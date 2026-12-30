// Initializes and updates the ATC Flight Radar dialog (D_ATCRadarDialog)
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
disableSerialization;

params ["_disp"];
if (isNull _disp) exitWith {};

uiNamespace setVariable ["D_ATCRadarDialog", _disp];

private _sKey = call {
	private _s = side (group player);
	if (_s == blufor) exitWith {"W"};
	if (_s == opfor) exitWith {"E"};
	"G"
};

// Map-portable base & runway detection
private _rwyMarker = if (d_tt_ver && {_sKey == "E"}) then {"d_runwaymarker_o"} else {"d_runwaymarker"};
private _hasRunway = markerPos _rwyMarker isNotEqualTo [0, 0, 0];

private _termInfo = (missionNamespace getVariable ["d_atc_terminals", createHashMap]) getOrDefault [_sKey, []];
private _basePos = if (_termInfo isNotEqualTo [] && {count _termInfo >= 2}) then {
	_termInfo # 1
} else {
	#ifndef __TT__
	if (!isNil "d_base_array" && {count d_base_array > 0}) then {d_base_array # 0} else {getPosASL player}
	#else
	((d_base_array # ([0, 1] select (_sKey == "E"))) # 0)
	#endif
};

// Build dynamic runway / landing pad list for this map (works on Altis and any other map!)
d_atc_ui_runways = [];
if (_hasRunway) then {
	private _rPos = markerPos _rwyMarker;
	private _rSize = markerSize _rwyMarker;
	private _rawDir = (((markerDir _rwyMarker) % 360) + 360) % 360;
	// Align runway heading to the LONG axis of the marker rectangle (handles both width > height and height > width)
	private _longDir = if ((_rSize # 0) > (_rSize # 1)) then {(_rawDir + 90) % 360} else {_rawDir};
	private _rDir = _longDir % 180; // 0..179 deg (e.g. 042° -> RWY 04)
	private _rDirOpp = _rDir + 180; // 180..359 deg (e.g. 222° -> RWY 22)

	private _numA = round (_rDir / 10);
	if (_numA == 0) then {_numA = 36};
	private _numB = ((_numA + 17) % 36) + 1;

	private _strA = if (_numA < 10) then {format ["0%1", _numA]} else {str _numA};
	private _strB = if (_numB < 10) then {format ["0%1", _numB]} else {str _numB};
	private _hdgA = round _rDir;
	private _hdgB = round _rDirOpp;
	private _hdgAStr = format ["%1%2%3", ["", "0"] select (_hdgA < 100), ["", "0"] select (_hdgA < 10), _hdgA];
	private _hdgBStr = format ["%1%2%3", ["", "0"] select (_hdgB < 100), ["", "0"] select (_hdgB < 10), _hdgB];

	private _halfLen = ((_rSize # 0) max (_rSize # 1)) * 0.75;
	private _thrA = _rPos getPos [_halfLen, _rDirOpp];
	private _thrB = _rPos getPos [_halfLen, _rDir];

	d_atc_ui_runways pushBack [format ["RWY %1 (%2°)", _strA, _hdgAStr], format ["RWY %1", _strA], _thrA, _hdgA, true];
	d_atc_ui_runways pushBack [format ["RWY %1 (%2°)", _strB, _hdgBStr], format ["RWY %1", _strB], _thrB, _hdgB, true];
} else {
	// Fallback only for maps without a runway marker
	d_atc_ui_runways pushBack ["BASE HELIPAD", "HELIPAD", [_basePos # 0, _basePos # 1, 0], 0, false];
};

// Populate Runway combo (IDC 7830)
private _cbRwy = _disp displayCtrl 7830;
lbClear _cbRwy;
{
	_cbRwy lbAdd (_x # 0);
} forEach d_atc_ui_runways;
if (count d_atc_ui_runways > 0) then {_cbRwy lbSetCurSel 0};

// Populate Target Type combo (IDC 7840)
d_atc_ui_targetTypes = [
	["CAS", "CAS / Strike"],
	["INTERCEPT", "Air Intercept"],
	["LZ", "LZ / Dropzone"],
	["ORBIT", "Patrol / Orbit"]
];
private _cbTgt = _disp displayCtrl 7840;
lbClear _cbTgt;
{
	_cbTgt lbAdd (_x # 1);
} forEach d_atc_ui_targetTypes;
_cbTgt lbSetCurSel 0;

// Shared client UI state
d_atc_ui_sideKey = _sKey;
d_atc_ui_basePos = [_basePos # 0, _basePos # 1, 0];
d_atc_ui_rwyMarker = _rwyMarker;
d_atc_ui_hasRunway = _hasRunway;
d_atc_ui_selected = objNull;
d_atc_ui_aircraft = [];
d_atc_ui_hostiles = [];
d_atc_ui_hostileGround = [];
d_atc_ui_hostileMode = "BOTH";
d_atc_ui_targetMode = false;
d_atc_ui_lastZoomTxt = "";
d_atc_ui_filters = createHashMapFromArray [
	["GROUND", true],
	["RUNWAY", true],
	["TAGS", true]
];

// Hide target-mode banner initially
(_disp displayCtrl 7806) ctrlShow false;

// Center radar on airfield at ~10 km view
private _map = _disp displayCtrl 7805;
private _initScale = (10000 / (worldSize max 8192)) min 0.45 max 0.06;
_map ctrlMapAnimAdd [0, _initScale, d_atc_ui_basePos];
ctrlMapAnimCommit _map;

// Claim active ATC operator seat on server
["CLAIM", player] remoteExecCall ["d_fnc_atcradarserver", 2];

private _fnc_pad3 = {
	private _n = round _this;
	format ["%1%2%3", ["", "0"] select (_n < 100), ["", "0"] select (_n < 10), _n]
};

// Live UI refresh loop (exits automatically when dialog closes)
while {!isNull _disp} do {
	// Auto-close if player dies or falls unconscious
	if (!alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false]}}) exitWith {
		closeDialog 0;
	};

	// Check operator status
	private _opInfo = (missionNamespace getVariable ["d_atc_operators", createHashMap]) getOrDefault [_sKey, [objNull, ""]];
	_opInfo params [["_opUnit", objNull], ["_opName", ""]];

	// If seat became free while dialog is open in view-only mode, claim it automatically
	if (isNull _opUnit) then {
		["CLAIM", player] remoteExecCall ["d_fnc_atcradarserver", 2];
	};

	private _isOperator = (_opUnit == player);
	private _opCtrl = _disp displayCtrl 7801;
	if (_isOperator) then {
		_opCtrl ctrlSetText format [localize "STR_DOM_MISSIONSTRING_2182", name player];
		_opCtrl ctrlSetTextColor [0.42, 0.88, 1.0, 1];
	} else {
		if (!isNull _opUnit && {_opName isNotEqualTo ""}) then {
			_opCtrl ctrlSetText format [localize "STR_DOM_MISSIONSTRING_2184", _opName];
			_opCtrl ctrlSetTextColor [1.0, 0.82, 0.30, 1];
		} else {
			_opCtrl ctrlSetText (localize "STR_DOM_MISSIONSTRING_2183");
			_opCtrl ctrlSetTextColor [0.66, 0.74, 0.82, 1];
		};
	};

	// Update Runway status badge
	private _rwyCtrl = _disp displayCtrl 7802;
	if (_hasRunway) then {
		private _rwyOccupied = (markerColor _rwyMarker) == "ColorRed";
		if (_rwyOccupied) then {
			_rwyCtrl ctrlSetText (localize "STR_DOM_MISSIONSTRING_2201");
			_rwyCtrl ctrlSetTextColor [1.0, 0.36, 0.34, 1];
			_rwyCtrl ctrlSetBackgroundColor [0.36, 0.08, 0.09, 0.95];
		} else {
			_rwyCtrl ctrlSetText (localize "STR_DOM_MISSIONSTRING_2200");
			_rwyCtrl ctrlSetTextColor [0.34, 0.96, 0.56, 1];
			_rwyCtrl ctrlSetBackgroundColor [0.05, 0.18, 0.11, 0.95];
		};
	} else {
		_rwyCtrl ctrlSetText "ATC HELIPAD";
		_rwyCtrl ctrlSetTextColor [0.42, 0.88, 1.0, 1];
		_rwyCtrl ctrlSetBackgroundColor [0.05, 0.11, 0.16, 0.95];
	};

	// Collect friendly player aircraft (same side)
	private _mySide = side (group player);
	private _airList = [];
	private _seen = [];
	{
		if (alive _x && {!(_x isKindOf "VirtualMan_F") && {side (group _x) == _mySide}}) then {
			private _v = vehicle _x;
			if (_v != _x && {alive _v && {_v isKindOf "Air" && {!(_v isKindOf "ParachuteBase") && {!(_v in _seen)}}}}) then {
				_seen pushBack _v;
				private _req = _v getVariable ["d_atc_req", []];
				private _prio = [1, 0] select (_req isNotEqualTo []);
				_airList pushBack [_prio, name (currentPilot _v), _v];
			};
		};
	} forEach (allPlayers - entities "HeadlessClient_F");
	_airList sort true;

	private _vehList = _airList apply {_x # 2};
	d_atc_ui_aircraft = _vehList;

	// Scan hostile air (>= 30m AGL) and hostile ground/naval combat vehicles at 2.5 Hz (fast onDraw)
	private _hAir = [];
	private _hGnd = [];
	{
		if (alive _x && {!(_x isKindOf "ParachuteBase")}) then {
			private _isAir = _x isKindOf "Air";
			if (_isAir || {_x isKindOf "LandVehicle" || {_x isKindOf "StaticWeapon" || {_x isKindOf "Ship"}}}) then {
				private _eff = effectiveCommander _x;
				private _vSide = if (!isNull _eff && {alive _eff}) then {
					side (group _eff)
				} else {
					if (unitIsUAV _x) then {
						[getNumber (configOf _x >> "side")] call BIS_fnc_sideType
					} else {
						sideUnknown
					}
				};
				if (_vSide in [west, east, independent] && {_mySide getFriend _vSide < 0.6}) then {
					if (_isAir) then {
						if (((getPosATLVisual _x) # 2) >= 30) then {
							_hAir pushBack _x;
						};
					} else {
						_hGnd pushBack _x;
					};
				};
			};
		};
	} forEach vehicles;
	d_atc_ui_hostiles = _hAir;
	d_atc_ui_hostileGround = _hGnd;

	// Update clock & contact counter
	private _dt = date;
	private _hh = _dt # 3;
	private _mm = _dt # 4;
	private _timeStr = format ["%1%2:%3%4", ["", "0"] select (_hh < 10), _hh, ["", "0"] select (_mm < 10), _mm];
	(_disp displayCtrl 7803) ctrlSetText format ["%1 | FRD: %2 | H-AIR: %3 | H-GND: %4", _timeStr, count _vehList, count _hAir, count _hGnd];

	// Backup refresh of top-bar zoom badge (IDC 7807) in case onDraw did not update yet
	private _zScale = (ctrlMapScale _map) max 0.001;
	private _zMult = 1 / _zScale;
	private _zStr = if (_zMult >= 10) then {str (round _zMult)} else {_zMult toFixed 1};
	private _zPos = ctrlPosition _map;
	private _zSpan = if (count _zPos == 4 && {(_zPos # 2) > 0 && {(_zPos # 3) > 0}}) then {
		(_map ctrlMapScreenToWorld [_zPos # 0, (_zPos # 1) + ((_zPos # 3) * 0.5)]) distance2D (_map ctrlMapScreenToWorld [(_zPos # 0) + (_zPos # 2), (_zPos # 1) + ((_zPos # 3) * 0.5)])
	} else {
		worldSize * _zScale
	};
	if (_zSpan <= 1) then {_zSpan = worldSize * _zScale};
	private _zSpanStr = if (_zSpan >= 1000) then {format ["%1 km", (_zSpan / 1000) toFixed 1]} else {format ["%1 m", round _zSpan]};
	private _zTxt = format ["ZOOM %1x | %2", _zStr, _zSpanStr];
	d_atc_ui_lastZoomTxt = _zTxt;
	(_disp displayCtrl 7807) ctrlSetText _zTxt;

	// Refresh listbox (IDC 7810) while preserving current selection
	d_atc_ui_refreshing = true;
	private _lb = _disp displayCtrl 7810;
	private _prevSel = d_atc_ui_selected;
	lbClear _lb;
	private _selIdx = -1;
	{
		private _v = _x;
		private _pilot = currentPilot _v;
		private _pName = if (!isNull _pilot) then {name _pilot} else {
			private _c = (crew _v) select {alive _x && {isPlayer _x}};
			if (_c isNotEqualTo []) then {name (_c # 0)} else {"CREW"}
		};
		private _vName = getText (configOf _v >> "displayName");
		private _alt = round ((getPosATL _v) # 2);
		private _req = _v getVariable ["d_atc_req", []];
		private _ord = _v getVariable ["d_atc_order", []];

		private _tag = "";
		private _col = [0.92, 0.95, 0.98, 1];
		if (_req isNotEqualTo []) then {
			_tag = if ((_req # 0) == "REQ_TAKEOFF") then {" [REQ T/O]"} else {" [REQ LND]"};
			_col = [1.0, 0.84, 0.28, 1];
		} else {
			if (_ord isNotEqualTo []) then {
				private _ot = _ord # 0;
				_tag = switch (_ot) do {
					case "TAKEOFF": {" [CLR T/O]"};
					case "LANDING": {" [CLR LND]"};
					case "HOLD": {" [HOLD]"};
					case "GOAROUND": {" [ABORT]"};
					case "TARGET": {format [" [%1]", _ord # 1]};
					default {""};
				};
				_col = switch (_ot) do {
					case "TAKEOFF": {[0.38, 0.96, 0.56, 1]};
					case "LANDING": {[0.40, 0.88, 1.0, 1]};
					case "HOLD": {[1.0, 0.84, 0.32, 1]};
					case "GOAROUND": {[1.0, 0.36, 0.34, 1]};
					case "TARGET": {[1.0, 0.68, 0.26, 1]};
					default {[0.92, 0.95, 0.98, 1]};
				};
			};
		};

		private _idx = _lb lbAdd format ["%1 | %2 (%3m)%4", _pName, _vName, _alt, _tag];
		_lb lbSetColor [_idx, _col];
		if (_v == _prevSel) then {_selIdx = _idx};
	} forEach _vehList;

	if (_selIdx == -1 && {count _vehList > 0}) then {
		_selIdx = 0;
		d_atc_ui_selected = _vehList # 0;
	};
	if (_selIdx >= 0) then {
		_lb lbSetCurSel _selIdx;
	} else {
		d_atc_ui_selected = objNull;
	};
	d_atc_ui_refreshing = false;

	// Update Telemetry StructuredText (IDC 7820)
	private _telCtrl = _disp displayCtrl 7820;
	if (!isNull d_atc_ui_selected && {alive d_atc_ui_selected}) then {
		private _v = d_atc_ui_selected;
		private _vName = getText (configOf _v >> "displayName");
		private _crewNames = ((crew _v) select {alive _x}) apply {name _x};
		private _altAgl = round ((getPosATL _v) # 2);
		private _altAsl = round ((getPosASL _v) # 2);
		private _spd = round (speed _v);
		private _hdg = (getDir _v) call _fnc_pad3;
		private _fuel = round ((fuel _v) * 100);
		private _hp = round ((1 - damage _v) * 100);
		private _distBase = ((_v distance2D d_atc_ui_basePos) / 1000) toFixed 1;
		private _brgFromBase = (d_atc_ui_basePos getDir _v) call _fnc_pad3;

		private _ord = _v getVariable ["d_atc_order", []];
		private _req = _v getVariable ["d_atc_req", []];
		private _ordStr = "<t color='#8aa0b5'>NONE</t>";
		if (_ord isNotEqualTo []) then {
			private _ot = _ord # 0;
			private _osub = _ord # 1;
			private _onote = _ord # 4;
			private _colHex = switch (_ot) do {
				case "TAKEOFF": {"#56f58c"};
				case "LANDING": {"#5cd8ff"};
				case "HOLD": {"#ffd652"};
				case "GOAROUND": {"#ff5c57"};
				case "TARGET": {"#ffaa3b"};
				default {"#e6eef5"};
			};
			private _dispSub = _osub;
			if (_ot == "TAKEOFF" && {(_osub find "PRESENT|") == 0}) then {
				_dispSub = "PRESENT POS";
			} else {
				if (_ot == "LANDING" && {(_osub find "BASE LZ|") == 0}) then {
					_dispSub = "BASE LZ";
				};
			};
			_ordStr = format ["<t color='%1'>%2 %3%4</t>", _colHex, _ot, _dispSub, if (_onote isNotEqualTo "") then {" - " + _onote} else {""}];
		};
		private _reqLine = "";
		if (_req isNotEqualTo []) then {
			private _rqTxt = if ((_req # 0) == "REQ_TAKEOFF") then {"TAKEOFF CLEARANCE"} else {"LANDING CLEARANCE"};
			_reqLine = format ["<br/><t color='#ffd652'>REQ: %1 (%2)</t>", _rqTxt, _req # 2];
		};

		_telCtrl ctrlSetStructuredText parseText format [
			"<t size='0.94' font='PuristaMedium' color='#dce6f0'><t font='PuristaSemibold' color='#62ceff'>%1</t> | Crew: %2<br/>ALT: %3m AGL (%4m ASL) | SPD: %5 km/h | HDG: %6°<br/>BASE: %7 km (BRG %8°) | FUEL: %9%11 | HULL: %10%11<br/>ORDER: %12%13</t>",
			_vName,
			(_crewNames joinString ", ") select [0, 42],
			_altAgl, _altAsl, _spd, _hdg,
			_distBase, _brgFromBase,
			_fuel, _hp, "%",
			_ordStr, _reqLine
		];
	} else {
		_telCtrl ctrlSetStructuredText parseText "<t size='0.94' font='PuristaMedium' color='#8aa0b5'>No active friendly aircraft selected.</t>";
		if (d_atc_ui_targetMode) then {
			d_atc_ui_targetMode = false;
			(_disp displayCtrl 7806) ctrlShow false;
		};
	};

	// Enable/disable operator controls
	private _canCmd = _isOperator && {!isNull d_atc_ui_selected && {alive d_atc_ui_selected}};
	{
		(_disp displayCtrl _x) ctrlEnable _canCmd;
	} forEach [7831, 7832, 7833, 7834, 7842, 7843];
	(_disp displayCtrl 7844) ctrlEnable _isOperator;

	sleep 0.4;
};
