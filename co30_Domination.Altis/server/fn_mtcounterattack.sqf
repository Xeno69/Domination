// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

private _ca_duration = 180;
private _tgt_pos = +d_cur_tgt_pos;
private _tgt_name = d_cur_tgt_name;
private _tgt_rad = d_cur_target_radius;

["STR_DOM_MISSIONSTRING_2162", _tgt_name, _ca_duration, true] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
[_ca_duration, _ca_duration, _tgt_name, true] remoteExecCall ["d_fnc_mtcounterattackclient", [0, -2] select isDedicated];

private _find_approach = {
	params ["_base_bearing"];
	private _res = [];
	for "_try" from 1 to 30 do {
		private _dir = _base_bearing + (random 50) - 25;
		private _dist = (_tgt_rad + 550) + (random 300);
		private _cand = _tgt_pos getPos [_dist, _dir];
		private _far_from_base = isNil "d_FLAG_BASE" || {isNull d_FLAG_BASE} || {_cand distance2D d_FLAG_BASE > 800};
		if (!surfaceIsWater _cand && {_far_from_base}) exitWith {
			_cand set [2, 0];
			_res = _cand;
		};
	};
	if (_res isEqualTo []) then {
		_res = [_tgt_pos, _tgt_rad + 450] call d_fnc_GetRanPointCircleOuter;
		_res set [2, 0];
	};
	_res
};

private _pick_attack_point = {
	if (d_currentcamps isNotEqualTo []) then {
		getPos (selectRandom d_currentcamps)
	} else {
		+_tgt_pos
	};
};

private _spawn_ca_wave = {
	params ["_bearing", "_num_inf", "_with_armor"];
	private _spos = [_bearing] call _find_approach;

	for "_i" from 1 to _num_inf do {
		private _ipos = _spos getPos [15 + random 25, random 360];
		_ipos set [2, 0];
		private _igrp = [d_side_enemy] call d_fnc_creategroup;
		private _utype = selectRandom ["allmen", "specops"];
		private _iunits = [_ipos, [_utype, d_enemy_side_short] call d_fnc_getunitlistm, _igrp, true, true] call d_fnc_makemgroup;
		_igrp deleteGroupWhenEmpty true;
		_igrp allowFleeing 0;
		private _att_pt = call _pick_attack_point;
		private _wp1 = _igrp addWaypoint [_att_pt, 25];
		_wp1 setWaypointType "SAD";
		_wp1 setWaypointBehaviour "AWARE";
		_wp1 setWaypointSpeed "FULL";
		_wp1 setWaypointCombatMode "RED";
		private _wp2 = _igrp addWaypoint [_tgt_pos, 40];
		_wp2 setWaypointType "SAD";
		d_delinfsm append _iunits;
		sleep 0.4;
	};

	if (_with_armor && {d_WithLessArmor != 2}) then {
		private _vpos = _spos getPos [30, random 360];
		private _roads = _vpos nearRoads 80;
		if (_roads isNotEqualTo []) then {_vpos = getPos (selectRandom _roads)};
		_vpos set [2, 0];
		private _vgrp = [d_side_enemy] call d_fnc_creategroup;
		private _vtype = if (d_WithLessArmor == 1) then {
			selectRandom ["jeep_mg", "jeep_gl", "wheeled_apc"]
		} else {
			selectRandom ["tracked_apc", "wheeled_apc", "tank"]
		};
		private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf}}}}}}}}};
		private _vclass = [_vtype, d_enemy_side_short] call d_fnc_getunitlistv;
		if (_vclass isEqualType "" && {_vclass isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _vclass)} && {!(_isNonVanilla && {((_vclass select [0, 2]) in ["O_", "B_", "I_"])})}) then {
			private _reta = [1, _vpos, _vclass, _vgrp, _vpos getDir _tgt_pos, true, true, true] call d_fnc_makevgroup;
			_vgrp deleteGroupWhenEmpty true;
			_vgrp allowFleeing 0;
			d_delvecsmt append (_reta # 0);
			d_delinfsm append (_reta # 1);
			private _att_pt = call _pick_attack_point;
			private _vwp1 = _vgrp addWaypoint [_att_pt, 35];
			_vwp1 setWaypointType "SAD";
			_vwp1 setWaypointBehaviour "AWARE";
			_vwp1 setWaypointSpeed "NORMAL";
			_vwp1 setWaypointCombatMode "RED";
			private _vwp2 = _vgrp addWaypoint [_tgt_pos, 50];
			_vwp2 setWaypointType "SAD";
		} else {
			deleteGroup _vgrp;
		};
	};
};

private _base_dir = if (!isNil "d_FLAG_BASE" && {!isNull d_FLAG_BASE}) then {
	d_FLAG_BASE getDir _tgt_pos
} else {
	random 360
};

// Initial counter-attack from two flanking vectors
[_base_dir, 1, true] call _spawn_ca_wave;
[_base_dir + 110, 1, true] call _spawn_ca_wave;

private _rem = _ca_duration;
private _wave2_spawned = false;
private _camp_lost_notified = false;
private _use_camps = d_ao_check_for_ai in [0, 1] && {d_sum_camps > 0};

while {_rem > 0 && {!d_mt_done && {!d_mt_ca_done}}} do {
	if (isMultiplayer && {(call d_fnc_PlayersNumber) == 0}) then {
		sleep 2;
		continue;
	};

	if (!_wave2_spawned && {_rem <= (_ca_duration - 75)}) then {
		_wave2_spawned = true;
		[_base_dir - 110, 1, true] call _spawn_ca_wave;
	};

	if (_use_camps && {d_campscaptured < d_sum_camps}) then {
		if (!_camp_lost_notified) then {
			_camp_lost_notified = true;
			["STR_DOM_MISSIONSTRING_2165", _tgt_name] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
		};
		[_rem, _ca_duration, _tgt_name, false] remoteExecCall ["d_fnc_mtcounterattackclient", [0, -2] select isDedicated];
	} else {
		_camp_lost_notified = false;
		_rem = _rem - 1;
		[_rem, _ca_duration, _tgt_name, false] remoteExecCall ["d_fnc_mtcounterattackclient", [0, -2] select isDedicated];
	};

	sleep 1;
};

[-1, _ca_duration, "", false] remoteExecCall ["d_fnc_mtcounterattackclient", [0, -2] select isDedicated];

if (!d_mt_done && {!d_mt_ca_done}) then {
	["STR_DOM_MISSIONSTRING_2164", _tgt_name, "", true] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
	{
		if (alive _x && {!(_x isKindOf "VirtualMan_F") && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false]) && {_x distance2D _tgt_pos < (_tgt_rad + 250)}}}}) then {
			_x addScore 3;
		};
	} forEach (allPlayers - entities "HeadlessClient_F");
};

d_mt_ca_done = true;
d_mt_ca_running = false;
