// by Xeno
//#define __DEBUG__
#include "..\..\x_setup.sqf"

__TRACE_1("","_this")

if (!isServer) exitWith {};

params ["_pos", "_trains"];

_trains = _trains select {!isNil "_x" && {!isNull _x}};
if (_trains isEqualTo []) exitWith {
	diag_log "DOM sidetrains: no valid train objects - aborting cleanly";
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};
d_x_sm_vec_rem_ar append _trains;

sleep 2.333;
["specops", 2, "allmen", 2, _pos, 200, true] spawn d_fnc_CreateInf;
sleep 2.333;
["aa", 1, "tracked_apc", 1, "tank", 1, _pos, 2, 300, true] spawn d_fnc_CreateArmor;

sleep 15.321;

#ifdef __TT__
d_sm_points_blufor = 0;
d_sm_points_opfor = 0;
{
	_x addEventHandler ["handleDamage", {call d_fnc_AddSMPoints}];
} forEach _trains;
#endif

private _num_t = count _trains;

while {true} do {
	if ({damage _x >= 0.9 || {!alive _x}} count _trains == _num_t) exitWith {};
	sleep 5.321;
	__TRACE_1("","_trains")
#ifdef __DEBUG__
	{
		__TRACE_3("","_x","damage _x","alive _x")
	} forEach _trains;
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
