// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

waitUntil {sleep 1; time > 0 && {!isNull player}};
if (getClientStateNumber >= 11) exitWith {};

// Stagger client reports (especially at mission start) to avoid server network/CPU bursts
sleep (8 + random 18);
if (isNull player || {getClientStateNumber >= 11}) exitWith {};

private _badChars = "|" + toString [10, 13];

private _mods = [];
{
	_x params [
		["_modName", "", [""]],
		["_modDir", "", [""]],
		["_isDefault", true, [true]],
		"",
		"",
		"",
		"",
		["_itemID", ""]
	];
	if (!_isDefault) then {
		_modName = ((_modName splitString _badChars) joinString " ") select [0, 80];
		_modDir = ((_modDir splitString _badChars) joinString " ") select [0, 80];
		private _idStr = if (_itemID isEqualType "") then {_itemID} else {str _itemID};
		_idStr = ((_idStr splitString _badChars) joinString "") select [0, 32];

		private _label = if (_modDir isNotEqualTo "" && {_modDir != _modName}) then {
			format ["%1 [%2]", _modName, _modDir]
		} else {
			[_modName, _modDir] select (_modName isEqualTo "")
		};
		if (_label isNotEqualTo "") then {
			if (_idStr isNotEqualTo "" && {_idStr != "0"}) then {
				_label = format ["%1 (ID:%2)", _label, _idStr];
			};
			_mods pushBack _label;
		};
	};
} forEach getLoadedModsInfo;

_mods sort true;
if (count _mods > 128) then {
	_mods resize 128;
};
private _modsStr = _mods joinString "|";

private _addons = +activatedAddons;
if (count _addons > 4096) then {
	_addons resize 4096;
};
private _addonsStr = ((_addons apply {((_x splitString _badChars) joinString "") select [0, 96]}) joinString "|") select [0, 131072];

sleep 0.05;
if (isNull player || {getClientStateNumber >= 11}) exitWith {};

[player, _modsStr, _addonsStr] remoteExec ["d_fnc_logClientAddons", 2];
