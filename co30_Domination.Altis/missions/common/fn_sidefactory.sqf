// by Xeno
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

#ifdef __TT__
d_sm_points_blufor = 0;
d_sm_points_opfor = 0;
#endif


private _barray = [];
{
	if (!isNil "_x" && {!isNull _x}) then {
		if (damage _x > 0 || {!alive _x}) then {
			_x setDamage [0, false];
		};
		_barray pushBack _x;
#ifdef __TT__
		_x addEventHandler ["handleDamage", {call d_fnc_AddSMPoints}];
#endif
	};
} forEach _this;

private _num_t = count _barray;
if (_num_t == 0) exitWith {
	diag_log "DOM sidefactory: no valid target buildings found - aborting cleanly";
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};

while {true} do {
	if ({damage _x >= 0.9 || {!alive _x}} count _barray == _num_t) exitWith {};
	sleep 5.321;
	__TRACE_1("","_barray")
	#ifdef __DEBUG__
	{
		__TRACE_3("","_x","damage _x","alive _x")
	} forEach _barray;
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
