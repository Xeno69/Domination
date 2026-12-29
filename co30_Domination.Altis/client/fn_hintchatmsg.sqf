// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

// displays a hint and a chat message, \n get removed for the chat text
// parameters: text (with \n for hints), type of chat ("HQ","SIDE","GLOBAL" or "GROUP")
// example: ["My nice text\n\nHello World", "HQ"] call d_fnc_HintChatMsg;
params ["_msg", "_type_chat", ["_docut", false]];

if (count _msg < 2) exitWith {};

private _arh = [];
private _arc = [];

for "_i" from 0 to count _msg - 1 do {
	if (_msg select [_i, 2] == "\n") then {
		_arh pushBack "<br/>";
		_arc pushBack " ";
		_i = _i + 1;
	} else {
		_arh pushBack (_msg select [_i, 1]);
		_arc pushBack (_msg select [_i, 1]);
	};
};

private _msg_struct = _arh joinString "";
private _nTitle = switch (toLowerANSI _type_chat) do {
	case "hq": {"HQ"};
	case "side": {"SIDE"};
	case "group": {"GROUP"};
	default {"INFO"};
};
private _nStyle = ["info", "warn"] select _docut;
[_nTitle, _msg_struct, _nStyle, 9] call d_fnc_notify;
private _msg_chat = _arc joinString "";

call {
	if (_type_chat == "hq") exitWith {[1, _msg_chat] call d_fnc_sideorsyschat};
	if (_type_chat == "side") exitWith {[0, _msg_chat] call d_fnc_sideorsyschat};
	if (_type_chat == "global") exitWith {systemChat _msg_chat};
	if (_type_chat == "group") exitWith {player groupChat _msg_chat};
};

if (_docut) then {
	"d_hc_msg" cutText [format ["<t color='#ff0000' size='2'>%1</t>", _msg_struct], "PLAIN DOWN", -1, true, true];
};