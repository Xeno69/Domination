// by Xeno
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_posi_array", "_dirs"];

#ifdef __TT__
d_sm_points_blufor = 0;
d_sm_points_opfor = 0;
#endif

private _tanks_ar = [];
if (!isNil "d_sm_tank" && {d_sm_tank isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> d_sm_tank)}}) then {
	for "_ii" from 1 to (count _posi_array) - 1 do {
		private _tank = createVehicle [d_sm_tank, _posi_array # _ii, [], 0, "NONE"];
		_tank allowDamage false;
		_tank spawn {
			scriptName "spawn_sidetanksallowdamage";
			sleep 30;
			if (!isNull _this) then {_this allowDamage true};
			__TRACE_1("damage1 allowed","_this")
		};
		private _tdir = if (count _dirs == (count _posi_array) - 1) then {
			_dirs # (_ii - 1)
		} else {
			if (_ii < count _dirs) then {_dirs # _ii} else {0}
		};
		_tank setDir _tdir;
		_tank setPos (_posi_array # _ii);
		d_x_sm_vec_rem_ar pushBack _tank;
		_tank lock true;
#ifdef __TT__
		_tank addEventHandler ["handleDamage", {call d_fnc_AddSMPoints}];
#endif
		_tanks_ar pushBack _tank;
#ifdef __SPE__
		// workaround for SPE, the SPE satchels virtually don't do any overall damage to tanks. Parts like tracks are destroyed but overall damage stays near 0
		_tank addEventHandler ["handleDamage", {
			__TRACE_1("","_this")
			if ((_this # 4) isKindOf ["TimeBombCore", configFile >> "CfgAmmo"]) then {
				params ["_tank"];
				_tank removeEventHandler [_thisEvent, _thisEventHandler];
				_tank setDamage 1;
			};
		}];
#endif
		sleep 0.512;
	};
};
if (_tanks_ar isEqualTo []) exitWith {
	diag_log "DOM sidetanks: no tanks spawned - aborting cleanly";
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};

sleep 2.333;
["specops", (floor (random 3)) min 1, "allmen", (floor (random 3)) min 1, _posi_array # 0, 300, true] spawn d_fnc_CreateInf;
sleep 2.333;
[selectRandom ["aa", "tank"], 1, selectRandom ["tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, _posi_array # 0, 1, 400, true] spawn d_fnc_CreateArmor;
sleep 1;
["stat_mg", 1, "stat_gl", 1, "", 0, _posi_array # 0, 1, 100, false] spawn d_fnc_CreateArmor;

_dirs = nil;
_posi_array = nil;

sleep 15.321;

private _num_t = count _tanks_ar;

while {true} do {
	if ({damage _x >= 0.9 || {!alive _x}} count _tanks_ar == _num_t) exitWith {};
	sleep 5.321;
	__TRACE_1("","_tanks_ar")
	#ifdef __DEBUG__
	{
		__TRACE_3("","_x","damage _x","alive _x")
	} forEach _tanks_ar;
	#endif
	if (d_sm_resolved) exitWith {};
};

if (!d_sm_resolved) then {
	#ifndef __TT__
	d_sm_winner = 2;
	#else
	if (d_sm_points_blufor > d_sm_points_opfor) then {
		d_sm_winner = 2;
	} else {
		if (d_sm_points_opfor > d_sm_points_blufor) then {
			d_sm_winner = 1;
		} else {
			if (d_sm_points_opfor == d_sm_points_blufor) then {
				d_sm_winner = 123;
			};
		};
	};
	#endif
};

d_sm_resolved = true;
