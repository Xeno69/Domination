// by Xeno / Domination Team Proximity HUD
//#define __DEBUG__
#include "..\x_setup.sqf"

disableSerialization;

private _disp = uiNamespace getVariable ["d_team_hud", displayNull];
(uiNamespace getVariable ["d_teamhud_ctrls", [controlNull, controlNull, [], [], controlNull, controlNull, []]]) params [
	"_outerCtrl", "_innerCtrl", "_axisCtrls", "_cardCtrls", "_selfCtrl", "_rangeCtrl", "_unitCtrls"
];

private _hide = d_teamhud_mode == 0
	|| {!alive player}
	|| {player getVariable ["xr_pluncon", false]}
	|| {player getVariable ["ace_isunconscious", false]}
	|| {visibleMap}
	|| {dialog}
	|| {cameraView == "GUNNER"}
	|| {!isNil "d_still_in_intro" && {d_still_in_intro}};

if (_hide) exitWith {
	if (d_teamhud_visible && {!isNull _disp}) then {
		_outerCtrl ctrlShow false;
		_innerCtrl ctrlShow false;
		{_x ctrlShow false} forEach _axisCtrls;
		{_x ctrlShow false} forEach _cardCtrls;
		_selfCtrl ctrlShow false;
		_rangeCtrl ctrlShow false;
		for "_i" from 0 to (d_teamhud_activecount - 1) do {
			(_unitCtrls # _i) ctrlShow false;
		};
		d_teamhud_activecount = 0;
		d_teamhud_visible = false;
		d_teamhud_alpha = 0;
		d_teamhud_lastalpha = -1;
	};
};

if (isNull _disp) exitWith {
	d_teamhud_layer cutRsc ["d_team_hud", "PLAIN", 0, false];
	uiNamespace setVariable ["d_teamhud_builtDisp", displayNull];
	d_teamhud_lastgeom = [];
	d_teamhud_slotstate = [];
	d_teamhud_activecount = 0;
	d_teamhud_visible = false;
	d_teamhud_lastrange = -1;
	d_teamhud_lastalpha = -1;
};

// Build controls once per display instance in exact draw order (rings -> axes -> labels -> self -> units)
if ((uiNamespace getVariable ["d_teamhud_builtDisp", displayNull]) != _disp) then {
	uiNamespace setVariable ["d_teamhud_builtDisp", _disp];
	_axisCtrls = [];
	_cardCtrls = [];
	_unitCtrls = [];
	d_teamhud_slotstate = [];
	d_teamhud_activecount = 0;
	d_teamhud_lastgeom = [];
	d_teamhud_lastrange = -1;
	d_teamhud_lastalpha = -1;
	d_teamhud_visible = false;

	// Outer & inner smooth circle rings (built-in RscPictureKeepAspect, shadow = 0)
	_outerCtrl = _disp ctrlCreate ["RscPictureKeepAspect", -1];
	_outerCtrl ctrlSetText "\A3\ui_f\data\map\markers\military\circle_CA.paa";
	_outerCtrl ctrlShow false;

	_innerCtrl = _disp ctrlCreate ["RscPictureKeepAspect", -1];
	_innerCtrl ctrlSetText "\A3\ui_f\data\map\markers\military\circle_CA.paa";
	_innerCtrl ctrlShow false;

	// 4 cardinal axis lines (center -> N, E, S, W)
	for "_i" from 0 to 3 do {
		private _c = _disp ctrlCreate ["D_TeamHudLine", -1];
		_c ctrlShow false;
		_axisCtrls pushBack _c;
	};

	// 4 cardinal letters (N, E, S, W)
	{
		private _c = _disp ctrlCreate ["D_TeamHudText", -1];
		_c ctrlSetText _x;
		if (_forEachIndex == 0) then {
			_c ctrlSetFont "PuristaBold";
		};
		_c ctrlShow false;
		_cardCtrls pushBack _c;
	} forEach ["N", "E", "S", "W"];

	// Range label
	_rangeCtrl = _disp ctrlCreate ["D_TeamHudText", -1];
	_rangeCtrl ctrlSetFont "PuristaMedium";
	_rangeCtrl ctrlSetFontHeight 0.020;
	_rangeCtrl ctrlShow false;

	// Center self icon (above axes)
	_selfCtrl = _disp ctrlCreate ["D_TeamHudPic", -1];
	_selfCtrl ctrlSetText "\a3\ui_f\data\map\markers\military\triangle_ca.paa";
	_selfCtrl ctrlShow false;

	// 24 reusable teammate icon slots (on top of all rings and axes)
	for "_i" from 0 to 23 do {
		private _c = _disp ctrlCreate ["D_TeamHudPic", -1];
		_c ctrlShow false;
		_unitCtrls pushBack _c;
	};

	uiNamespace setVariable ["d_teamhud_ctrls", [_outerCtrl, _innerCtrl, _axisCtrls, _cardCtrls, _selfCtrl, _rangeCtrl, _unitCtrls]];
};

// Recompute static ring/self/range geometry only when resolution or UI scale changes
private _geom = [safeZoneX, safeZoneY, safeZoneW, safeZoneH, pixelW, pixelH];
if (_geom isNotEqualTo d_teamhud_lastgeom) then {
	d_teamhud_lastgeom = _geom;
	private _aspect = pixelW / pixelH;
	private _ry = 0.064 * safeZoneH;
	private _rx = _ry * _aspect;
	private _cx = safeZoneX + 0.5 * safeZoneW;
	private _cy = safeZoneY + safeZoneH - 0.068 - _ry * 1.06;
	d_teamhud_geomvals = [_cx, _cy, _rx, _ry, _aspect];

	_outerCtrl ctrlSetPosition [_cx - _rx, _cy - _ry, _rx * 2, _ry * 2];
	_outerCtrl ctrlCommit 0;

	_innerCtrl ctrlSetPosition [_cx - _rx * 0.5, _cy - _ry * 0.5, _rx, _ry];
	_innerCtrl ctrlCommit 0;

	private _selfH = _ry * 0.24;
	private _selfW = _selfH * _aspect;
	_selfCtrl ctrlSetPosition [_cx - _selfW * 0.5, _cy - _selfH * 0.5, _selfW, _selfH];
	_selfCtrl ctrlCommit 0;

	_rangeCtrl ctrlSetPosition [_cx + _rx * 0.72, _cy + _ry * 0.74, 0.070, 0.024];
	_rangeCtrl ctrlCommit 0;
	d_teamhud_lastalpha = -1;
};

d_teamhud_geomvals params ["_cx", "_cy", "_rx", "_ry", "_aspect"];

private _pVeh = vehicle player;
private _inVeh = _pVeh != player;
private _range = [50, 150] select _inVeh;

if (_range != d_teamhud_lastrange) then {
	d_teamhud_lastrange = _range;
	_rangeCtrl ctrlSetText format ["%1m", _range];
};

private _pPos = getPosASLVisual _pVeh;
private _now = diag_tickTime;

// Slow scan (every 0.4s): filter nearby teammates, deduplicate vehicles, resolve player/vehicle icons
if (_now - d_teamhud_lastscan >= 0.4) then {
	d_teamhud_lastscan = _now;
	private _pGrp = group player;
	private _pSide = side _pGrp;
	private _ldr = leader _pGrp;
	private _scanRangeSq = (_range * 1.15) ^ 2;

	private _candidates = [];
	private _seenUnits = createHashMap;

	{
		if (_x != player && {alive _x && {!isObjectHidden _x}}) then {
			_seenUnits set [hashValue _x, true];
			_candidates pushBack [_x, true];
		};
	} forEach (units _pGrp);

	if (d_teamhud_mode == 2) then {
		if (!isNil "d_allplayers") then {
			{
				private _k = hashValue _x;
				if (_x != player && {alive _x && {!isObjectHidden _x && {!(_k in _seenUnits) && {_pSide getFriend (side (group _x)) >= 0.6}}}}) then {
					_seenUnits set [_k, true];
					_candidates pushBack [_x, false];
				};
			} forEach d_allplayers;
		};

		// Friendly playable AI (playableUnits in MP, switchableUnits in SP)
		{
			private _k = hashValue _x;
			if (_x != player && {alive _x && {!isObjectHidden _x && {!(_k in _seenUnits) && {!(_x isKindOf "HeadlessClient_F") && {!(_x isKindOf "VirtualMan_F") && {_pSide getFriend (side (group _x)) >= 0.6}}}}}}) then {
				_seenUnits set [_k, true];
				_candidates pushBack [_x, false];
			};
		} forEach ([switchableUnits, playableUnits] select isMultiplayer);

		// Recruited AI from all friendly players in the AI version
		if (d_with_ai && {!isNil "d_allplayerai"}) then {
			{
				private _k = hashValue _x;
				if (_x != player && {alive _x && {!isObjectHidden _x && {!(_k in _seenUnits) && {_pSide getFriend (side (group _x)) >= 0.6}}}}) then {
					_seenUnits set [_k, true];
					_candidates pushBack [_x, false];
				};
			} forEach d_allplayerai;
		};
	};

	private _seenVehs = createHashMap;
	private _entries = [];

	{
		_x params ["_u", "_isGrp"];
		private _uVeh = vehicle _u;
		// Skip passengers riding inside the player's own vehicle
		if (_inVeh && {_uVeh == _pVeh}) then {continue};

		private _uPos = getPosASLVisual _uVeh;
		private _dx = (_uPos # 0) - (_pPos # 0);
		private _dy = (_uPos # 1) - (_pPos # 1);
		private _dSq = _dx * _dx + _dy * _dy;
		if (_dSq > _scanRangeSq) then {continue};

		private _isUncon = (_u getVariable ["xr_pluncon", false]) || {_u getVariable ["ace_isunconscious", false]};
		private _isLdr = _isGrp && {_u == _ldr};
		private _isVeh = _uVeh != _u;

		private _col = if (_isUncon) then {
			[0.98, 0.24, 0.24]
		} else {
			if (_isGrp) then {
				[[0.34, 0.92, 0.46], [0.52, 1.00, 0.54]] select _isLdr
			} else {
				[0.44, 0.84, 0.58]
			};
		};

		if (_isVeh) then {
			private _vKey = hashValue _uVeh;
			if (_vKey in _seenVehs) then {
				// Upgrade existing vehicle entry if a squadmate or unconscious unit is inside
				private _eIdx = _seenVehs get _vKey;
				private _existing = _entries # _eIdx;
				if (_isGrp && {!(_existing # 1)}) then {
					_existing set [1, true];
					if !(_existing # 2) then {
						_existing set [3, _col];
					};
				};
				if (_isUncon && {!(_existing # 2)}) then {
					_existing set [2, true];
					_existing set [3, [0.98, 0.24, 0.24]];
				};
				continue;
			};

			private _vType = typeOf _uVeh;
			private _tex = d_teamhud_iconcache get _vType;
			if (isNil "_tex") then {
				private _ico = getText (configOf _uVeh >> "icon");
				_tex = if (_ico isNotEqualTo "") then {
					private _cfgTex = getText (configFile >> "CfgVehicleIcons" >> _ico);
					if (_cfgTex isNotEqualTo "") then {_cfgTex} else {_ico}
				} else {
					"\a3\ui_f\data\map\vehicleicons\iconcar_ca.paa"
				};
				d_teamhud_iconcache set [_vType, _tex];
			};

			private _idx = _entries pushBack [_uVeh, _isGrp, _isUncon, _col, _tex, true, _dSq];
			_seenVehs set [_vKey, _idx];
		} else {
			private _uType = typeOf _u;
			private _tex = d_teamhud_iconcache get _uType;
			if (isNil "_tex") then {
				private _ico = getText (configOf _u >> "icon");
				_tex = if (_ico isNotEqualTo "") then {
					private _cfgTex = getText (configFile >> "CfgVehicleIcons" >> _ico);
					if (_cfgTex isNotEqualTo "") then {_cfgTex} else {_ico}
				} else {
					"\a3\ui_f\data\map\vehicleicons\iconman_ca.paa"
				};
				d_teamhud_iconcache set [_uType, _tex];
			};
			_entries pushBack [_u, _isGrp, _isUncon, _col, _tex, false, _dSq];
		};
	} forEach _candidates;

	// Prioritize own group -> unconscious -> closest when more than 24 contacts are nearby
	if (count _entries > 24) then {
		private _sorted = _entries apply {
			[([1, 0] select (_x # 1)) * 100000000 + ([1, 0] select (_x # 2)) * 10000000 + (_x # 6), _x]
		};
		_sorted sort true;
		_sorted resize 24;
		_entries = _sorted apply {_x # 1};
	};

	d_teamhud_cache = _entries;
};

// Show base controls if previously hidden
if (!d_teamhud_visible) then {
	_outerCtrl ctrlShow true;
	_innerCtrl ctrlShow true;
	{_x ctrlShow true} forEach _axisCtrls;
	{_x ctrlShow true} forEach _cardCtrls;
	_selfCtrl ctrlShow true;
	_rangeCtrl ctrlShow true;
	d_teamhud_visible = true;
	d_teamhud_lastalpha = -1;
};

// Check how many cached contacts are currently inside active range
private _camVec = getCameraViewDirection player;
private _pDir = (_camVec # 0) atan2 (_camVec # 1);

private _drawList = [];
{
	_x params ["_obj", "_isGrp", "_isUncon", "_col", "_tex", "_isVeh"];
	if (!isNull _obj && {alive _obj}) then {
		private _uPos = getPosASLVisual _obj;
		private _dx = (_uPos # 0) - (_pPos # 0);
		private _dy = (_uPos # 1) - (_pPos # 1);
		private _dist = sqrt (_dx * _dx + _dy * _dy);
		if (_dist <= _range) then {
			_drawList pushBack [_obj, _isGrp, _isUncon, _col, _tex, _isVeh, _dx, _dy, _dist, (_uPos # 2) - (_pPos # 2)];
		};
	};
} forEach d_teamhud_cache;

// Smooth auto-dim to ~15% when alone, fade up to 100% when teammates are nearby
private _targetAlpha = [0.15, 1.0] select (_drawList isNotEqualTo []);
private _dt = (diag_deltaTime min 0.1) max 0.001;
d_teamhud_alpha = d_teamhud_alpha + ((_targetAlpha - d_teamhud_alpha) * ((_dt * 5.0) min 1));
private _a = d_teamhud_alpha;

// Update static ring, self arrow, and range label colors only when alpha changes
if (abs (_a - d_teamhud_lastalpha) > 0.004) then {
	d_teamhud_lastalpha = _a;
	_outerCtrl ctrlSetTextColor [1, 1, 1, 0.18 * _a];
	_innerCtrl ctrlSetTextColor [1, 1, 1, 0.10 * _a];
	private _axisCol = [1, 1, 1, 0.22 * _a];
	{_x ctrlSetTextColor _axisCol} forEach _axisCtrls;
	_selfCtrl ctrlSetTextColor [0.48, 0.94, 0.58, 0.78 * _a];
	_rangeCtrl ctrlSetTextColor [1, 1, 1, 0.42 * _a];
};

// Rotate cardinal axis lines (up to inner edge of outer ring) and white N/E/S/W letters
private _axisRx = _rx * 0.74;
private _axisRy = _ry * 0.74;
private _cardW = 0.030;
private _cardH = 0.026;
{
	_x params ["_idx", "_deg", "_isNorth"];
	private _cAng = _deg - _pDir;
	private _sAng = sin _cAng;
	private _coAng = cos _cAng;

	private _aCtrl = _axisCtrls # _idx;
	_aCtrl ctrlSetPosition [_cx, _cy, _sAng * _axisRx, -_coAng * _axisRy];
	_aCtrl ctrlCommit 0;

	private _cCtrl = _cardCtrls # _idx;
	_cCtrl ctrlSetPosition [
		_cx + _sAng * _rx * 1.02 - _cardW * 0.5,
		_cy - _coAng * _ry * 1.02 - _cardH * 0.5,
		_cardW,
		_cardH
	];
	_cCtrl ctrlSetTextColor [1, 1, 1, ([0.52, 0.62] select _isNorth) * _a];
	_cCtrl ctrlCommit 0;
} forEach [
	[0, 0, true],
	[1, 90, false],
	[2, 180, false],
	[3, 270, false]
];

// Draw teammate icons
private _pulse = 0.70 + 0.26 * sin (_now * 360);
private _drawn = 0;

{
	if (_drawn >= 24) exitWith {};
	_x params ["_obj", "_isGrp", "_isUncon", "_col", "_tex", "_isVeh", "_dx", "_dy", "_dist", "_dz"];

	private _norm = ((_dist / _range) min 1) * 0.74;
	private _bearing = _dx atan2 _dy;
	private _relAng = _bearing - _pDir;
	private _sx = _cx + (sin _relAng) * _norm * _rx;
	private _sy = _cy - (cos _relAng) * _norm * _ry;

	private _sizeFactor = if (_isVeh) then {
		[0.30, 0.36] select _isGrp
	} else {
		[0.25, 0.31] select _isGrp
	};
	private _ih = _ry * _sizeFactor;
	private _iw = _ih * _aspect;

	private _ctrl = _unitCtrls # _drawn;

	// Avoid redundant ctrlSetText calls unless texture changed for this slot
	if (count d_teamhud_slotstate <= _drawn || {(d_teamhud_slotstate # _drawn) isNotEqualTo _tex}) then {
		_ctrl ctrlSetText _tex;
		d_teamhud_slotstate set [_drawn, _tex];
	};

	_ctrl ctrlSetPosition [_sx - _iw * 0.5, _sy - _ih * 0.5, _iw, _ih];
	_ctrl ctrlSetAngle [(getDirVisual _obj) - _pDir, 0.5, 0.5];

	private _hMul = [1.0, 0.82] select (abs _dz > 4.5);
	private _uAlpha = if (_isUncon) then {
		_pulse * _a
	} else {
		([0.78, 0.86] select _isGrp) * _hMul * _a
	};
	_ctrl ctrlSetTextColor [_col # 0, _col # 1, _col # 2, _uAlpha];

	if (_drawn >= d_teamhud_activecount) then {
		_ctrl ctrlShow true;
	};
	_ctrl ctrlCommit 0;
	_drawn = _drawn + 1;
} forEach _drawList;

// Hide any previously used slots that are no longer needed
if (_drawn < d_teamhud_activecount) then {
	for "_i" from _drawn to (d_teamhud_activecount - 1) do {
		(_unitCtrls # _i) ctrlShow false;
	};
};
d_teamhud_activecount = _drawn;
