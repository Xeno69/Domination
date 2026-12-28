// by Xeno (batched per-group positioning & spawn damage protection)
//#define __DEBUG__
#include "..\x_setup.sqf"

private _units = if (_this isEqualType []) then { _this } else { [_this] };

{
	if (!isNull _x && {alive _x}) then {
		_x allowDamage false;
		_x setDamage 0;
		private _pos = getPosATL _x;
		private _start = [_pos # 0, _pos # 1, 100];
		private _tries = 0;
		while {_tries < 40 && {lineIntersects [ATLToASL _start, ATLToASL _pos]}} do {
			_pos set [2, (_pos # 2) + 0.25];
			_tries = _tries + 1;
		};
		if (_tries > 0) then {
			_x setPosATL _pos;
		};
	};
} forEach _units;

sleep (3.5 + random 1.5);

{
	if (!isNull _x) then {
		_x setDamage 0;
		_x allowDamage true;
	};
} forEach _units;
