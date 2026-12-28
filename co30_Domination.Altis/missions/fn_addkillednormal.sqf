// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

__TRACE_1("","_this")

#ifdef __TT__
d_sm_points_blufor = 0;
d_sm_points_opfor = 0;

_this addEventhandler ["handleDamage", {call d_fnc_smhandledeh}];
_this addEventHandler ["hit", {call d_fnc_smhiteh2}];
#else
if (!d_with_ace) then {
	_this addEventHandler ["handleDamage", {
		private _inst = _this # 6;
		if (!isNull _inst && {(_this # 5) <= 0 && {isPlayer [_inst]}}) then {
			(_this # 0) setVariable ["d_last_damager", _inst];
		};
	}];
};
#endif

_this addEventhandler ["killed", {call d_fnc_KilledSMTargetNormal}];