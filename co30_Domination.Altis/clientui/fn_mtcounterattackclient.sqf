// by Antigravity (Domination expansion)
//#define __DEBUG__
//#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params [["_rem", -1], ["_total", 180], ["_tgt_name", ""], ["_play_alarm", false], ["_dirs_str", ""]];

private _disp = uiNamespace getVariable "d_RscLastChance";
if (isNil "_disp" || {isNull _disp}) then {
	"d_RscLastChance" cutRsc ["d_RscLastChance", "PLAIN"];
	_disp = uiNamespace getVariable "d_RscLastChance";
};

private _ctrl_pic = _disp displayCtrl 50;
private _ctrl_txt = _disp displayCtrl 3900;

if (_rem < 0) then {
	_ctrl_pic ctrlShow false;
	_ctrl_txt ctrlShow false;
} else {
	if (_play_alarm) then {
		playSound "d_IncomingChallenge2";
	};
	_ctrl_pic ctrlShow true;
	_ctrl_txt ctrlShow true;
	private _hudTxt = format [localize "STR_DOM_MISSIONSTRING_2163", _tgt_name, _rem];
	if (_dirs_str isNotEqualTo "") then {
		_hudTxt = format ["%1  [%2]", _hudTxt, _dirs_str];
	};
	_ctrl_txt ctrlSetText _hudTxt;
	private _lin = round (linearConversion [0, _total max 1, (_total - _rem) max 0, 0, 24, true]);
	_ctrl_pic ctrlSetText format ["\A3\Ui_f\data\IGUI\Cfg\HoldActions\progress\progress_%1_ca.paa", _lin];
};
