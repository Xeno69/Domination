// by Xeno (upgraded road-based tactical convoy patrols)
//#define __DEBUG__
#include "..\x_setup.sqf"

__TRACE("Starting _make_isle_grp")

private _forceRoad = (missionNamespace getVariable ["d_IsleDefForceFollowRoad", 0]) == 0;
private _allplayers = (allPlayers - entities "HeadlessClient_F") select {!(_x isKindOf "VirtualMan_F")};

private _hasMT = !isNil "d_cur_tgt_pos" && {d_cur_tgt_pos isEqualType [] && {count d_cur_tgt_pos >= 2 && {d_cur_tgt_pos isNotEqualTo [0, 0, 0]}}};
private _mtPos = if (_hasMT) then {+d_cur_tgt_pos} else {+(d_with_isledefense # 0)};
private _mtRad = if (!isNil "d_cur_target_radius" && {d_cur_target_radius isEqualType 0 && {d_cur_target_radius > 0}}) then {d_cur_target_radius} else {500};

private _fnc_isPosSafe = {
	params ["_p"];
	if (count _p < 2 || {surfaceIsWater _p}) exitWith {false};
#ifndef __TT__
	if (_p distance2D d_FLAG_BASE < 2000) exitWith {false};
#else
	if (_p distance2D d_WFLAG_BASE < 2000 || {_p distance2D d_EFLAG_BASE < 2000}) exitWith {false};
#endif
	if (_p distance2D d_old_old_start < 500) exitWith {false};
	if (_hasMT && {_p distance2D _mtPos < (_mtRad + 650)}) exitWith {false};
	(_allplayers findIf {_x distance2D _p < 1400}) == -1
};

private _fnc_pickValidRoad = {
	params ["_probe", "_rad"];
	private _roads = _probe nearRoads _rad;
	if (_roads isEqualTo []) exitWith {objNull};
	private _main = [];
	private _other = [];
	{
		private _ri = getRoadInfo _x;
		if (_ri isNotEqualTo [] && {!(_ri # 2)}) then {
			private _rType = _ri # 0;
			if (_rType in ["MAIN ROAD", "ROAD", "TRACK"]) then {
				private _rp = getPosATL _x;
				if ([_rp] call _fnc_isPosSafe) then {
					if (_rType in ["MAIN ROAD", "ROAD"]) then {
						_main pushBack _x;
					} else {
						_other pushBack _x;
					};
				};
			};
		};
	} forEach _roads;
	if (_main isNotEqualTo []) exitWith {selectRandom _main};
	if (_other isNotEqualTo []) exitWith {selectRandom _other};
	objNull
};

// 1. Prefer a road in the wider operational ring around the current Main Target
private _leadRoad = objNull;
private _start_point = [];

if (_hasMT) then {
	private _innerR = (_mtRad + 850) max 1200;
	private _outerR = (_mtRad + 3400) max 3600;
	for "_try" from 1 to 40 do {
		private _probe = (_mtPos getPos [_innerR + random (_outerR - _innerR), random 360]) call d_fnc_WorldBoundsCheck;
		if (!surfaceIsWater _probe) then {
			private _r = [_probe, 300] call _fnc_pickValidRoad;
			if (!isNull _r) exitWith {
				_leadRoad = _r;
				_start_point = getPosATL _r;
			};
		};
		sleep 0.05;
	};
};

// 2. Fallback: road inside the isle defense marker square
if (_start_point isEqualTo []) then {
	for "_try" from 1 to 40 do {
		private _probe = (d_with_isledefense call d_fnc_GetRanPointSquare) call d_fnc_WorldBoundsCheck;
		if (count _probe >= 2 && {!surfaceIsWater _probe}) then {
			private _r = [_probe, 350] call _fnc_pickValidRoad;
			if (!isNull _r) exitWith {
				_leadRoad = _r;
				_start_point = getPosATL _r;
			};
		};
		sleep 0.05;
	};
};

// 3. Last-resort fallback for roadless 3rd-party maps
if (_start_point isEqualTo []) then {
	private _dc = 0;
	while {_dc < 60} do {
		private _cand = (d_with_isledefense call d_fnc_GetRanPointSquare) call d_fnc_WorldBoundsCheck;
		if ([_cand] call _fnc_isPosSafe) exitWith {
			_start_point = _cand;
		};
		sleep 0.1;
		_dc = _dc + 1;
	};
	if (_start_point isEqualTo []) then {
		_start_point = (d_with_isledefense call d_fnc_GetRanPointSquare) call d_fnc_WorldBoundsCheck;
	};
};

_start_point = _start_point call d_fnc_WorldBoundsCheck;
__TRACE_1("","_start_point")
sleep 0.01;
d_old_old_start = _start_point;

// Build 3 road-aligned convoy spawn slots (28m spacing behind lead vehicle),
// oriented along the chosen patrol orbit direction so all vehicles face WP #1 with zero U-turn
private _turnDir = selectRandom [-1, 1];
private _tangentDir = ((_mtPos getDir _start_point) + (90 * _turnDir) + 360) % 360;
private _leadDir = _tangentDir;
private _spawnSlots = [];

if (!isNull _leadRoad) then {
	private _conn = roadsConnectedTo [_leadRoad, true];
	if (_conn isNotEqualTo []) then {
		// Pick the connected road segment best aligned with the forward patrol direction
		private _bestFwd = _conn # 0;
		private _bestDiff = 999;
		{
			private _d = _leadRoad getDir _x;
			private _diff = abs (((_d - _tangentDir + 540) % 360) - 180);
			if (_diff < _bestDiff) then {
				_bestDiff = _diff;
				_bestFwd = _x;
			};
		} forEach _conn;
		_leadDir = _leadRoad getDir _bestFwd;
	} else {
		private _ri = getRoadInfo _leadRoad;
		if (count _ri >= 8) then {
			private _d1 = (_ri # 6) getDir (_ri # 7);
			private _d2 = (_d1 + 180) % 360;
			private _diff1 = abs (((_d1 - _tangentDir + 540) % 360) - 180);
			private _diff2 = abs (((_d2 - _tangentDir + 540) % 360) - 180);
			_leadDir = [_d2, _d1] select (_diff1 <= _diff2);
		};
	};
	_spawnSlots pushBack [getPosATL _leadRoad, _leadDir];

	// Walk backwards along connected road segments for vehicles 2 and 3
	private _curRoad = _leadRoad;
	private _visited = [_leadRoad];
	private _backDir = (_leadDir + 180) % 360;
	private _lastSlotPos = getPosATL _leadRoad;

	for "_slotIdx" from 1 to 2 do {
		private _foundSeg = objNull;
		private _walkRoad = _curRoad;
		private _walkDist = 0;

		for "_step" from 1 to 10 do {
			private _nexts = (roadsConnectedTo [_walkRoad, true]) select {!(_x in _visited)};
			if (_nexts isEqualTo []) exitWith {};

			private _bestNext = objNull;
			private _bestDiff = 999;
			{
				private _d = _walkRoad getDir _x;
				private _diff = abs (((_d - _backDir + 540) % 360) - 180);
				if (_diff < _bestDiff) then {
					_bestDiff = _diff;
					_bestNext = _x;
				};
			} forEach _nexts;

			if (isNull _bestNext || {_bestDiff > 75}) exitWith {};
			_visited pushBack _bestNext;
			_walkDist = (getPosATL _bestNext) distance2D _lastSlotPos;
			_backDir = _walkRoad getDir _bestNext;
			_walkRoad = _bestNext;
			if (_walkDist >= 26) exitWith {
				_foundSeg = _bestNext;
			};
		};

		if (!isNull _foundSeg) then {
			private _sPos = getPosATL _foundSeg;
			// Align vehicle along the road tangent (backwards walk inverted = forward along road), not chord across a bend
			private _sDir = (_backDir + 180) % 360;
			_spawnSlots pushBack [_sPos, _sDir];
			_curRoad = _foundSeg;
			_lastSlotPos = _sPos;
		} else {
			private _fallbackPos = _lastSlotPos getPos [28, (_leadDir + 180) % 360];
			_spawnSlots pushBack [_fallbackPos, _leadDir];
			_lastSlotPos = _fallbackPos;
		};
	};
} else {
	_spawnSlots = [
		[_start_point, _leadDir],
		[_start_point getPos [28, (_leadDir + 180) % 360], _leadDir],
		[_start_point getPos [56, (_leadDir + 180) % 360], _leadDir]
	];
};

// Guaranteed 3-vehicle tactical convoy roster: Point (scout) -> Center (carrier/APC) -> Rear (heavy/AA)
private _fnc_pickVehClass = {
	params ["_cats"];
	private _res = "";
	{
		private _c = [_x, d_enemy_side_short] call d_fnc_getunitlistv;
		if (_c isEqualType "" && {_c isNotEqualTo ""}) exitWith {_res = _c};
	} forEach _cats;
	_res
};

private _var = if (d_WithIsleDefense == 2) then {
	[
		[["wheeled_apc", "jeep_gl", "jeep_mg"]] call _fnc_pickVehClass,
		[["wheeled_apc", "tracked_apc", "jeep_mg"]] call _fnc_pickVehClass,
		[[selectRandom ["aa", "tracked_apc", "tank"], "wheeled_apc"]] call _fnc_pickVehClass
	]
} else {
	[
		[[selectRandom ["jeep_mg", "jeep_gl"], "wheeled_apc"]] call _fnc_pickVehClass,
		[["wheeled_apc", "jeep_mg", "jeep_gl"]] call _fnc_pickVehClass,
		[[selectRandom ["wheeled_apc", "jeep_gl", "jeep_mg"], "wheeled_apc"]] call _fnc_pickVehClass
	]
};
_var = _var select {_x isNotEqualTo ""};

private _units = [];
private _vecs = [];
private _agrp = [d_side_enemy] call d_fnc_creategroup;
_agrp deleteGroupWhenEmpty true;

{
	private _slot = _spawnSlots select (_forEachIndex min (count _spawnSlots - 1));
	_slot params ["_sPos", "_sDir"];
	private _reta = [1, _sPos, _x, _agrp, _sDir, false, false, false, true] call d_fnc_makevgroup;
	__TRACE_1("","_reta")
	if ((_reta # 0) isNotEqualTo [] && {!isNull ((_reta # 0) # 0)}) then {
		_vecs append (_reta # 0);
		_units append (_reta # 1);
	};
	sleep 0.45;
} forEach _var;

sleep 0.25;

// Configure disciplined road-column convoy driving BEFORE potential Headless Client transfer
_agrp setVariable ["d_PATR", true];
_agrp setVariable ["d_PATR_ISLE", true];
_agrp setVariable ["d_is_v_gr", true];
_agrp setVariable ["d_convoy_combat", false];
_agrp setVariable ["d_convoy_vecs", _vecs];
_agrp setFormation "COLUMN";
_agrp setBehaviour "SAFE";
_agrp setSpeedMode "NORMAL";
_agrp setCombatMode "YELLOW";

{
	_agrp addVehicle _x;
	_x allowCrewInImmobile true;
	_x setVariable ["d_cur_pos", getPosASL _x];
	_x setVariable ["d_stuck_strikes", 0];
	_x setVariable ["d_atc_ignore", true, true];
	_x setConvoySeparation 28;
	_x forceFollowRoad _forceRoad;
	if !(_x isKindOf "Air") then {
		_x limitSpeed 42;
	};
} forEach _vecs;

// Spawn mounted escort infantry squad in separate group (dismounts & flanks cleanly on contact)
// IMPORTANT: Never call `_escortGrp addVehicle _x` on vehicles already driven by `_agrp` — dual-group
// vehicle ownership causes Arma 3's AI to stall the driver and freeze the entire convoy!
private _escortGrp = grpNull;
private _carriers = _vecs select {alive _x && {(_x emptyPositions "cargo") > 0}};
if (_carriers isNotEqualTo []) then {
	// Prefer the vehicle with the most cargo seats (typically the center APC)
	private _sortedCarriers = [_carriers, [], {_x emptyPositions "cargo"}, "DESCEND"] call BIS_fnc_sortBy;
	private _totalCargo = 0;
	{_totalCargo = _totalCargo + (_x emptyPositions "cargo")} forEach _sortedCarriers;

	private _wantInf = (4 + floor random 2) min _totalCargo;
	if (_wantInf >= 2) then {
		private _infPool = ["allmen", d_enemy_side_short] call d_fnc_getunitlistm;
		if (_infPool isNotEqualTo []) then {
			_escortGrp = [d_side_enemy] call d_fnc_creategroup;
			_escortGrp deleteGroupWhenEmpty true;
			_escortGrp setVariable ["d_PATR", true];
			_escortGrp setVariable ["d_PATR_ISLE", true];
			_escortGrp setVariable ["d_convoy_vehgrp", _agrp];

			private _primaryCarrier = _sortedCarriers # 0;
			private _escortUnits = [getPosATL _primaryCarrier, _infPool, _escortGrp, false, false, _wantInf, true] call d_fnc_makemgroup;

			{
				private _u = _x;
				private _seated = false;
				{
					if ((_x emptyPositions "cargo") > 0) exitWith {
						_u assignAsCargo _x;
						_u moveInCargo _x;
						_seated = true;
					};
				} forEach _sortedCarriers;
				if (!_seated || {isNull objectParent _u}) then {
					deleteVehicle _u;
				} else {
					_units pushBack _u;
				};
			} forEach _escortUnits;

			_escortGrp setBehaviour "SAFE";
			_escortGrp setCombatMode "YELLOW";
			_agrp setVariable ["d_convoy_escort", _escortGrp];
		};
	};
};

// Assign tactical road-ring patrol route aligned with the convoy's forward spawn direction
[_agrp, _start_point, _turnDir, _leadDir] call d_fnc_isle_patrolroute;

#ifndef __TT__
if (d_searchintel # 5 == 1) then {
	_agrp spawn d_fnc_IsleDefMarkerMove;
};
#endif

// Hand off to Headless Client (if present) and launch coordinated combat monitor
_agrp call d_fnc_addgrp2hc;
if (!isNull _escortGrp) then {
	_escortGrp call d_fnc_addgrp2hc;
};

[_agrp, _vecs, _escortGrp] spawn d_fnc_isle_convoycombat;

[_agrp, _units, _vecs, _escortGrp]
