//#define __DEBUG__
#include "..\..\x_setup.sqf"

__TRACE_1("","_this")

if !(isServer) exitWith {};

params ["_pos", "_type", ["_docreatearmor", false], ["_docreateinf", false]];

private _mines = [];
private _arrows = [];
if (_type isEqualTo "naval") then {
    for "_i" from 1 to ((ceil random 6) max 4) do {
	   private _mpos = [];
	   for "_try" from 1 to 20 do {
	       private _cand = _pos getPos [5 + random 55, random 360];
	       if (surfaceIsWater _cand) exitWith {_mpos = _cand};
	   };
	   if (_mpos isEqualTo []) then {_mpos = +_pos};
	   private _depth = abs (getTerrainHeightASL _mpos);
	   private _mine = createMine ["UnderwaterMine", _mpos, [], 0];
	   if (_depth > 2) then {
	       private _z = -(1.5 + random ((_depth - 2.5) max 0.5));
	       _mine setPosASL [_mpos # 0, _mpos # 1, _z max -(_depth - 0.5)];
	   };
	   _mines pushBack _mine;
	   __TRACE_1("","_mine")
    };
} else {
	private _roads = (_pos nearRoads 150) select {count roadsConnectedto _x > 1};
	__TRACE_1("","count _roads");
	if (_roads isNotEqualTo []) then {
	    for "_i" from 1 to ((4 + round random 4) min (count _roads)) do {
	       if (_roads isEqualTo []) exitWith {};
	       private _road = selectRandom _roads;
		   _roads = _roads - [_road];
		   private _mine = createMine [selectRandom ["APERSBoundingMine", "APERSTripMine", "APERSMine", "ATMine"], [(getPos _road # 0) + 2.5 - random 5, (getPos _road # 1) + 2.5 - random 5, 0], [], 0];
		   _mine setPosATL [getPosATL _mine # 0, getPosATL _mine # 1, 0.01];
           _mines pushBack _mine;
	    };
	} else {
	    _pos = [_pos, 150] call d_fnc_getFlatArea;
	    private _arrow = "Sign_Arrow_Large_F" createVehicle [0, 0, 0];
	    _arrow setPos [_pos # 0, _pos # 1, 15];
		_arrows pushBack _arrow;
	    for "_i" from 1 to (5 + round random 5) do {
		   private _mine = createMine [selectRandom ["APERSBoundingMine","APERSTripMine","APERSMine","ATMine"], [(_pos # 0) + 25 - random 50, (_pos # 1) + 25 - random 50, 0], [], 0];
		   _mines pushBack _mine;
	    };	
	};
};

__TRACE_1("","count _mines");
#ifdef __DEBUG__
{
   [format ["mines_%1", _x], getPosASL _x, "ICON", "ColorOrange", [0.8,0.8], "mine", 0, "mil_dot"] call d_fnc_CreateMarkerGlobal;
} forEach _mines;
#endif
sleep 2;

if (_docreateinf) then {
	private _diam = 300;
	if (_type isEqualTo "naval") then {
		_diam = 500;
	};
	["specops", (floor (random 3)) min 1, "allmen", (floor (random 3)) min 1, d_x_sm_pos # 0, _diam, true] spawn d_fnc_CreateInf;
	sleep 2.333;
};
if (_type isEqualTo "naval") then {
	if ((missionNamespace getVariable [format ["d_divers_%1", d_enemy_side_short], []]) isNotEqualTo []) then {
		__TRACE("Creating divers")
		private _agrp = [d_side_enemy] call d_fnc_creategroup;
		private _npos = _pos vectorAdd [0, 0, -5];
		d_x_sm_rem_ar append ([_npos, ["divers", d_enemy_side_short] call d_fnc_getunitlistm, _agrp, false] call d_fnc_makemgroup);
		[_agrp, _npos, [_npos, 100], [5, 7, 10], "", 0, false, 1] spawn d_fnc_MakePatrolWPX;
		sleep 0.2;
	};
};
if (_docreatearmor) then {
	private _diam = 400;
	if (_type isEqualTo "naval") then {
		_diam = 600;
	};
	[selectRandom ["aa", "tank"], 1, selectRandom ["tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 1, d_x_sm_pos # 0, 1, _diam, true] spawn d_fnc_CreateArmor;
	sleep 2.333;
	if (_type isNotEqualTo "naval") then {
		["stat_mg", 1, "stat_gl", 1, "", 0, d_x_sm_pos # 0, 1, 100, false] spawn d_fnc_CreateArmor;
	};
	sleep 1;
};

{d_side_enemy revealMine _x} forEach _mines;
d_x_sm_vec_rem_ar append _mines;

private _mforceendtime = time + 4800;

while {!d_sm_resolved} do {
	sleep 5;
	if (_mines findIf {mineActive _x} == -1) exitWith {
		if (!d_sm_resolved) then {
			d_sm_winner = 2;
		};
		d_sm_resolved = true;
	};
	sleep 0.1;
	if (isMultiplayer && {(call d_fnc_PlayersNumber) == 0}) then {
		_mforceendtime = _mforceendtime - time;
		while {!d_sm_resolved} do {
			sleep (1.012 + random 1);
			if ((call d_fnc_PlayersNumber) > 0) exitWith {};
		};
		_mforceendtime = time + _mforceendtime;
	};
	if (d_sm_resolved) exitWith {};
	sleep 0.1;
	if (time > _mforceendtime) exitWith {
		if (!d_sm_resolved) then {
			d_sm_winner = -1100;
		};
		d_sm_resolved = true;
	};
};
if (_arrows isNotEqualTo []) then {deleteVehicle _arrows};
