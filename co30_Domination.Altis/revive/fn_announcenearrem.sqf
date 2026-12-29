// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

//__TRACE_1("","_this")

private _idx = xr_announce_unit_ar find _this;

if (_idx != -1) then {
	xr_announce_ar deleteAt _idx;
	xr_announce_unit_ar deleteAt _idx;
	if (xr_announce_ar isNotEqualTo []) then {
		private _hintar = [];
		{
			_hintar pushBack (_x # 1);
		} forEach xr_announce_ar;

		[
			"REVIVE",
			_hintar joinString "<br/>",
			"alert",
			15,
			"\a3\ui_f\data\igui\cfg\actions\heal_ca.paa",
			"xr_revive_near"
		] call d_fnc_notify;
	} else {
		["DISMISS", "xr_revive_near"] call d_fnc_notify;
	};
};
