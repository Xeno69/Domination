// by Xeno
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params ["_var", "_side"];

if (_side getFriend side (group player) < 0.6) exitWith {};
private _unit = missionNamespace getVariable [_var, objNull];
if (isNull _unit) exitWith {};

private _kbscript = "bikb\domkba3.bikb";
private _topic = call {
	if (_side == blufor) exitWith {"HQ_W"};
	if (_side == opfor) exitWith {"HQ_E"};
	"HQ_I"
};
_unit kbAddTopic [_topic, _kbscript];
if ((_var select [(count _var) - 1, 1]) == "1") then {
	private _artTopic = call {
		if (_side == blufor) exitWith {"HQ_ART_W"};
		if (_side == opfor) exitWith {"HQ_ART_E"};
		"HQ_ART_I"
	};
	_unit kbAddTopic [_artTopic, _kbscript];
};
private _strp = ["dplayerstr", getPlayerUID player] select isMultiplayer;
_unit kbAddTopic ["PL" + _strp, _kbscript];
