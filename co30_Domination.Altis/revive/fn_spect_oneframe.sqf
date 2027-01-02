// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

#define __dspctrl(ctrlid) ((uiNamespace getVariable "xr_SpectDlg") displayCtrl ctrlid)
#define __spectdlg1006e ((uiNamespace getVariable "xr_SpectDlg") displayCtrl 1006)

//__TRACE("start one frame")
getMousePosition params ["_mpx", "_mpy"];
xr_mouseDeltaPos set [0, xr_mouseLastX - _mpx];
xr_mouseDeltaPos set [1, xr_mouseLastY - _mpy];
xr_mouseLastX = _mpx;
xr_mouseLastY = _mpy;
if (xr_MouseScroll != 0) then {
	xr_sdistance = xr_sdistance - (xr_MouseScroll * 0.11);
	xr_MouseScroll = xr_MouseScroll * 0.75;
	if (xr_sdistance > xr_maxDistance) then {
		xr_sdistance = xr_maxDistance;
	} else {
		if (xr_sdistance < -xr_maxDistance) then {
			xr_sdistance = -xr_maxDistance;
		};
	};
	if (xr_sdistance < -0.6) then {xr_sdistance = -0.6};
};

if (xr_MouseButtons # 0) then {
	if (isNull xr_spectcamtarget) exitWith {xr_cur_world_obj = objNull};
	private _cursObj = objNull;
	private _intsecs = [_mpx, _mpy, xr_spectcamtarget, vehicle xr_spectcamtarget] call BIS_fnc_getIntersectionsUnderCursor;
	
	if (_intsecs isNotEqualTo []) then {
		_cursObj = (_intsecs # 0) # 3;
	};
	if (!isNull _cursObj && {!(_cursObj getEntityInfo 0)}) then {
		if (crew _cursObj isNotEqualTo []) then {
			(crew _cursObj) findIf {
				private _ret = isPlayer [_x];
				if (_ret) then {
					_cursObj = _x;
				};
				_ret
			};
		} else {
			_cursObj = objNull;
		};
	};
	if (!isNull _cursObj && {side (group _cursObj) getFriend xr_side_pl < 0.6}) then {
		_cursObj = objNull;
	};
	xr_cur_world_obj = _cursObj;
};

private _helperls = [];
if (time > xr_spect_timer) then {
	//__TRACE_1("","xr_spect_timer")
	private _fnc_getIcon = {
		params ["_u"];
		private _pic = _u getVariable "d_p_icon";
		if (isNil "_pic") then {
			_pic = getText ((configOf _u) >> "icon");
			if (_pic isNotEqualTo "") then {
				_pic = getText (configFile >> "CfgVehicleIcons" >> _pic);
			};
			if (_pic isEqualTo "") then {
				_pic = "#(argb,8,8,3)color(1,1,1,0)";
			};
			_u setVariable ["d_p_icon", _pic];
		};
		_pic
	};

	if (!xr_pl_no_lifes) then {
		if (xr_x_withresp) then {
			private _pic = [player] call _fnc_getIcon;
			private _selfTip = format ["%1 | %2", xr_name_player, groupId (group player)];
			_helperls pushBack [-100, xr_name_player, getPlayerUID player, _pic, [0.45, 0.85, 1.0, 1], "YOU", [0.45, 0.85, 1.0, 0.95], _selfTip];
		};
		
		private _vecp = vehicle player;
		{
			private _dist = (vehicle _x) distance2D _vecp;
			private _pic = [_x] call _fnc_getIcon;
			private _isUncon = _x getVariable ["xr_pluncon", false];
			private _isMedic = _x getUnitTrait "medic";
			private _isSquad = group _x == group player;
			private _inVeh = !isNull objectParent _x;

			private _leftTxt = name _x;
			if (_isUncon) then {
				_leftTxt = _leftTxt + "  [UNCON]";
			} else {
				if (_isMedic) then {
					_leftTxt = _leftTxt + "  [MED]";
				};
			};

			private _distTxt = if (_dist >= 1000) then {
				format ["%1 km", (_dist / 1000) toFixed 1]
			} else {
				format ["%1 m", round _dist]
			};

			private _leftCol = if (_isUncon) then {
				[1.0, 0.52, 0.36, 0.95]
			} else {
				if (_isSquad) then {
					[0.38, 0.94, 0.54, 1]
				} else {
					if (_isMedic) then {
						[0.98, 0.84, 0.45, 1]
					} else {
						[0.92, 0.95, 0.98, 0.92]
					}
				}
			};

			private _rightCol = if (_isUncon) then {
				[1.0, 0.50, 0.36, 0.90]
			} else {
				if (_dist < 150) then {
					[0.38, 0.95, 0.55, 1]
				} else {
					if (_dist < 500) then {
						[0.48, 0.84, 0.98, 0.95]
					} else {
						[0.64, 0.72, 0.80, 0.85]
					}
				}
			};

			private _vehStr = if (_inVeh) then {format [" (%1)", getText (configOf (vehicle _x) >> "displayName")]} else {""};
			private _tip = format ["%1 | %2%3 | %4", name _x, groupId (group _x), _vehStr, _distTxt];

			_helperls pushBack [_dist, _leftTxt, getPlayerUID _x, _pic, _leftCol, _distTxt, _rightCol, _tip];
		} forEach (d_allplayers select {_x != player});
	} else {
		private _sfm = markerPos "xr_playerparkmarker";
		{
			private _distup = (vehicle _x) distance2D _sfm;
			if (_distup > 100) then {
				private _pic = [_x] call _fnc_getIcon;
				private _isSquad = group _x == group player;
				private _leftCol = [[0.92, 0.95, 0.98, 0.92], [0.38, 0.94, 0.54, 1]] select _isSquad;
				private _vehStr = if (!isNull objectParent _x) then {format [" (%1)", getText (configOf (vehicle _x) >> "displayName")]} else {""};
				private _tip = format ["%1 | %2%3", name _x, groupId (group _x), _vehStr];
				_helperls pushBack [_distup, name _x, getPlayerUID _x, _pic, _leftCol, groupId (group _x), [0.64, 0.72, 0.80, 0.85], _tip];
			};
		} forEach (d_allplayers select {_x != player});
	};
	xr_x_updatelb = true;
	private _curDisp = uiNamespace getVariable ["xr_SpectDlg", displayNull];
	private _panelOpen = !isNull _curDisp && {ctrlShown (_curDisp displayCtrl 1001)};
	xr_spect_timer = time + ([10, 3] select _panelOpen);
};

if (xr_x_updatelb && {!isNil {uiNamespace getVariable "xr_SpectDlg"}}) then {
	//__TRACE_1("","xr_x_updatelb")
	xr_x_updatelb = false;
	private _spectD = uiNamespace getVariable "xr_SpectDlg";
	private _lbctr = _spectD displayCtrl 1000;
	lbClear _lbctr;
	{
		private _idx = _lbctr lbAdd (_x # 1);
		_lbctr lbSetData [_idx, _x # 2];
		_lbctr lbSetValue [_idx, _x # 0];
		_lbctr lbSetPicture [_idx, _x # 3];
		_lbctr lbSetColor [_idx, _x # 4];
		_lbctr lbSetPictureColor [_idx, _x # 4];
		_lbctr lbSetPictureColorSelected [_idx, _x # 4];
		_lbctr lbSetTextRight [_idx, _x # 5];
		_lbctr lbSetColorRight [_idx, _x # 6];
		_lbctr lbSetTooltip [_idx, _x # 7];
	} forEach _helperls;
	(_spectD displayCtrl 1008) ctrlSetText str (count _helperls);
	//__TRACE_1("","_helperls")
	private _setidx = -1;
	if (_helperls isNotEqualTo []) then {
		lbSortByValue _lbctr;
		_setidx = 0;
		private _spectcamtargetstr = xr_spectcamtargetstr;
		for "_i" from 0 to (lbSize _lbctr) -1 do {
			if (_spectcamtargetstr == _lbctr lbData _i) exitWith {
				_setidx = _i;
			};
		};
	};
	//__TRACE_1("","_setidx")
	if (_setidx != -1) then {_lbctr lbSetCurSel _setidx};
};
_helperls = nil;

if (!isNull xr_cur_world_obj && {xr_MouseButtons # 0 && {xr_cur_world_obj != xr_spectcamtarget}}) then {
	private _lbctr = (uiNamespace getVariable "xr_SpectDlg") displayCtrl 1000;
	private _str = getPlayerUID xr_cur_world_obj;
	for "_i" from 0 to (lbSize _lbctr) - 1 do {
		if (_str == _lbctr lbData _i) exitWith {
			[_lbctr, _i] call xr_fnc_targetsslbchange;
		};
	};
};

// user pressed ESC
private _spectdisp = uiNamespace getVariable "xr_SpectDlg";
if ((isNil "_spectdisp" || {!ctrlShown (_spectdisp displayCtrl 1002)}) && {!xr_stopspect && {player getVariable "xr_pluncon"}}) then {
	//__TRACE("ctrl not shown anymore, black out")
	"xr_revtxt" cutText ["","BLACK OUT", 1];
	//__TRACE("creating new dialog")
	createDialog "xr_SpectDlg";
	private _disp = uiNamespace getVariable "xr_SpectDlg";
	{__dspctrl(_x) ctrlShow false} forEach [1001, 3000, 900, 11003, 11004];
	if (!xr_x_withresp) then {
		{__dspctrl(_x) ctrlShow false} forEach [1020, 1021, 1005, 1006, 1025, 1026, 1027, 1028];
	} else {
		xr_u_ott = -1;
		if (xr_respawn_available) then {
			__spectdlg1006e ctrlSetText xr_x_loc_922;
			__spectdlg1006e ctrlSetTextColor [0.32, 0.96, 0.50, 1];
			__spectdlg1006e ctrlCommit 0;
		};
	};
	if (!xr_pl_no_lifes) then {
		xr_spectcamtarget = player;
		xr_spectcamtargetstr = getPlayerUID player;
		xr_spectcam cameraEffect ["INTERNAL", "Back"];
		xr_spectcam camCommit 0;
		cameraEffectEnableHUD true;
		__dspctrl(1010) ctrlSetText xr_name_player;
		call xr_fnc_nearplayercheckui;
	} else {
		{__dspctrl(_x) ctrlShow false} forEach [9994, 9995, 9996, 9997, 9998, 9999];
		private _sfm = markerPos "xr_playerparkmarker";
		private _visobj = objNull;
		d_allplayers findIf {
			private _ret = _x != player && {_x distance2D _sfm > 100};
			if (_ret) then {
				_visobj = _x;
			};
			_ret
		};
		if (isNull _visobj) then {_visobj = player};
		private _nposvis = ASLToAGL (visiblePositionASL (vehicle _visobj));
		private _campos = [(_nposvis # 0) - 1 + random 2, (_nposvis # 1) - 1 + random 2, 2];
		xr_spectcam = "camera" camCreate _campos;
		xr_spectcamtarget = _visobj;
		xr_spectcamtargetstr = getPlayerUID _visobj;
		xr_spectcam cameraEffect ["INTERNAL", "Back"];
		xr_spectcam camCommit 0;
		cameraEffectEnableHUD true;
		__dspctrl(1010) ctrlSetText (name _visobj);
	};
	xr_spect_timer = -1;
	//__TRACE("ctrl not shown anymore, black in")
	"xr_revtxt" cutText ["","BLACK IN", 1];
};
if (isNull xr_spectcamtarget) then { // player disconnect !?!
	//private _nposvis = ASLToAGL (visiblePositionASL (vehicle player));
	//private _campos = [(_nposvis # 0) - 1 + random 2, (_nposvis # 1) - 1 + random 2, 2];
	xr_spectcamtarget = player;
	xr_spectcamtargetstr = getPlayerUID player;
	xr_spectcam cameraEffect ["INTERNAL", "Back"];
	xr_spectcam camCommit 0;
	cameraEffectEnableHUD true;
	__dspctrl(1010) ctrlSetText xr_name_player;
};

private _bb = boundingBoxreal vehicle xr_spectcamtarget;
private _l = ((_bb # 1) # 1) - ((_bb # 0) # 1);
#define __hstr 0.15
if (isNil "xr_hhx") then {xr_hhx = 2};
xr_hhx = ((((_bb # 1) # 2) - ((_bb # 0) # 2)) * __hstr) + (xr_hhx * (1 - __hstr));

private _vpmtw = ASLToAGL (visiblePositionASL (vehicle xr_spectcamtarget));
xr_spectcam camSetTarget (_vpmtw vectorAdd [0, 0, xr_hhx * 0.6]);
xr_spectcam camSetFov xr_szoom;

private _lsdist = _l * (0.3 max xr_sdistance);
private _d = -_lsdist;
private _co = cos xr_fangleY;
xr_spectcam camSetRelPos [(sin xr_fangle * _d) * _co, (cos xr_fangle * _d) * _co, sin xr_fangleY * _lsdist];
xr_spectcam camCommit 0;
cameraEffectEnableHUD true;
//__TRACE("end one frame")