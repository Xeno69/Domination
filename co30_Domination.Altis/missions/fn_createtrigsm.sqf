// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"
__TRACE_1("","_this")

if (!hasInterface) exitWith {};

params ["_pos", "_type"];

if (_type == 0) exitWith {
	d_sm_curptrigger = [_pos, [30, 30, 0, false, 80], ["ANYPLAYER", "PRESENT", true], ["player in thislist && {!(call d_fnc_hasrespirator)}", "d_sm_curptrig_script = 0 spawn d_fnc_smcough", "terminate d_sm_curptrig_script; d_sm_curptrig_script = nil"]] call d_fnc_createtriggerlocal;
};

if (_type == 1) exitWith {
	_pos params ["_jpos", "_jrad"];
	d_sm_curptrigger = [_jpos, [_jrad, _jrad, 0, false, 500], ["ANYPLAYER", "PRESENT", true], ["player in thislist && {!(missionNamespace getVariable ['d_sm_ew_disabled', false])}", "d_sm_ew_in_zone = true; d_sm_curptrig_script = 0 spawn d_fnc_smewjam", "d_sm_ew_in_zone = false;"]] call d_fnc_createtriggerlocal;
};
