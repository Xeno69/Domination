// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_createarmor", false], ["_createinf", false]];

private _raft_class = "C_Rubberboat";

private _enemy_boat = switch (d_enemy_side_short) do {
	case "E": {"O_Boat_Armed_01_hmg_F"};
	case "W": {"B_Boat_Armed_01_minigun_F"};
	case "G": {"I_Boat_Armed_01_minigun_F"};
	default {"O_Boat_Armed_01_hmg_F"};
};

private _is_water = surfaceIsWater _poss;
private _raft = createVehicle [_raft_class, _poss, [], 0, "NONE"];
_raft setDir (random 360);
if (_is_water) then {
	_raft setPosASL [_poss # 0, _poss # 1, 0.2];
} else {
	_raft setPos _poss;
};
_raft setFuel 0;
_raft allowDamage false;
d_x_sm_vec_rem_ar pushBack _raft;

sleep 1.5;

private _owngroup = [d_side_player] call d_fnc_creategroup;
private _pilot1 = _owngroup createUnit [d_sm_pilottype, _poss, [], 0, "NONE"];
private _pilot2 = _owngroup createUnit [d_sm_pilottype, _poss, [], 0, "NONE"];
[_pilot1, _pilot2] joinSilent _owngroup;

{
	_x allowDamage false;
	_x setCaptive true;
	_x call d_fnc_removenvgoggles_fak;
	_x enableStamina false;
	_x enableFatigue false;
	_x disableAI "RADIOPROTOCOL";
	if (_is_water) then {
		_x moveInCargo _raft;
	} else {
		private _ppos = _poss getPos [3 + random 3, random 360];
		_ppos set [2, 0];
		[_x, _ppos] call d_fnc_setposagls;
		_x disableAI "PATH";
	};
} forEach [_pilot1, _pilot2];

private _otrig = [
	_raft,
	[250, 250, 0, false, 10],
	["ANYPLAYER", "PRESENT", true],
	[
		"this",
		"{if (alive _x) then {_x setDamage 0; _x setCaptive false; _x allowDamage true;}} forEach (thisTrigger getVariable ['d_objs', []]);",
		"{if (alive _x) then {_x setCaptive true; _x allowDamage false;}} forEach (thisTrigger getVariable ['d_objs', []]);"
	]
] call d_fnc_createtriggerlocal;
_otrig setVariable ["d_objs", [_pilot1, _pilot2]];

// Spawn enemy patrol boats circling the sea rescue area
for "_b" from 0 to 2 do {
	private _bpos = [];
	for "_try" from 1 to 25 do {
		private _cand = _poss getPos [140 + random 140, (_b * 120) + (random 40) - 20];
		if (surfaceIsWater _cand) exitWith {_bpos = _cand};
	};
	if (_bpos isNotEqualTo []) then {
		private _boat = createVehicle [_enemy_boat, _bpos, [], 0, "NONE"];
		_boat setPosASL [_bpos # 0, _bpos # 1, 0.2];
		_boat setDir (random 360);
		d_x_sm_vec_rem_ar pushBack _boat;
		private _bgrp = d_side_enemy createVehicleCrew _boat;
		private _bunits = units _bgrp;
		if (_bunits isNotEqualTo []) then {
			_bgrp deleteGroupWhenEmpty true;
			_bgrp allowFleeing 0;
			_boat allowCrewInImmobile true;
			d_x_sm_rem_ar append _bunits;
			for "_w" from 0 to 3 do {
				private _wpos = _poss getPos [150 + random 120, (_b * 120) + (_w * 90)];
				if (surfaceIsWater _wpos) then {
					private _wp = _bgrp addWaypoint [_wpos, 25];
					_wp setWaypointType "MOVE";
					_wp setWaypointBehaviour "AWARE";
					_wp setWaypointSpeed "NORMAL";
				};
			};
			if (count waypoints _bgrp > 1) then {
				private _cwp = _bgrp addWaypoint [waypointPosition [_bgrp, 1], 0];
				_cwp setWaypointType "CYCLE";
			};
		} else {
			deleteGroup _bgrp;
		};
	};
	sleep 0.5;
};

if (d_with_ranked || {d_database_found}) then {d_sm_p_pos = nil};

private _pilots_at_base = false;
private _is_dead = false;
private _rescued = false;
private _next_smoke = 0;
private _resctimestarted = time;

private _join_rescuer = {
	params ["_units", "_rescuer"];
	{
		if (alive _x) then {
			if (!isNull objectParent _x) then {
				unassignVehicle _x;
				moveOut _x;
			};
			_x setCaptive false;
			_x allowDamage true;
			_x setUnitPos "AUTO";
			_x enableAI "PATH";
			private _ogrp = group _x;
			[_x] join _rescuer;
			if (count units _ogrp == 0) then {deleteGroup _ogrp};
		};
	} forEach _units;
};

while {!_pilots_at_base && {!_is_dead && {!d_sm_resolved}}} do {
	if (isMultiplayer) then {
		while {(call d_fnc_PlayersNumber) == 0} do {
			_resctimestarted = time;
			sleep 2;
		};
	};

	if (!alive _pilot1 && {!alive _pilot2}) exitWith {
		_is_dead = true;
	};

	if (!_rescued) then {
		if (time > _next_smoke) then {
			private _near_any = ((allPlayers - entities "HeadlessClient_F") findIf {alive _x && {_x distance2D _raft < 1200}}) != -1;
			if (_near_any) then {
				private _spos = getPosASL _raft;
				private _smk = createVehicle ["SmokeShellOrange", [_spos # 0, _spos # 1, 1], [], 0, "CAN_COLLIDE"];
				_smk setPosASL [_spos # 0, _spos # 1, (_spos # 2) + 0.5];
				_next_smoke = time + 55;
			};
		};

		private _check_anchor = if (alive _pilot1) then {_pilot1} else {_pilot2};
		private _nobjs = (_check_anchor nearEntities ["CAManBase", 30]) select {alive _x && {isPlayer _x && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}};
		if (_nobjs isEqualTo []) then {
			// Also detect players in boats or hovering helicopters within 35m
			private _nvecs = (_check_anchor nearEntities [["Ship", "Air"], 35]) select {{isPlayer _x && {alive _x}} count (crew _x) > 0};
			if (_nvecs isNotEqualTo []) then {
				private _pcrew = (crew (_nvecs # 0)) select {isPlayer _x && {alive _x}};
				if (_pcrew isNotEqualTo []) then {_nobjs = [_pcrew # 0]};
			};
		};

		if (_nobjs isNotEqualTo []) then {
			_rescued = true;
			_resctimestarted = time;
			[[_pilot1, _pilot2], _nobjs # 0] call _join_rescuer;
			if (!isNull _otrig) then {deleteVehicle _otrig};
		};

		if (!_rescued && {time - _resctimestarted > 3600}) then {
			_is_dead = true;
		};
	} else {
		if ((alive _pilot1 && {_pilot1 distance2D d_FLAG_BASE < 60}) || {alive _pilot2 && {_pilot2 distance2D d_FLAG_BASE < 60}}) exitWith {
			_pilots_at_base = true;
		};
		if (!isNil "d_flag_airfield" && {(alive _pilot1 && {_pilot1 distance2D d_flag_airfield < 60}) || {alive _pilot2 && {_pilot2 distance2D d_flag_airfield < 60}}}) exitWith {
			_pilots_at_base = true;
		};
		if ((alive _pilot1 && {!(isPlayer [leader (group _pilot1)])}) || {alive _pilot2 && {!(isPlayer [leader (group _pilot2)])}}) then {
			_rescued = false;
		};
		if (time - _resctimestarted > 3600) then {
			_is_dead = true;
		};
	};

	sleep 4.5;
};

if (!d_sm_resolved) then {
	if (_is_dead) then {
		d_sm_winner = -700;
	} else {
		if (_pilots_at_base) then {
			if (d_with_ranked || {d_database_found}) then {
				(getPosATL d_FLAG_BASE) remoteExecCall ["d_fnc_smsvpos", [0, -2] select isDedicated];
			};
			d_sm_winner = 2;
		};
	};
};

sleep 2;
{
	if (!isNull _x) then {
		if (!isNull objectParent _x) then {
			(objectParent _x) deleteVehicleCrew _x;
		} else {
			deleteVehicle _x;
		};
	};
} forEach [_pilot1, _pilot2];
if (!isNull _otrig) then {deleteVehicle _otrig};

d_sm_resolved = true;
