// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_createarmor", false], ["_createinf", false]];

private _mortar_class = switch (d_enemy_side_short) do {
	case "E": {"O_Mortar_01_F"};
	case "W": {"B_Mortar_01_F"};
	case "G": {"I_Mortar_01_F"};
	default {"O_Mortar_01_F"};
};
private _box_class = switch (d_enemy_side_short) do {
	case "E": {"Box_East_AmmoOrd_F"};
	case "W": {"Box_NATO_AmmoOrd_F"};
	case "G": {"Box_IND_AmmoOrd_F"};
	default {"Box_East_AmmoOrd_F"};
};

private _mortars = [];
private _mgrp = [d_side_enemy] call d_fnc_creategroup;
_mgrp allowFleeing 0;

for "_i" from 0 to 2 do {
	private _ang = _i * 120;
	private _mpos = _poss getPos [12, _ang];
	_mpos set [2, 0];

	private _mortar = createVehicle [_mortar_class, _mpos, [], 0, "NONE"];
	_mortar setDir _ang;
	_mortar setPos _mpos;
	_mortar lock true;
	_mortar enableWeaponDisassembly false;
	_mortar allowCrewInImmobile true;
	d_x_sm_vec_rem_ar pushBack _mortar;
	_mortars pushBack _mortar;

	private _crew_class = getText (configFile >> "CfgVehicles" >> _mortar_class >> "crew");
	private _gunner = _mgrp createUnit [_crew_class, _mpos, [], 0, "NONE"];
	[_gunner] joinSilent _mgrp;
	_gunner call d_fnc_removenvgoggles_fak;
	_gunner assignAsGunner _mortar;
	_gunner moveInGunner _mortar;
	_gunner setSkill 0.7;
	d_x_sm_rem_ar pushBack _gunner;

	// Sandbag emplacements around each mortar
	for "_s" from 0 to 1 do {
		private _sang = _ang + (_s * 180);
		private _spos = _mpos getPos [2.4, _sang];
		_spos set [2, 0];
		private _bag = createVehicle ["Land_BagFence_Round_F", _spos, [], 0, "NONE"];
		_bag setDir (_sang + 180);
		_bag setPos _spos;
		d_x_sm_vec_rem_ar pushBack _bag;
	};

	sleep 0.3;
};

for "_b" from 0 to 1 do {
	private _bpos = _poss getPos [4, _b * 180];
	_bpos set [2, 0];
	private _box = createVehicle [_box_class, _bpos, [], 0, "NONE"];
	_box setPos _bpos;
	d_x_sm_vec_rem_ar pushBack _box;
};

if (_createarmor) then {
	sleep 2.1;
	[selectRandom ["aa", "tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, "", 0, _poss, 1, 350, true] spawn d_fnc_CreateArmor;
	sleep 1;
	["stat_mg", 1, "stat_gl", 1, "", 0, _poss, 1, 100, false] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 2, "allmen", (floor (random 3)) max 1, _poss, 220, true] spawn d_fnc_CreateInf;
};

private _next_fire = time + 25;

while {!d_sm_resolved && {{alive _x} count _mortars > 0}} do {
	if (time >= _next_fire) then {
		private _active_mortars = _mortars select {alive _x && {alive (gunner _x)}};
		if (_active_mortars isNotEqualTo []) then {
			private _targets = (allPlayers - entities "HeadlessClient_F") select {
				alive _x &&
				{!(_x isKindOf "VirtualMan_F")} &&
				{!(_x getVariable ["xr_pluncon", false])} &&
				{!(_x getVariable ["ace_isunconscious", false])} &&
				{(vehicle _x) isKindOf "Land"} &&
				{private _d = _x distance2D _poss; _d > 130 && {_d < 1800}} &&
				{(_x distance2D _poss < 850) || {(d_side_enemy knowsAbout _x) >= 1.5}}
			};
			if (_targets isNotEqualTo []) then {
				private _tgt = selectRandom _targets;
				private _tpos = (getPosATL _tgt) getPos [45 + random 50, random 360];
				private _near_players = _targets select {_x distance2D _tpos < 250};
				{
					["STR_DOM_MISSIONSTRING_2145"] remoteExecCall ["d_fnc_smmsg", _x];
				} forEach _near_players;

				{
					_x setVehicleAmmo 1;
					private _mags = getArtilleryAmmo [_x];
					if (_mags isNotEqualTo []) then {
						if (_tpos inRangeOfArtillery [[_x], _mags # 0]) then {
							_x doArtilleryFire [_tpos, _mags # 0, 2];
						};
					};
				} forEach _active_mortars;
			};
		};
		_next_fire = time + 40 + (random 20);
	};
	sleep 4;
};

if (!d_sm_resolved) then {
	d_sm_winner = 2;
};
d_sm_resolved = true;
