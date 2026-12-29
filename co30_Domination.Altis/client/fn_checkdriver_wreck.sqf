// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_vec", "_position", "_enterer"];

__TRACE_1("","_this")

if (_enterer != player) exitWith {};

private _exit_it = false;

#ifdef __TT__
private _d_side = _vec getVariable "d_side";
if (!isNil "_d_side") then {
	if (d_player_side == blufor && {_d_side == opfor}) then {
		_exit_it = true;
		[localize "STR_DOM_MISSIONSTRING_171", "SIDE"] call d_fnc_HintChatMsg;
	} else {
		if (d_player_side == opfor && {_d_side == blufor}) then {
			_exit_it = true;
			[localize "STR_DOM_MISSIONSTRING_172", "SIDE"] call d_fnc_HintChatMsg;
		};
	};
};
#endif

if (!_exit_it && {_position == "driver"}) then {
	if (d_with_ranked && {rankId player < (d_wreck_lift_rank call d_fnc_GetRankIndex)}) exitWith {
		[1, format [localize "STR_DOM_MISSIONSTRING_179a", rank player, d_wreck_lift_rank call d_fnc_GetRankString]] call d_fnc_sideorsyschat;
		_exit_it = true;
	};
	private _rawPic = getText (configOf _vec >> "picture");
	private _cfgIcon = getText (configFile >> "CfgVehicleIcons" >> _rawPic);
	private _wPic = [_rawPic, _cfgIcon] select (_cfgIcon isNotEqualTo "");
	[localize "STR_DOM_MISSIONSTRING_659", localize "STR_DOM_MISSIONSTRING_1744", "mhq", 9, _wPic, "veh_welcome", {!isNull objectParent player && {d_player_canu}}] call d_fnc_notify;
	[_vec] spawn d_fnc_wreck_transport;
};

if (_exit_it) then {
	_enterer action ["getOut", _vec];
};