// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_pos_array", ["_dirs", []], ["_createarmor", false], ["_createinf", false]];

private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf || {d_ws}}}}}}}}}};
private _armed_boat = if (!isNil "d_sm_speedboat" && {d_sm_speedboat isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> d_sm_speedboat)} && {!(_isNonVanilla && {((d_sm_speedboat select [0, 2]) in ["O_", "B_", "I_"])})}) then {
	d_sm_speedboat
} else {
	if (_isNonVanilla) then {
		""
	} else {
		switch (d_enemy_side_short) do {
			case "E": {"O_Boat_Armed_01_hmg_F"};
			case "W": {"B_Boat_Armed_01_minigun_F"};
			case "G": {"I_Boat_Armed_01_minigun_F"};
			default {"O_Boat_Armed_01_hmg_F"};
		}
	}
};
if (_armed_boat isEqualTo "") exitWith {
	diag_log "DOM sideboatraid: no mod-native armed boat available, aborting side mission cleanly";
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};
private _trans_boat = call {
	if (d_vn && {isClass (configFile >> "CfgVehicles" >> "vn_o_boat_01_00")}) exitWith {"vn_o_boat_01_00"};
	if (_isNonVanilla) exitWith {_armed_boat};
	switch (d_enemy_side_short) do {
		case "E": {"O_Boat_Transport_01_F"};
		case "W": {"B_Boat_Transport_01_F"};
		case "G": {"I_Boat_Transport_01_F"};
		default {"O_Boat_Transport_01_F"};
	}
};

private _spawn_entries = [];
if (count _pos_array > 1) then {
	for "_i" from 0 to (count _pos_array - 1) do {
		private _bdir = if (_i < count _dirs) then {_dirs # _i} else {random 360};
		_spawn_entries pushBack [_pos_array # _i, _bdir, _i % 2 == 0];
	};
} else {
	private _center = _pos_array # 0;
	private _base_dir = if (_dirs isNotEqualTo []) then {_dirs # 0} else {0};
	_spawn_entries pushBack [_center, _base_dir, true];
	for "_i" from 1 to 3 do {
		private _bpos = [];
		for "_try" from 1 to 25 do {
			private _cand = _center getPos [35 + random 55, (_i * 120) + (random 40) - 20];
			if (surfaceIsWater _cand) exitWith {
				_bpos = _cand;
			};
		};
		if (_bpos isEqualTo []) then {
			for "_try" from 1 to 30 do {
				private _cand = _center getPos [25 + random 95, random 360];
				if (surfaceIsWater _cand) exitWith {
					_bpos = _cand;
				};
			};
		};
		if (_bpos isEqualTo []) then {
			_bpos = +_center;
		};
		_spawn_entries pushBack [_bpos, random 360, _i == 1];
	};
};

private _boats_ar = [];
private _center_pos = _pos_array # 0;

{
	_x params ["_bpos", "_bdir", "_is_armed"];
	private _btype = [_trans_boat, _armed_boat] select _is_armed;
	private _boat = createVehicle [_btype, _bpos, [], 0, "NONE"];
	_boat setDir _bdir;
	if (surfaceIsWater _bpos) then {
		_boat setPosASL [_bpos # 0, _bpos # 1, 0.2];
	} else {
		_boat setPos _bpos;
	};
	_boat allowDamage false;
	_boat spawn {
		scriptName "spawn_sideboatraid_dam";
		sleep 5;
		if (!isNull _this) then {_this allowDamage true};
	};
	d_x_sm_vec_rem_ar pushBack _boat;
	_boats_ar pushBack _boat;

	if (_is_armed) then {
		private _bgrp = d_side_enemy createVehicleCrew _boat;
		private _bunits = units _bgrp;
		if (_bunits isNotEqualTo []) then {
			_bgrp deleteGroupWhenEmpty true;
			_bgrp allowFleeing 0;
			_boat allowCrewInImmobile true;
			d_x_sm_rem_ar append _bunits;
			for "_w" from 0 to 3 do {
				private _wpos = _center_pos getPos [60 + random 80, _w * 90];
				if (surfaceIsWater _wpos) then {
					private _wp = _bgrp addWaypoint [_wpos, 20];
					_wp setWaypointType "MOVE";
					_wp setWaypointBehaviour "AWARE";
					_wp setWaypointSpeed "LIMITED";
				};
			};
			if (count waypoints _bgrp > 1) then {
				private _cwp = _bgrp addWaypoint [waypointPosition [_bgrp, 1], 0];
				_cwp setWaypointType "CYCLE";
			};
		} else {
			deleteGroup _bgrp;
		};
	} else {
		_boat lock true;
	};
	sleep 0.5;
} forEach _spawn_entries;

// Optional coastal security on nearby dry land
if (_createarmor || {_createinf}) then {
	private _land_pos = [];
	if (!surfaceIsWater _center_pos) then {
		_land_pos = _center_pos;
	} else {
		for "_dist" from 50 to 350 step 30 do {
			for "_ang" from 0 to 330 step 30 do {
				private _cand = _center_pos getPos [_dist, _ang];
				if (!surfaceIsWater _cand) exitWith {
					_land_pos = _cand;
				};
			};
			if (_land_pos isNotEqualTo []) exitWith {};
		};
	};
	if (_land_pos isNotEqualTo []) then {
		if (_createarmor) then {
			sleep 1.5;
			[selectRandom ["aa", "tracked_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 1, "", 0, _land_pos, 1, 200, true] spawn d_fnc_CreateArmor;
		};
		if (_createinf) then {
			sleep 1.5;
			["specops", 1, "allmen", 2, _land_pos, 180, true] spawn d_fnc_CreateInf;
		};
	};
};

sleep 8;

private _num_t = count _boats_ar;

while {!d_sm_resolved} do {
	if ({!alive _x || {damage _x >= 0.9}} count _boats_ar == _num_t) exitWith {};
	sleep 4.5;
};

if (!d_sm_resolved) then {
	d_sm_winner = 2;
};
d_sm_resolved = true;
