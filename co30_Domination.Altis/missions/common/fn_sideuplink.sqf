// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_dir", 0], ["_holdmins", 4], ["_createarmor", false], ["_createinf", false]];

private _hold_secs = ((_holdmins * 60) max 60) min 900;

private _terminal = createVehicle ["Land_DataTerminal_01_F", _poss, [], 0, "NONE"];
_terminal setDir _dir;
_terminal setPos _poss;
_terminal allowDamage false;
d_x_sm_vec_rem_ar pushBack _terminal;

// Sandbag perimeter around terminal
for "_a" from 0 to 3 do {
	private _ang = _dir + (_a * 90);
	private _spos = _poss getPos [3.5, _ang];
	_spos set [2, 0];
	private _bag = createVehicle ["Land_BagFence_Round_F", _spos, [], 0, "NONE"];
	_bag setDir (_ang + 180);
	_bag setPos _spos;
	d_x_sm_vec_rem_ar pushBack _bag;
};

d_sm_uplink_started = false;
publicVariable "d_sm_uplink_started";
[_terminal, 5] remoteExecCall ["d_fnc_addactionssm", [0, -2] select isDedicated, _terminal];

if (_createarmor) then {
	sleep 2.1;
	[selectRandom ["aa", "tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, "", 0, _poss, 1, 300, true] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 1, "allmen", 2, _poss, 180, true] spawn d_fnc_CreateInf;
};

while {!d_sm_uplink_started && {!d_sm_resolved && {alive _terminal}}} do {
	sleep 2.5;
};

if (d_sm_resolved || {!alive _terminal}) exitWith {
	remoteExecCall ["", _terminal];
	if (!d_sm_resolved) then {
		d_sm_winner = -1500;
		d_sm_resolved = true;
	};
	d_sm_uplink_started = nil;
	publicVariable "d_sm_uplink_started";
};

[_terminal, 3] call BIS_fnc_dataTerminalAnimate;
_terminal allowDamage true;
d_sm_uplink_destroyed = false;
_terminal setVariable ["d_term_dmg", 0];
_terminal addEventHandler ["HandleDamage", {
	params ["_obj", "_sel", "_dmg"];
	if (_sel isEqualTo "" && {_dmg > 0}) then {
		private _tot = (_obj getVariable ["d_term_dmg", 0]) + _dmg;
		_obj setVariable ["d_term_dmg", _tot];
		if (_tot >= 2.0) then {d_sm_uplink_destroyed = true};
	};
	0
}];
_terminal addEventHandler ["Explosion", {
	params ["_obj", "_dmg"];
	if (_dmg > 0.2) then {
		private _tot = (_obj getVariable ["d_term_dmg", 0]) + (_dmg * 1.5);
		_obj setVariable ["d_term_dmg", _tot];
		if (_tot >= 2.0) then {d_sm_uplink_destroyed = true};
	};
}];

["STR_DOM_MISSIONSTRING_2136"] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];

private _spawn_qrf_wave = {
	params ["_target_pos", "_with_vec"];
	private _wpos = [];
	for "_try" from 1 to 30 do {
		private _cand = _target_pos getPos [380 + random 220, random 360];
		if (!surfaceIsWater _cand) exitWith {_wpos = _cand};
	};
	if (_wpos isEqualTo []) then {_wpos = [_target_pos, 350] call d_fnc_GetRanPointCircleOuter};
	_wpos set [2, 0];

	private _igrp = [d_side_enemy] call d_fnc_creategroup;
	_igrp deleteGroupWhenEmpty true;
	private _iunits = [_wpos, [selectRandom ["allmen", "specops"], d_enemy_side_short] call d_fnc_getunitlistm, _igrp, true, true] call d_fnc_makemgroup;
	_igrp allowFleeing 0;
	private _wp = _igrp addWaypoint [_target_pos, 25];
	_wp setWaypointType "SAD";
	_wp setWaypointBehaviour "AWARE";
	_wp setWaypointSpeed "FULL";
	_wp setWaypointCombatMode "RED";
	d_x_sm_rem_ar append _iunits;

	if (_with_vec && {d_WithLessArmor_side != 2}) then {
		private _vgrp = [d_side_enemy] call d_fnc_creategroup;
		_vgrp deleteGroupWhenEmpty true;
		private _vtype = selectRandom ["jeep_mg", "jeep_gl", "wheeled_apc", "tracked_apc"];
		private _vpos = _wpos getPos [25, random 360];
		_vpos set [2, 0];
		private _reta = [1, _vpos, [_vtype, d_enemy_side_short] call d_fnc_getunitlistv, _vgrp, _vpos getDir _target_pos, true, true, true] call d_fnc_makevgroup;
		d_x_sm_vec_rem_ar append (_reta # 0);
		if (missionNamespace getVariable ["d_atcradar_show_sm", 1] == 0) then {
			{_x setVariable ["d_atc_ignore", true, true]} forEach (_reta # 0);
		};
		d_x_sm_rem_ar append (_reta # 1);
		_vgrp allowFleeing 0;
		private _vwp = _vgrp addWaypoint [_target_pos, 40];
		_vwp setWaypointType "SAD";
		_vwp setWaypointBehaviour "AWARE";
		_vwp setWaypointSpeed "NORMAL";
		_vwp setWaypointCombatMode "RED";
	};
};

private _start_time = time;
private _end_time = _start_time + _hold_secs;
private _wave_stage = 0;
private _next_notify = _start_time + 60;
private _notified_30 = false;

[_poss, true] call _spawn_qrf_wave;
_wave_stage = 1;

while {time < _end_time && {!d_sm_uplink_destroyed && {alive _terminal && {!d_sm_resolved}}}} do {
	private _rem = round (_end_time - time);
	private _progress = (time - _start_time) / _hold_secs;

	if (_wave_stage == 1 && {_progress >= 0.4}) then {
		_wave_stage = 2;
		[_poss, true] call _spawn_qrf_wave;
	};
	if (_wave_stage == 2 && {_progress >= 0.72}) then {
		_wave_stage = 3;
		[_poss, false] call _spawn_qrf_wave;
	};

	if (time >= _next_notify && {_rem > 35}) then {
		["STR_DOM_MISSIONSTRING_2137", _rem] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
		_next_notify = time + 60;
	};
	if (!_notified_30 && {_rem <= 30 && {_rem > 5}}) then {
		_notified_30 = true;
		["STR_DOM_MISSIONSTRING_2137", _rem] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
	};

	sleep 2;
};

remoteExecCall ["", _terminal];
if (!isNull _terminal) then {
	_terminal removeAllEventHandlers "HandleDamage";
	_terminal removeAllEventHandlers "Explosion";
};

if (!d_sm_resolved) then {
	if (d_sm_uplink_destroyed || {!alive _terminal}) then {
		if (!isNull _terminal) then {
			createVehicle ["SmallSecondary", getPosATL _terminal, [], 0, "CAN_COLLIDE"];
			deleteVehicle _terminal;
		};
		d_sm_winner = -1500;
	} else {
		[_terminal, 0] call BIS_fnc_dataTerminalAnimate;
		d_sm_winner = 2;
	};
};

d_sm_uplink_destroyed = nil;
d_sm_uplink_started = nil;
publicVariable "d_sm_uplink_started";

d_sm_resolved = true;
