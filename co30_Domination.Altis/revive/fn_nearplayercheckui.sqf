// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

disableSerialization;
private _disp = uiNamespace getVariable ["xr_SpectDlg", displayNull];
if (isNull _disp) exitWith {};

private _ctrl = _disp displayCtrl 9999;
if (xr_near_players isNotEqualTo []) then {
	private _sorted = [];
	{
		if (!isNull _x && {alive _x}) then {
			_sorted pushBack [round (_x distance player), _x];
		};
	} forEach xr_near_players;
	_sorted sort true;

	private _s_p = [];
	{
		_x params ["_dist", "_unit"];
		private _isMedic = _unit getUnitTrait "Medic";
		private _nameCol = if (_isMedic) then {"#5ce1e6"} else {"#edf2f7"};
		private _tag = if (_isMedic) then {" <t color='#4ade80'>[MEDIC]</t>"} else {""};
		_s_p pushBack format ["<t color='%1'>%2</t>%3 <t color='#94a3b8'>(%4m)</t><br/>", _nameCol, name _unit, _tag, _dist];
	} forEach _sorted;

	_ctrl ctrlSetStructuredText parseText format ["<t size='0.95' align='right' font='PuristaMedium' shadow='1'>%1</t>", _s_p joinString ""];
	_ctrl ctrlCommit 0;
} else {
	_ctrl ctrlSetStructuredText parseText format ["<t color='#94a3b8' size='0.95' align='right' font='PuristaMedium' shadow='1'>%1</t>", localize "STR_DOM_MISSIONSTRING_405"];
	_ctrl ctrlCommit 0;
};
