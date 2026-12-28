// by Longtime
//#define __DEBUG__
#include "..\..\x_setup.sqf"

#ifdef __TT__
//do not run this event in TvT (for now)
if (true) exitWith {};
#endif

// Defense only, enemies will spawn nearby and move into the city, no enemies will spawn in the maintarget
// This may run concurrently with fn_event_guerrila_infantry_incoming

if !(isServer) exitWith {};

params ["_target_radius", "_target_center", ["_target_group_count_multiplier", 1]];

private _mt_idx = d_current_target_index;
private _event_name = "ENEMY_INCOMING";
private _mt_event_key = format ["d_X_MTEVENT_%1_%2", d_cur_tgt_name, _event_name];

diag_log [format ["start event: %1", _mt_event_key]];

private _townNearbyName = "";
private _townNearbyPos = [];
private _minimumDistanceFromMaintarget = 300;
private _maximumDistanceFromMaintarget = 400;

private _towns = nearestLocations [_target_center, ["NameCityCapital", "NameCity", "NameVillage"], 10000];

// find a town outside the minimum distance
{
	if (_target_center distance2D getPos _x > _minimumDistanceFromMaintarget) exitWith {
		_townNearbyPos = getPos _x;
		_townNearbyName = text _x;
	};
} forEach _towns;

private _spawn_pos = [];

if (_townNearbyPos isEqualTo []) then {
	diag_log ["unable to find a nearby town so will choose a random position"];
	_spawn_pos = [[[_target_center, _maximumDistanceFromMaintarget]],[[_target_center, _minimumDistanceFromMaintarget],["water"]]] call BIS_fnc_randomPos;
	if (_spawn_pos isEqualTo [0, 0]) then {_spawn_pos = _target_center};
	_townNearbyName = "Unknown";
} else {
	_spawn_pos = _townNearbyPos;
};

private _x_mt_event_ar = [];

private _eventDescription = format [localize "STR_DOM_MISSIONSTRING_2028_ENEMY_ATTACK", d_cur_tgt_name];
d_mt_event_messages_array pushBack _eventDescription;
publicVariable "d_mt_event_messages_array";

d_kb_logic1 kbTell [
	d_kb_logic2,
	d_kb_topic_side,
	"MTEventSideEnemyAttack",
	["1", "", d_cur_tgt_name, []],
	d_kbtel_chan
];

if (_target_center distance2D _spawn_pos > _maximumDistanceFromMaintarget) then {
	// try to find a midpoint between chosen location and maintarget, too far for infantry to walk from location to location
	private _midpoint_pos = [
		((_target_center # 0) + (_spawn_pos # 0))/2,
		((_target_center # 1) + (_spawn_pos # 1))/2
	];
	if ((_midpoint_pos distance2D _target_center) > _maximumDistanceFromMaintarget || {(_midpoint_pos distance2D _target_center) < _minimumDistanceFromMaintarget}) then {
		// midpoint is too far or too close, give up looking for nearby towns and just choose a random position in the desired range
		private _rpos = [[[_target_center, _maximumDistanceFromMaintarget]],[[_target_center, _minimumDistanceFromMaintarget],["water"]]] call BIS_fnc_randomPos;
		_spawn_pos = if (_rpos isEqualTo [0, 0]) then {_target_center} else {_rpos};
	} else {
		_spawn_pos = _midpoint_pos;
	};
};

d_preemptive_special_event_startpos_opfor = _spawn_pos;
publicVariable "d_preemptive_special_event_startpos_opfor";

// wait for the radiotower to be created (abort cleanly if MT ends early)
waitUntil {sleep 1; !(d_mt_tower_pos isEqualTo []) || {d_mt_done || {d_current_target_index != _mt_idx}}};
if (d_mt_done || {d_current_target_index != _mt_idx}) exitWith {
	d_mt_event_messages_array deleteAt (d_mt_event_messages_array find _eventDescription);
	publicVariable "d_mt_event_messages_array";
	d_preemptive_special_event = false;
	publicVariable "d_preemptive_special_event";
	d_preemptive_special_event_startpos_opfor = [];
	publicVariable "d_preemptive_special_event_startpos_opfor";
};

diag_log ["radiotower exists, creating incoming enemy units now"];

sleep 7;

private _newgroups_inf = [];
private _newgroups_veh = [];
// calculate the sum of all groups of AI
private _targetGroupCount = ceil ((d_occ_cnt_current + d_ovrw_cnt_current + d_amb_cnt_current + d_grp_cnt_footpatrol) * _target_group_count_multiplier);
private _enemyForceInf = [];

for "_i" from 0 to _targetGroupCount do {
	_enemyForceInf pushBack "allmen";
};

private _incoming_vehs = [];

if (d_WithLessArmor == 0 || {d_WithLessArmor == 3}) then {
	// "normal" or random which we force to normal
	_incoming_vehs = ["jeep_mg", "wheeled_apc"];
};

if (d_WithLessArmor == 1) then {
	// "less"
	_incoming_vehs = ["jeep_mg", "jeep_mg"];
};

if (d_WithLessArmor == 4) then {
	// high
	_incoming_vehs = ["jeep_mg", "wheeled_apc", "tracked_apc"];
};

{
	private _unitlist = [_x, d_enemy_side_short] call d_fnc_getunitlistm;
	private _newgroup = [d_side_enemy] call d_fnc_creategroup;
	private _rand_pos = [[[_spawn_pos, 175]],["water"]] call BIS_fnc_randomPos;
	if (_rand_pos isEqualTo [0, 0]) then {_rand_pos = _spawn_pos};
	private _units = [_rand_pos, _unitlist, _newgroup, false, true] call d_fnc_makemgroup;
	{
		_x setSkill ["courage", 1];
		_x setSkill ["commanding", 1];
		_x_mt_event_ar pushBack _x;
	} forEach _units;
	_newgroups_inf pushBack _newgroup;
	d_delinfsm append _units;
	if (d_with_dynsim == 0) then {
		[_newgroup, 0] spawn d_fnc_enabledynsim;
	};
} forEach _enemyForceInf;

private _vdir = _spawn_pos getDir _target_center;
{
	private _unitlist = [_x, d_enemy_side_short] call d_fnc_getunitlistv;
	private _newgroup = [d_side_enemy] call d_fnc_creategroup;
	private _rand_pos = [[[_spawn_pos, 35]],["water"]] call BIS_fnc_randomPos;
	if (_rand_pos isEqualTo [0, 0]) then {_rand_pos = _spawn_pos};
	private _road_list = _rand_pos nearroads 20;
	private _spawn_pos_foreach = [];
	if (!(_road_list isEqualTo [])) then {
		_spawn_pos_foreach = getPosASL (selectRandom _road_list);
	} else {
		_spawn_pos_foreach = _rand_pos;
	};
	private _vecs_and_crews = [1, _spawn_pos_foreach, _unitlist, _newgroup, _vdir, true, true, true] call d_fnc_makevgroup;
	{
		_x setSkill ["courage", 1];
		_x setSkill ["commanding", 1];
	} forEach (_vecs_and_crews # 1); // crews
	_x_mt_event_ar append (_vecs_and_crews # 0); // vehicles
	_x_mt_event_ar append (_vecs_and_crews # 1); // crews
	d_delvecsmt append (_vecs_and_crews # 0);
	d_delinfsm append (_vecs_and_crews # 1);
	_newgroups_veh pushBack _newgroup;
	if (d_with_dynsim == 0) then {
		[_newgroup, 0] spawn d_fnc_enabledynsim;
	};
} forEach _incoming_vehs;

private _marker_enemy_spawn = ["d_mt_event_marker_enemyincoming", _spawn_pos, "ICON","ColorBlack", [1, 1], localize "STR_DOM_MISSIONSTRING_964", 0, "mil_start"] call d_fnc_CreateMarkerGlobal;
[_marker_enemy_spawn, "STR_DOM_MISSIONSTRING_964"] remoteExecCall ["d_fnc_setmatxtloc", [0, -2] select isDedicated];

private _tWait = time + 30;
waitUntil {sleep 1; time >= _tWait || {d_mt_done || {d_current_target_index != _mt_idx}}};

// infantry go first
if (!d_mt_done && {d_current_target_index == _mt_idx}) then {
	{
		private _wp_pos = [];
		if (33 > random 100) then {
			private _midpoint_pos = [
				((_target_center # 0) + (_spawn_pos # 0))/2,
				((_target_center # 1) + (_spawn_pos # 1))/2
			];
			_wp_pos = [[[_midpoint_pos, (d_cur_target_radius * 0.2)]],["water"]] call BIS_fnc_randomPos;
		} else {
			_wp_pos = [[[_target_center, (d_cur_target_radius * 0.2)]],["water"]] call BIS_fnc_randomPos;
		};
		if (_wp_pos isEqualTo [0, 0]) then {_wp_pos = _target_center};
		_x setCombatMode "RED";
		_x setSpeedMode "FULL";
		_x setBehaviour "SAFE";
		private _wp = _x addWaypoint [_wp_pos, 0];
		_wp setWaypointBehaviour "SAFE";
		_wp setWaypointSpeed "FULL";
		_wp setWaypointType "SAD";
		_wp setWaypointFormation "STAG COLUMN";
	} forEach _newgroups_inf;

	_tWait = time + 120;
	waitUntil {sleep 1; time >= _tWait || {d_mt_done || {d_current_target_index != _mt_idx}}};
};

// vehicles go second
if (!d_mt_done && {d_current_target_index == _mt_idx}) then {
	{
		private _wp_pos = [[[_target_center, (d_cur_target_radius * 0.4)]],["water"]] call BIS_fnc_randomPos;
		if (_wp_pos isEqualTo [0, 0]) then {_wp_pos = _target_center};
		_x setCombatMode "RED";
		_x setSpeedMode "FULL";
		_x setBehaviour "SAFE";
		private _wp = _x addWaypoint [_wp_pos, 0];
		_wp setWaypointBehaviour "SAFE";
		_wp setWaypointSpeed "FULL";
		_wp setWaypointType "SAD";
		_wp setWaypointFormation "STAG COLUMN";
	} forEach _newgroups_veh;
};

waitUntil {sleep 1; d_mt_done || {d_current_target_index != _mt_idx}};

// cleanup
diag_log [format ["cleanup of event: %1", _mt_event_key]];
d_mt_event_messages_array deleteAt (d_mt_event_messages_array find _eventDescription);
publicVariable "d_mt_event_messages_array";

deleteMarker _marker_enemy_spawn;

d_preemptive_special_event = false;
publicVariable "d_preemptive_special_event";
d_preemptive_special_event_startpos_opfor = [];
publicVariable "d_preemptive_special_event_startpos_opfor";

