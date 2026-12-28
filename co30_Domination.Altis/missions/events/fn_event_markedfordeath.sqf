// by Longtime
//#define __DEBUG__
#include "..\..\x_setup.sqf"

// When triggered the player closest to _target_center will become a priority target. All moving enemies will move and attack that specific player until dead.
// Target player must survive long enough to win the mission.

#ifdef __TT__
//do not run this event in TvT (for now)
if (true) exitWith {};
#endif

if (!isServer) exitWith {};

params ["_target_radius", "_target_center"];
private _mt_idx = d_current_target_index;
private _event_name = "MARKED_FOR_DEATH";
private _mt_event_key = format ["d_X_MTEVENT_%1_%2", d_cur_tgt_name, _event_name];
diag_log [format ["start event: %1", _mt_event_key]];

private _trigger = [_target_center, [(d_cur_target_radius * 0.50),(d_cur_target_radius * 0.50),0,false,10], ["ANYPLAYER","PRESENT",true], ["this","thisTrigger setVariable ['d_event_start_time', time];",""]] call d_fnc_CreateTriggerLocal;

private _event_survive_time = 180; // in seconds
private _event_succeed_points = 5;

waitUntil {sleep 2; d_mt_done || {d_current_target_index != _mt_idx || {!isNil {_trigger getVariable "d_event_start_time"}}}};
if (d_mt_done || {d_current_target_index != _mt_idx}) exitWith {deleteVehicle _trigger};

private _event_start_time = _trigger getVariable "d_event_start_time";
private _candPlayers = (allPlayers - (entities "HeadlessClient_F")) select {
	alive _x
	&& {!(_x isKindOf "VirtualMan_F")
	&& {!(_x getVariable ["xr_pluncon", false])
	&& {!(_x getVariable ["ace_isunconscious", false])}}}
};
if (_candPlayers isEqualTo []) exitWith {deleteVehicle _trigger};

private _event_target = [_candPlayers, _target_center] call BIS_fnc_nearestPosition;
if !(_event_target isEqualType objNull && {!isNull _event_target && {alive _event_target}}) exitWith {deleteVehicle _trigger};

d_priority_targets pushBackUnique _event_target;
publicVariable "d_priority_targets";
private _event_target_name = name _event_target;

[_event_target, 19] call d_fnc_setekmode;

diag_log [format["markedfordeath begins start time: %1 _event_target_name: %2", _event_start_time, _event_target_name]];
d_kb_logic1 kbTell [
	d_kb_logic2,
	d_kb_topic_side,
	"PlayerMarkedForDeath",
	["1", "", _event_target_name, []],
	["2", "", str _event_survive_time, []],
	d_kbtel_chan
];

private _event_description = format [localize "STR_DOM_MISSIONSTRING_MARKEDFORDEATH", _event_target_name, _event_survive_time];
d_mt_event_messages_array pushBack _event_description;
publicVariable "d_mt_event_messages_array";

// waitUntil killed, disconnected, MT ends, or _event_survive_time duration
waitUntil {
	sleep 3;
	d_mt_done
	|| {d_current_target_index != _mt_idx
	|| {isNull _event_target
	|| {!alive _event_target
	|| {!(_event_target in d_priority_targets)
	|| {(time - _event_start_time) > _event_survive_time}}}}}
};

if (!isNull _event_target) then {
	[_event_target, 19, 0] call d_fnc_setekmode;
};

diag_log ["markedfordeath ended"];

if (!d_mt_done && {d_current_target_index == _mt_idx}) then {
	if (isNull _event_target || {!alive _event_target || {!(_event_target in d_priority_targets)}}) then {
		diag_log ["markedfordeath failure"];
		private _fail_survive_time = round (time - _event_start_time);
		d_kb_logic1 kbTell [
			d_kb_logic2,
			d_kb_topic_side,
			"PlayerMarkedForDeathFail",
			["1", "", _event_target_name, []],
			["2", "", str _fail_survive_time, []],
			d_kbtel_chan
		];
	} else {
		diag_log ["markedfordeath success"];
		d_kb_logic1 kbTell [
			d_kb_logic2,
			d_kb_topic_side,
			"PlayerMarkedForDeathSucceed",
			["1", "", _event_target_name, []],
			["2", "", str _event_survive_time, []],
			["3", "", str _event_succeed_points, []],
			d_kbtel_chan
		];
		{
			_x addScore _event_succeed_points;
		} forEach ((allPlayers - entities "HeadlessClient_F") select {!(_x isKindOf "VirtualMan_F")});
	};
};

// cleanup
diag_log [format ["cleanup of event: %1", _mt_event_key]];
deleteVehicle _trigger;
d_priority_targets = d_priority_targets - [_event_target, objNull];
publicVariable "d_priority_targets";
d_mt_event_messages_array deleteAt (d_mt_event_messages_array find _event_description);
publicVariable "d_mt_event_messages_array";
