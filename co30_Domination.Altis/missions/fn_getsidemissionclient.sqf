// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params ["_do_hint"];

__TRACE_1("","d_cur_sm_idx")

if (d_cur_sm_idx == -1) exitWith {};

//if (isServer && {!isDedicated}) then {
if (!isServer) then {
	if (d_cur_sm_idx < 50000) then {
		call compileScript [format ["missions\%3\%2%1.sqf", d_cur_sm_idx, d_sm_fname, d_sm_folder], false];
	} else {
		[d_cur_sm_idx] call d_fnc_getbymarkersm;
	};
};

if (d_with_ranked || {d_database_found}) then {
	d_was_at_sm = false;
	d_sm_running = true;

	if (d_cur_sm_idx != -1 && {d_x_sm_type != "convoy"}) then {
		(d_x_sm_pos # 0) spawn d_fnc_sm_dist;
	};
};

if (_do_hint) then {
	if (alive player && {!(player getVariable ["xr_pluncon", false]) && {!(player getVariable ["ace_isunconscious", false]) && {isNull (uiNamespace getVariable ["xr_SpectDlg", displayNull])}}}) then {
		playSound "d_IncomingChallenge2";
		[localize "STR_DOM_MISSIONSTRING_710", d_cur_sm_txt, "info", 10, "", "sm_new"] call d_fnc_notify;
	};
};

d_sm_task_seq = (missionNamespace getVariable ["d_sm_task_seq", 0]) + 1;
d_cur_sm_task_id = format ["d_sm_task_%1_%2", d_cur_sm_idx, d_sm_task_seq];
[true, d_cur_sm_task_id, [d_cur_sm_txt, format ["Side Mission #%1", d_cur_sm_idx], format ["d_XMISSIONM%1", d_cur_sm_idx + 1]], d_x_sm_pos # 0, false, 1, true, "Attack", false] call d_fnc_taskcreate;
