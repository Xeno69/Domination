// Live tactical ATC Flight Radar onDraw renderer
#include "..\x_setup.sqf"

disableSerialization;
params ["_map"];

private _basePos = missionNamespace getVariable ["d_atc_ui_basePos", [0, 0, 0]];
if (_basePos isEqualTo [0, 0, 0]) exitWith {};

private _filters = missionNamespace getVariable ["d_atc_ui_filters", createHashMap];
private _hostileMode = missionNamespace getVariable ["d_atc_ui_hostileMode", "BOTH"];
private _showHostileAir = _hostileMode in ["BOTH", "AIR"];
private _showHostileLand = _hostileMode in ["BOTH", "LAND"];
private _showGround = _filters getOrDefault ["GROUND", true];
private _showRunway = _filters getOrDefault ["RUNWAY", true];
private _showThreat = _filters getOrDefault ["THREAT", true];
private _showTags = _filters getOrDefault ["TAGS", true];
private _selVeh = missionNamespace getVariable ["d_atc_ui_selected", objNull];
private _rwyMarker = missionNamespace getVariable ["d_atc_ui_rwyMarker", "d_runwaymarker"];
private _hasRunway = missionNamespace getVariable ["d_atc_ui_hasRunway", false];

private _t = diag_tickTime;
private _pulse = 0.55 + (0.45 * sin (_t * 360));
private _mapScale = (ctrlMapScale _map) max 0.001;

if (isNil "d_atc_ui_iconCache") then {d_atc_ui_iconCache = createHashMap};
private _fnc_getAirIcon = {
	params ["_veh", ["_isHostile", false]];
	private _isUav = unitIsUAV _veh;
	private _key = format ["%1_%2", typeOf _veh, [0, 1] select _isHostile];
	private _cached = d_atc_ui_iconCache get _key;
	if (!isNil "_cached") exitWith {_cached};

	private _res = if (_isUav) then {
		private _raw = getText (configOf _veh >> "icon");
		private _tex = "";
		if (_raw isNotEqualTo "") then {
			private _mapped = getText (configFile >> "CfgVehicleIcons" >> _raw);
			_tex = if (_mapped isNotEqualTo "") then {_mapped} else {_raw};
		};
		private _texL = toLowerANSI _tex;
		if (_tex isEqualTo "" || {_texL find "iconhelicopter" != -1 || {_texL find "iconplane" != -1}}) then {
			[["\A3\ui_f\data\map\markers\nato\b_uav.paa", "\A3\ui_f\data\map\markers\nato\o_uav.paa"] select _isHostile, false]
		} else {
			[_tex, true]
		}
	} else {
		if (_veh isKindOf "Plane") then {
			["\A3\ui_f\data\map\vehicleicons\iconplane_ca.paa", true]
		} else {
			["\A3\ui_f\data\map\vehicleicons\iconhelicopter_ca.paa", true]
		}
	};

	d_atc_ui_iconCache set [_key, _res];
	_res
};

if (isNil "d_atc_ui_roleCache") then {d_atc_ui_roleCache = createHashMap};
private _fnc_getHostileRole = {
	params ["_veh"];
	private _explicit = _veh getVariable ["d_atc_role", ""];
	if (_explicit isNotEqualTo "") exitWith {_explicit};

	private _vType = typeOf _veh;
	private _cached = d_atc_ui_roleCache get _vType;
	if (!isNil "_cached") exitWith {_cached};

	private _cfg = configOf _veh;
	private _typeL = toLowerANSI _vType;
	private _nameL = toLowerANSI (getText (_cfg >> "displayName"));
	private _hasPylons = isClass (_cfg >> "Components" >> "TransportPylonsComponent");

	private _allWpns = weapons _veh;
	{
		_allWpns append (_veh weaponsTurret _x);
	} forEach (allTurrets _veh);
	private _combatWpns = _allWpns select {
		private _wl = toLowerANSI _x;
		_wl find "cmflare" == -1
		&& {_wl find "smokelauncher" == -1
		&& {_wl find "laserdesignator" == -1
		&& {_wl find "horn" == -1
		&& {_wl find "fakeweapon" == -1}}}}
	};

	private _role = if (unitIsUAV _veh) then {
		if (_combatWpns isNotEqualTo [] || {_hasPylons || {_typeL find "_cas_" != -1}}) then {
			"UAV CAS"
		} else {
			"UAV"
		}
	} else {
		call {
			if (
				(_typeL find "_attack_" != -1)
				|| {_typeL find "_cas_" != -1}
				|| {_typeL find "_fighter_" != -1}
				|| {_typeL find "_gunship" != -1}
				|| {_nameL find "kajman" != -1}
				|| {_nameL find "blackfoot" != -1}
				|| {_nameL find "neophron" != -1}
				|| {_nameL find "wipeout" != -1}
				|| {_nameL find "shikra" != -1}
				|| {_nameL find "gryphon" != -1}
				|| {_nameL find "buzzard" != -1}
				|| {_typeL find "mi24" != -1}
				|| {_typeL find "mi28" != -1}
				|| {_typeL find "ka52" != -1}
				|| {_typeL find "ka50" != -1}
				|| {_typeL find "ah64" != -1}
				|| {_typeL find "ah1" != -1}
				|| {_typeL find "su25" != -1}
				|| {_typeL find "mig" != -1}
				|| {_typeL find "a10" != -1}
				|| {_typeL find "f22" != -1}
				|| {_typeL find "fw190" != -1}
				|| {_typeL find "ju87" != -1}
			) exitWith {"CAS"};

			if (
				(_typeL find "_transport_" != -1)
				|| {_typeL find "_infantry_" != -1}
				|| {_typeL find "_vehicle_" != -1}
				|| {_typeL find "_cargo_" != -1}
				|| {_typeL find "_medevac_" != -1}
				|| {_typeL find "_unarmed_" != -1}
				|| {_nameL find "taru" != -1}
				|| {_nameL find "huron" != -1}
				|| {_nameL find "mohawk" != -1}
				|| {_nameL find "blackfish" != -1}
				|| {_nameL find "xi'an" != -1}
				|| {_typeL find "l410" != -1}
				|| {_typeL find "c130" != -1}
			) exitWith {"TRANSPORT"};

			private _seats = getNumber (_cfg >> "transportSoldier");
			if (_seats >= 6 && {!_hasPylons && {count _combatWpns <= 1}}) exitWith {"TRANSPORT"};
			if (_combatWpns isNotEqualTo [] || {_hasPylons}) exitWith {"CAS"};
			"TRANSPORT"
		}
	};

	d_atc_ui_roleCache set [_vType, _role];
	_role
};

if (isNil "d_atc_ui_gndCache") then {d_atc_ui_gndCache = createHashMap};
private _fnc_getGroundInfo = {
	params ["_veh"];
	private _vType = typeOf _veh;
	private _cached = d_atc_ui_gndCache get _vType;
	if (!isNil "_cached") exitWith {_cached};

	private _cfg = configOf _veh;
	private _typeL = toLowerANSI _vType;
	private _nameL = toLowerANSI (getText (_cfg >> "displayName"));

	// Resolve real vehicle map icon from config
	private _raw = getText (_cfg >> "icon");
	private _tex = "";
	if (_raw isNotEqualTo "") then {
		private _mapped = getText (configFile >> "CfgVehicleIcons" >> _raw);
		_tex = if (_mapped isNotEqualTo "") then {_mapped} else {_raw};
	};
	if (_tex isEqualTo "") then {
		_tex = if (_veh isKindOf "Tank") then {
			"\A3\ui_f\data\map\vehicleicons\icontank_ca.paa"
		} else {
			if (_veh isKindOf "StaticWeapon") then {
				"\A3\ui_f\data\map\vehicleicons\iconstaticaa_ca.paa"
			} else {
				if (_veh isKindOf "Ship") then {
					"\A3\ui_f\data\map\vehicleicons\iconship_ca.paa"
				} else {
					"\A3\ui_f\data\map\vehicleicons\iconcar_ca.paa"
				}
			}
		};
	};

	private _threat = getArray (_cfg >> "threat");
	private _aaThreat = if (count _threat >= 3) then {_threat # 2} else {0};
	private _isArty = (_veh isKindOf "StaticMortar") || {getNumber (_cfg >> "artilleryScanner") > 0} || {_typeL find "_mbt_02_arty" != -1} || {_typeL find "arty" != -1};
	private _isSamOrRadar = (_typeL find "sam_system" != -1) || {_typeL find "radar_system" != -1} || {_typeL find "sa2" != -1} || {_typeL find "rsna75" != -1};
	private _isAA = _isSamOrRadar || {_typeL find "_aa_" != -1} || {_nameL find "tigris" != -1} || {_nameL find "cheetah" != -1} || {_nameL find "shilka" != -1} || {_nameL find "tunguska" != -1} || {_aaThreat >= 0.7};

	private _info = call {
		if (_isSamOrRadar) exitWith {
			private _lbl = if (_typeL find "radar" != -1 || {_typeL find "rsna75" != -1}) then {"RADAR"} else {"SAM"};
			[_tex, _lbl, [1.0, 0.18, 0.62, 0.98], true, 4000]
		};
		if (_isAA) exitWith {
			[_tex, "AA", [1.0, 0.22, 0.56, 0.96], true, 2200]
		};
		if (_isArty) exitWith {
			[_tex, "ARTY", [1.0, 0.44, 0.16, 0.96], true, 0]
		};
		if (_veh isKindOf "StaticWeapon") exitWith {
			[_tex, "STATIC", [1.0, 0.68, 0.28, 0.90], false, 0]
		};
		if (_veh isKindOf "Ship") exitWith {
			[_tex, "BOAT", [1.0, 0.48, 0.36, 0.94], false, 0]
		};
		if (_typeL find "apc_" != -1 || {_veh isKindOf "Wheeled_APC_F"}) exitWith {
			[_tex, "APC", [1.0, 0.60, 0.20, 0.95], false, 0]
		};
		if (_veh isKindOf "Tank") exitWith {
			[_tex, "TANK", [1.0, 0.54, 0.16, 0.96], false, 0]
		};
		[_tex, "VEH", [0.98, 0.72, 0.26, 0.90], false, 0]
	};

	d_atc_ui_gndCache set [_vType, _info];
	_info
};

// ================= 1. CONCENTRIC RANGE RINGS & COMPASS ROSE =================
{
	private _r = _x;
	private _alpha = if (_r in [5000, 10000, 20000]) then {0.38} else {0.20};
	_map drawEllipse [_basePos, _r, _r, 0, [0.36, 0.72, 0.96, _alpha], ""];
	if (_r >= 2000) then {
		private _lblPos = _basePos getPos [_r, 0];
		_map drawIcon ["#(argb,8,8,3)color(0,0,0,0)", [0.54, 0.82, 1.0, 0.72], _lblPos, 0, 0, 0, format ["%1KM", round (_r / 1000)], 0, 0.032, "PuristaMedium", "center"];
	};
} forEach [2000, 5000, 10000, 15000, 20000];

// Azimuth crosshairs (N/E/S/W) and 30-degree radials
for "_ang" from 0 to 330 step 30 do {
	private _isCard = (_ang % 90) == 0;
	private _end = _basePos getPos [20000, _ang];
	private _start = if (_isCard) then {_basePos} else {_basePos getPos [5000, _ang]};
	_map drawLine [_start, _end, [0.32, 0.64, 0.88, [0.14, 0.28] select _isCard]];
};

// Base / Tower center icon
_map drawIcon ["\A3\ui_f\data\map\markers\nato\b_air.paa", [0.42, 0.88, 1.0, 0.95], _basePos, 20, 20, 0, "ATC", 0, 0.038, "PuristaSemibold", "right"];

// ================= 2. ROTATING RADAR SWEEP =================
private _sweepAng = (_t * 45) % 360;
private _sweepRad = 20000;
for "_s" from 0 to 6 do {
	private _a = (_sweepAng - (_s * 2.8) + 360) % 360;
	private _al = (0.70 - (_s * 0.10)) max 0.06;
	_map drawLine [_basePos, _basePos getPos [_sweepRad, _a], [0.38, 0.86, 1.0, _al]];
};

// ================= 3. RUNWAY & APPROACH CORRIDOR OVERLAY =================
private _rwyGeom = missionNamespace getVariable ["d_atc_ui_rwyGeom", []];
if (_showRunway && {_hasRunway && {_rwyGeom isNotEqualTo []}}) then {
	_rwyGeom params ["_rPos", "_halfLen", "_halfWidth", "_rDir", "_rDirOpp"];
	private _rwyOccupied = missionNamespace getVariable ["d_atc_ui_rwyOccupied", (markerColor _rwyMarker) == "ColorRed"];
	private _rwyCol = if (_rwyOccupied) then {[1.0, 0.22, 0.20, 0.95]} else {[0.20, 1.0, 0.45, 0.90]};
	private _corCol = if (_rwyOccupied) then {[1.0, 0.28, 0.22, 0.42]} else {[0.20, 0.95, 0.50, 0.38]};

	// Runway rectangle: halfWidth (X) perpendicular to runway, halfLen (Y) aligned with _rDir
	_map drawRectangle [_rPos, _halfWidth, _halfLen, _rDir, _rwyCol, "#(rgb,8,8,3)color(0.15,0.6,0.3,0.18)"];

	// Extended centerlines & approach funnels (3.5 km each side along the true runway axis)
	private _endA = _rPos getPos [_halfLen, _rDirOpp];
	private _endB = _rPos getPos [_halfLen, _rDir];
	private _extA = _endA getPos [3500, _rDirOpp];
	private _extB = _endB getPos [3500, _rDir];

	_map drawLine [_endA, _extA, _corCol];
	_map drawLine [_endB, _extB, _corCol];
	_map drawLine [_endA, _endA getPos [3200, _rDirOpp + 9], _corCol];
	_map drawLine [_endA, _endA getPos [3200, _rDirOpp - 9], _corCol];
	_map drawLine [_endB, _endB getPos [3200, _rDir + 9], _corCol];
	_map drawLine [_endB, _endB getPos [3200, _rDir - 9], _corCol];

	private _numA = round (_rDir / 10);
	if (_numA == 0) then {_numA = 36};
	private _numB = ((_numA + 17) % 36) + 1;
	private _strA = if (_numA < 10) then {format ["0%1", _numA]} else {str _numA};
	private _strB = if (_numB < 10) then {format ["0%1", _numB]} else {str _numB};
	_map drawIcon ["#(argb,8,8,3)color(0,0,0,0)", _rwyCol, _endA getPos [450, _rDirOpp], 0, 0, 0, format ["RWY %1", _strA], 1, 0.032, "RobotoCondensedBold", "center"];
	_map drawIcon ["#(argb,8,8,3)color(0,0,0,0)", _rwyCol, _endB getPos [450, _rDir], 0, 0, 0, format ["RWY %1", _strB], 1, 0.032, "RobotoCondensedBold", "center"];
};

// ================= 4. GROUND / MISSION & BASE SERVICE OVERLAY =================
if (_showGround) then {
	private _mtPos = missionNamespace getVariable ["d_cur_tgt_pos", []];
	private _mtRad = missionNamespace getVariable ["d_cur_target_radius", 300];
	private _mtName = missionNamespace getVariable ["d_cur_tgt_name", ""];
	if (_mtPos isNotEqualTo [] && {!(missionNamespace getVariable ["d_target_clear", false])}) then {
		_map drawEllipse [_mtPos, _mtRad, _mtRad, 0, [1.0, 0.35, 0.20, 0.72], "#(rgb,8,8,3)color(0.7,0.15,0.1,0.12)"];
		_map drawIcon ["\A3\ui_f\data\map\markers\military\objective_CA.paa", [1.0, 0.45, 0.25, 0.85], _mtPos, 20, 20, 0, format ["MT: %1", _mtName], 1, 0.034, "RobotoCondensedBold", "right"];
	};

	// Active Side Mission marker (if present)
	private _smDrawPos = markerPos "d_sm_marker";
	if (_smDrawPos isEqualTo [0, 0, 0]) then {
		private _smIdx = missionNamespace getVariable ["d_cur_sm_idx", -1];
		if (_smIdx != -1) then {
			_smDrawPos = markerPos (format ["d_XMISSIONM%1", _smIdx + 1]);
		};
	};
	if (_smDrawPos isNotEqualTo [0, 0, 0]) then {
		private _smLbl = if ((missionNamespace getVariable ["d_atcradar_show_sm", 1]) == 0) then {"SM (NO CAS)"} else {"SM"};
		_map drawEllipse [_smDrawPos, 220, 220, 0, [1.0, 0.78, 0.20, 0.65], ""];
		_map drawIcon ["\A3\ui_f\data\map\markers\military\warning_CA.paa", [1.0, 0.82, 0.25, 0.85], _smDrawPos, 18, 18, 0, _smLbl, 1, 0.032, "RobotoCondensed", "right"];
	};

	// Friendly deployed MHQs
	{
		if (!isNull _x && {alive _x && {_x getVariable ["d_MHQ_Deployed", false]}}) then {
			private _mTxt = _x getVariable ["d_mhq_txt", "MHQ"];
			_map drawIcon ["\A3\ui_f\data\map\markers\nato\b_hq.paa", [0.35, 0.85, 1.0, 0.75], getPosATLVisual _x, 18, 18, 0, _mTxt, 0, 0.030, "RobotoCondensed", "right"];
		};
	} forEach (missionNamespace getVariable ["d_mhq_3ddraw", []]);

	// Base Service Pad status (when zoomed in around base)
	if (_mapScale < 0.25) then {
		{
			_x params ["_pPos", "_pLbl", "_pBusy"];
			private _pCol = if (_pBusy) then {[1.0, 0.76, 0.22, 0.92]} else {[0.32, 0.92, 0.56, 0.82]};
			private _pTxt = if (_showTags) then {format ["%1 [%2]", _pLbl, ["FREE", "BUSY"] select _pBusy]} else {""};
			_map drawIcon ["\A3\ui_f\data\map\markers\nato\b_maint.paa", _pCol, _pPos, 16, 16, 0, _pTxt, 1, 0.026, "RobotoCondensed", "right"];
		} forEach (missionNamespace getVariable ["d_atc_ui_servicePads", []]);
	};
};

// ================= 5A. HOSTILE GROUND & NAVAL TARGETS + AA/SAM THREAT RINGS =================
private _hostileGround = missionNamespace getVariable ["d_atc_ui_hostileGround", []];
if (_showHostileLand) then {
	private _showAllGndTags = _showTags && {_mapScale < 0.26};
	{
		if (!isNull _x && {alive _x}) then {
			private _pos = getPosATLVisual _x;
			private _vel = velocity _x;
			private _vx = _vel # 0;
			private _vy = _vel # 1;
			private _spd2D = sqrt (_vx * _vx + _vy * _vy);
			private _gDir = getDirVisual _x;

			([_x] call _fnc_getGroundInfo) params ["_gIco", "_gLbl", "_gCol", "_isHighPrio", ["_threatRad", 0]];

			// AA / SAM threat ring
			if (_showThreat && {_threatRad > 0}) then {
				_map drawEllipse [
					_pos, _threatRad, _threatRad, 0,
					[_gCol # 0, _gCol # 1, _gCol # 2, 0.52],
					"#(rgb,8,8,3)color(0.75,0.12,0.38,0.06)"
				];
			};

			if (_spd2D >= 2.0) then {
				private _moveDir = ((_vx atan2 _vy) + 360) % 360;
				_map drawLine [_pos, _pos getPos [_spd2D * 15, _moveDir], [_gCol # 0, _gCol # 1, _gCol # 2, 0.60]];
			};

			private _gTag = if (_showTags && {_isHighPrio || {_showAllGndTags}}) then {_gLbl} else {""};
			private _gSz = [17, 20] select _isHighPrio;
			_map drawIcon [_gIco, _gCol, _pos, _gSz, _gSz, _gDir, _gTag, 1, 0.028, "RobotoCondensedBold", "right"];
			if (_isHighPrio) then {
				_map drawIcon ["\A3\ui_f\data\map\markers\military\box_CA.paa", [_gCol # 0, _gCol # 1, _gCol # 2, 0.78], _pos, 24, 24, 45, "", 0];
			};
		};
	} forEach _hostileGround;
};

// ================= 5B. HOSTILE AIR CONTACTS + RADAR TRAILS =================
private _trails = missionNamespace getVariable ["d_atc_ui_trails", createHashMap];
private _hostileAir = missionNamespace getVariable ["d_atc_ui_hostiles", []];
if (_showHostileAir) then {
	{
		if (!isNull _x && {alive _x}) then {
			private _pos = getPosATLVisual _x;
			if ((_pos # 2) >= 30) then {
				private _vel = velocity _x;
				private _vx = _vel # 0;
				private _vy = _vel # 1;
				private _spd2D = sqrt (_vx * _vx + _vy * _vy);
				private _drawDir = if (_spd2D >= 2.5) then {
					((_vx atan2 _vy) + 360) % 360
				} else {
					getDirVisual _x
				};

				private _isUav = unitIsUAV _x;
				private _hRole = [_x] call _fnc_getHostileRole;
				private _hCol = if (_hRole == "TRANSPORT") then {
					[1.0, 0.54, 0.18, 0.96]
				} else {
					[1.0, 0.24, 0.22, 0.96]
				};

				// Breadcrumb trail dots
				private _tk = netId _x;
				if (_tk isEqualTo "") then {_tk = str _x};
				private _tPts = _trails getOrDefault [_tk, []];
				private _tCnt = count _tPts;
				if (_tCnt > 0) then {
					{
						private _al = ((_forEachIndex + 1) / (_tCnt + 1)) * 0.65;
						_map drawIcon ["\A3\ui_f\data\map\markers\military\dot_CA.paa", [_hCol # 0, _hCol # 1, _hCol # 2, _al], _x, 9, 9, 0, "", 0];
					} forEach _tPts;
				};

				if (_spd2D >= 2.5) then {
					private _pred = _pos getPos [_spd2D * 30, _drawDir];
					_map drawLine [_pos, _pred, [_hCol # 0, _hCol # 1, _hCol # 2, 0.75]];
				};

				([_x, true] call _fnc_getAirIcon) params ["_ico", "_rotates"];
				private _icoDir = [0, _drawDir] select _rotates;
				private _hTag = "";
				if (_showTags) then {
					_hTag = format ["HOSTILE %1 | %2m | %3kmh", _hRole, round (_pos # 2), round (_spd2D * 3.6)];
				};
				private _icoSz = [22, 20] select _isUav;
				_map drawIcon [_ico, _hCol, _pos, _icoSz, _icoSz, _icoDir, _hTag, 1, 0.032, "RobotoCondensedBold", "right"];
				if (_rotates) then {
					private _ringSz = [28, 25] select _isUav;
					_map drawIcon ["\A3\ui_f\data\map\markers\military\triangle_CA.paa", [_hCol # 0, _hCol # 1, _hCol # 2, 0.75], _pos, _ringSz, _ringSz, 0, "", 0];
				};
			};
		};
	} forEach _hostileAir;
};

// ================= 6. FRIENDLY AIRCRAFT, TRAILS, ORDERS & TCAS =================
private _friendlyAir = missionNamespace getVariable ["d_atc_ui_aircraft", []];
private _fnc_isOptOut = missionNamespace getVariable ["d_atc_fnc_isOptOut", {false}];
private _airborneFrd = [];

{
	if (!isNull _x && {alive _x}) then {
		private _v = _x;
		private _isOptOut = [_v] call _fnc_isOptOut;
		private _pos = getPosATLVisual _v;
		private _vel = velocity _v;
		private _vx = _vel # 0;
		private _vy = _vel # 1;
		private _spd2D = sqrt (_vx * _vx + _vy * _vy);
		private _dir = if (_spd2D >= 2.5) then {
			((_vx atan2 _vy) + 360) % 360
		} else {
			getDirVisual _v
		};
		private _isSel = (!_isOptOut && {_v == _selVeh});
		private _ord = if (_isOptOut) then {[]} else {_v getVariable ["d_atc_order", []]};
		private _req = if (_isOptOut) then {[]} else {_v getVariable ["d_atc_req", []]};

		if ((_pos # 2) >= 15 && {!(unitIsUAV _v)}) then {
			_airborneFrd pushBack [_v, _pos, (getPosASLVisual _v) # 2];
		};

		// Breadcrumb trail dots
		private _tk = netId _v;
		if (_tk isEqualTo "") then {_tk = str _v};
		private _tPts = _trails getOrDefault [_tk, []];
		private _tCnt = count _tPts;
		if (_tCnt > 0) then {
			private _trCol = if (_isOptOut) then {[0.58, 0.64, 0.70]} else {[0.30, 0.96, 0.78]};
			{
				private _al = ((_forEachIndex + 1) / (_tCnt + 1)) * 0.62;
				_map drawIcon ["\A3\ui_f\data\map\markers\military\dot_CA.paa", [_trCol # 0, _trCol # 1, _trCol # 2, _al], _x, 9, 9, 0, "", 0];
			} forEach _tPts;
		};

		// Predicted 30s flight vector (aligned with icon track direction)
		if (_spd2D >= 2.5) then {
			private _pred = _pos getPos [_spd2D * 30, _dir];
			private _vecCol = if (_isOptOut) then {
				[0.58, 0.64, 0.70, 0.36]
			} else {
				[0.30, 1.0, 0.65, [0.55, 0.90] select _isSel]
			};
			_map drawLine [_pos, _pred, _vecCol];
		};

		// Assigned target / landing / hold vector line & destination marker
		if (_ord isNotEqualTo []) then {
			_ord params ["_ot", "_osub", "_tPos", "_tObj"];
			private _dest = [];
			if (!isNull _tObj && {alive _tObj}) then {
				_dest = getPosATLVisual _tObj;
			} else {
				if (_tPos isNotEqualTo []) then {
					_dest = _tPos;
				};
			};
			if (_dest isNotEqualTo [] && {_ot in ["TARGET", "LANDING", "HOLD"]}) then {
				private _lCol = switch (_ot) do {
					case "LANDING": {[0.25, 0.92, 1.0, [0.55, 0.95] select _isSel]};
					case "HOLD": {[1.0, 0.85, 0.25, [0.50, 0.90] select _isSel]};
					default {[1.0, 0.62, 0.18, [0.55, 0.95] select _isSel]};
				};
				_map drawLine [_pos, _dest, _lCol];
				private _dIcon = switch (_ot) do {
					case "LANDING": {"\A3\ui_f\data\map\markers\military\end_CA.paa"};
					case "HOLD": {"\A3\ui_f\data\map\markers\military\circle_CA.paa"};
					default {"\A3\ui_f\data\map\markers\military\destroy_CA.paa"};
				};
				private _dispSub = (_osub splitString "|") param [0, _osub];
				_map drawIcon [_dIcon, _lCol, _dest, 22, 22, 0, format ["%1 %2", _ot, _dispSub], 1, 0.032, "RobotoCondensedBold", "right"];
			};
		};

		// Selection highlight ring
		if (_isSel) then {
			_map drawIcon ["\A3\ui_f\data\map\groupicons\selector_selectedMission_ca.paa", [0.35, 1.0, 0.55, 0.95], _pos, 34, 34, (_t * 40) % 360, "", 0];
		};

		// Pending pilot request pulsing ring
		if (_req isNotEqualTo []) then {
			private _rqRingCol = switch (_req # 0) do {
				case "REQ_TARGET": {[1.0, 0.64, 0.18, _pulse]};
				case "STATUS_RTB": {[0.78, 0.52, 1.0, _pulse]};
				default {[1.0, 0.82, 0.15, _pulse]};
			};
			_map drawIcon ["\A3\ui_f\data\map\markers\military\circle_CA.paa", _rqRingCol, _pos, 32, 32, 0, "", 0];
		};

		// Friendly aircraft icon & flight data block
		private _isUav = unitIsUAV _v;
		([_v, false] call _fnc_getAirIcon) params ["_ico", "_rotates"];
		private _icoDir = [0, _dir] select _rotates;

		private _col = if (_isOptOut) then {
			[0.58, 0.64, 0.70, 0.78]
		} else {
			if (_req isNotEqualTo []) then {
				switch (_req # 0) do {
					case "REQ_TARGET": {[1.0, 0.70, 0.24, 1]};
					case "STATUS_RTB": {[0.80, 0.58, 1.0, 1]};
					default {[1.0, 0.85, 0.25, 1]};
				}
			} else {
				if (_isSel) then {[0.45, 1.0, 0.65, 1]} else {[0.25, 0.92, 0.85, 0.95]}
			}
		};

		private _tag = "";
		if (_showTags) then {
			private _pilot = currentPilot _v;
			private _pName = if (_isUav) then {"UAV"} else {if (!isNull _pilot) then {name _pilot} else {"AIR"}};
			private _alt = round (_pos # 2);
			private _spd = round (_spd2D * 3.6);
			private _hdg = round _dir;
			private _hdgStr = format ["%1%2%3", ["", "0"] select (_hdg < 100), ["", "0"] select (_hdg < 10), _hdg];
			private _st = "";
			if (_isOptOut) then {
				_st = " [NO ATC]";
			} else {
				if (_req isNotEqualTo []) then {
					_st = switch (_req # 0) do {
						case "REQ_TAKEOFF": {" [REQ T/O]"};
						case "REQ_LANDING": {" [REQ LND]"};
						case "REQ_TARGET": {" [RDY TGT]"};
						case "STATUS_RTB": {" [RTB]"};
						default {" [REQ]"};
					};
				} else {
					if (_ord isNotEqualTo []) then {
						_st = format [" [%1]", _ord # 0];
					};
				};
			};
			_tag = format ["%1 | %2m %3kmh %4°%5", _pName, _alt, _spd, _hdgStr, _st];
		};

		_map drawIcon [_ico, _col, _pos, 24, 24, _icoDir, _tag, 1, 0.032, "RobotoCondensedBold", "right"];
	};
} forEach _friendlyAir;

// TCAS Proximity Warning (friendly airborne aircraft within 350m 2D & 100m altitude)
private _tcasAlert = false;
private _nAirFrd = count _airborneFrd;
if (_nAirFrd >= 2) then {
	for "_i" from 0 to (_nAirFrd - 2) do {
		(_airborneFrd # _i) params ["", "_pA", "_zA"];
		for "_j" from (_i + 1) to (_nAirFrd - 1) do {
			(_airborneFrd # _j) params ["", "_pB", "_zB"];
			if ((_pA distance2D _pB) < 350 && {abs (_zA - _zB) < 100}) then {
				_tcasAlert = true;
				private _mid = [((_pA # 0) + (_pB # 0)) * 0.5, ((_pA # 1) + (_pB # 1)) * 0.5, 0];
				_map drawLine [_pA, _pB, [1.0, 0.16, 0.16, _pulse]];
				_map drawEllipse [_mid, 200, 200, 0, [1.0, 0.16, 0.16, _pulse], "#(rgb,8,8,3)color(1,0.1,0.1,0.10)"];
				_map drawIcon ["\A3\ui_f\data\map\markers\military\warning_CA.paa", [1.0, 0.22, 0.20, _pulse], _mid, 24, 24, 0, "TCAS!", 1, 0.036, "RobotoCondensedBold", "center"];
			};
		};
	};
};
if (_tcasAlert && {_t - (missionNamespace getVariable ["d_atc_ui_lastTcasBeep", -10]) >= 6}) then {
	d_atc_ui_lastTcasBeep = _t;
	playSound "FD_CP_Not_Clear_F";
};

// ================= 7. LIVE BRAA CURSOR LINE & READOUT (IDC 7808) =================
private _disp = uiNamespace getVariable ["D_ATCRadarDialog", ctrlParent _map];
if (!isNull _disp) then {
	private _mMouse = missionNamespace getVariable ["d_atc_ui_mousePos", []];
	private _braaTxt = "";
	if (_mMouse isNotEqualTo []) then {
		private _cWorld = _map ctrlMapScreenToWorld _mMouse;
		_cWorld set [2, 0];
		private _snapM = (_mapScale * worldSize * 0.025) max 85;

		// Snap onto hovered visible hostile contact for exact BRAA
		private _snapObj = objNull;
		private _snapIsAir = false;
		private _bestD = _snapM * 1.4;
		if (_showHostileAir) then {
			{
				if (!isNull _x && {alive _x}) then {
					private _d = _x distance2D _cWorld;
					if (_d < _bestD) then {_bestD = _d; _snapObj = _x; _snapIsAir = true};
				};
			} forEach _hostileAir;
		};
		if (_showHostileLand) then {
			{
				if (!isNull _x && {alive _x}) then {
					private _d = _x distance2D _cWorld;
					if (_d < _bestD) then {_bestD = _d; _snapObj = _x; _snapIsAir = false};
				};
			} forEach _hostileGround;
		};

		private _dstPos = if (!isNull _snapObj) then {getPosATLVisual _snapObj} else {_cWorld};
		if (!isNull _snapObj) then {
			_map drawIcon ["\A3\ui_f\data\map\groupicons\selector_selectedEnemy_ca.paa", [1.0, 0.84, 0.25, 0.90], _dstPos, 28, 28, 0, "", 0];
		};

		if (!isNull _selVeh && {alive _selVeh}) then {
			private _sPos = getPosATLVisual _selVeh;
			private _lineCol = if (!isNull _snapObj) then {[1.0, 0.78, 0.24, 0.72]} else {[0.42, 0.88, 1.0, 0.48]};
			_map drawLine [_sPos, _dstPos, _lineCol];

			private _brg = round (_sPos getDir _dstPos);
			private _brgStr = format ["%1%2%3", ["", "0"] select (_brg < 100), ["", "0"] select (_brg < 10), _brg];
			private _distM = _sPos distance2D _dstPos;
			private _rngStr = if (_distM >= 1000) then {format ["%1 km", (_distM / 1000) toFixed 1]} else {format ["%1 m", round _distM]};

			private _sVel = velocity _selVeh;
			private _sSpdMs = sqrt ((_sVel # 0) * (_sVel # 0) + (_sVel # 1) * (_sVel # 1));
			private _est = false;
			if (_sSpdMs < 6) then {
				_sSpdMs = if (_selVeh isKindOf "Plane") then {150} else {65};
				_est = true;
			};
			private _etaSec = round (_distM / (_sSpdMs max 1));
			private _etaM = floor (_etaSec / 60);
			private _etaS = _etaSec % 60;
			private _etaStr = format ["%1%2:%3%4", ["", "~"] select _est, _etaM, ["", "0"] select (_etaS < 10), _etaS];

			if (!isNull _snapObj) then {
				private _sName = getText (configOf _snapObj >> "displayName");
				if (_snapIsAir) then {
					private _dAlt = round (((getPosASLVisual _snapObj) # 2) - ((getPosASLVisual _selVeh) # 2));
					private _dAltStr = if (_dAlt >= 0) then {format ["+%1m", _dAlt]} else {format ["%1m", _dAlt]};
					_braaTxt = format [" BRAA %1° | %2 | ETA %3 | ALT %4m (%5) | %6", _brgStr, _rngStr, _etaStr, round (_dstPos # 2), _dAltStr, _sName];
				} else {
					_braaTxt = format [" BRAA %1° | %2 | ETA %3 | GRID %4 | %5", _brgStr, _rngStr, _etaStr, mapGridPosition _dstPos, _sName];
				};
			} else {
				_braaTxt = format [" BRAA %1° | %2 | ETA %3 | GRID %4", _brgStr, _rngStr, _etaStr, mapGridPosition _dstPos];
			};
		} else {
			private _bBrg = round (_basePos getDir _dstPos);
			private _bBrgStr = format ["%1%2%3", ["", "0"] select (_bBrg < 100), ["", "0"] select (_bBrg < 10), _bBrg];
			private _bDist = ((_basePos distance2D _dstPos) / 1000) toFixed 1;
			_braaTxt = format [" GRID %1 | BASE %2 km (BRG %3°)", mapGridPosition _dstPos, _bDist, _bBrgStr];
		};
	};
	if (_braaTxt isNotEqualTo (missionNamespace getVariable ["d_atc_ui_lastBraaTxt", ""])) then {
		d_atc_ui_lastBraaTxt = _braaTxt;
		private _bCtrl = _disp displayCtrl 7808;
		_bCtrl ctrlSetText _braaTxt;
		_bCtrl ctrlShow (_braaTxt isNotEqualTo "");
	};

	// ================= 8. LIVE ZOOM & RANGE BADGE (TOP BAR, IDC 7807) =================
	private _mPos = ctrlPosition _map;
	private _zoomMult = 1 / _mapScale;
	private _zoomStr = if (_zoomMult >= 10) then {str (round _zoomMult)} else {_zoomMult toFixed 1};

	private _spanM = if (count _mPos == 4 && {(_mPos # 2) > 0 && {(_mPos # 3) > 0}}) then {
		private _wLeft = _map ctrlMapScreenToWorld [_mPos # 0, (_mPos # 1) + ((_mPos # 3) * 0.5)];
		private _wRight = _map ctrlMapScreenToWorld [(_mPos # 0) + (_mPos # 2), (_mPos # 1) + ((_mPos # 3) * 0.5)];
		_wLeft distance2D _wRight
	} else {
		worldSize * _mapScale
	};
	if (_spanM <= 1) then {_spanM = worldSize * _mapScale};
	private _spanStr = if (_spanM >= 1000) then {format ["%1 km", (_spanM / 1000) toFixed 1]} else {format ["%1 m", round _spanM]};
	private _badgeTxt = format ["ZOOM %1x | %2", _zoomStr, _spanStr];
	if (_badgeTxt isNotEqualTo (missionNamespace getVariable ["d_atc_ui_lastZoomTxt", ""])) then {
		d_atc_ui_lastZoomTxt = _badgeTxt;
		(_disp displayCtrl 7807) ctrlSetText _badgeTxt;
	};
};
