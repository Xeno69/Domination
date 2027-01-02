// by Xeno (enhanced tactical 3D indicators)
//#define __DEBUG__
#include "..\x_setup.sqf"

private _pos_cam = positionCameraToWorld [0,0,0];

private ["_distp", "_col", "_ico", "_tex", "_txt", "_obj", "_box", "_alpha", "_icoSize", "_txtSize", "_drawPos"];
private _with_3Di = d_with_3Dicon;
private _d3d_locs4a = d_d3d_locs4a;
private _d_3draw_ar = d_3draw_ar;
private _streamOk = (d_force_isstreamfriendlyui != 1 && {!isStreamFriendlyUIEnabled});
if (isNil "d_marker_icon_cache") then {d_marker_icon_cache = createHashMap};
private _iconCache = d_marker_icon_cache;

// 1. Service Points, Flags & Base Facilities
private _iaar = [_pos_cam, 250, 250, 0, false];
{
	_obj = _x # 0;
	_distp = _pos_cam distance _obj;
	_alpha = linearConversion [140, 250, _distp, 1.0, 0.70, true];
	_icoSize = linearConversion [20, 250, _distp, 1.05, 0.82, true];
	_txtSize = linearConversion [20, 250, _distp, 0.040, 0.033, true];
	_tex = ["#(argb,8,8,3)color(0,0,0,0)", _obj getVariable "d_tex"] select (_with_3Di == 1);
	_drawPos = ASLToAGL ((getPosASL _obj) vectorAdd [0, 0, (_x # 2) + (_distp * 0.042)]);
	if (_x # 4 == 0) then {
		drawIcon3D [_tex, [0.20, 0.74, 1.0, _alpha], _drawPos, _icoSize, _icoSize, 0, _x # 1, 1, _txtSize, "RobotoCondensedBold"];
	} else {
		private _remSec = round ((_obj getVariable ["d_curreptime", -1]) - serverTime) max 0;
		drawIcon3D [_tex, [1.0, 0.80, 0.08, _alpha], _drawPos, _icoSize, _icoSize, 0, format [_d3d_locs4a, _remSec], 1, _txtSize, "RobotoCondensedBold"];
	};
} forEach (_d_3draw_ar select {alive (_x # 0) && {(_x # 0) inArea _iaar && {((crew (_x # 0)) findIf {alive _x && {isPlayer _x}}) == -1}}});

// 2. Ammo Boxes
private _d_all_p_a_boxes = d_all_p_a_boxes;
_iaar = [_pos_cam, 80, 80, 0, false];
if (_with_3Di == 1 && {_streamOk}) then {
	{
		_box = _x # 0;
		_distp = _pos_cam distance _box;
		_alpha = linearConversion [50, 80, _distp, 1.0, 0.75, true];
		_icoSize = linearConversion [10, 80, _distp, 1.0, 0.82, true];
		_txtSize = linearConversion [10, 80, _distp, 0.039, 0.033, true];
		private _rawCol = _x # 1;
		_col = [_rawCol # 0, _rawCol # 1, _rawCol # 2, _alpha];
		private _percVal = _box getVariable "d_abox_perc";
		_txt = if (!isNil "_percVal") then {
			if (_percVal <= 25) then {_col = [1.0, 0.50, 0.10, _alpha]};
			format ["%1 (%2%3)", _x # 2, round _percVal, "%"]
		} else {
			_x # 2
		};
		_drawPos = ASLToAGL ((getPosASL _box) vectorAdd [0, 0, 1.4 + (_distp * 0.035)]);
		drawIcon3D ["a3\ui_f\data\IGUI\Cfg\Actions\reammo_ca.paa", _col, _drawPos, _icoSize, _icoSize, 0, _txt, 1, _txtSize, "RobotoCondensedBold"];
	} forEach (_d_all_p_a_boxes select {!isNull (_x # 0) && {(_x # 0) inArea _iaar}});
};

// 3. AI Recruitment Points
if (d_with_ai) then {
	private _d3d_locsaire = d_d3d_locsaire;
	private _d_allai_recruit_objs = d_allai_recruit_objs;
	_iaar = [_pos_cam, 150, 150, 0, false];
	{
		_distp = _pos_cam distance _x;
		_alpha = linearConversion [90, 150, _distp, 1.0, 0.72, true];
		_icoSize = linearConversion [15, 150, _distp, 1.0, 0.82, true];
		_txtSize = linearConversion [15, 150, _distp, 0.040, 0.033, true];
		_drawPos = ASLToAGL ((visiblePositionASL _x) vectorAdd [0, 0, 2.8 + (_distp * 0.04)]);
		drawIcon3D ["\A3\ui_f\data\IGUI\Cfg\SimpleTasks\types\meet_ca.paa", [1.0, 0.82, 0.10, _alpha], _drawPos, _icoSize, _icoSize, 0, _d3d_locsaire, 1, _txtSize, "RobotoCondensedBold"];
	} forEach (_d_allai_recruit_objs select {alive _x && {_x inArea _iaar}});
};

// 4. Mobile Headquarters (MHQs) - single crisp non-overlapping label
private _d_mhq_3ddraw = d_mhq_3ddraw;
_iaar = [_pos_cam, 200, 200, 0, false];
{
	_distp = _pos_cam distance _x;
	_alpha = linearConversion [120, 200, _distp, 1.0, 0.72, true];
	_icoSize = linearConversion [15, 200, _distp, 1.05, 0.84, true];
	_txtSize = linearConversion [15, 200, _distp, 0.041, 0.034, true];
	private _isDepl = _x getVariable ["d_MHQ_Deployed", false];
	_col = [[0.18, 0.74, 1.0, _alpha], [0.18, 0.96, 0.36, _alpha]] select _isDepl;
	_ico = if (_x isKindOf "Air") then {
		"\A3\ui_f\data\IGUI\Cfg\SimpleTasks\types\heli_ca.paa"
	} else {
		if (_x isKindOf "Ship") then {
			"\A3\ui_f\data\IGUI\Cfg\SimpleTasks\types\boat_ca.paa"
		} else {
			"\A3\ui_f\data\IGUI\Cfg\SimpleTasks\types\truck_ca.paa"
		}
	};
	_drawPos = ASLToAGL ((visiblePositionASL _x) vectorAdd [0, 0, 4.4 + (_distp * 0.04)]);
	private _mhqName = _x getVariable ["d_mhq_txt", "MHQ"];
	private _mhqLbl = if (_isDepl) then {
		format ["%1 [DEPLOYED] (%2m)", _mhqName, round _distp]
	} else {
		format ["%1 (%2m)", _mhqName, round _distp]
	};
	drawIcon3D [_ico, _col, _drawPos, _icoSize, _icoSize, 0, _mhqLbl, 1, _txtSize, "RobotoCondensedBold"];
} forEach (_d_mhq_3ddraw select {alive _x && {_x inArea _iaar && {((crew _x) findIf {alive _x && {isPlayer _x}}) == -1}}});

// 5. Main Target Camps
if (d_cur_tgt_pos isNotEqualTo [] && {d_currentcamps isNotEqualTo []}) then {
	if (_pos_cam distance2D d_cur_tgt_pos < 1500) then {
		private _own_sides = d_own_sides;
		private _d_dr3dca_hash = d_dr3dca_hash;
		private _d_currentcamps = d_currentcamps;
		private _campPulse = 0.88 + 0.12 * sin (diag_tickTime * 320);
		{
			if (_x inArea _iaar) then {
				_distp = _pos_cam distance _x;
				_alpha = linearConversion [110, 200, _distp, 1.0, 0.70, true];
				_icoSize = linearConversion [15, 200, _distp, 1.15, 0.84, true];
				_txtSize = linearConversion [15, 200, _distp, 0.040, 0.033, true];
				private _campLbl = format ["Camp %1", _forEachIndex + 1];
				_ico = if !((_x getVariable "d_SIDE") in _own_sides) then {
					private _capTime = (_x getVariable "d_CAPTIME") max 1;
					private _curCap = _x getVariable "d_CURCAPTIME";
					private _lin = (floor (linearConversion [0, _capTime, _curCap, 0, 24])) min 24 max 0;
					private _pct = round ((_curCap / _capTime) * 100) min 100 max 0;
					if (_x getVariable "d_STALL") then {
						_col = [1.0, 0.82, 0.08, _alpha * _campPulse];
						_icoSize = _icoSize * (0.95 + 0.08 * _campPulse);
						if (_pct > 0) then {_campLbl = format ["%1 (%2%3)", _campLbl, _pct, "%"]};
					} else {
						private _t = _lin / 24;
						_col = [1.0 - (_t * 0.80), 0.18 + (_t * 0.78), 0.15 + (_t * 0.22), _alpha];
						if (_pct > 0) then {_campLbl = format ["%1 (%2%3)", _campLbl, _pct, "%"]};
					};
					_d_dr3dca_hash get _lin
				} else {
					_col = [0.18, 0.96, 0.36, _alpha];
					"\A3\Ui_f\data\IGUI\Cfg\HoldActions\progress\progress_24_ca.paa"
				};
				if (d_force_isstreamfriendlyui != 1) then {
					_drawPos = ASLToAGL ((visiblePositionASL _x) vectorAdd [0, 0, 7.0 + (_distp * 0.04)]);
					drawIcon3D [_ico, _col, _drawPos, _icoSize, _icoSize, 0, _campLbl, 1, _txtSize, "RobotoCondensedBold"];
				};
			};
		} forEach _d_currentcamps;
	};
};

// 6. Near User Map Markers in 3D
private _col_s = d_color_hash;
if (d_showallnearusermarkers) then {
	private "_pos";
	private _d_allnearusermarkers = d_allnearusermarkers;
	_iaar = [_pos_cam, 1000, 1000, 0, false];
	{
		_pos = markerPos _x;
		_pos set [2, 10];
		if (_pos inArea _iaar) then {
			_distp = _pos_cam distance _pos;
			_alpha = linearConversion [450, 1000, _distp, 1.0, 0.65, true];
			_icoSize = linearConversion [50, 1000, _distp, 1.10, 0.78, true];
			_txtSize = linearConversion [50, 1000, _distp, 0.048, 0.034, true];
			private _rawCol = _col_s get (getMarkerColor _x);
			if (isNil "_rawCol" || {_rawCol isEqualTo []}) then {
				_col = [1.0, 1.0, 1.0, _alpha];
			} else {
				_col = [_rawCol # 0, _rawCol # 1, _rawCol # 2, _alpha];
			};
			private _mType = markerType _x;
			_ico = _iconCache get _mType;
			if (isNil "_ico") then {
				_ico = getText (configfile >> "CfgMarkers" >> _mType >> "icon");
				_iconCache set [_mType, _ico];
			};
			private _mTxt = markerText _x;
			_txt = if (_mTxt isEqualTo "") then {format ["%1m", round _distp]} else {format ["%1 (%2m)", _mTxt, round _distp]};
			drawLine3D [_pos vectorAdd [0, 0, -10], _pos vectorAdd [0, 0, -0.8], [_col # 0, _col # 1, _col # 2, _alpha * 0.75], 3];
			drawIcon3D [_ico, _col, _pos, _icoSize, _icoSize, 0, _txt, 1, _txtSize, "RobotoCondensedBold"];
		};
	} forEach (_d_allnearusermarkers # currentChannel);
};

// 7. Group Rally Point
private _rp_pos = (group player) getVariable "d_rally_point_pos";
if (!isNil "_rp_pos" && {_streamOk}) then {
	private _rp_dist = _pos_cam distance2D _rp_pos;
	if (_rp_dist < 200) then {
		private _rp_alpha = linearConversion [120, 200, _rp_dist, 0.58, 0.0, true];
		private _rp_ico = linearConversion [20, 200, _rp_dist, 0.95, 0.72, true];
		private _rp_txt = linearConversion [20, 200, _rp_dist, 0.036, 0.030, true];
		private _rp_agl = [_rp_pos # 0, _rp_pos # 1, 4.0 + (_rp_dist * 0.012)];
		drawLine3D [[_rp_pos # 0, _rp_pos # 1, 0.2], _rp_agl vectorAdd [0, 0, -0.6], [1.0, 0.82, 0.10, _rp_alpha * 0.45], 2];
		drawIcon3D ["\A3\ui_f\data\IGUI\Cfg\SimpleTasks\types\meet_ca.paa", [1.0, 0.82, 0.10, _rp_alpha], _rp_agl, _rp_ico, _rp_ico, 0, format ["%1 (%2m)", localize "STR_DOM_MISSIONSTRING_2117", round _rp_dist], 1, _rp_txt, "RobotoCondensedBold"];
	};
};

// 8. ATC Flight Radar 3D Orders (Pilots)
private _pVeh = vehicle player;
if (
	alive player
	&& {!(missionNamespace getVariable ["d_atc_optout", false])
	&& {!(player getVariable ["xr_pluncon", false])
	&& {!(player getVariable ["ace_isunconscious", false])
	&& {_pVeh != player
	&& {alive _pVeh
	&& {_pVeh isKindOf "Air"
	&& {_streamOk}}}}}}}
) then {
	private _atcOrd = _pVeh getVariable ["d_atc_order", []];
	if (_atcOrd isNotEqualTo []) then {
		_atcOrd params ["_ot", "_osub", "_tPos", "_tObj"];
		private _dPos = [];
		private _isObjTarget = false;
		if (!isNull _tObj && {alive _tObj}) then {
			_dPos = getPosATLVisual _tObj;
			_isObjTarget = true;
			if (!(_tObj isKindOf "Air") && {markerPos "d_atc_order_marker" isNotEqualTo [0, 0, 0] && {(markerPos "d_atc_order_marker") distance2D _dPos > 25}}) then {
				"d_atc_order_marker" setMarkerPosLocal _dPos;
			};
		} else {
			if (_tPos isNotEqualTo []) then {
				_dPos = _tPos;
			} else {
				if (markerPos "d_atc_order_marker" isNotEqualTo [0, 0, 0]) then {
					deleteMarkerLocal "d_atc_order_marker";
				};
			};
		};
		if (_dPos isNotEqualTo [] && {_ot in ["TARGET", "LANDING", "HOLD"]}) then {
			private _distM = _pos_cam distance _dPos;
			private _distTxt = if (_distM >= 1000) then {format ["%1km", (_distM / 1000) toFixed 1]} else {format ["%1m", round _distM]};
			private _brg = round (_pVeh getDir _dPos);
			private _brgStr = format ["%1%2%3", ["", "0"] select (_brg < 100), ["", "0"] select (_brg < 10), _brg];
			private _lbl = switch (_ot) do {
				case "LANDING": {
					(_osub splitString "|") params [["_rwy", "LND"]];
					format ["ATC LND %1 | %2 | %3°", _rwy, _distTxt, _brgStr]
				};
				case "HOLD": {
					format ["ATC HOLD %1 | %2 | %3°", _osub, _distTxt, _brgStr]
				};
				default {
					if (_isObjTarget && {_tObj isKindOf "Air"}) then {
						private _altDiff = round (((getPosASLVisual _tObj) # 2) - ((getPosASLVisual _pVeh) # 2));
						private _altStr = if (_altDiff >= 0) then {format ["+%1m", _altDiff]} else {format ["%1m", _altDiff]};
						format ["ATC %1 (%2) | %3 | %4° | %5", _osub, getText (configOf _tObj >> "displayName"), _distTxt, _brgStr, _altStr]
					} else {
						if (_isObjTarget) then {
							format ["ATC %1 (%2) | %3 | %4°", _osub, getText (configOf _tObj >> "displayName"), _distTxt, _brgStr]
						} else {
							format ["ATC %1 | %2 | %3°", _osub, _distTxt, _brgStr]
						};
					};
				};
			};
			_ico = switch (_ot) do {
				case "LANDING": {"\A3\ui_f\data\map\markers\military\end_CA.paa"};
				case "HOLD": {"\A3\ui_f\data\map\markers\military\circle_CA.paa"};
				default {"\A3\ui_f\data\map\markers\military\destroy_CA.paa"};
			};
			private _col3d = switch (_ot) do {
				case "LANDING": {[0.36, 0.96, 1.0, 1.0]};
				case "HOLD": {[1.0, 0.84, 0.28, 0.95]};
				default {if (_isObjTarget) then {[1.0, 0.28, 0.24, 1.0]} else {[1.0, 0.78, 0.22, 1.0]}};
			};
			private _atcPulse = if (_ot == "TARGET") then {0.94 + 0.12 * sin (diag_tickTime * 340)} else {1.0};
			_icoSize = (linearConversion [100, 5000, _distM, 1.14, 0.86, true]) * _atcPulse;
			_drawPos = if (_isObjTarget) then {
				_dPos vectorAdd [0, 0, [4, 7] select (_tObj isKindOf "Air")]
			} else {
				if (_ot == "HOLD") then {
					[_dPos # 0, _dPos # 1, ((_dPos # 2) max 40) + 6]
				} else {
					[_dPos # 0, _dPos # 1, 8 + (_distM * 0.008)]
				};
			};
			if (!_isObjTarget && {_ot != "HOLD" && {_distM < 3500}}) then {
				drawLine3D [[_dPos # 0, _dPos # 1, 0.3], _drawPos vectorAdd [0, 0, -1.0], [_col3d # 0, _col3d # 1, _col3d # 2, 0.72], 3];
			};
			drawIcon3D [_ico, _col3d, _drawPos, _icoSize, _icoSize, 0, _lbl, 1, 0.039, "RobotoCondensedBold"];
		};
	};
} else {
	if (markerPos "d_atc_order_marker" isNotEqualTo [0, 0, 0]) then {
		deleteMarkerLocal "d_atc_order_marker";
	};
};

// 9. Parajump Beacon Flag
#ifndef __TT__
if (!isNull d_near_player_flag && {_streamOk}) then {
	private _beamBoost = linearConversion [0, 1, sunOrMoon, 80, 1100, true];
	drawLaser [
		d_near_player_flag_pos,
		[0, 0, 1],
		[_beamBoost, _beamBoost * 0.84, _beamBoost * 0.24],
		[],
		10,
		28,
		220,
		false
	];
	private _fdist = d_near_player_flag_pos2 distance2D player;
	if (_fdist < 500) then {
		private _rawCol = _col_s get (getMarkerColor d_near_player_flag_marker);
		_alpha = linearConversion [250, 500, _fdist, 1.0, 0.65, true];
		if (isNil "_rawCol" || {_rawCol isEqualType 1 || {_rawCol isEqualTo []}}) then {
			_col = [0.46, 0.90, 1.0, _alpha];
		} else {
			_col = [_rawCol # 0, _rawCol # 1, _rawCol # 2, _alpha];
		};
		private _fmType = markerType d_near_player_flag_marker;
		_ico = _iconCache get _fmType;
		if (isNil "_ico") then {
			_ico = getText (configfile >> "CfgMarkers" >> _fmType >> "icon");
			_iconCache set [_fmType, _ico];
		};
		_icoSize = linearConversion [20, 500, _fdist, 1.10, 0.85, true];
		_txtSize = linearConversion [20, 500, _fdist, 0.043, 0.036, true];
		drawIcon3D [_ico, _col, d_near_player_flag_pos2, _icoSize, _icoSize, 0, format ["Parajump (%1m)", round _fdist], 1, _txtSize, "RobotoCondensedBold"];
	};
};
#endif
