// Server-side handler when the Radio Tower field generator is quietly shut down or destroyed
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params [["_gen", objNull], ["_caller", objNull]];

if !(missionNamespace getVariable ["d_mt_tower_power", false]) exitWith {};
private _curGen = missionNamespace getVariable ["d_mt_tower_gen", objNull];
if (!isNull _curGen && {!isNull _gen && {_gen != _curGen}}) exitWith {};

// If shut down via HoldAction while generator is still intact, validate proximity
if (alive _curGen && {!isNull _caller && {isPlayer _caller && {_caller distance _curGen > 12}}}) exitWith {};

d_mt_tower_power = false;
publicVariable "d_mt_tower_power";
d_mt_tower_defense_active = false;
publicVariable "d_mt_tower_defense_active";

private _genPos = if (!isNull _curGen) then {getPosASL _curGen} else {[]};
private _towerTop = missionNamespace getVariable ["d_mt_tower_top_pos", []];
private _tgtPos = missionNamespace getVariable ["d_cur_tgt_pos", []];
private _tgtRad = missionNamespace getVariable ["d_cur_target_radius", 300];

// Notify living, conscious players near the Main Target + play electrical spark burst
private _mtPlayers = (allPlayers - entities "HeadlessClient_F") select {
	alive _x
	&& {!(_x isKindOf "VirtualMan_F")
	&& {!(_x getVariable ["xr_pluncon", false])
	&& {!(_x getVariable ["ace_isunconscious", false])
	&& {_tgtPos isEqualTo [] || {_x distance2D _tgtPos <= (_tgtRad + 450)}}}}}
};
if (_mtPlayers isNotEqualTo []) then {
	["gen_off", _genPos, _towerTop] remoteExecCall ["d_fnc_radiotowerfx_event", _mtPlayers];
};

// Award +3 tactical bonus points to the player who disabled/destroyed the generator
if (!isNull _caller && {isPlayer _caller && {alive _caller}}) then {
	_caller addScore 3;
	[16, 3] remoteExecCall ["d_fnc_scoreadded", _caller];
};
