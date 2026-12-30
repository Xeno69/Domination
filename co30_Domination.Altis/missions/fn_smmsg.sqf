// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface || {isStreamFriendlyUIEnabled || {!alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false]}}}}) exitWith {};

params ["_strkey", ["_arg1", ""], ["_arg2", ""], ["_do_hint", false], ["_title", "SIDE MISSION"], ["_tag", "sm_msg"]];

private _txt = call {
	if (_arg1 isEqualTo "") exitWith {
		localize _strkey
	};
	if (_arg2 isEqualTo "") exitWith {
		format [localize _strkey, _arg1]
	};
	format [localize _strkey, _arg1, _arg2]
};

[1, _txt] call d_fnc_sideorsyschat;
if (_do_hint) then {
	[_title, _txt, "info", 9, "", _tag] call d_fnc_notify;
};
