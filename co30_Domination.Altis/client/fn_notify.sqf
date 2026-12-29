// Unified top-right stacked tactical notification system (auto-fadeout & smooth upward slide)
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
disableSerialization;

// Helper: smoothly reposition all active (non-fading) cards vertically from top to bottom
private _fnc_reflow = {
	params [["_animTime", 0.22]];
	private _items = uiNamespace getVariable ["d_notify_items", []];
	private _curY = safeZoneY + 0.205;
	private _gapY = 0.011;
	{
		_x params ["", "", "_ctrls", "_cardH", "", "", "_fading"];
		if (!_fading) then {
			{
				_x params ["_c", "_relY"];
				if (!isNull _c) then {
					_c ctrlSetPositionY (_curY + _relY);
					_c ctrlCommit _animTime;
				};
			} forEach _ctrls;
			_curY = _curY + _cardH + _gapY;
		};
	} forEach _items;
	_curY
};

// Helper: fade out a card and delete its controls after animation
private _fnc_removeItem = {
	params ["_item"];
	if (_item # 6) exitWith {};
	_item set [6, true];
	private _ctrls = _item # 2;
	private _id = _item # 0;
	{
		private _c = _x # 0;
		if (!isNull _c) then {
			_c ctrlSetFade 1;
			_c ctrlCommit 0.26;
		};
	} forEach _ctrls;
	[_id, _ctrls] spawn {
		scriptName "spawn_d_notify_cleanup";
		params ["_id", "_ctrls"];
		sleep 0.30;
		{
			private _c = _x # 0;
			if (!isNull _c) then {ctrlDelete _c};
		} forEach _ctrls;
		private _items = uiNamespace getVariable ["d_notify_items", []];
		private _idx = _items findIf {(_x # 0) == _id};
		if (_idx != -1) then {
			_items deleteAt _idx;
			uiNamespace setVariable ["d_notify_items", _items];
		};
	};
};

// Mode: ["DISMISS_ALL"]
if ((_this # 0) isEqualTo "DISMISS_ALL") exitWith {
	private _items = uiNamespace getVariable ["d_notify_items", []];
	{
		if (!(_x # 6)) then {
			[_x] call _fnc_removeItem;
		};
	} forEach (+_items);
};

// Mode: ["DISMISS", _tag]
if ((_this # 0) isEqualTo "DISMISS") exitWith {
	private _tag = param [1, "", [""]];
	if (_tag isEqualTo "") exitWith {};
	private _items = uiNamespace getVariable ["d_notify_items", []];
	private _changed = false;
	{
		if (!(_x # 6) && {(_x # 1) == _tag}) then {
			[_x] call _fnc_removeItem;
			_changed = true;
		};
	} forEach (+_items);
	if (_changed) then {
		[0.24] call _fnc_reflow;
	};
};

params [
	["_title", "", [""]],
	["_body", "", [""]],
	["_style", "info", [""]],
	["_duration", 9, [0]],
	["_icon", "", [""]],
	["_tag", "", [""]],
	["_aliveCond", {true}, [{}]]
];

if (_title isEqualTo "" && {_body isEqualTo ""}) exitWith {};

// Never show notifications while player is dead, unconscious, or in the Revive/Spectate dialog
if (!alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false] || {!isNull (uiNamespace getVariable ["xr_SpectDlg", displayNull])}}}) exitWith {};

// Ensure d_notify_hud display exists
private _disp = uiNamespace getVariable ["d_notify_hud", displayNull];
if (isNull _disp) then {
	uiNamespace setVariable ["d_notify_items", []];
	"d_notify_hud" cutRsc ["d_notify_hud", "PLAIN", 0, false];
	_disp = uiNamespace getVariable ["d_notify_hud", displayNull];
};
if (isNull _disp) exitWith {};

private _items = uiNamespace getVariable ["d_notify_items", []];

// Dismiss or update in-place any existing card with the same tag
private _updatedInPlace = false;
if (_tag isNotEqualTo "") then {
	{
		if (!(_x # 6) && {(_x # 1) == _tag}) then {
			if ((count _x >= 11) && {(_x # 7) == _title && {(_x # 8) == _style && {!isNull (_x # 9)}}}) then {
				private _bodyCtrl = _x # 9;
				private _bodyRelY = _x # 10;
				_bodyCtrl ctrlSetStructuredText parseText format [
					"<t font='PuristaMedium' size='0.72' color='#e6eff8' shadow='1'>%1</t>",
					_body
				];
				private _textH = ((ctrlTextHeight _bodyCtrl) max 0.026) min 0.22;
				_bodyCtrl ctrlSetPositionH (_textH + 0.006);
				_bodyCtrl ctrlCommit 0;
				private _newH = (_bodyRelY + _textH + 0.012) max 0.068;
				if (abs (_newH - (_x # 3)) > 0.003) then {
					private _ctrls = _x # 2;
					((_ctrls # 0) # 0) ctrlSetPositionH _newH;
					((_ctrls # 0) # 0) ctrlCommit 0;
					((_ctrls # 2) # 0) ctrlSetPositionH _newH;
					((_ctrls # 2) # 0) ctrlCommit 0;
					_x set [3, _newH];
					[0.15] call _fnc_reflow;
				};
				_x set [4, time + (_duration max 2)];
				_x set [5, _aliveCond];
				_updatedInPlace = true;
			} else {
				[_x] call _fnc_removeItem;
			};
		};
	} forEach (+_items);
};
if (_updatedInPlace) exitWith {};

// Cap visible stack at 4 cards (fade out oldest first)
private _activeCount = {_x # 6 isEqualTo false} count _items;
while {_activeCount >= 4} do {
	private _oldIdx = _items findIf {!(_x # 6)};
	if (_oldIdx == -1) exitWith {};
	[_items # _oldIdx] call _fnc_removeItem;
	_activeCount = _activeCount - 1;
};

// Reflow existing cards first so the new card lands cleanly at the bottom
private _topY = [0.22] call _fnc_reflow;

// Style palette
private _palette = switch (toLowerANSI _style) do {
	case "welcome": {[[0.30, 0.78, 0.96, 0.85], "#8cf084"]};
	case "warn";
	case "mhq": {[[0.98, 0.72, 0.18, 0.88], "#ffc747"]};
	case "alert";
	case "danger": {[[0.96, 0.28, 0.26, 0.92], "#ff5a52"]};
	case "success": {[[0.26, 0.84, 0.52, 0.88], "#5ce68a"]};
	default {[[0.30, 0.78, 0.96, 0.85], "#5ad8ff"]};
};
_palette params ["_accentCol", "_titleHex"];

private _cardX = safeZoneX + safeZoneW - 0.400;
private _cardW = 0.385;
private _padX = 0.014;
private _innerW = _cardW - (_padX * 2);
private _hasHeader = _title isNotEqualTo "";
private _hasIcon = _hasHeader && {_icon isNotEqualTo ""};

private _ctrls = [];

// 1. Card background
private _bg = _disp ctrlCreate ["RscText", -1];
_bg ctrlSetBackgroundColor [0.032, 0.045, 0.062, 0.56];
_bg ctrlSetPosition [_cardX, _topY, _cardW, 0.08];
_ctrls pushBack [_bg, 0];

// 2. Top accent bar
private _accent = _disp ctrlCreate ["RscText", -1];
_accent ctrlSetBackgroundColor _accentCol;
_accent ctrlSetPosition [_cardX, _topY, _cardW, 0.0038];
_ctrls pushBack [_accent, 0];

// 3. Subtle border frame
private _frame = _disp ctrlCreate ["RscFrame", -1];
_frame ctrlSetTextColor [_accentCol # 0, _accentCol # 1, _accentCol # 2, 0.34];
_frame ctrlSetPosition [_cardX, _topY, _cardW, 0.08];
_ctrls pushBack [_frame, 0];

private _bodyRelY = 0.014;

if (_hasHeader) then {
	private _titleX = _cardX + _padX;
	private _titleW = _innerW;

	if (_hasIcon) then {
		private _iconCtrl = _disp ctrlCreate ["RscPictureKeepAspect", -1];
		_iconCtrl ctrlSetText _icon;
		_iconCtrl ctrlSetTextColor [0.80, 0.94, 1.0, 0.96];
		_iconCtrl ctrlSetPosition [_cardX + _padX, _topY + 0.011, 0.046, 0.031];
		_ctrls pushBack [_iconCtrl, 0.011];
		_titleX = _cardX + _padX + 0.052;
		_titleW = _innerW - 0.052;
	};

	private _titleCtrl = _disp ctrlCreate ["RscStructuredText", -1];
	_titleCtrl ctrlSetFade 1;
	_titleCtrl ctrlSetBackgroundColor [0, 0, 0, 0];
	_titleCtrl ctrlSetPosition [_titleX, _topY + 0.010, _titleW, 0.08];
	_titleCtrl ctrlCommit 0;
	_titleCtrl ctrlSetStructuredText parseText format [
		"<t font='PuristaBold' size='0.80' color='%1' shadow='1'>%2</t>",
		_titleHex, _title
	];
	private _titleH = ((ctrlTextHeight _titleCtrl) max 0.028) min 0.08;
	_titleCtrl ctrlSetPositionH (_titleH + 0.004);
	_ctrls pushBack [_titleCtrl, 0.010];

	private _hdrBottom = (if (_hasIcon) then {_titleH max 0.031} else {_titleH}) + 0.016;
	if (_body isNotEqualTo "") then {
		private _sep = _disp ctrlCreate ["RscText", -1];
		_sep ctrlSetBackgroundColor [_accentCol # 0, _accentCol # 1, _accentCol # 2, 0.32];
		_sep ctrlSetPosition [_cardX + _padX, _topY + _hdrBottom, _innerW, 0.0018];
		_ctrls pushBack [_sep, _hdrBottom];
		_bodyRelY = _hdrBottom + 0.008;
	} else {
		_bodyRelY = _hdrBottom + 0.003;
	};
};

private _cardH = _bodyRelY + 0.010;
private _bodyCtrlRef = controlNull;

if (_body isNotEqualTo "") then {
	private _bodyCtrl = _disp ctrlCreate ["RscStructuredText", -1];
	_bodyCtrlRef = _bodyCtrl;
	_bodyCtrl ctrlSetFade 1;
	_bodyCtrl ctrlSetBackgroundColor [0, 0, 0, 0];
	_bodyCtrl ctrlSetPosition [_cardX + _padX, _topY + _bodyRelY, _innerW, 0.28];
	_bodyCtrl ctrlCommit 0;
	_bodyCtrl ctrlSetStructuredText parseText format [
		"<t font='PuristaMedium' size='0.72' color='#e6eff8' shadow='1'>%1</t>",
		_body
	];
	private _textH = ((ctrlTextHeight _bodyCtrl) max 0.026) min 0.22;
	_bodyCtrl ctrlSetPositionH (_textH + 0.006);
	_ctrls pushBack [_bodyCtrl, _bodyRelY];
	_cardH = (_bodyRelY + _textH + 0.012) max 0.068;
};

_bg ctrlSetPositionH _cardH;
_frame ctrlSetPositionH _cardH;

// Smooth fade-in
{
	private _c = _x # 0;
	_c ctrlSetFade 1;
	_c ctrlCommit 0;
	_c ctrlSetFade 0;
	_c ctrlCommit 0.22;
} forEach _ctrls;

private _id = (uiNamespace getVariable ["d_notify_id", 0]) + 1;
uiNamespace setVariable ["d_notify_id", _id];

_items pushBack [_id, _tag, _ctrls, _cardH, time + (_duration max 2), _aliveCond, false, _title, _style, _bodyCtrlRef, _bodyRelY];
uiNamespace setVariable ["d_notify_items", _items];

// Start lightweight manager loop if not already running (exits automatically when queue is empty)
private _loop = uiNamespace getVariable ["d_notify_loop", scriptNull];
if (isNull _loop || {scriptDone _loop}) then {
	private _h = [_fnc_reflow, _fnc_removeItem] spawn {
		scriptName "spawn_d_notify_manager";
		disableSerialization;
		params ["_fnc_reflow", "_fnc_removeItem"];
		while {true} do {
			sleep 0.25;
			private _disp = uiNamespace getVariable ["d_notify_hud", displayNull];
			private _items = uiNamespace getVariable ["d_notify_items", []];
			if (_items isEqualTo [] || {isNull _disp}) exitWith {
				uiNamespace setVariable ["d_notify_items", []];
			};

			private _isBlocked = !alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false] || {!isNull (uiNamespace getVariable ["xr_SpectDlg", displayNull])}}};
			private _changed = false;
			{
				_x params ["", "", "", "", "_expTime", "_cond", "_fading"];
				if (!_fading && {_isBlocked || {time >= _expTime || {!(call _cond)}}}) then {
					[_x] call _fnc_removeItem;
					_changed = true;
				};
			} forEach (+_items);

			if (_changed) then {
				[0.24] call _fnc_reflow;
			};
		};
	};
	uiNamespace setVariable ["d_notify_loop", _h];
};
