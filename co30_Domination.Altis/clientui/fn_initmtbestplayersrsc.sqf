// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

disableSerialization;

private _disp = uiNamespace getVariable ["d_mtbestplayers_rsc", displayNull];
if (isNull _disp) exitWith {};

private _ctrl = _disp displayCtrl 107;
private _tgtCtrl = _disp displayCtrl 105;
if (!isNil "d_cur_tgt_name" && {d_cur_tgt_name isNotEqualTo ""}) then {
	_tgtCtrl ctrlSetText d_cur_tgt_name;
};

_ctrl lnbAddColumn 0.01;
_ctrl lnbAddColumn 0.14;
_ctrl lnbAddColumn 0.78;

__TRACE_1("","d_temp_mt_bestplayers_list")

private _hdrIdx = _ctrl lnbAddRow ["#", "Name", "Score"];
private _hdrCol = [0.58, 0.76, 0.90, 0.95];
_ctrl lnbSetColor [[_hdrIdx, 0], _hdrCol];
_ctrl lnbSetColor [[_hdrIdx, 1], _hdrCol];
_ctrl lnbSetColor [[_hdrIdx, 2], _hdrCol];

private _list = if (isNil "d_temp_mt_bestplayers_list") then {[]} else {d_temp_mt_bestplayers_list};
private _myName = if (isNil "d_name_pl") then {name player} else {d_name_pl};

{
	private _rank = _forEachIndex + 1;
	private _score = _x # 0;
	private _pName = _x # 1;
	private _scoreStr = if (_score > 0) then {format ["+%1", _score]} else {str _score};
	private _rowidx = _ctrl lnbAddRow [format ["#%1", _rank], _pName, _scoreStr];

	private _col = call {
		if (_rank == 1) exitWith {[1.0, 0.82, 0.28, 1]};
		if (_pName == _myName) exitWith {[0.50, 0.95, 0.58, 1]};
		if (_rank == 2) exitWith {[0.84, 0.90, 0.96, 1]};
		if (_rank == 3) exitWith {[0.92, 0.62, 0.38, 1]};
		if (_rowidx % 2 == 0) exitWith {[0.86, 0.91, 0.96, 0.92]};
		[0.74, 0.82, 0.90, 0.90]
	};
	_ctrl lnbSetColor [[_rowidx, 0], _col];
	_ctrl lnbSetColor [[_rowidx, 1], _col];
	_ctrl lnbSetColor [[_rowidx, 2], _col];
} forEach _list;

// Dynamically size card height to match actual number of players (no giant empty box)
private _rowCount = ((count _list) + 1) min 12;
private _lbH = (_rowCount * 0.034) + 0.010;
private _cardH = (0.068 + _lbH) min (0.48 min (safeZoneH * 0.52));

private _bg = _disp displayCtrl 100;
private _frame = _disp displayCtrl 102;
_bg ctrlSetPositionH _cardH;
_frame ctrlSetPositionH _cardH;
_ctrl ctrlSetPositionH (_cardH - 0.064);
{_x ctrlCommit 0} forEach [_bg, _frame, _ctrl];

d_temp_mt_bestplayers_list = nil;
