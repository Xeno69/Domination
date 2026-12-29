// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!d_player_canu || {!isNil "d_is_sat_on"}) exitWith {false};

private _pin_v = false;
private _ct = if (isNull objectParent player) then {
	cursorObject
} else {
	_pin_v = true;
	vehicle player
};

__TRACE_2("","_ct","_pin_v")

if (!alive _ct) exitWith {false};

if (!_pin_v && {_ct distance2D player > 20 || {!(_ct isKindOf "Car") && {!(_ct isKindOf "Tank") && {!(_ct isKindOf "Air")}} || {_ct isKindOf "ParachuteBase" || {unitIsUAV _ct || {(crew _ct) findIf {alive _x} == -1}}}}}) exitWith {false};
if ((crew _ct) findIf {alive _x && {d_player_side getFriend side (group _x) >= 0.6}} == -1) exitWith {false};

private _fcAll = fullCrew [_ct, "", true];
private _totalSeats = count _fcAll;
private _fc = (fullCrew _ct) select {alive (_x # 0)};

__TRACE_1("","_fc")

if (_fc isEqualTo []) exitWith {false};

// Sanitize player/AI names for parseText (< and & break structured text)
private _fnc_esc = {
	if (_this find "&" == -1 && {_this find "<" == -1}) exitWith {_this};
	private _out = "";
	{
		_out = _out + (switch (_x) do {
			case 38: {"&amp;"};
			case 60: {"&lt;"};
			default {toString [_x]};
		});
	} forEach (toArray _this);
	_out
};

// Order crew cleanly: driver -> commander -> gunner/turret -> cargo (players before AI within role)
private _s_p = [];
private _s_ai = [];
private _plGrp = group player;

{
	_x params ["_uni", "_role"];
	private _roleInfo = call {
		if (_role == "driver") exitWith {
			["\A3\ui_f\data\IGUI\RscIngameUI\RscUnitInfo\role_driver_ca.paa", "#5cc8ff"]
		};
		if (_role == "commander") exitWith {
			["\A3\ui_f\data\IGUI\RscIngameUI\RscUnitInfo\role_commander_ca.paa", "#ffd166"]
		};
		if (_role == "gunner" || {_role == "turret"}) exitWith {
			["\A3\ui_f\data\IGUI\RscIngameUI\RscUnitInfo\role_gunner_ca.paa", "#ff9f5a"]
		};
		["\A3\ui_f\data\IGUI\RscIngameUI\RscUnitInfo\role_cargo_ca.paa", "#b4c6d8"]
	};
	_roleInfo params ["_rpic", "_rcol"];
	private _safeName = (name _uni) call _fnc_esc;

	if (isPlayer _uni) then {
		private _nCol = if (_uni == player) then {
			"#8cf084"
		} else {
			if (group _uni == _plGrp) then {"#82d8ff"} else {"#eef4fa"}
		};
		_s_p pushBack format ["<img size='0.95' color='%1' image='%2'/> <t color='%3'>%4</t>", _rcol, _rpic, _nCol, _safeName];
	} else {
		_s_ai pushBack format ["<img size='0.95' color='%1' image='%2'/> <t color='#9fb0c2'>%3 <t size='0.82' color='#708498'>[AI]</t></t>", _rcol, _rpic, _safeName];
	};
} forEach _fc;

private _lines = _s_p + _s_ai;
private _bodyStr = format ["<t font='PuristaMedium' size='0.94' shadow='1'>%1</t>", _lines joinString "<br/>"];

// Resolve vehicle picture icon
private _cfgCt = configOf _ct;
private _rawPic = getText (_cfgCt >> "picture");
private _cfgIcon = getText (configFile >> "CfgVehicleIcons" >> _rawPic);
private _vecPic = [_rawPic, _cfgIcon] select (_cfgIcon isNotEqualTo "");

disableSerialization;
private _disp = uiNamespace getVariable ["d_rscCrewText", displayNull];
if (isNull _disp) then {
	__TRACE("disp is null")
	"d_rscCrewText" cutRsc ["d_rscCrewText", "PLAIN", 0.15, false];
	_disp = uiNamespace getVariable ["d_rscCrewText", displayNull];
};
if (isNull _disp) exitWith {false};

private _bg = _disp displayCtrl 9990;
private _accent = _disp displayCtrl 9991;
private _frame = _disp displayCtrl 9992;
private _iconCtrl = _disp displayCtrl 9993;
private _titleCtrl = _disp displayCtrl 9994;
private _countCtrl = _disp displayCtrl 9995;
private _sepCtrl = _disp displayCtrl 9996;
private _ctrl = _disp displayCtrl 9999;

private _vName = [_ct] call d_fnc_GetDisplayName;
_titleCtrl ctrlSetText format ["%1: %2", localize "STR_DOM_MISSIONSTRING_538", _vName];
_countCtrl ctrlSetText format ["%1 / %2", count _fc, _totalSeats max (count _fc)];

if (_vecPic isNotEqualTo "") then {
	_iconCtrl ctrlShow true;
	_iconCtrl ctrlSetText _vecPic;
	_titleCtrl ctrlSetPositionX (safeZoneX + safeZoneW - 0.243);
	_titleCtrl ctrlSetPositionW 0.158;
} else {
	_iconCtrl ctrlShow false;
	_titleCtrl ctrlSetPositionX (safeZoneX + safeZoneW - 0.285);
	_titleCtrl ctrlSetPositionW 0.200;
};

_ctrl ctrlSetStructuredText parseText _bodyStr;
private _textH = (ctrlTextHeight _ctrl) max 0.028;
private _maxCardH = (safeZoneH - 0.40) max 0.24;
private _cardH = ((0.060 + _textH) min _maxCardH) max 0.090;

// Anchor cleanly ABOVE d_vec_hud when driver HUD is visible, or at the bottom-right corner otherwise
private _vecHudDisp = uiNamespace getVariable ["d_vec_hud", displayNull];
private _bottomY = if (!isNull _vecHudDisp) then {
	private _vhBg = _vecHudDisp displayCtrl 64430;
	if (!isNull _vhBg) then {
		((ctrlPosition _vhBg) # 1) - 0.012
	} else {
		safeZoneY + safeZoneH - 0.247
	}
} else {
	safeZoneY + safeZoneH - 0.063
};
private _topY = (_bottomY - _cardH) max (safeZoneY + 0.12);

_bg ctrlSetPositionY _topY;
_bg ctrlSetPositionH _cardH;
_accent ctrlSetPositionY _topY;
_frame ctrlSetPositionY _topY;
_frame ctrlSetPositionH _cardH;
_iconCtrl ctrlSetPositionY (_topY + 0.011);
_titleCtrl ctrlSetPositionY (_topY + 0.010);
_countCtrl ctrlSetPositionY (_topY + 0.010);
_sepCtrl ctrlSetPositionY (_topY + 0.042);
_ctrl ctrlSetPositionY (_topY + 0.049);
_ctrl ctrlSetPositionH (_cardH - 0.056);

{_x ctrlCommit 0} forEach [_bg, _accent, _frame, _iconCtrl, _titleCtrl, _countCtrl, _sepCtrl, _ctrl];

private _dospawn = d_rscCrewTextShownTimeEnd == -1;
d_rscCrewTextShownTimeEnd = time + 5;
if (_dospawn) then {
	0 spawn {
		scriptName "spawn_crewrsc";
		private _vecp = vehicle player;
		while {true} do {
			sleep 0.221;
			if (time > d_rscCrewTextShownTimeEnd || {!d_player_canu || {vehicle player != _vecp}}) exitWith {};
		};
		"d_rscCrewText" cutFadeOut 0.25;
		d_rscCrewTextShownTimeEnd = -1;
	};
};