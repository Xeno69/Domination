/*
	WS_fnc_radioMsg
	Sendet einen stimmungsvollen Bundeswehr-Funkspruch an Clients.

	Parameter:
		0: STRING - Absender (z.B. "FUEHRUNG", "MARDER 1", "KRANICH", "PELIKAN (CH-53G)")
		1: STRING - Nachricht
*/

params [
	["_sender", "FUEHRUNG", [""]],
	["_msg", "", [""]]
];

if (!hasInterface || { _msg == "" }) exitWith {};

playSound "FD_Finish_F";
[west, "HQ"] sideChat format ["[%1] %2", _sender, _msg];
