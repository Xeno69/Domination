// Handles UI buttons, filters, zoom, clearances, broadcasts, and dialog unload for ATC Flight Radar
#include "..\x_setup.sqf"

disableSerialization;
params [["_cmd", "", [""]]];

private _disp = uiNamespace getVariable ["D_ATCRadarDialog", displayNull];

if (_cmd == "UNLOAD") exitWith {
	uiNamespace setVariable ["D_ATCRadarDialog", nil];
	if (!isNil "d_atc_ui_savedBaseMarkers" && {d_atc_ui_savedBaseMarkers isNotEqualTo []}) then {
		{
			_x params ["_mName", "_mAlpha", "_mSize"];
			if (markerType _mName isNotEqualTo "") then {
				_mName setMarkerAlphaLocal _mAlpha;
				_mName setMarkerSizeLocal _mSize;
			};
		} forEach d_atc_ui_savedBaseMarkers;
		d_atc_ui_savedBaseMarkers = [];
	};
	d_atc_ui_targetMode = false;
	d_atc_ui_trackMode = false;
	d_atc_ui_mousePos = [];
	d_atc_ui_trails = createHashMap;
	d_atc_ui_servicePads = [];
	d_atc_ui_lastZoomTxt = "";
	d_atc_ui_lastBraaTxt = "";
	["RELEASE", player, getPlayerUID player] remoteExecCall ["d_fnc_atcradarserver", 2];
};

if (isNull _disp) exitWith {};

private _map = _disp displayCtrl 7805;

if (_cmd == "SET_TRACK") exitWith {
	params ["", ["_state", false]];
	d_atc_ui_trackMode = _state;
	private _tBtn = _disp displayCtrl 7855;
	if (_state) then {
		_tBtn ctrlSetText "TRACK: ON";
		_tBtn ctrlSetTextColor [0.34, 0.96, 0.62, 1];
		_tBtn ctrlSetBackgroundColor [0.06, 0.24, 0.16, 0.96];
	} else {
		_tBtn ctrlSetText "TRACK";
		_tBtn ctrlSetTextColor [0.92, 0.95, 0.98, 1];
		_tBtn ctrlSetBackgroundColor [0.09, 0.13, 0.18, 0.94];
	};
};

if (_cmd == "RANGE") exitWith {
	params ["", ["_meters", 10000]];
	if (missionNamespace getVariable ["d_atc_ui_trackMode", false]) then {
		["SET_TRACK", false] call d_fnc_atcradar_action;
	};
	private _center = missionNamespace getVariable ["d_atc_ui_basePos", getPosATL player];
	ctrlMapAnimClear _map;
	if (_meters <= 0) then {
		_map ctrlMapAnimAdd [0.25, 0.85, [worldSize / 2, worldSize / 2, 0]];
	} else {
		private _scale = (_meters / (worldSize max 8192)) min 0.9 max 0.025;
		_map ctrlMapAnimAdd [0.25, _scale, _center];
	};
	ctrlMapAnimCommit _map;
};

if (_cmd == "CENTER_BASE") exitWith {
	if (missionNamespace getVariable ["d_atc_ui_trackMode", false]) then {
		["SET_TRACK", false] call d_fnc_atcradar_action;
	};
	private _center = missionNamespace getVariable ["d_atc_ui_basePos", getPosATL player];
	ctrlMapAnimClear _map;
	_map ctrlMapAnimAdd [0.25, ctrlMapScale _map, _center];
	ctrlMapAnimCommit _map;
};

if (_cmd == "CENTER_SEL") exitWith {
	private _sel = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _sel || {!alive _sel}) exitWith {
		["SET_TRACK", false] call d_fnc_atcradar_action;
	};
	private _newState = !(missionNamespace getVariable ["d_atc_ui_trackMode", false]);
	["SET_TRACK", _newState] call d_fnc_atcradar_action;
	if (_newState) then {
		ctrlMapAnimClear _map;
		_map ctrlMapAnimAdd [0.25, ctrlMapScale _map, getPosATLVisual _sel];
		ctrlMapAnimCommit _map;
	};
	playSound "ReadoutClick";
};

if (_cmd == "FILTER") exitWith {
	params ["", ["_key", ""], ["_val", true]];
	if (isNil "d_atc_ui_filters") then {d_atc_ui_filters = createHashMap};
	d_atc_ui_filters set [_key, _val];
};

if (_cmd == "CYCLE_HOSTILE_MODE") exitWith {
	private _cur = missionNamespace getVariable ["d_atc_ui_hostileMode", "BOTH"];
	private _next = switch (_cur) do {
		case "BOTH": {"AIR"};
		case "AIR": {"LAND"};
		default {"BOTH"};
	};
	d_atc_ui_hostileMode = _next;
	private _btn = _disp displayCtrl 7860;
	switch (_next) do {
		case "AIR": {
			_btn ctrlSetText "TGT: AIR ONLY";
			_btn ctrlSetTextColor [1, 0.44, 0.42, 1];
			_btn ctrlSetBackgroundColor [0.28, 0.07, 0.08, 0.94];
		};
		case "LAND": {
			_btn ctrlSetText "TGT: LAND ONLY";
			_btn ctrlSetTextColor [1, 0.68, 0.28, 1];
			_btn ctrlSetBackgroundColor [0.24, 0.13, 0.05, 0.94];
		};
		default {
			_btn ctrlSetText "TGT: AIR+LAND";
			_btn ctrlSetTextColor [1, 0.82, 0.36, 1];
			_btn ctrlSetBackgroundColor [0.22, 0.09, 0.08, 0.94];
		};
	};
	playSound "ReadoutClick";
};

if (_cmd == "SELECT_LB") exitWith {
	if (missionNamespace getVariable ["d_atc_ui_refreshing", false]) exitWith {};
	params ["", ["_idx", -1]];
	private _list = missionNamespace getVariable ["d_atc_ui_selectable", []];
	if (_idx >= 0 && {_idx < count _list}) then {
		private _cand = _list # _idx;
		if !([_cand] call (missionNamespace getVariable ["d_atc_fnc_isOptOut", {false}])) then {
			d_atc_ui_selected = _cand;
		};
	};
};

if (_cmd == "TOGGLE_TARGET_MODE") exitWith {
	private _sel = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _sel || {!alive _sel || {[_sel] call (missionNamespace getVariable ["d_atc_fnc_isOptOut", {false}])}}) exitWith {};
	d_atc_ui_targetMode = !(missionNamespace getVariable ["d_atc_ui_targetMode", false]);
	(_disp displayCtrl 7806) ctrlShow d_atc_ui_targetMode;
	playSound "ReadoutClick";
};

if (_cmd == "SEND_ORDER") exitWith {
	params ["", ["_orderType", ""]];
	private _sel = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _sel || {!alive _sel || {[_sel] call (missionNamespace getVariable ["d_atc_fnc_isOptOut", {false}])}}) exitWith {};

	d_atc_ui_targetMode = false;
	(_disp displayCtrl 7806) ctrlShow false;

	private _rwyIdx = (lbCurSel (_disp displayCtrl 7830)) max 0;
	private _rwys = missionNamespace getVariable ["d_atc_ui_runways", []];
	private _subType = "";
	private _targetPos = [];
	private _isRwyOrder = false;

	private _isVtolOrHeli = (_sel isKindOf "Helicopter")
		|| {getNumber ((configOf _sel) >> "vtol") > 0}
		|| {_sel isKindOf "VTOL_Base_F"};

	if (_orderType == "TAKEOFF" && {_isVtolOrHeli}) then {
		// Helicopters & VTOLs take off directly from their current position (no runway required)
		private _curHdg = round (getDir _sel);
		private _hdgStr = format ["%1%2%3", ["", "0"] select (_curHdg < 100), ["", "0"] select (_curHdg < 10), _curHdg];
		_subType = format ["PRESENT|%1", _hdgStr];
		_targetPos = getPosATLVisual _sel;
		_isRwyOrder = false;
	} else {
		if (_orderType == "LANDING" && {_isVtolOrHeli}) then {
			// Helicopters & VTOLs land at a free clear spot near the Base Flag (off the runway)
			private _flagPos = if (!isNil "d_FLAG_BASE" && {!isNull d_FLAG_BASE}) then {
				getPosATL d_FLAG_BASE
			} else {
				missionNamespace getVariable ["d_atc_ui_basePos", getPosATL player]
			};
			_flagPos = [_flagPos # 0, _flagPos # 1, 0];

			private _bb = 0 boundingBoxReal _sel;
			private _acRad = (((_bb # 1 # 0) - (_bb # 0 # 0)) max ((_bb # 1 # 1) - (_bb # 0 # 1))) * 0.5;
			_acRad = (_acRad max 7) min 20;
			private _safeClear = _acRad + 4;

			// Avoid assigning the same landing spot to two aircraft simultaneously
			private _reservedSpots = [];
			{
				if (!isNull _x && {alive _x && {_x != _sel}}) then {
					private _o = _x getVariable ["d_atc_order", []];
					if (_o isNotEqualTo [] && {(_o # 0) == "LANDING" && {(_o # 2) isNotEqualTo []}}) then {
						_reservedSpots pushBack (_o # 2);
					};
				};
			} forEach (missionNamespace getVariable ["d_atc_ui_aircraft", []]);

			// Runway exclusion zone (+18m margin) so vertical-landing aircraft stay clear of the true runway
			private _rwyGeom = missionNamespace getVariable ["d_atc_ui_rwyGeom", []];
			private _rwyArea = if (_rwyGeom isNotEqualTo []) then {
				_rwyGeom params ["_rgPos", "_rgHalfLen", "_rgHalfW", "_rgDir"];
				[_rgPos, _rgHalfW + 18, _rgHalfLen + 18, _rgDir, true]
			} else {
				private _rwyMrk = missionNamespace getVariable ["d_atc_ui_rwyMarker", "d_runwaymarker"];
				if (markerPos _rwyMrk isNotEqualTo [0, 0, 0]) then {
					private _rs = markerSize _rwyMrk;
					[markerPos _rwyMrk, (_rs # 0) + 18, (_rs # 1) + 18, markerDir _rwyMrk, true]
				} else {
					[]
				}
			};

			// Avoid blocking service pads and bonus spawn markers
			private _avoidPos = [];
			{
				private _mp = markerPos _x;
				if (_mp isNotEqualTo [0, 0, 0]) then {_avoidPos pushBack _mp};
			} forEach [
				"d_chopper_service", "d_wreck_service", "d_aircraft_service", "d_vec_service", "bonus_air", "bonus_vehicles",
				"d_chopper_serviceR", "d_wreck_serviceR", "d_aircraft_serviceR", "d_vehicle_serviceR", "bonus_airR", "bonus_vehiclesR"
			];

			private _fnc_isSpotFree = {
				params ["_p", ["_maxGrad", 0.22], ["_clr", _safeClear]];
				if (surfaceIsWater _p) exitWith {false};
				if (_rwyArea isNotEqualTo [] && {_p inArea _rwyArea}) exitWith {false};
				if (_p distance2D _flagPos < 20) exitWith {false};
				if ((_reservedSpots findIf {_x distance2D _p < (_clr * 1.8)}) != -1) exitWith {false};
				if ((_avoidPos findIf {_x distance2D _p < 18}) != -1) exitWith {false};
				if ((_p isFlatEmpty [-1, -1, _maxGrad, (_acRad min 8), 0, false]) isEqualTo []) exitWith {false};

				// Must be free of other vehicles and crates
				private _nearVehs = (nearestObjects [_p, ["Air", "LandVehicle", "Ship", "ReammoBox_F"], _clr]) - [_sel];
				if (_nearVehs isNotEqualTo []) exitWith {false};

				// Must be free of buildings, tents, flagpoles, and tall static objects (excluding flat HeliH pads)
				private _nearObjs = nearestObjects [_p, ["Building", "Static", "ThingX"], _clr];
				private _blocked = (_nearObjs findIf {
					!(_x isKindOf "HeliH") && {
						private _ob = 0 boundingBoxReal _x;
						((_ob # 1 # 2) - (_ob # 0 # 2)) >= 0.45
					}
				}) != -1;
				if (_blocked) exitWith {false};

				// Must be free of terrain obstacles (trees, poles, walls, hangars, fuel stations, edge lights)
				private _nearTerr = nearestTerrainObjects [_p, ["TREE", "SMALL TREE", "BUILDING", "HOUSE", "WALL", "FENCE", "POWER LINES", "LIGHTHOUSE", "FUELSTATION", "TOWER", "BUNKER", "FORTRESS", "TRANSMITTER", "WATERTOWER", "HIDE"], _clr, false, true];
				(_nearTerr findIf {
					private _tb = 0 boundingBoxReal _x;
					((_tb # 1 # 2) - (_tb # 0 # 2)) >= 0.45
				}) == -1
			};

			private _landPos = [];

			// 1. Prefer a free existing helipad near the Base Flag (excluding ammo-load pads)
			private _pads = (nearestObjects [_flagPos, ["HeliH"], 220]) select {((toLowerANSI (str _x)) find "d_ammoload") != 0};
			{
				private _pp = getPosATL _x;
				_pp set [2, 0];
				if ([_pp] call _fnc_isSpotFree) exitWith {
					_landPos = _pp;
				};
			} forEach _pads;

			// 2. Otherwise sweep expanding rings around Base Flag starting from aircraft's approach bearing
			if (_landPos isEqualTo []) then {
				private _baseAng = _flagPos getDir _sel;
				{
					private _dist = _x;
					for "_a" from 0 to 23 do {
						private _cand = _flagPos getPos [_dist, (_baseAng + (_a * 15)) % 360];
						_cand set [2, 0];
						if ([_cand] call _fnc_isSpotFree) exitWith {
							_landPos = _cand;
						};
					};
					if (_landPos isNotEqualTo []) exitWith {};
				} forEach [32, 50, 70, 95, 125, 160, 200];
			};

			// 3. Relaxed fallback if base is tightly packed / sloped
			if (_landPos isEqualTo []) then {
				private _baseAng = _flagPos getDir _sel;
				{
					private _dist = _x;
					for "_a" from 0 to 23 do {
						private _cand = _flagPos getPos [_dist, (_baseAng + (_a * 15)) % 360];
						_cand set [2, 0];
						if ([_cand, 0.35, (_acRad + 2)] call _fnc_isSpotFree) exitWith {
							_landPos = _cand;
						};
					};
					if (_landPos isNotEqualTo []) exitWith {};
				} forEach [40, 75, 120, 175, 230];
			};

			if (_landPos isEqualTo []) then {
				private _emp = _flagPos findEmptyPosition [25, 240, typeOf _sel];
				if (_emp isNotEqualTo [] && {!surfaceIsWater _emp && {_rwyArea isEqualTo [] || {!(_emp inArea _rwyArea)}}}) then {
					_landPos = [_emp # 0, _emp # 1, 0];
				} else {
					_landPos = _flagPos getPos [45, _flagPos getDir _sel];
					_landPos set [2, 0];
				};
			};

			private _appHdg = round (_sel getDir _landPos);
			private _hdgStr = format ["%1%2%3", ["", "0"] select (_appHdg < 100), ["", "0"] select (_appHdg < 10), _appHdg];
			_subType = format ["BASE LZ|%1", _hdgStr];
			_targetPos = _landPos;
			_isRwyOrder = false;
		} else {
			if (_rwys isNotEqualTo [] && {_rwyIdx < count _rwys}) then {
				(_rwys # _rwyIdx) params ["", "_shortLbl", "_padPos", "_padHdg", "_usesRwy"];
				_isRwyOrder = _usesRwy;
				if (_orderType in ["TAKEOFF", "LANDING"]) then {
					private _hdgStr = format ["%1%2%3", ["", "0"] select (_padHdg < 100), ["", "0"] select (_padHdg < 10), _padHdg];
					_subType = format ["%1|%2", _shortLbl, _hdgStr];
					_targetPos = _padPos;
				} else {
					if (_orderType == "HOLD") then {
						_subType = _shortLbl;
						_targetPos = getPosATLVisual _sel;
					};
				};
			};
		};
	};

	// Warn controller if issuing runway takeoff/landing while runway is occupied
	private _rwyMarker = missionNamespace getVariable ["d_atc_ui_rwyMarker", "d_runwaymarker"];
	private _rwyOcc = missionNamespace getVariable ["d_atc_ui_rwyOccupied", (markerColor _rwyMarker) == "ColorRed"];
	if (_isRwyOrder && {_orderType in ["TAKEOFF", "LANDING"] && {_rwyOcc}}) then {
		systemChat (localize "STR_DOM_MISSIONSTRING_2215");
		playSound "FD_CP_Not_Clear_F";
	} else {
		playSound "ReadoutClick";
	};

	private _note = ctrlText (_disp displayCtrl 7841);
	["ORDER", player, _sel, _orderType, _targetPos, objNull, _subType, _note] remoteExecCall ["d_fnc_atcradarserver", 2];
};

if (_cmd == "BROADCAST") exitWith {
	private _msg = ctrlText (_disp displayCtrl 7841);
	if (_msg isEqualTo "") then {
		private _rwyMarker = missionNamespace getVariable ["d_atc_ui_rwyMarker", "d_runwaymarker"];
		private _rwyOcc = missionNamespace getVariable ["d_atc_ui_rwyOccupied", (markerColor _rwyMarker) == "ColorRed"];
		_msg = if (_rwyOcc) then {
			localize "STR_DOM_MISSIONSTRING_2201"
		} else {
			localize "STR_DOM_MISSIONSTRING_2200"
		};
	};
	["BROADCAST", player, _msg] remoteExecCall ["d_fnc_atcradarserver", 2];
	(_disp displayCtrl 7841) ctrlSetText "";
	playSound "ReadoutClick";
};
