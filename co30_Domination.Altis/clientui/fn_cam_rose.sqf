// by Xeno
// Rotating tactical compass rose for Revive Spectating & SatView
// Uses true 360-degree rotating vector glyphs for N/E/S/W (since Arma 3 ctrlSetAngle does not rotate RscText)
//#include "..\x_setup.sqf"

"d_cam_rose" cutRsc ["d_cam_rose", "PLAIN", 0.15, false];

disableSerialization;

// Vector glyph strokes in local letter coords: lx left->right, ly -0.5 (top/outward) -> +0.5 (bottom/inward)
private _glyphDefs = [
	// N (0 deg) - cyan-white highlight
	[0, [0.48, 0.90, 1.0, 0.95], [
		[[-0.45,  0.50], [-0.45, -0.50]],
		[[-0.45, -0.50], [ 0.45,  0.50]],
		[[ 0.45,  0.50], [ 0.45, -0.50]]
	]],
	// E (90 deg)
	[90, [1, 1, 1, 0.88], [
		[[-0.42, -0.50], [-0.42,  0.50]],
		[[-0.42, -0.50], [ 0.42, -0.50]],
		[[-0.42,  0.00], [ 0.30,  0.00]],
		[[-0.42,  0.50], [ 0.42,  0.50]]
	]],
	// S (180 deg)
	[180, [1, 1, 1, 0.88], [
		[[ 0.42, -0.50], [-0.42, -0.50]],
		[[-0.42, -0.50], [-0.42,  0.00]],
		[[-0.42,  0.00], [ 0.42,  0.00]],
		[[ 0.42,  0.00], [ 0.42,  0.50]],
		[[ 0.42,  0.50], [-0.42,  0.50]]
	]],
	// W (270 deg)
	[270, [1, 1, 1, 0.88], [
		[[-0.58, -0.50], [-0.30,  0.50]],
		[[-0.30,  0.50], [ 0.00, -0.15]],
		[[ 0.00, -0.15], [ 0.30,  0.50]],
		[[ 0.30,  0.50], [ 0.58, -0.50]]
	]]
];

private _fnc_buildRose = {
	params ["_disp"];
	private _ringCtrl = _disp displayCtrl 64430;
	private _axisCtrls = [
		[_disp displayCtrl 64436, 0],
		[_disp displayCtrl 64437, 90],
		[_disp displayCtrl 64438, 180],
		[_disp displayCtrl 64439, 270]
	];
	// Build shadowed double-stroke vector line controls for crisp, truly rotating N/E/S/W glyphs
	private _glyphCtrls = [];
	{
		_x params ["_deg", "_col", "_segs"];
		private _segCtrls = [];
		{
			private _cShad = _disp ctrlCreate ["D_TeamHudLine", -1];
			_cShad ctrlSetTextColor [0, 0, 0, 0.65];
			private _cMain1 = _disp ctrlCreate ["D_TeamHudLine", -1];
			_cMain1 ctrlSetTextColor _col;
			private _cMain2 = _disp ctrlCreate ["D_TeamHudLine", -1];
			_cMain2 ctrlSetTextColor _col;
			_segCtrls pushBack [_cShad, _cMain1, _cMain2, _x # 0, _x # 1];
		} forEach _segs;
		_glyphCtrls pushBack [_deg, _segCtrls];
	} forEach _glyphDefs;
	[_ringCtrl, _axisCtrls, _glyphCtrls]
};

private _disp = uiNamespace getVariable ["d_cam_rose", displayNull];
if (isNull _disp) exitWith {};

([_disp] call _fnc_buildRose) params ["_ringCtrl", "_axisCtrls", "_glyphCtrls"];

private _lastGeom = [];
private _cx = 0;
private _cy = 0;
private _rx = 0;
private _ry = 0;
private _aspect = 1;

while {!isNil "d_do_end_rose"} do {
	if (isNull _disp) then {
		"d_cam_rose" cutRsc ["d_cam_rose", "PLAIN", 0, false];
		_disp = uiNamespace getVariable ["d_cam_rose", displayNull];
		if (isNull _disp) then {sleep 0.1; continue};
		([_disp] call _fnc_buildRose) params ["_rc", "_ac", "_gc"];
		_ringCtrl = _rc;
		_axisCtrls = _ac;
		_glyphCtrls = _gc;
		_lastGeom = [];
	};

	private _inSpect = !isNull (uiNamespace getVariable ["xr_SpectDlg", displayNull]);
	private _geom = [safeZoneX, safeZoneY, safeZoneW, safeZoneH, pixelW, pixelH, _inSpect];
	if (_geom isNotEqualTo _lastGeom) then {
		_lastGeom = _geom;
		_aspect = pixelW / pixelH;
		_ry = 0.038 * safeZoneH;
		_rx = _ry * _aspect;
		_cx = safeZoneX + safeZoneW - (_rx * 1.35) - 0.028;
		// Always clears the bottom-right spectator help panel (starts at SafeZoneH - 0.184) at any UI scale
		_cy = if (_inSpect) then {
			safeZoneY + safeZoneH - 0.184 - (_ry * 1.45) - 0.020
		} else {
			safeZoneY + safeZoneH - (_ry * 1.45) - 0.045
		};

		_ringCtrl ctrlSetPosition [_cx - _rx, _cy - _ry, _rx * 2, _ry * 2];
		_ringCtrl ctrlCommit 0;
	};

	if (!isNil "d_cam_rose_target_obj" && {!isNull d_cam_rose_target_obj}) then {
		private _dir = getDirVisual d_cam_rose_target_obj;
		private _axisRx = _rx * 0.72;
		private _axisRy = _ry * 0.72;
		private _lblRx = _rx * 1.02;
		private _lblRy = _ry * 1.02;
		private _glyphH = 0.0135 * safeZoneH;
		private _pw = pixelW;
		private _ph = pixelH;

		{
			_x params ["_aCtrl", "_deg"];
			private _cAng = _deg - _dir;
			_aCtrl ctrlSetPosition [_cx, _cy, (sin _cAng) * _axisRx, -(cos _cAng) * _axisRy];
			_aCtrl ctrlCommit 0;
		} forEach _axisCtrls;

		{
			_x params ["_deg", "_segCtrls"];
			private _cAng = _deg - _dir;
			private _sA = sin _cAng;
			private _cA = cos _cAng;
			private _px = _cx + _sA * _lblRx;
			private _py = _cy - _cA * _lblRy;

			{
				_x params ["_cShad", "_cMain1", "_cMain2", "_p0", "_p1"];
				_p0 params ["_x0", "_y0"];
				_p1 params ["_x1", "_y1"];

				// Transform local glyph coords so top of letter (-0.5) points radially outward along _cAng
				private _sx0 = _px + ((_x0 * _cA) - (_y0 * _sA)) * _glyphH * _aspect;
				private _sy0 = _py + ((_x0 * _sA) + (_y0 * _cA)) * _glyphH;
				private _sx1 = _px + ((_x1 * _cA) - (_y1 * _sA)) * _glyphH * _aspect;
				private _sy1 = _py + ((_x1 * _sA) + (_y1 * _cA)) * _glyphH;
				private _dx = _sx1 - _sx0;
				private _dy = _sy1 - _sy0;

				_cShad ctrlSetPosition [_sx0 + _pw * 1.4, _sy0 + _ph * 1.4, _dx, _dy];
				_cShad ctrlCommit 0;

				_cMain1 ctrlSetPosition [_sx0, _sy0, _dx, _dy];
				_cMain1 ctrlCommit 0;

				_cMain2 ctrlSetPosition [_sx0 + _pw * 0.75, _sy0 + _ph * 0.75, _dx, _dy];
				_cMain2 ctrlCommit 0;
			} forEach _segCtrls;
		} forEach _glyphCtrls;
	};

	sleep 0.015;
};

"d_cam_rose" cutFadeOut 0.2;