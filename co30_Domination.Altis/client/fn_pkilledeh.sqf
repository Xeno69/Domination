// by Xeno
#include "..\x_setup.sqf"

#ifdef __TT__
if (_this # 1 == 0) then {
	(_this # 0) remoteExecCall ["d_fnc_plcheckkillblufor", 2];
} else {
	(_this # 0) remoteExecCall ["d_fnc_plcheckkillopfor", 2];
};
#endif
[0] call d_fnc_playerspawn;
d_player_in_vec = false;
uiNamespace setVariable ["BIS_fnc_guiMessage_status", false];

deleteMarkerLocal "d_atc_order_marker";
private _atcOpen = !isNull (uiNamespace getVariable ["D_ATCRadarDialog", displayNull]);
if (_atcOpen) then {
	closeDialog 0;
};
private _atcOps = missionNamespace getVariable ["d_atc_operators", createHashMap];
if (_atcOpen || {!isNil "d_atc_client_sidekey" && {((_atcOps getOrDefault [d_atc_client_sidekey, [objNull]]) # 0) == player}}) then {
	["RELEASE", player, getPlayerUID player] remoteExecCall ["d_fnc_atcradarserver", 2];
};
private _atcVeh = vehicle player;
if (_atcVeh != player && {_atcVeh isKindOf "Air" && {((_atcVeh getVariable ["d_atc_order", []]) isNotEqualTo []) || {(_atcVeh getVariable ["d_atc_req", []]) isNotEqualTo []}}}) then {
	["PILOT_KILLED", player, _atcVeh] remoteExecCall ["d_fnc_atcradarserver", 2];
};

if (d_database_found) then {
	player setVariable ["d_move_stop", getPosWorld player];
	call d_fnc_updatemove;
};