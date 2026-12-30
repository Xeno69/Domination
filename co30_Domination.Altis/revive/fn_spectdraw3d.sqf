// by Xeno (enhanced spectator 3D nametags)
//#define __DEBUG__
//#include "..\x_macros.sqf"

private ["_distu", "_vu", "_targetPos", "_dodraw", "_tex", "_rtex", "_rsize", "_hh", "_alpha", "_txtSize", "_col", "_opax", "_subTxt", "_subOff"];
[positionCameraToWorld [0,0,0], d_dist_pname_hud, d_fnc_gethpname, d_fnc_getrankpic] params ["_cam2world", "_d_pn_hud", "_fnc_ghpn", "_fnc_grp"];
private _gpl = group player;
private _gLead = leader _gpl;

{
	_distu = _cam2world distance _x;
	if (_distu <= _d_pn_hud) then {
		_opax = isNull objectParent _x;
		_vu = vehicle _x;
		_dodraw = if (_opax) then {
			private _hSel = _x selectionPosition "pilot";
			if (_hSel isEqualTo [0, 0, 0]) then {_hSel = _x selectionPosition "Head"};
			_targetPos = (_x modelToWorldVisual _hSel) vectorAdd [0, 0, 0.55 + (_distu * 0.052)];
			true
		} else {
			private _drv = driver _vu;
			private _showCrew = call {
				if (alive _drv && {isPlayer _drv}) exitWith {_x == _drv};
				private _cmd = commander _vu;
				if (alive _cmd && {isPlayer _cmd}) exitWith {_x == _cmd};
				private _gnr = gunner _vu;
				if (alive _gnr && {isPlayer _gnr}) exitWith {_x == _gnr};
				private _plCrew = (crew _vu) select {alive _x && {isPlayer _x}};
				_plCrew isNotEqualTo [] && {_x == (_plCrew # 0)}
			};
			if (_showCrew) then {
				private _topZ = (((boundingBoxReal _vu) # 1 # 2) max 1.8) + 0.45 + (_distu * 0.014);
				_targetPos = _vu modelToWorldVisual [0, 0, _topZ];
			};
			_showCrew
		};
		if (_dodraw && {_targetPos isNotEqualTo []}) then {
			_alpha = linearConversion [150, _d_pn_hud, _distu, 1.0, 0.62, true];
			_txtSize = linearConversion [10, 200, _distu, 0.038, 0.030, true];
			private _inGrp = (group _x == _gpl);
			private _isMedic = _x getUnitTrait "Medic";
			_col = call {
				if (_inGrp && {_x == _gLead}) exitWith {[1.0, 0.86, 0.34, _alpha]};
				if (_inGrp) exitWith {[0.44, 0.96, 0.60, _alpha]};
				if (_isMedic) exitWith {[0.42, 0.88, 1.0, _alpha]};
				[0.92, 0.96, 1.0, _alpha]
			};
			if (_distu <= 200) then {
				_tex = [_x] call _fnc_ghpn;
				if (isNil "_tex") then {_tex = name _x};
				if (!_opax && {!isNull _vu}) then {
					private _plCnt = {alive _x && {isPlayer _x}} count (crew _vu);
					if (_plCnt > 1) then {
						_tex = format ["%1 (+%2)", _tex, _plCnt - 1];
					};
				};
				if (_distu <= 120) then {
					_tex = format ["%1 (%2m)", _tex, round _distu];
				};
				_hh = _x call _fnc_grp;
				_rtex = _hh # 0;
				_rsize = (_hh # 1) * (linearConversion [10, 200, _distu, 1.18, 0.92, true]);
				drawIcon3D [_rtex, _col, _targetPos, _rsize, _rsize, 0, _tex, 1, _txtSize, "RobotoCondensedBold"];
			} else {
				drawIcon3D ["\A3\ui_f\data\map\markers\military\dot_CA.paa", [_col # 0, _col # 1, _col # 2, _alpha], _targetPos, 0.68, 0.68, 0, "", 1, 0.02, "RobotoCondensed"];
			};
		};
	};
} forEach (d_allplayers select {
	alive _x
	&& {!(_x isKindOf "VirtualMan_F")}
	&& {!(_x getVariable ["xr_pluncon", false])}
	&& {!(_x getVariable ["ace_isunconscious", false])}
	&& {!(_x getVariable ["xr_plno3dd", false])}
	&& {isNil "xr_uncon_units" || {!(_x in xr_uncon_units)}}
});