// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
disableSerialization;

params [["_vec", objNull], ["_vtype", ""]];

private _vec_msg1 = if (_vtype == "MHQ") then {
	localize "STR_DOM_MISSIONSTRING_628"
} else {
	if (_vtype == "Engineer") then {
		localize "STR_DOM_MISSIONSTRING_629"
	} else {
		""
	};
};

// Resolve vehicle picture icon
private _pic = "";
if (!isNull _vec) then {
	private _cfg = configOf _vec;
	private _rawPic = getText (_cfg >> "picture");
	private _cfgIcon = getText (configFile >> "CfgVehicleIcons" >> _rawPic);
	_pic = [_rawPic, _cfgIcon] select (_cfgIcon isNotEqualTo "");
};

// Sequence guard so re-entering a vehicle cleanly supersedes any older welcome thread
private _seq = (uiNamespace getVariable ["d_vec_welcome_seq", 0]) + 1;
uiNamespace setVariable ["d_vec_welcome_seq", _seq];

private _welcomeTitle = format [localize "STR_DOM_MISSIONSTRING_627", d_name_pl];
private _inVecCond = {!isNull objectParent player && {d_player_canu}};

// Phase 1: Welcome card (8 seconds, auto-dismissed on vehicle exit)
[_welcomeTitle, _vec_msg1, "welcome", 8, _pic, "veh_welcome", _inVecCond] call d_fnc_notify;

private _endtime = time + 8;
while {!isNull objectParent player && {d_player_canu && {time < _endtime && {(uiNamespace getVariable ["d_vec_welcome_seq", 0]) == _seq}}}} do {
	sleep 0.35;
};

if ((uiNamespace getVariable ["d_vec_welcome_seq", 0]) != _seq) exitWith {};

// Phase 2 (MHQ only): Amber reminder to deploy the MHQ (7 seconds)
if (_vtype == "MHQ" && {d_player_canu && {!isNull objectParent player}}) then {
	[localize "STR_DOM_MISSIONSTRING_659", localize "STR_DOM_MISSIONSTRING_1968", "mhq", 7, _pic, "veh_welcome", _inVecCond] call d_fnc_notify;
};