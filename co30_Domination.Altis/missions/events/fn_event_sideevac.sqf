// by Xeno (modified by Longtime)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

#ifdef __TT__
//do not run this event in TvT (for now)
if (true) exitWith {};
#endif

// Shot down chopper as an event - no timer.
// Random crash site location, pilots are teleported to a nearby building and ordered posture down.
// The pilots are vulnerable to damage after 30 seconds.  Rescue magically by being near the pilots.

if !(isServer) exitWith {};

params ["_target_radius", "_target_center"];

private _mt_idx = d_current_target_index;
private _event_name = "PILOT_RESCUE";
private _mt_event_key = format ["d_X_MTEVENT_%1_%2", d_cur_tgt_name, _event_name];

diag_log [format ["start event: %1", _mt_event_key]];

private _event_succeed_points = 5;

//position the event site at max distance 65% of target radius and min 25% of target radius
private _poss = [[[_target_center, (d_cur_target_radius * 0.65)]],[[_target_center, (d_cur_target_radius * 0.25)], "water"]] call BIS_fnc_randomPos;
if (_poss isEqualTo [0, 0]) then {_poss = _target_center};
private _x_mt_event_ar = [];

private _trigger = [_poss, [120,120,0,false,30], ["ANYPLAYER","PRESENT",true], ["this","thisTrigger setVariable ['d_event_start', true]",""]] call d_fnc_CreateTriggerLocal;

waitUntil {sleep 1; d_mt_done || {d_current_target_index != _mt_idx || {!isNil {_trigger getVariable "d_event_start"}}}};
if (d_mt_done || {d_current_target_index != _mt_idx}) exitWith {deleteVehicle _trigger};

private _eventDescription = localize "STR_DOM_MISSIONSTRING_1803_NO_TIMER";
d_mt_event_messages_array pushBack _eventDescription;
publicVariable "d_mt_event_messages_array";

private _wreck_cls = if (!isNil "d_sm_wrecktype" && {d_sm_wrecktype isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> d_sm_wrecktype)}}) then {
	d_sm_wrecktype
} else {
	"Land_Wreck_Heli_Attack_01_F"
};
private _pilot_cls = if (!isNil "d_sm_pilottype" && {d_sm_pilottype isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> d_sm_pilottype)}}) then {
	d_sm_pilottype
} else {
	private _pl = ["allmen", d_own_side_short] call d_fnc_getunitlistm;
	if (_pl isNotEqualTo []) then {_pl # 0} else {switch (d_own_side_short) do {case "W": {"B_Helipilot_F"}; case "E": {"O_helipilot_F"}; default {"I_helipilot_F"}}}
};

private _wreck = createVehicle [_wreck_cls, _poss, [], 0, "NONE"];
_wreck setDir (random 360);
_wreck setPos _poss;
_wreck lock true;
_x_mt_event_ar pushBack _wreck;

private _distanceToEnablePilotMovement = 3; //in meters

sleep 2;

private _marker = ["d_mt_event_marker_sideevac", _poss, "ICON","ColorBlack", [1, 1], localize "STR_DOM_MISSIONSTRING_CRASH", 0, "mil_warning"] call d_fnc_CreateMarkerGlobal;
[_marker, "STR_DOM_MISSIONSTRING_CRASH"] remoteExecCall ["d_fnc_setmatxtloc", [0, -2] select isDedicated];

d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MTEventSideEvac",d_kbtel_chan];

private _owngroup1 = [d_side_player] call d_fnc_creategroup;
__TRACE_1("","_owngroup1")
private _nposss = _poss findEmptyPosition [10, 25, _pilot_cls];
if (_nposss isEqualTo []) then {_nposss = _poss};
private _pilot1 = _owngroup1 createUnit [_pilot_cls, _nposss, [], 0, "NONE"];
[_pilot1] joinSilent _owngroup1;
_x_mt_event_ar pushBack _pilot1;
[_pilot1, 120] call d_fnc_nodamoffdyn;
__TRACE_1("","_pilot1")
_pilot1 call d_fnc_removenvgoggles_fak;
[_pilot1, getPos _pilot1] call d_fnc_setposagls;
_pilot1 enableStamina false;
_pilot1 enableFatigue false;
_pilot1 disableAI "RADIOPROTOCOL";
removeFromRemainsCollector [_pilot1];
_pilot1 addEventHandler ["Killed", {
	(_this # 0) spawn {
		scriptName "special cleanup rules for rescue pilots";
		sleep 1200;
		if (!isNull _this) then {addToRemainsCollector [_this]};
	};
}];

private _owngroup2 = [d_side_player] call d_fnc_creategroup;
__TRACE_1("","_owngroup2")
private _pilot2 = _owngroup2 createUnit [_pilot_cls, getPos _pilot1, [], 0, "NONE"];
[_pilot2] joinSilent _owngroup2;
_x_mt_event_ar pushBack _pilot2;
[_pilot2, 120] call d_fnc_nodamoffdyn;
__TRACE_1("","_pilot2")
_pilot2 call d_fnc_removenvgoggles_fak;
[_pilot2, getPos _pilot2] call d_fnc_setposagls;
_pilot2 enableStamina false;
_pilot2 enableFatigue false;
_pilot2 disableAI "RADIOPROTOCOL";
removeFromRemainsCollector [_pilot2];
_pilot2 addEventHandler ["Killed", {
	(_this # 0) spawn {
		scriptName "special cleanup rules for rescue pilots";
		sleep 1200;
		if (!isNull _this) then {addToRemainsCollector [_this]};
	};
}];

private _occPos1 = [[[_poss, 35]], ["water"]] call BIS_fnc_randomPos;
if (_occPos1 isEqualTo [0, 0]) then {_occPos1 = _poss};
[
	_occPos1,
	[_pilot1],
	10,
	false,
	false,
	false,
	false,
	2,
	true
] call d_fnc_Zen_OccupyHouse;

private _occPos2 = [[[_poss, 35]], ["water"]] call BIS_fnc_randomPos;
if (_occPos2 isEqualTo [0, 0]) then {_occPos2 = _poss};
[
	_occPos2,
	[_pilot2],
	10,
	false,
	false,
	false,
	false,
	2,
	true
] call d_fnc_Zen_OccupyHouse;

sleep 1;

_pilot1 setUnitPos "DOWN";
_pilot2 setUnitPos "DOWN";
_pilot1 forceSpeed 0;
_pilot2 forceSpeed 0;
_owngroup1 setCombatMode "BLUE";
_owngroup2 setCombatMode "BLUE";

sleep 3.14;

_pilot1 disableAI "PATH";
_pilot1 setDamage 0.15;
_pilot2 disableAI "PATH";
_pilot2 setDamage 0.15;

if (d_with_dynsim == 0) then {
	[_owngroup1] spawn d_fnc_enabledynsim;
	[_owngroup2] spawn d_fnc_enabledynsim;
};

private _is_dead1 = false;
private _is_dead2 = false;
private _is_dead_all = false;
private _rescued1 = false;
private _rescued2 = false;

while {!d_mt_done && {d_current_target_index == _mt_idx}} do {

	// if both pilots are dead then exit
	if (_is_dead1 && {_is_dead2}) exitWith { _is_dead_all = true };
	
	private _resolved1 = (_rescued1 || _is_dead1);
	private _resolved2 = (_rescued2 || _is_dead2);
	
	// if both pilots are resolved then exit
	if (_resolved1 && {_resolved2}) exitWith {};
	
	// is pilot1 resolved?
	if (!_resolved1) then {
		if (alive _pilot1) then {
			private _nobjs = (_pilot1 nearEntities ["CAManBase", _distanceToEnablePilotMovement]) select {alive _x && {(isPlayer _x) && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}};
			if (_nobjs isNotEqualTo []) then {
				_rescued1 = true;
				__TRACE("rescued1")
				deleteVehicle _pilot1;
				// todo announce
			};
		} else {
			_is_dead1 = true;
		};
	};
	
	// is pilot2 resolved?
	if (!_resolved2) then {
		if (alive _pilot2) then {
			private _nobjs = (_pilot2 nearEntities ["CAManBase", _distanceToEnablePilotMovement]) select {alive _x && {(isPlayer _x) && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}};
			if (_nobjs isNotEqualTo []) then {
				_rescued2 = true;
				__TRACE("rescued2")
				deleteVehicle _pilot2;
				// todo announce
			};
		} else {
			_is_dead2 = true;
		};
	};

	sleep 5.621;
	
};

if (_rescued1 || {_rescued2}) then {
	d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MTEventSideEvacSucceed",d_kbtel_chan];
	d_kb_logic1 kbTell [
		d_kb_logic2,
		d_kb_topic_side,
		"EventSucceed",
		["1", "", str _event_succeed_points, []],
		d_kbtel_chan
	];
	{
		_x addScore _event_succeed_points;
	} forEach ((allPlayers - entities "HeadlessClient_F") select {!(_x isKindOf "VirtualMan_F")});
	if (alive _pilot1) then {
		_pilot1 setDamage 0;
	};
	if (alive _pilot2) then {
		_pilot2 setDamage 0;
	};
} else {
	if (_is_dead_all || {_is_dead1 && {_is_dead2}}) then {
		d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MTEventSideEvacFail",d_kbtel_chan];
	};
};

if (!d_mt_done && {d_current_target_index == _mt_idx}) then {sleep 12};

{
	if (!isNull _x) then {
		if (!isNull objectParent _x) then {
			(objectParent _x) deleteVehicleCrew _x;
		} else {
			deleteVehicle _x;
		};
	};
} forEach [_pilot1, _pilot2];

d_mt_event_messages_array deleteAt (d_mt_event_messages_array find _eventDescription);
publicVariable "d_mt_event_messages_array";

deleteVehicle _trigger;
deleteMarker _marker; 

//this mission only has a few objects, prefer to leave them until the maintarget is complete
//it looks bad when the crashed helicopter is suddenly deleted during cleanup
waitUntil {sleep 5; d_mt_done || {d_current_target_index != _mt_idx}};

// cleanup
diag_log [format ["cleanup of event: %1", _mt_event_key]];
_x_mt_event_ar call d_fnc_deletearrayunitsvehicles;
