// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"
__TRACE_1("","_this")

if (!hasInterface) exitWith {};

params ["_obj", "_type"];
if (isNull _obj) exitWith {};

if (_type == 0) exitWith {
	_obj addAction [localize "STR_DOM_MISSIONSTRING_2024", {[_this # 0, 3] call BIS_fnc_dataTerminalAnimate}, nil, 1, true, true, "", "_target animationSourcePhase 'Antenna_source' == 0 && {d_player_canu}", 5];

	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_1839",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		/* 4 condition to show */			"_target animationSourcePhase 'Antenna_source' == 3 && {!(missionNamespace getVariable ['d_data_was_send', true]) && {player distance2D _target <= 5 && {d_player_canu}}}",
		/* 5 condition for action */		"_target animationSourcePhase 'Antenna_source' == 3 && {!(missionNamespace getVariable ['d_data_was_send', true]) && {_caller distance2D _target <= 5 && {d_player_canu}}}",
		/* 6 code executed on start */		{systemChat (localize "STR_DOM_MISSIONSTRING_1838")},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_data_was_send = true;
			publicVariable "d_data_was_send";
			systemChat (localize "STR_DOM_MISSIONSTRING_1843");
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			12,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};

if (_type == 1) exitWith {
	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2025",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 4 condition to show */			"!(missionNamespace getVariable ['d_sm_leak_sealed', true]) && {d_player_canu && {player distance2D _target <= 8}}",
		/* 5 condition for action */		"!(missionNamespace getVariable ['d_sm_leak_sealed', true]) && {d_player_canu && {_caller distance2D _target <= 8}}",
		/* 6 code executed on start */		{systemChat (localize "STR_DOM_MISSIONSTRING_2026")},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_sm_leak_sealed = true;
			publicVariable "d_sm_leak_sealed";
			systemChat (localize "STR_DOM_MISSIONSTRING_2027");
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			12,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};

if (_type == 2) exitWith {
	private _idx = [
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2031",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 4 condition to show */			"!(missionNamespace getVariable ['d_sm_farpseized', true]) && {d_player_canu && {player distance2D _target <= 6}}",
		/* 5 condition for action */		"!(missionNamespace getVariable ['d_sm_farpseized', true]) && {d_player_canu && {_caller distance2D _target <= 6}}",
		/* 6 code executed on start */		{systemChat (localize "STR_DOM_MISSIONSTRING_2032")},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_sm_farpseized = true;
			publicVariable "d_sm_farpseized";
			systemChat (localize "STR_DOM_MISSIONSTRING_2030");
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			12,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
	_obj setVariable ["d_sm_holdactionidx", _idx];
};

if (_type == 3) exitWith {
	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2122",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		/* 4 condition to show */			"alive _target && {!(missionNamespace getVariable ['d_sm_uav_data_recovered', true]) && {d_player_canu && {player distance2D _target <= 6}}}",
		/* 5 condition for action */		"alive _target && {!(missionNamespace getVariable ['d_sm_uav_data_recovered', true]) && {d_player_canu && {_caller distance2D _target <= 6}}}",
		/* 6 code executed on start */		{systemChat (localize "STR_DOM_MISSIONSTRING_2123")},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_sm_uav_data_recovered = true;
			publicVariable "d_sm_uav_data_recovered";
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			10,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};

if (_type == 4) exitWith {
	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2129",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 4 condition to show */			"!(missionNamespace getVariable ['d_sm_ew_disabled', true]) && {d_player_canu && {player distance2D _target <= 5}}",
		/* 5 condition for action */		"!(missionNamespace getVariable ['d_sm_ew_disabled', true]) && {d_player_canu && {_caller distance2D _target <= 5}}",
		/* 6 code executed on start */		{systemChat (localize "STR_DOM_MISSIONSTRING_2130")},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_sm_ew_disabled = true;
			publicVariable "d_sm_ew_disabled";
			systemChat (localize "STR_DOM_MISSIONSTRING_2131");
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			12,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};

if (_type == 5) exitWith {
	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2135",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		/* 4 condition to show */			"!(missionNamespace getVariable ['d_sm_uplink_started', true]) && {d_player_canu && {player distance2D _target <= 5}}",
		/* 5 condition for action */		"!(missionNamespace getVariable ['d_sm_uplink_started', true]) && {d_player_canu && {_caller distance2D _target <= 5}}",
		/* 6 code executed on start */		{},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_sm_uplink_started = true;
			publicVariable "d_sm_uplink_started";
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			8,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};

if (_type == 6) exitWith {
	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2140",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_search_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_search_ca.paa",
		/* 4 condition to show */			"!isNil 'd_sm_bb_carrier' && {isNull d_sm_bb_carrier && {d_player_canu && {player distance2D _target <= 4}}}",
		/* 5 condition for action */		"!isNil 'd_sm_bb_carrier' && {isNull d_sm_bb_carrier && {d_player_canu && {_caller distance2D _target <= 4}}}",
		/* 6 code executed on start */		{},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
			if (isNull (missionNamespace getVariable ["d_sm_bb_carrier", objNull])) then {
				d_sm_bb_carrier = _caller;
				publicVariable "d_sm_bb_carrier";
			};
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			4,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};

if (_type == 7) exitWith {
	[
		/* 0 object */						_obj,
		/* 1 action title */				localize "STR_DOM_MISSIONSTRING_2152",
		/* 2 idle icon */					"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 3 progress icon */				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
		/* 4 condition to show */			"alive _target && {!(missionNamespace getVariable ['d_sm_ied_defused', true]) && {d_player_canu && {player distance2D _target <= 4}}}",
		/* 5 condition for action */		"alive _target && {!(missionNamespace getVariable ['d_sm_ied_defused', true]) && {d_player_canu && {_caller distance2D _target <= 4}}}",
		/* 6 code executed on start */		{systemChat (localize "STR_DOM_MISSIONSTRING_2153")},
		/* 7 code executed per tick */		{},
		/* 8 code executed on completion */	{
#ifdef __TT__
			d_sm_side_caller = side group _caller;
			publicVariable "d_sm_side_caller";
#endif
			d_sm_ied_defused = true;
			publicVariable "d_sm_ied_defused";
			systemChat (localize "STR_DOM_MISSIONSTRING_2154");
		},
		/* 9 code executed on interruption */	{},
		/* 10 arguments */					[],
		/* 11 action duration */			12,
		/* 12 priority */					-1,
		/* 13 remove on completion */		true,
		/* 14 show unconscious */			false
	] call bis_fnc_holdActionAdd;
};
