// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_dir", 0], ["_minutes", 12], ["_createarmor", false], ["_createinf", false]];

private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf || {d_ws}}}}}}}}}};
private _heli_cls = if (d_gmcwg && {!isNil "d_airai_attack_chopper"} && {d_airai_attack_chopper isNotEqualTo []}) then {
	selectRandom d_airai_attack_chopper
} else {
	missionNamespace getVariable ["d_sm_chopper", ""]
};
if (_heli_cls isEqualTo "" || {!isClass (configFile >> "CfgVehicles" >> _heli_cls)} || {_isNonVanilla && {(_heli_cls select [0, 7]) in ["O_Heli_", "B_Heli_", "I_Heli_"]}}) exitWith {
	diag_log "DOM sidehelipadraid: no mod-native enemy helicopter class available, aborting side mission cleanly";
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};

private _wait_secs = ((_minutes max 3) min 45) * 60;
private _helis = [];

for "_i" from 0 to 1 do {
	private _offset = if (_i == 0) then {0} else {32};
	private _hpos = if (_offset == 0) then {+_poss} else {_poss getPos [_offset, _dir + 90]};
	private _flat = _hpos findEmptyPosition [0, 60, _heli_cls];
	if (_flat isNotEqualTo [] && {!surfaceIsWater _flat}) then {_hpos = _flat};
	_hpos set [2, 0];

	private _pad = createVehicle ["Land_HelipadCircle_F", _hpos, [], 0, "NONE"];
	_pad setPos _hpos;
	d_x_sm_vec_rem_ar pushBack _pad;

	private _heli = createVehicle [_heli_cls, _hpos, [], 0, "NONE"];
	_heli setDir _dir;
	_heli setPos _hpos;
	_heli setFuel 0.05;
	_heli lock true;
	_heli allowDamage false;
	_heli spawn {
		scriptName "spawn_sidehelipadraid_dam";
		sleep 5;
		if (!isNull _this) then {
			_this allowDamage true;
			_this addEventHandler ["handleDamage", {
				params ["_unit", "", "_damage", "", "_ammo", "_hitIndex"];
				if (_ammo isNotEqualTo "" && {_ammo call d_fnc_checksimminet}) exitWith {_damage};
				if (_hitIndex < 0) then {damage _unit} else {_unit getHitIndex _hitIndex}
			}];
		};
	};
	d_x_sm_vec_rem_ar pushBack _heli;
	_helis pushBack _heli;
	sleep 0.5;
};

private _trf = ["tr_fuel", d_enemy_side_short] call d_fnc_getunitlistv;
private _fuel_cls = if (_trf isEqualType "" && {_trf isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _trf)} && {!(_isNonVanilla && {((_trf select [0, 2]) in ["O_", "B_", "I_"])})}) then {
	_trf
} else {
	if (!isNil "d_sm_fueltrucktype" && {d_sm_fueltrucktype isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> d_sm_fueltrucktype)} && {!(_isNonVanilla && {((d_sm_fueltrucktype select [0, 2]) in ["O_", "B_", "I_"])})}) then {
		d_sm_fueltrucktype
	} else {
		""
	}
};
if (_fuel_cls isNotEqualTo "") then {
	private _fpos = _poss getPos [18, _dir + 180];
	private _fflat = _fpos findEmptyPosition [0, 40, _fuel_cls];
	if (_fflat isNotEqualTo [] && {!surfaceIsWater _fflat}) then {_fpos = _fflat};
	_fpos set [2, 0];
	private _ftruck = createVehicle [_fuel_cls, _fpos, [], 0, "NONE"];
	_ftruck setDir _dir;
	_ftruck setPos _fpos;
	_ftruck lock true;
	d_x_sm_vec_rem_ar pushBack _ftruck;
};

if (_createarmor) then {
	sleep 2.1;
	["aa", 1, selectRandom ["tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, _poss, 1, 350, true] spawn d_fnc_CreateArmor;
	sleep 1;
	["stat_mg", 1, "stat_gl", 1, "", 0, _poss, 1, 100, false] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 2, "allmen", (floor (random 3)) max 1, _poss, 220, true] spawn d_fnc_CreateInf;
};

private _endtime = time + _wait_secs;
private _warned_5 = false;
private _warned_2 = false;
private _escaped = false;

while {!d_sm_resolved && {{alive _x} count _helis > 0}} do {
	if (isMultiplayer && {(call d_fnc_PlayersNumber) == 0}) then {
		private _rem_t = _endtime - time;
		while {(call d_fnc_PlayersNumber) == 0 && {!d_sm_resolved}} do {
			sleep 2;
		};
		_endtime = time + _rem_t;
	};
	if (d_sm_resolved) exitWith {};

	private _rem = _endtime - time;
	if (!_warned_5 && {_rem <= 300 && {_rem > 150}}) then {
		_warned_5 = true;
		["STR_DOM_MISSIONSTRING_2148", 5] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
	};
	if (!_warned_2 && {_rem <= 120 && {_rem > 15}}) then {
		_warned_2 = true;
		["STR_DOM_MISSIONSTRING_2148", 2] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
	};

	if (time >= _endtime) exitWith {
		_escaped = true;
	};

	sleep 3;
};

if (!d_sm_resolved) then {
	if (_escaped) then {
		private _attack_pos = if (!isNil "d_cur_tgt_pos" && {d_cur_tgt_pos isNotEqualTo []}) then {d_cur_tgt_pos} else {_poss};
		{
			if (alive _x && {canMove _x}) then {
				_x removeAllEventHandlers "handleDamage";
				_x lock false;
				_x setFuel 1;
				private _hgrp = d_side_enemy createVehicleCrew _x;
				_hgrp deleteGroupWhenEmpty true;
				_hgrp allowFleeing 0;
				_hgrp setCombatMode "RED";
				_hgrp setBehaviour "COMBAT";
				_x flyInHeight 100;
				d_x_sm_rem_ar append (units _hgrp);
				private _wp = _hgrp addWaypoint [_attack_pos, 150];
				_wp setWaypointType "SAD";
				_wp setWaypointSpeed "FULL";
			};
		} forEach _helis;
		d_sm_winner = -1300;
	} else {
		d_sm_winner = 2;
	};
};

d_sm_resolved = true;
