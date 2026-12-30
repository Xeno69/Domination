// by Xeno (enhanced tactical 3D ACE revive indicator)
#include "..\x_setup.sqf"

if (alive player && {!(player getVariable ["ace_isunconscious", false])}) then {
	private _cam2world = positionCameraToWorld [0,0,0];
	private _pulse = 0.88 + 0.14 * sin (diag_tickTime * 360);
	private ["_dist", "_uname", "_alpha", "_icoSize", "_txtSize", "_pos", "_subOff"];
	{
		_dist = _cam2world distance _x;
		if (_dist < 400) then {
			_uname = _x getVariable "d_uname_short";
			if (isNil "_uname") then {
				_uname = name _x;
				_x setVariable ["d_uname_short", _uname];
			};
			_alpha = linearConversion [200, 400, _dist, 1.0, 0.72, true];
			_icoSize = (linearConversion [15, 400, _dist, 1.12, 0.85, true]) * _pulse;
			_txtSize = linearConversion [15, 400, _dist, 0.041, 0.034, true];
			private _carrier = attachedTo _x;
			private _isMoving = (!isNull _carrier && {_carrier isKindOf "Man"})
				|| {_x getVariable ["ace_dragging_isCarried", false]
				|| {_x getVariable ["ace_dragging_isDragged", false]
				|| {!isNull (_x getVariable ["ace_dragging_carrier", objNull])
				|| {!isNull (_x getVariable ["ace_dragging_dragger", objNull])}}}};
			private _col = if (_isMoving) then {
				[1.0, 0.80, 0.08, _alpha]
			} else {
				[1.0, 0.18, 0.16, _alpha]
			};
			private _hSel = _x selectionPosition "pilot";
			if (_hSel isEqualTo [0, 0, 0]) then {_hSel = _x selectionPosition "head"};
			_pos = (_x modelToWorldVisual _hSel) vectorAdd [0, 0, 0.78 + (_dist * 0.038)];
			private _lbl = if (_isMoving) then {
				format ["%1 [MOVING] (%2m)", _uname, round _dist]
			} else {
				format ["%1 [SOS] (%2m)", _uname, round _dist]
			};
			drawIcon3D ["\A3\Ui_f\data\IGUI\Cfg\HoldActions\holdAction_revive_ca.paa", _col, _pos, _icoSize, _icoSize, 0, _lbl, 1, _txtSize, "RobotoCondensedBold"];
		};
	} forEach (d_allplayers select {alive _x && {!(_x isKindOf "VirtualMan_F") && {_x getVariable ["ace_isunconscious", false]}}});
};
