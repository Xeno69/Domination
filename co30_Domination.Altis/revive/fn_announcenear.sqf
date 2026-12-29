// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

//__TRACE_1("","_this")

if (!alive player || {player getVariable ["xr_pluncon", false]}) exitWith {
	["DISMISS", "xr_revive_near"] call d_fnc_notify;
	xr_announce_ar = [];
	xr_announce_unit_ar = [];
};

private _reldir = player getRelDir _this;

private _where = call {
	if (_reldir >= 315 || {_reldir <= 45}) exitWith {
		localize "STR_DOM_MISSIONSTRING_1720";
	};
	if (_reldir > 45 && {_reldir <= 135}) exitWith {
		localize "STR_DOM_MISSIONSTRING_1721";
	};
	if (_reldir > 135 && {_reldir <= 225}) exitWith {
		localize "STR_DOM_MISSIONSTRING_1722";
	};
	localize "STR_DOM_MISSIONSTRING_1723";
};

//__TRACE_1("","_reldir")

private _dist = round (player distance2D _this);
private _line = format [
	"<t color='#ffffff'>%1</t> <t color='#ffbd47'>(%2m)</t>",
	format [localize "STR_DOM_MISSIONSTRING_1719", format ["<t font='PuristaBold' color='#ff9478'>%1</t>", name _this], _where],
	_dist
];

private _exIdx = xr_announce_unit_ar find _this;
if (_exIdx != -1) then {
	xr_announce_ar set [_exIdx, [time + 15, _line]];
} else {
	xr_announce_ar pushBack [time + 15, _line];
	xr_announce_unit_ar pushBack _this;
};

private _hintar = [];
{
	private _u = xr_announce_unit_ar # _forEachIndex;
	if (time > _x # 0 || {isNull _u || {!alive _u || {!(_u getVariable ["xr_pluncon", false])}}}) then {
		xr_announce_ar set [_forEachIndex, -1];
		xr_announce_unit_ar set [_forEachIndex, -1];
	} else {
		_hintar pushBack (_x # 1);
	};
} forEach xr_announce_ar;

xr_announce_ar = xr_announce_ar - [-1];
xr_announce_unit_ar = xr_announce_unit_ar - [-1];

if (_hintar isNotEqualTo []) then {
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
