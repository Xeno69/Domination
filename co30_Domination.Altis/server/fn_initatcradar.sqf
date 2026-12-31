// Map-portable Air Traffic Control (ATC) Tower & Console initializer
// Auto-detects airport control towers on Altis and any other map, or uses optional d_atc_console / "d_atc_tower" marker, or falls back to base flag.
#include "..\x_setup.sqf"

if (!isServer) exitWith {};
if (isNil "d_with_atcradar") then {d_with_atcradar = 1};
if (d_with_atcradar == 0) exitWith {
	diag_log "DOM ATC Radar: disabled by mission parameter.";
};

// Public state (supports both Coop and TvT cleanly via side keys "W", "E", "G")
d_atc_terminals = createHashMap;
d_atc_operators = createHashMap;
d_atc_op_meta = createHashMap; // server-only: sideKey -> [unit, uid, ownerId, name]
d_atc_broadcast_cd = createHashMap;
d_atc_protected_bldgs = [];
d_atc_locked_consoles = [];

private _towerClasses = [
	"Land_Airport_Tower_F",
	"Land_Airport_01_controlTower_F",
	"Land_Airport_02_controlTower_F",
	"Land_ControlTower_01_F",
	"Land_ControlTower_02_F",
	"Land_Mil_ControlTower",
	"Land_A_ControlTower",
	"Land_vn_airport_01_controltower_f",
	"Land_gm_euro_misc_controltower_01",
	"Land_SPE_Airfield_ControlTower_01"
];

private _consoleClass = call {
	if (isClass (configFile >> "CfgVehicles" >> "Land_MultiScreenComputer_01_olive_F")) exitWith {"Land_MultiScreenComputer_01_olive_F"};
	if (isClass (configFile >> "CfgVehicles" >> "Land_Laptop_unfolded_F")) exitWith {"Land_Laptop_unfolded_F"};
	if (isClass (configFile >> "CfgVehicles" >> "Land_Laptop_03_olive_F")) exitWith {"Land_Laptop_03_olive_F"};
	"Sign_Sphere10cm_F"
};

private _fnc_protectBuilding = {
	params [["_bldg", objNull]];
	if (isNull _bldg) exitWith {};
	_bldg allowDamage false;
	_bldg addEventHandler ["HandleDamage", {0}];
	_bldg setDamage [0, false];
	{
		_x removeCuratorEditableObjects [[_bldg], false];
	} forEach allCurators;
	d_atc_protected_bldgs pushBackUnique _bldg;
};

private _fnc_lockConsole = {
	params [["_obj", objNull], ["_anchorPosASL", []], ["_anchorDir", 0], ["_disableSim", true]];
	if (isNull _obj) exitWith {};
	_obj allowDamage false;
	_obj addEventHandler ["HandleDamage", {0}];
	_obj setDamage [0, false];
	_obj setVariable ["d_liftit", false, true];
	_obj setVariable ["d_no_lift", true, true];
	_obj setVariable ["d_nodyn", true, true];
	_obj setVariable ["ace_dragging_canCarry", false, true];
	_obj setVariable ["ace_dragging_canDrag", false, true];
	_obj setVariable ["ace_cargo_canLoad", 0, true];
	_obj setVariable ["ace_cargo_size", -1, true];
	if (!isNil "ace_dragging_fnc_setDraggable") then {
		[_obj, false] call ace_dragging_fnc_setDraggable;
	};
	if (!isNil "ace_dragging_fnc_setCarryable") then {
		[_obj, false] call ace_dragging_fnc_setCarryable;
	};
	{
		_x removeCuratorEditableObjects [[_obj], false];
	} forEach allCurators;
	if (_disableSim) then {
		_obj enableSimulationGlobal false;
	};
	private _pos = if (_anchorPosASL isNotEqualTo []) then {+_anchorPosASL} else {getPosASL _obj};
	d_atc_locked_consoles pushBack [_obj, _pos, _anchorDir, _disableSim];
};

private _fnc_setupSideTerminal = {
	params ["_sideKey", "_basePos", "_rwyMarker", "_customObjName", "_customMarkerName", "_fallbackObj"];

	private _rwyPos = if (_rwyMarker isNotEqualTo "" && {markerPos _rwyMarker isNotEqualTo [0, 0, 0]}) then {
		markerPos _rwyMarker
	} else {
		_basePos
	};

	// 1. Optional mission-placed object (e.g. d_atc_console / d_atc_console_e)
	private _customObj = missionNamespace getVariable [_customObjName, objNull];
	if (!isNull _customObj) exitWith {
		private _cPosASL = getPosASL _customObj;
		private _cDir = getDir _customObj;
		[_customObj, _cPosASL, _cDir, true] call _fnc_lockConsole;
		private _nearBldg = nearestBuilding _customObj;
		if (!isNull _nearBldg && {_nearBldg distance2D _customObj < 25}) then {
			[_nearBldg] call _fnc_protectBuilding;
		} else {
			_nearBldg = objNull;
		};
		[_customObj, _cPosASL, _nearBldg]
	};

	// 2. Optional mission-placed marker (e.g. "d_atc_tower" / "d_atc_tower_e")
	if (_customMarkerName isNotEqualTo "" && {markerPos _customMarkerName isNotEqualTo [0, 0, 0]}) exitWith {
		private _mpos = markerPos _customMarkerName;
		private _mdir = markerDir _customMarkerName;
		private _obj = createVehicle [_consoleClass, _mpos, [], 0, "CAN_COLLIDE"];
		_obj setDir _mdir;
		_obj setPosATL [_mpos # 0, _mpos # 1, 0];
		if (_consoleClass == "Sign_Sphere10cm_F") then {_obj hideObjectGlobal true};
		private _objPosASL = getPosASL _obj;
		[_obj, _objPosASL, _mdir, true] call _fnc_lockConsole;
		private _nearBldg = nearestBuilding _obj;
		if (!isNull _nearBldg && {_nearBldg distance2D _obj < 25}) then {
			[_nearBldg] call _fnc_protectBuilding;
		} else {
			_nearBldg = objNull;
		};
		[_obj, _objPosASL, _nearBldg]
	};

	// 3. Auto-detect airport control tower near base or runway (works on Altis, Tanoa, Malden, Livonia, Stratis, CUP, VN, GM, SPE, etc.)
	private _searchCenters = [_basePos];
	if (_rwyPos distance2D _basePos > 100) then {
		_searchCenters pushBack _rwyPos;
	};

	private _foundTower = objNull;
	private _bestDist = 1e9;
	{
		private _center = _x;
		private _nearObjs = (nearestTerrainObjects [_center, ["BUILDING", "HOUSE", "FORTRESS"], 750, false]) + (_center nearObjects ["Building", 750]);
		{
			private _t = typeOf _x;
			private _tl = toLowerANSI _t;
			if (alive _x && {_t in _towerClasses || {_tl find "controltower" > -1 || {_tl find "airport_tower" > -1}}}) then {
				private _d = _x distance2D _center;
				if (_d < _bestDist) then {
					_bestDist = _d;
					_foundTower = _x;
				};
			};
		} forEach _nearObjs;
	} forEach _searchCenters;

	if (!isNull _foundTower) exitWith {
		[_foundTower] call _fnc_protectBuilding;
		private _bposList = _foundTower buildingPos -1;
		private _targetPosASL = getPosASL _foundTower;

		if (_bposList isNotEqualTo []) then {
			// Prefer topmost enclosed interior position (glass ATC control room, not open rooftop)
			private _interior = _bposList select {
				private _asl = AGLToASL _x;
				lineIntersects [_asl vectorAdd [0, 0, 0.4], _asl vectorAdd [0, 0, 4.5], _foundTower]
				|| {lineIntersectsSurfaces [_asl vectorAdd [0, 0, 0.4], _asl vectorAdd [0, 0, 4.5], objNull, objNull, true, 1, "GEOM", "NONE"] isNotEqualTo []}
			};
			private _pool = if (_interior isNotEqualTo []) then {_interior} else {_bposList};
			private _bestPos = _pool # 0;
			{
				if ((_x # 2) > (_bestPos # 2)) then {
					_bestPos = _x;
				};
			} forEach _pool;
			_targetPosASL = AGLToASL _bestPos;
		};

		private _obj = createVehicle [_consoleClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
		private _objDir = ((_targetPosASL getDir _rwyPos) + 180) % 360;
		private _objPosASL = _targetPosASL vectorAdd [0, 0, 0.05];
		_obj setDir _objDir;
		_obj setPosASL _objPosASL;
		if (_consoleClass == "Sign_Sphere10cm_F") then {_obj hideObjectGlobal true};
		_obj setVariable ["d_atc_tower_bldg", _foundTower, true];
		[_obj, _objPosASL, _objDir, true] call _fnc_lockConsole;

		diag_log ["DOM ATC Radar: spawned console in tower", typeOf _foundTower, "for side", _sideKey, "at", _targetPosASL];
		[_obj, _objPosASL, _foundTower]
	};

	// 4. Fallback for maps without a control tower (e.g. carrier or small FOB)
	private _fb = if (!isNil "_fallbackObj" && {!isNull _fallbackObj}) then {_fallbackObj} else {objNull};
	private _fbPos = if (!isNull _fb) then {getPosASL _fb} else {_basePos};
	if (!isNull _fb) then {
		[_fb, _fbPos, getDir _fb, false] call _fnc_lockConsole;
	};
	diag_log ["DOM ATC Radar: no tower found for side", _sideKey, "- using fallback", _fb];
	[_fb, _fbPos, objNull]
};

#ifndef __TT__
private _sideKey = call {
	if (d_own_side == "WEST") exitWith {"W"};
	if (d_own_side == "EAST") exitWith {"E"};
	"G"
};
private _basePos = if (!isNil "d_base_array" && {count d_base_array > 0}) then {d_base_array # 0} else {getPosASL d_FLAG_BASE};
private _res = [_sideKey, _basePos, "d_runwaymarker", "d_atc_console", "d_atc_tower", d_FLAG_BASE] call _fnc_setupSideTerminal;
d_atc_terminals set [_sideKey, _res];
d_atc_operators set [_sideKey, [objNull, ""]];
#else
private _baseW = (d_base_array # 0) # 0;
private _baseE = (d_base_array # 1) # 0;
private _resW = ["W", _baseW, "d_runwaymarker", "d_atc_console", "d_atc_tower", d_WFLAG_BASE] call _fnc_setupSideTerminal;
private _resE = ["E", _baseE, "d_runwaymarker_o", "d_atc_console_e", "d_atc_tower_e", d_EFLAG_BASE] call _fnc_setupSideTerminal;
d_atc_terminals set ["W", _resW];
d_atc_terminals set ["E", _resE];
d_atc_operators set ["W", [objNull, ""]];
d_atc_operators set ["E", [objNull, ""]];
#endif

publicVariable "d_atc_terminals";
publicVariable "d_atc_operators";

if (d_atc_protected_bldgs isNotEqualTo []) then {
	addMissionEventHandler ["BuildingChanged", {
		params ["_from", "_to", "_isRuin"];
		if (_from in d_atc_protected_bldgs) then {
			if (_isRuin && {!isNull _to}) then {
				deleteVehicle _to;
			};
			_from setDamage [0, false];
			_from hideObjectGlobal false;
			_from allowDamage false;
		};
	}];
};

// Keep ATC radar console(s) permanently anchored and indestructible (guards against ACE drag/carry, Zeus, physics, or scripts)
if (d_atc_locked_consoles isNotEqualTo []) then {
	0 spawn {
		scriptName "spawn_atc_console_guard";
		while {true} do {
			sleep 3;
			{
				_x params ["_obj", "_anchorPosASL", "_anchorDir", "_disableSim"];
				if (!isNull _obj) then {
					if (!isNull (attachedTo _obj)) then {
						detach _obj;
					};
					if ((getPosASL _obj) vectorDistance _anchorPosASL > 0.15) then {
						_obj setVelocity [0, 0, 0];
						_obj setPosASL _anchorPosASL;
						_obj setDir _anchorDir;
						_obj setVectorUp [0, 0, 1];
						{
							_x removeCuratorEditableObjects [[_obj], false];
						} forEach allCurators;
					};
					if (damage _obj > 0) then {
						_obj setDamage [0, false];
					};
					_obj allowDamage false;
					if (_disableSim && {simulationEnabled _obj}) then {
						_obj enableSimulationGlobal false;
					};
				};
			} forEach d_atc_locked_consoles;
			{
				if (!isNull _x && {damage _x > 0}) then {
					_x setDamage [0, false];
					_x allowDamage false;
				};
			} forEach d_atc_protected_bldgs;
		};
	};
};
