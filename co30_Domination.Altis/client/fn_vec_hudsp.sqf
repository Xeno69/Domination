// by Xeno
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

private _speed_str = localize "STR_DOM_MISSIONSTRING_611";
private _fuel_str = localize "STR_DOM_MISSIONSTRING_612";
private _dam_str = localize "STR_DOM_MISSIONSTRING_613";
private _dir_str = localize "STR_DOM_MISSIONSTRING_614";
private _gendirlist = ["N", "N-NE", "NE", "E-NE", "E", "E-SE", "SE", "S-SE", "S", "S-SW", "SW", "W-SW", "W", "W-NW", "NW", "N-NW", "N"];

disableSerialization;

#define __CTRL(A) (_disp displayCtrl A)
#define __BAR_MAXW 0.256

params ["_vec"];

private _cfgVec = configOf _vec;
private _rawPic = getText (_cfgVec >> "picture");
private _cfgIcon = getText (configFile >> "CfgVehicleIcons" >> _rawPic);
private _vecPic = [_rawPic, _cfgIcon] select (_cfgIcon isNotEqualTo "");

private _fnc_setupCard = {
	params ["_disp", "_title", "_pic", "_isStatic"];
	if (isNull _disp) exitWith {};
	private _iconCtrl = __CTRL(64440);
	private _nameCtrl = __CTRL(64432);
	if (_pic isNotEqualTo "") then {
		_iconCtrl ctrlShow true;
		_iconCtrl ctrlSetText _pic;
		_nameCtrl ctrlSetPositionX (safeZoneX + safeZoneW - 0.239);
		_nameCtrl ctrlSetPositionW 0.214;
	} else {
		_iconCtrl ctrlShow false;
		_nameCtrl ctrlSetPositionX (safeZoneX + safeZoneW - 0.283);
		_nameCtrl ctrlSetPositionW 0.256;
	};
	_nameCtrl ctrlSetText _title;
	_nameCtrl ctrlCommit 0;

	if (_isStatic) then {
		{__CTRL(_x) ctrlShow false} forEach [64433, 64434, 64445, 64441, 64442];
		private _baseY = safeZoneY + safeZoneH - 0.195;
		__CTRL(64430) ctrlSetPositionY _baseY;
		__CTRL(64430) ctrlSetPositionH 0.132;
		__CTRL(64431) ctrlSetPositionY _baseY;
		__CTRL(64437) ctrlSetPositionY _baseY;
		__CTRL(64437) ctrlSetPositionH 0.132;
		_iconCtrl ctrlSetPositionY (_baseY + 0.011);
		_nameCtrl ctrlSetPositionY (_baseY + 0.010);
		__CTRL(64438) ctrlSetPositionY (_baseY + 0.043);
		__CTRL(64436) ctrlSetPositionX (safeZoneX + safeZoneW - 0.283);
		__CTRL(64436) ctrlSetPositionW 0.256;
		__CTRL(64436) ctrlSetPositionY (_baseY + 0.050);
		__CTRL(64435) ctrlSetPositionY (_baseY + 0.082);
		__CTRL(64446) ctrlSetPositionY (_baseY + 0.082);
		__CTRL(64443) ctrlSetPositionY (_baseY + 0.108);
		__CTRL(64444) ctrlSetPositionY (_baseY + 0.108);
		{__CTRL(_x) ctrlCommit 0} forEach [64430, 64431, 64437, 64440, 64432, 64438, 64436, 64435, 64446, 64443, 64444];
	};
};

private _fnc_updateDamage = {
	params ["_disp", "_dam"];
	private _damPct = round (_dam * 100);
	private _damCol = call {
		if (_damPct >= 55) exitWith {[0.96, 0.28, 0.26, 0.96]};
		if (_damPct >= 20) exitWith {[0.98, 0.72, 0.18, 0.96]};
		[0.35, 0.88, 0.62, 0.96]
	};
	private _damTag = call {
		if (_damPct >= 55) exitWith {"CRIT"};
		if (_damPct >= 20) exitWith {"WARN"};
		"OK"
	};
	__CTRL(64435) ctrlSetText format ["%1%%", format [_dam_str, _damPct]];
	private _stCtrl = __CTRL(64446);
	_stCtrl ctrlSetText _damTag;
	_stCtrl ctrlSetTextColor _damCol;
	private _bar = __CTRL(64444);
	_bar ctrlSetBackgroundColor _damCol;
	_bar ctrlSetPositionW ((_dam min 1 max 0) * __BAR_MAXW);
	_bar ctrlCommit 0.15;
};

if (_vec isKindOf "LandVehicle" && {!(_vec isKindOf "StaticWeapon")}) then {
	private _vtype = _vec getVariable ["d_vec_type", ""];
	if (_vtype == "MHQ" || {_vtype == "Engineer"}) then {
		[_vec, _vtype] spawn d_fnc_vec_welcome_message;
	};

	private _fuelcap = getNumber(_cfgVec >> "fuelCapacity");
	private _vec_name = [_vec] call d_fnc_GetDisplayName;
	while {d_player_in_vec && {d_player_canu}} do {
		if (player == currentPilot _vec) then {
			"d_vec_hud" cutRsc ["d_vec_hud", "PLAIN", 0.2, false];
			private _disp = uiNamespace getVariable ["d_vec_hud", displayNull];
			[_disp, _vec_name, _vecPic, false] call _fnc_setupCard;
			private _ison = true;
			while {d_player_in_vec && {alive player && {player == currentPilot _vec}}} do {
				if (!visibleMap) then {
					if (!_ison) then {
						"d_vec_hud" cutRsc ["d_vec_hud", "PLAIN", 0.2, false];
						_disp = uiNamespace getVariable ["d_vec_hud", displayNull];
						[_disp, _vec_name, _vecPic, false] call _fnc_setupCard;
						_ison = true;
					};

					if (!isNull _disp) then {
						__CTRL(64433) ctrlSetText format [_speed_str, round (speed _vec)];

						private _vdir = round (getDirVisual _vec);
						private _gendir = _gendirlist select (round (_vdir / 22.5));
						__CTRL(64436) ctrlSetText format [_dir_str, _vdir, _gendir];

						private _fuelVal = (fuel _vec) min 1 max 0;
						private _fuelPct = round (_fuelVal * 100);
						private _fuelCol = call {
							if (_fuelPct <= 15) exitWith {[0.96, 0.28, 0.26, 0.96]};
							if (_fuelPct <= 35) exitWith {[0.98, 0.72, 0.18, 0.96]};
							[0.26, 0.80, 0.56, 0.96]
						};
						__CTRL(64434) ctrlSetText format [_fuel_str, round (_fuelVal * _fuelcap)];
						private _fpCtrl = __CTRL(64445);
						_fpCtrl ctrlSetText format ["%1%%", _fuelPct];
						_fpCtrl ctrlSetTextColor _fuelCol;
						private _fBar = __CTRL(64442);
						_fBar ctrlSetBackgroundColor _fuelCol;
						_fBar ctrlSetPositionW (_fuelVal * __BAR_MAXW);
						_fBar ctrlCommit 0.15;

						[_disp, damage _vec] call _fnc_updateDamage;
					};
				} else {
					if (_ison) then {
						"d_vec_hud" cutFadeOut 0.15;
						_ison = false;
					};
				};
				sleep 0.25;
			};
			"d_vec_hud" cutFadeOut 0.2;
		};
		sleep 0.532;
	};
} else {
	if (_vec isKindOf "StaticWeapon" && {!(_vec isKindOf "StaticATWeapon")}) then {
		private _vec_name = [typeOf _vec, "CfgVehicles"] call d_fnc_GetDisplayName;
		private _type_weap = (getArray(_cfgVec >> "Turrets" >> "MainTurret" >> "weapons")) # 0;
		while {d_player_in_vec && {d_player_canu}} do {
			if (player == gunner _vec) then {
				"d_vec_hud" cutRsc ["d_vec_hud", "PLAIN", 0.2, false];
				private _disp = uiNamespace getVariable ["d_vec_hud", displayNull];
				[_disp, _vec_name, _vecPic, true] call _fnc_setupCard;
				private _ison = true;
				while {d_player_in_vec && {alive player && {player == gunner _vec}}} do {
					if (!visibleMap) then {
						if (!_ison) then {
							"d_vec_hud" cutRsc ["d_vec_hud", "PLAIN", 0.2, false];
							_disp = uiNamespace getVariable ["d_vec_hud", displayNull];
							[_disp, _vec_name, _vecPic, true] call _fnc_setupCard;
							_ison = true;
						};
						if (!isNull _disp) then {
							private _vecwdir = _vec weaponDirection _type_weap;
							private _dirtmp = round((_vecwdir # 0) atan2 (_vecwdir # 1));
							if (_dirtmp < 0) then {_dirtmp = _dirtmp + 360};
							private _gendir = _gendirlist select (round (_dirtmp / 22.5));
							__CTRL(64436) ctrlSetText format [_dir_str, _dirtmp, _gendir];
							[_disp, damage _vec] call _fnc_updateDamage;
						};
					} else {
						if (_ison) then {
							"d_vec_hud" cutFadeOut 0.15;
							_ison = false;
						};
					};
					sleep 0.25;
				};
				"d_vec_hud" cutFadeOut 0.2;
			};
			sleep 0.532;
		};
	};
};
