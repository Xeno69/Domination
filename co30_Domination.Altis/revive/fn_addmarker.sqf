// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

//__TRACE_1("","_this")
params ["_unit", "_pos", "_mname"];

if (!alive _unit || {!(_unit getVariable ["xr_pluncon", false])}) exitWith {
	if (markerPos _mname isNotEqualTo [0,0,0]) then {
		deleteMarker _mname;
	};
};

if (markerPos _mname isNotEqualTo [0,0,0]) then {
	deleteMarker _mname;
};
[_mname, _pos, "ICON", "ColorBlue", [0.4,0.4], format [localize "STR_DOM_MISSIONSTRING_910", name _unit], 0, "KIA"] call d_fnc_CreateMarkerGlobal;
#ifndef __TT__
	[_mname, name _unit] remoteExecCall ["xr_fnc_setmatxtloc", [0, -2] select isDedicated];
#else
	_mname remoteExecCall ["deleteMarkerLocal", [blufor, opfor] select (side (group _unit) == blufor)];
	[_mname, name _unit] remoteExecCall ["xr_fnc_setmatxtloc", [blufor, opfor] select (side (group _unit) == opfor)];
#endif

private _oldGuard = _unit getVariable ["xr_marker_guard", scriptNull];
if (!isNull _oldGuard) then {
	terminate _oldGuard;
};
private _guard = [_unit, _mname] spawn {
	scriptName "spawn_xr_marker_guard";
	params ["_unit", "_mname"];
	sleep 2;
	while {markerPos _mname isNotEqualTo [0, 0, 0]} do {
		if (isNull _unit || {!alive _unit || {!(_unit getVariable ["xr_pluncon", false])}}) exitWith {
			deleteMarker _mname;
		};
		sleep 2;
	};
};
_unit setVariable ["xr_marker_guard", _guard];
