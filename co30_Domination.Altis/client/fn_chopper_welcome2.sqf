// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
disableSerialization;

params ["_chopttype", ["_vec", objNull]];

private _welcome_str1 = format [localize "STR_DOM_MISSIONSTRING_183", d_name_pl];
private ["_welcome_str2", "_welcome_str3"];

call {
	if (_chopttype == 1) exitWith {
		_welcome_str2 = localize "STR_DOM_MISSIONSTRING_184";
		_welcome_str3 = localize "STR_DOM_MISSIONSTRING_185";
	};
	if (_chopttype == 0) exitWith {
		_welcome_str2 = localize "STR_DOM_MISSIONSTRING_186";
		_welcome_str3 = localize "STR_DOM_MISSIONSTRING_187";
	};
	_welcome_str2 = localize "STR_DOM_MISSIONSTRING_188";
	_welcome_str3 = localize "STR_DOM_MISSIONSTRING_189";
};

private _canLoad = _vec getVariable ["d_canloadbox", false];
private _welcome_str4 = [localize "STR_DOM_MISSIONSTRING_191", localize "STR_DOM_MISSIONSTRING_190"] select _canLoad;

// Resolve vehicle picture icon
private _pic = "";
if (!isNull _vec) then {
	private _cfg = configOf _vec;
	private _rawPic = getText (_cfg >> "picture");
	private _cfgIcon = getText (configFile >> "CfgVehicleIcons" >> _rawPic);
	_pic = [_rawPic, _cfgIcon] select (_cfgIcon isNotEqualTo "");
};

private _ammoCol = ["#b0c2d4", "#9ee89e"] select _canLoad;
private _bodyHtml = format [
	"<t font='PuristaSemibold' color='#eef4fa'>%1</t><br/><t color='#c6d8ea'>%2</t><br/><t color='%3'>%4</t>",
	_welcome_str2, _welcome_str3, _ammoCol, _welcome_str4
];

private _pilotCond = {!isNull objectParent player && {d_player_canu && {player == currentPilot (vehicle player)}}};
[_welcome_str1, _bodyHtml, "welcome", 10, _pic, "veh_welcome", _pilotCond] call d_fnc_notify;
