// by Xeno (enhanced tactical 3D revive indicator)
//#define __DEBUG__
//#include "..\x_macros.sqf"

if (alive player && {xr_uncon_units isNotEqualTo []}) then {
	private _cam2world = positionCameraToWorld [0,0,0];
	private _hasStale = false;
	private _pulse = 0.88 + 0.14 * sin (diag_tickTime * 360);
	private ["_dist", "_uname", "_alpha", "_icoSize", "_txtSize", "_col", "_pos", "_subTxt", "_subOff"];
	{
		if (isNull _x || {!alive _x || {!(_x getVariable ["xr_pluncon", false])}}) then {
			_hasStale = true;
		} else {
			if (_cam2world distance2D _x < 400) then {
				_dist = _cam2world distance _x;
				_uname = _x getVariable "d_uname_short";
				if (isNil "_uname") then {
					_uname = name _x;
					_x setVariable ["d_uname_short", _uname];
				};
				_alpha = linearConversion [200, 400, _dist, 1.0, 0.72, true];
				_icoSize = (linearConversion [15, 400, _dist, 1.12, 0.85, true]) * _pulse;
				_txtSize = linearConversion [15, 400, _dist, 0.041, 0.034, true];
				private _carrier = attachedTo _x;
				private _isMoving = (_x getVariable ["xr_dragged", false]) || {!isNull _carrier && {_carrier isKindOf "Man"}};
				_col = if (_isMoving) then {
					[1.0, 0.80, 0.08, _alpha]
				} else {
					[1.0, 0.18, 0.16, _alpha]
				};
				private _hSel = _x selectionPosition "pilot";
				if (_hSel isEqualTo [0, 0, 0]) then {_hSel = _x selectionPosition "head"};
				_pos = (_x modelToWorldVisual _hSel) vectorAdd [0, 0, 0.78 + (_dist * 0.038)];
				_subTxt = if (_isMoving) then {
					format ["%1 [MOVING] (%2m)", _uname, round _dist]
				} else {
					format ["%1 [SOS] (%2m)", _uname, round _dist]
				};
				drawIcon3D ["\A3\Ui_f\data\IGUI\Cfg\HoldActions\holdAction_revive_ca.paa", _col, _pos, _icoSize, _icoSize, 0, _subTxt, 1, _txtSize, "RobotoCondensedBold"];
			};
		};
	} forEach xr_uncon_units;
	if (_hasStale) then {
		xr_uncon_units = xr_uncon_units select {!isNull _x && {alive _x && {_x getVariable ["xr_pluncon", false]}}};
	};
};