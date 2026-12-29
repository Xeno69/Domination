// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params ["_wf"];
if (isNull _wf) exitWith {};

disableSerialization;
private _disp = uiNamespace getVariable ["d_ProgressBar", displayNull];
if (isNull _disp) exitWith {};

// Only run one smooth interpolation loop per open display + camp
if ((uiNamespace getVariable ["d_pb_disp", displayNull]) isEqualTo _disp && {(uiNamespace getVariable ["d_pb_wf", objNull]) isEqualTo _wf}) exitWith {};
uiNamespace setVariable ["d_pb_disp", _disp];
uiNamespace setVariable ["d_pb_wf", _wf];

private _ctrlBar = _disp displayCtrl 3800;
private _ctrlAcc = _disp displayCtrl 3601;
private _ctrlIcon = _disp displayCtrl 3604;
private _ctrlLbl = _disp displayCtrl 3900;
private _ctrlPct = _disp displayCtrl 3901;

private _campIdx = if (!isNil "d_currentcamps") then {d_currentcamps find _wf} else {-1};
private _baseLbl = if (_campIdx >= 0) then {
	format ["%1 %2", localize "STR_DOM_MISSIONSTRING_1272", _campIdx + 1]
} else {
	localize "STR_DOM_MISSIONSTRING_1272"
};
private _stallLbl = format ["%1 - %2", _baseLbl, localize "STR_DOM_MISSIONSTRING_1967"];

private _maxBarW = 0.432;
private _tickInterval = 3.0; // Matches fn_HandleCamps2.fsm / fn_HandleCampsTT2.fsm _delay = 3
#ifdef __TT__
private _step = 3;
#else
private _step = 6;
#endif

private _lastCap = _wf getVariable ["d_CURCAPTIME", 0];
private _visCap = _lastCap;
private _tickStart = diag_tickTime;
private _lastPctInt = -1;
private _lastStall = -1;

private _fnc_applyVisual = {
	params ["_pct", "_isStalled", "_commit"];
	private _pctInt = (round (_pct * 100)) min 100 max 0;
	private _barCol = if (_isStalled) then {
		[0.98, 0.72, 0.16, 0.95]
	} else {
		if (_pct < 0.5) then {
			private _t = _pct * 2;
			[0.94 + (0.02 * _t), 0.28 + (0.44 * _t), 0.22 - (0.04 * _t), 0.95]
		} else {
			private _t = (_pct - 0.5) * 2;
			[0.96 - (0.74 * _t), 0.72 + (0.16 * _t), 0.18 + (0.26 * _t), 0.95]
		}
	};
	private _accCol = [_barCol # 0, _barCol # 1, _barCol # 2, 0.92];
	private _txtCol = [_barCol # 0, _barCol # 1, _barCol # 2, 1];

	_ctrlBar ctrlSetPositionW (_pct * _maxBarW);
	_ctrlBar ctrlSetBackgroundColor _barCol;
	_ctrlBar ctrlCommit _commit;

	_ctrlAcc ctrlSetBackgroundColor _accCol;
	_ctrlIcon ctrlSetTextColor _txtCol;

	private _stallNum = [0, 1] select _isStalled;
	if (_stallNum != _lastStall) then {
		_lastStall = _stallNum;
		if (_isStalled) then {
			_ctrlLbl ctrlSetText _stallLbl;
			_ctrlLbl ctrlSetTextColor [1.0, 0.84, 0.36, 1];
		} else {
			_ctrlLbl ctrlSetText _baseLbl;
			_ctrlLbl ctrlSetTextColor [0.92, 0.95, 0.98, 1];
		};
	};

	if (_pctInt != _lastPctInt || {_isStalled}) then {
		_lastPctInt = _pctInt;
		_ctrlPct ctrlSetText format ["%1%%", _pctInt];
	};
	_ctrlPct ctrlSetTextColor (if (_isStalled) then {[1.0, 0.84, 0.36, 1]} else {_txtCol});
};

while {!isNull _disp && {!isNull _wf}} do {
	// Camp captured: snap cleanly to 100% green before FSM fades out the bar
	if ((_wf getVariable ["d_SIDE", ""]) == d_own_side) exitWith {
		[1, false, 0.12] call _fnc_applyVisual;
	};

	private _capTime = (_wf getVariable ["d_CAPTIME", 45]) max 1;
	private _curCap = _wf getVariable ["d_CURCAPTIME", 0];
	private _isStalled = _wf getVariable ["d_STALL", false];

	if (_curCap != _lastCap) then {
		if (_curCap > _lastCap) then {
			_step = ((_curCap - _lastCap) max 3) min 24;
		} else {
			// Cap progress was reset
			_visCap = _curCap;
		};
		_lastCap = _curCap;
		_tickStart = diag_tickTime;
	};

	// Server captures strictly on (_curcaptime > _captime), so final threshold is next multiple of _step above _capTime
	private _totalNeeded = ((floor (_capTime / _step)) + 1) * _step;

	if (_isStalled) then {
		_tickStart = diag_tickTime;
	} else {
		private _elapsed = ((diag_tickTime - _tickStart) / _tickInterval) min 1.0 max 0;
		private _goalCap = (_curCap + (_step * _elapsed)) min _totalNeeded;
		_visCap = _visCap + ((_goalCap - _visCap) * 0.22);
		if (_visCap > _totalNeeded) then {_visCap = _totalNeeded};
	};

	private _pct = (_visCap / _totalNeeded) min 1 max 0;
	[_pct, _isStalled, 0.06] call _fnc_applyVisual;

	sleep 0.05;
};

if ((uiNamespace getVariable ["d_pb_disp", displayNull]) isEqualTo _disp) then {
	uiNamespace setVariable ["d_pb_disp", nil];
	uiNamespace setVariable ["d_pb_wf", nil];
};