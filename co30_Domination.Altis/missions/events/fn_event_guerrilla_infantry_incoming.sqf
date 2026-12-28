// by Longtime
//#define __DEBUG__
#include "..\..\x_setup.sqf"

#ifdef __TT__
//do not run this event in TvT (for now)
if (true) exitWith {};
#endif

// Guerilla infantry spawn in a location near the maintarget and then move into the center of maintarget with a Search and Destroy waypoint
// This may run concurrently with fn_event_enemy_incoming

if !(isServer) exitWith {};

params ["_target_radius", "_target_center", ["_spawn_pos", []], ["_with_vehicles", false], ["_target_group_count_multiplier", 1]];

private _mt_idx = d_current_target_index;
private _event_name = "GUERRILLA_INFANTRY";
private _mt_event_key = format ["d_X_MTEVENT_%1_%2", d_cur_tgt_name, _event_name];

diag_log [format ["start event: %1", _mt_event_key]];

private _townNearbyName = "";
private _townNearbyPos = [];
private _minimumDistanceFromMaintarget = 250;
private _maximumDistanceFromMaintarget = 300;
private _marker = nil;

private _towns = nearestLocations [_target_center, ["NameCityCapital", "NameCity", "NameVillage"], 10000];

// find a town outside the minimum distance
{
	if (_target_center distance2D getPos _x > _minimumDistanceFromMaintarget) exitWith {
		_townNearbyPos = getPos _x;
		_townNearbyName = text _x;
	};
} forEach _towns;

if (_townNearbyPos isEqualTo []) then {
	diag_log ["choosing a random position to start, unable to find a nearby town location to spawn infantry for guerrilla mission event", d_cur_tgt_name];
	_townNearbyPos = [[[_target_center, _maximumDistanceFromMaintarget]],[[_target_center, _minimumDistanceFromMaintarget],["water"]]] call BIS_fnc_randomPos;
	if (_townNearbyPos isEqualTo [0, 0]) then {_townNearbyPos = _target_center};
	_townNearbyName = "nearby";
};

private _x_mt_event_ar = [];

private _trigger = [_target_center, [d_cur_target_radius,d_cur_target_radius,0,false,30], ["ANYPLAYER","PRESENT",true], ["this","thisTrigger setVariable ['d_event_start', true]",""]] call d_fnc_CreateTriggerLocal;

if (d_preemptive_special_event) then {
	_townNearbyName = "nearby";
} else {
	waitUntil {sleep 1; d_mt_done || {d_current_target_index != _mt_idx || {!isNil {_trigger getVariable "d_event_start"}}}};
	if (d_mt_done || {d_current_target_index != _mt_idx}) exitWith {deleteVehicle _trigger};
};

private _eventDescription = format [localize "STR_DOM_MISSIONSTRING_2028_INFANTRY", _townNearbyName];
d_mt_event_messages_array pushBack _eventDescription;
publicVariable "d_mt_event_messages_array";

d_kb_logic1 kbTell [
	d_kb_logic2,
	d_kb_topic_side,
	"MTEventSideGuerrInfantry",
	["1", "", _townNearbyName, []],
	d_kbtel_chan
];

private _newgroups_inf = [];
private _newgroups_veh = [];

if (_spawn_pos isEqualTo []) then {
	// spawn position was not provided, calculate the spawn position using _townNearbyPos  
	_spawn_pos = _townNearbyPos;
	
	if (_target_center distance2D _spawn_pos > _maximumDistanceFromMaintarget) then {
		// try to find a midpoint between chosen location and maintarget, too far for infantry to walk from location to location
		private _midpoint_pos = [
			((_target_center # 0) + (_townNearbyPos # 0))/2,
			((_target_center # 1) + (_townNearbyPos # 1))/2
		];
		if ((_midpoint_pos distance2D _target_center) > _maximumDistanceFromMaintarget || {(_midpoint_pos distance2D _target_center) < _minimumDistanceFromMaintarget}) then {
			// midpoint is too far or too close, give up looking for nearby towns and just choose a random position in the desired range
			private _rpos = [[[_target_center, _maximumDistanceFromMaintarget]],[[_target_center, _minimumDistanceFromMaintarget],["water"]]] call BIS_fnc_randomPos;
			_spawn_pos = if (_rpos isEqualTo [0, 0]) then {_target_center} else {_rpos};
		} else {
			_spawn_pos = _midpoint_pos;
		};
	};
};

private _waterTries = 0;
while {surfaceIsWater _spawn_pos && {_waterTries < 50}} do {
	_waterTries = _waterTries + 1;
	_spawn_pos = _spawn_pos getPos [20, _spawn_pos getDir _target_center];
	sleep 0.01;
};
if (surfaceIsWater _spawn_pos) then {_spawn_pos = _target_center};

private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf || {d_ws}}}}}}}}}};
private _useFactInd = (!_isNonVanilla || {(missionNamespace getVariable ["d_guerrilla_factions", 0]) > 0}) && {!isNil "d_faction_independent_array" && {count d_faction_independent_array > 1}};

if (_with_vehicles) then {
	private _vehPool = if (_useFactInd) then {
		(d_faction_independent_array # 1) select {_x isEqualType "" && {_x isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> _x)}}}
	} else {
		[]
	};
	if (_vehPool isEqualTo []) then {
		private _fallbackV = ["jeep_mg", "G"] call d_fnc_getunitlistv;
		if (_fallbackV isEqualType "" && {_fallbackV isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> _fallbackV)}}) then {
			_vehPool = [_fallbackV];
		};
	};
	private _vehCnt = call {
		if (d_WithLessArmor == 0 || {d_WithLessArmor == 3}) exitWith {2};
		if (d_WithLessArmor == 1) exitWith {1};
		if (d_WithLessArmor == 4) exitWith {3};
		0
	};
	private _incoming_vehs = [];
	if (_vehPool isNotEqualTo [] && {_vehCnt > 0}) then {
		for "_vi" from 1 to _vehCnt do {
			_incoming_vehs pushBack (selectRandom _vehPool);
		};
	};
	
	private _vdir = _spawn_pos getDir _target_center;
    {
    	private _vname = _x;
    	private _newgroup = [independent] call d_fnc_creategroup;
    	private _rand_pos = [[[_spawn_pos, 150]],["water"]] call BIS_fnc_randomPos;
		if (_rand_pos isEqualTo [0, 0]) then {_rand_pos = _spawn_pos};
		private _road_list = _rand_pos nearroads 30;
		private _spawn_pos_foreach = [];
		if (!(_road_list isEqualTo [])) then {
			_spawn_pos_foreach = getPosASL (selectRandom _road_list);
		} else {
			_spawn_pos_foreach = _rand_pos;
		};
    	private _vecs_and_crews = [1, _spawn_pos_foreach, _vname, _newgroup, _vdir, true, true, true] call d_fnc_makevgroup;
    	_newgroups_veh pushBack _newgroup;
    	if (d_with_dynsim == 0) then {
    		[_newgroup, 0] spawn d_fnc_enabledynsim;
    	};
    	_x_mt_event_ar append (_vecs_and_crews # 0); // vehicles
    	_x_mt_event_ar append (_vecs_and_crews # 1); // crews
    	d_delvecsmt append (_vecs_and_crews # 0);
		d_delinfsm append (_vecs_and_crews # 1);
		{
			_x setSkill ["courage", 1];
			_x setSkill ["commanding", 1];
		} forEach _vecs_and_crews # 1; // crews
    } forEach _incoming_vehs;
};

// calculate the sum of all groups of AI
private _targetGroupCount = ceil ((d_occ_cnt_current + d_ovrw_cnt_current + d_amb_cnt_current + d_grp_cnt_footpatrol) * _target_group_count_multiplier);

// guerrillas should be outnumbered
private _guerrillaGroupCount = round(_targetGroupCount / 3) min 3;
private _guerrillaForce = [];
for "_i" from 0 to _guerrillaGroupCount do {
	_guerrillaForce pushBack "allmen";
};

private _guerrillaBaseSkill = 0.85;

{
	private _unitlist = [_x, "G"] call d_fnc_getunitlistm;
	if (_useFactInd && {(d_faction_independent_array # 0) isNotEqualTo []}) then {
		private _candList = selectRandom (d_faction_independent_array # 0);
		if (_candList isEqualType [] && {_candList isNotEqualTo [] && {isClass (configFile >> "CfgVehicles" >> (_candList # 0))}}) then {
			_unitlist = _candList;
		};
	};
	private _newgroup = [independent] call d_fnc_creategroup;
	private _rand_pos = [[[_spawn_pos, 100]],["water"]] call BIS_fnc_randomPos;
	if (_rand_pos isEqualTo [0, 0]) then {_rand_pos = _spawn_pos};
	private _units = [_rand_pos, _unitlist, _newgroup, false, true, 5, true] call d_fnc_makemgroup;
	{
		_x setSkill _guerrillaBaseSkill;
		_x setSkill ["courage", 1];
		_x setSkill ["commanding", 1];
		_x_mt_event_ar pushBack _x;
		_x addEventHandler ["handleHeal", {call d_fnc_handleheal}];
	} forEach _units;
	_newgroups_inf pushBack _newgroup;
	d_delinfsm append _units;
	if (d_with_dynsim == 0) then {
		[_newgroup, 0] spawn d_fnc_enabledynsim;
	};
} forEach _guerrillaForce;

_marker = ["d_mt_event_marker_guerrillainfantry", _spawn_pos, "ICON","ColorBlack", [1, 1], localize "STR_DOM_MISSIONSTRING_GUERRILLAS", 0, "mil_start"] call d_fnc_CreateMarkerGlobal;
[_marker, "STR_DOM_MISSIONSTRING_GUERRILLAS"] remoteExecCall ["d_fnc_setmatxtloc", [0, -2] select isDedicated];

if (d_preemptive_special_event) then {
	private _tWait = time + 45;
	waitUntil {sleep 1; time >= _tWait || {d_mt_done || {d_current_target_index != _mt_idx}}};
};

// infantry go first
if (!d_mt_done && {d_current_target_index == _mt_idx}) then {
	{
		private _wp_pos = [[[_target_center, (d_cur_target_radius * 0.2)]],["water"]] call BIS_fnc_randomPos;
		if (_wp_pos isEqualTo [0, 0]) then {_wp_pos = _target_center};
		_x setCombatMode "RED";
		_x setSpeedMode "FULL";
		_x setBehaviour "CARELESS";
		private _wp = _x addWaypoint [_wp_pos, 0];
		_wp setWaypointBehaviour "SAFE";
		_wp setWaypointSpeed "FULL";
		_wp setWaypointType "SAD";
		_wp setWaypointFormation "STAG COLUMN";
	} forEach _newgroups_inf;

	private _tWait2 = time + 120;
	waitUntil {sleep 1; time >= _tWait2 || {d_mt_done || {d_current_target_index != _mt_idx}}};
};

// vehicles go second
if (!d_mt_done && {d_current_target_index == _mt_idx}) then {
	{
		private _wp_pos = [[[_target_center, (d_cur_target_radius * 0.2)]],["water"]] call BIS_fnc_randomPos;
		if (_wp_pos isEqualTo [0, 0]) then {_wp_pos = _target_center};
		_x setCombatMode "RED";
		_x setSpeedMode "FULL";
		_x setBehaviour "CARELESS";
		private _wp = _x addWaypoint [_wp_pos, 0];
		_wp setWaypointBehaviour "COMBAT";
		_wp setWaypointSpeed "FULL";
		_wp setWaypointType "SAD";
		_wp setWaypointFormation "VEE";
	} forEach _newgroups_veh;

	sleep 2.333;

	if (!isNil "d_event_trigger_tanks_guerr") then {
		d_event_trigger_tanks_guerr setVariable ["d_event_start", true, true];
	};
};

private _all_dead = false;
while {sleep 5; !d_mt_done && {d_current_target_index == _mt_idx && {!_all_dead}}} do {
	private _foundAlive = (_newgroups_inf findIf {(units _x) findIf {alive _x} > -1} > -1) || {
		_newgroups_veh findIf {(units _x) findIf {alive _x} > -1} > -1
	};
	_all_dead = !_foundAlive;
};

d_mt_event_messages_array deleteAt (d_mt_event_messages_array find _eventDescription);
publicVariable "d_mt_event_messages_array";

waitUntil {sleep 1; d_mt_done || {d_current_target_index != _mt_idx}};

// cleanup
diag_log [format ["cleanup of event: %1", _mt_event_key]];
deleteVehicle _trigger;
if (!isNil "_marker") then {deleteMarker _marker};
