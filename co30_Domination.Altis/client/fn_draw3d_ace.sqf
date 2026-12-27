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
			_pos = (getPosATLVisual _x) vectorAdd [0, 0, 1.05 + (_dist * 0.035)];
			drawIcon3D ["\A3\Ui_f\data\IGUI\Cfg\HoldActions\holdAction_revive_ca.paa", [1.0, 0.18, 0.16, _alpha], _pos, _icoSize, _icoSize, 0, format ["%1 [SOS] (%2m)", _uname, round _dist], 1, _txtSize, "RobotoCondensedBold"];
		};
	} forEach (d_allplayers select {alive _x && {!(_x isKindOf "VirtualMan_F") && {_x getVariable ["ace_isunconscious", false]}}});
};
