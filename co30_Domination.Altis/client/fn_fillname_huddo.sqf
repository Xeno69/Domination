// by Xeno (enhanced visual nametags)
//#define __DEBUG__
#include "..\x_setup.sqf"

__TRACE("fillname_huddo")

d_pl_name_huddo_ar = [];
if (d_show_pname_hud && {!visibleMap && {isNil "d_is_sat_on"}}) then {
	if (alive player && {!(player getVariable ["xr_pluncon", false]) && {!(player getVariable ["ace_isunconscious", false])}}) then {
		private ["_distu", "_vu", "_targetPos", "_dodraw", "_tex", "_rtex", "_rsize", "_hh", "_opax", "_alpha", "_txtSize", "_col", "_subTxt", "_subOffset"];
		[positionCameraToWorld [0,0,0], d_dist_pname_hud, d_show_player_namesx, d_fnc_gethpname, d_fnc_gethpnameai, d_fnc_getrankpic] params ["_cam2world", "_d_pn_hud", "_s_p_namesx", "_fnc_ghpn", "_fnc_ghpnai", "_nfc_grp"];
		private _epp = eyePos player;
		private _gpl = group player;
		private _gLead = leader _gpl;

		{
			_distu = _cam2world distance _x;
			if (_distu <= _d_pn_hud) then {
				_opax = isNull objectParent _x;
				if (!_opax || {[objNull, "VIEW"] checkVisibility [_epp, eyePos _x] > 0.49}) then {
					_vu = objNull;
					_dodraw = if (_opax) then {
						private _hSel = _x selectionPosition "pilot";
						if (_hSel isEqualTo [0, 0, 0]) then {_hSel = _x selectionPosition "head"};
						_targetPos = (_x modelToWorldVisual _hSel) vectorAdd [0, 0, 0.55 + (_distu * 0.052)];
						true
					} else {
						_vu = vehicle _x;
						private _showCrew = if (_vu == vehicle player) then {
							false
						} else {
							private _drv = driver _vu;
							call {
								if (alive _drv && {isPlayer _drv}) exitWith {_x == _drv};
								private _cmd = commander _vu;
								if (alive _cmd && {isPlayer _cmd}) exitWith {_x == _cmd};
								private _gnr = gunner _vu;
								if (alive _gnr && {isPlayer _gnr}) exitWith {_x == _gnr};
								private _plCrew = (crew _vu) select {alive _x && {isPlayer _x}};
								_plCrew isNotEqualTo [] && {_x == (_plCrew # 0)}
							}
						};
						if (_showCrew) then {
							private _topZ = (((boundingBoxReal _vu) # 1 # 2) max 1.8) + 0.45 + (_distu * 0.014);
							_targetPos = _vu modelToWorldVisual [0, 0, _topZ];
						};
						_showCrew
					};

					if (_dodraw) then {
						_alpha = linearConversion [150, _d_pn_hud, _distu, 1.0, 0.62, true];
						_txtSize = linearConversion [10, 200, _distu, 0.038, 0.030, true];
						private _inGrp = (group _x == _gpl);
						private _isMedic = _x getUnitTrait "Medic";

						// Refined tactical color palette
						_col = call {
							if (_s_p_namesx == 2) exitWith {
								private _hp = 1 - damage _x;
								if (_hp >= 0.75) exitWith {[0.42, 0.96, 0.56, _alpha]};
								if (_hp >= 0.40) exitWith {[1.0, 0.84, 0.30, _alpha]};
								[1.0, 0.34, 0.30, _alpha]
							};
							if (_inGrp && {_x == _gLead}) exitWith {[1.0, 0.86, 0.34, _alpha]}; // Squad Leader: warm gold
							if (_inGrp) exitWith {[0.44, 0.96, 0.60, _alpha]};                   // Own Group: soft mint
							if (_isMedic) exitWith {[0.42, 0.88, 1.0, _alpha]};                  // Medic: medical cyan
							[0.92, 0.96, 1.0, _alpha]                                            // Friendly: crisp ice-white
						};

						if (_distu <= 200) then {
							_tex = call {
								if (_s_p_namesx == 1) exitWith {
									[_x] call _fnc_ghpn
								};
								if (_s_p_namesx == 2) exitWith {
									format ["HP %1%2", round ((1 - damage _x) * 100), "%"]
								};
								""
							};
							if (isNil "_tex") then {_tex = name _x};

							// Show extra crew count if inside a multi-player vehicle
							if (!_opax && {!isNull _vu && {_s_p_namesx == 1}}) then {
								private _plCnt = {alive _x && {isPlayer _x}} count (crew _vu);
								if (_plCnt > 1) then {
									_tex = format ["%1 (+%2)", _tex, _plCnt - 1];
								};
							};

							// Append compact distance within 75m on same line (never overlaps regardless of FOV/zoom)
							if (_distu <= 75 && {_s_p_namesx == 1}) then {
								_tex = format ["%1 (%2m)", _tex, round _distu];
							};

							_hh = _x call _nfc_grp;
							_rtex = _hh # 0;
							_rsize = (_hh # 1) * (linearConversion [10, 200, _distu, 1.18, 0.92, true]);

							// Main nametag line (solid black drop shadow = 1, RobotoCondensedBold)
							d_pl_name_huddo_ar pushBack [_rtex, _col, _targetPos, _rsize, _rsize, 0, _tex, 1, _txtSize, "RobotoCondensedBold"];
						} else {
							// Distant friendly indicator (200m - 300m): clean tactical dot instead of "*"
							private _dotCol = [_col # 0, _col # 1, _col # 2, _alpha];
							d_pl_name_huddo_ar pushBack ["\A3\ui_f\data\map\markers\military\dot_CA.paa", _dotCol, _targetPos, 0.68, 0.68, 0, "", 1, 0.02, "RobotoCondensed"];
						};
					};
				};
			};
		} forEach (d_allplayers select {
			alive _x
			&& {_x != player}
			&& {!(_x getVariable ["xr_pluncon", false])}
			&& {!(_x getVariable ["ace_isunconscious", false])}
			&& {!(_x getVariable ["xr_plno3dd", false])}
			&& {isNil "xr_uncon_units" || {!(_x in xr_uncon_units)}}
		});

		if (d_with_ai) then {
			{
				_distu = _cam2world distance _x;
				if (_distu <= _d_pn_hud) then {
					if ([objNull, "VIEW"] checkVisibility [_epp, eyePos _x] > 0.49) then {
						private _hSel = _x selectionPosition "pilot";
						if (_hSel isEqualTo [0, 0, 0]) then {_hSel = _x selectionPosition "head"};
						_targetPos = (_x modelToWorldVisual _hSel) vectorAdd [0, 0, 0.55 + (_distu * 0.052)];
						_alpha = linearConversion [150, _d_pn_hud, _distu, 1.0, 0.62, true];
						_txtSize = linearConversion [10, 200, _distu, 0.038, 0.030, true];
						private _inGrp = (group _x == _gpl);
						private _isMedic = _x getUnitTrait "Medic";

						_col = call {
							if (_s_p_namesx == 2) exitWith {
								private _hp = 1 - damage _x;
								if (_hp >= 0.75) exitWith {[0.42, 0.96, 0.56, _alpha]};
								if (_hp >= 0.40) exitWith {[1.0, 0.84, 0.30, _alpha]};
								[1.0, 0.34, 0.30, _alpha]
							};
							if (_inGrp) exitWith {[0.44, 0.96, 0.60, _alpha]};
							if (_isMedic) exitWith {[0.42, 0.88, 1.0, _alpha]};
							[0.92, 0.96, 1.0, _alpha]
						};

						if (_distu <= 200) then {
							_tex = call {
								if (_s_p_namesx == 1) exitWith {
									[_x] call _fnc_ghpnai
								};
								if (_s_p_namesx == 2) exitWith {
									format ["HP %1%2", round ((1 - damage _x) * 100), "%"]
								};
								""
							};
							if (isNil "_tex") then {_tex = "(AI) " + name _x};
							if (_distu <= 75 && {_s_p_namesx == 1}) then {
								_tex = format ["%1 (%2m)", _tex, round _distu];
							};

							_hh = _x call _nfc_grp;
							_rtex = _hh # 0;
							_rsize = (_hh # 1) * (linearConversion [10, 200, _distu, 1.18, 0.92, true]);

							d_pl_name_huddo_ar pushBack [_rtex, _col, _targetPos, _rsize, _rsize, 0, _tex, 1, _txtSize, "RobotoCondensedBold"];
						} else {
							private _dotCol = [_col # 0, _col # 1, _col # 2, _alpha];
							d_pl_name_huddo_ar pushBack ["\A3\ui_f\data\map\markers\military\dot_CA.paa", _dotCol, _targetPos, 0.68, 0.68, 0, "", 1, 0.02, "RobotoCondensed"];
						};
					};
				};
			} forEach (d_allplayerai select {
				alive _x
				&& {isNull objectParent _x}
				&& {!(_x getVariable ["xr_pluncon", false])}
				&& {!(_x getVariable ["ace_isunconscious", false])}
				&& {!(_x getVariable ["xr_plno3dd", false])}
				&& {isNil "xr_uncon_units" || {!(_x in xr_uncon_units)}}
			});
		};
	};
} else {
	if (!d_show_pname_hud) then {
		removeMissionEventHandler ["Draw3D", d_phudraw3d];
		d_pl_name_huddo_ar = [];
		d_phudraw3d = -1;
	};
};
