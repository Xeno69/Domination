// Subtle colored glowing orbs orbiting the active Main Target Radio Tower at night (visible ~1.6 km)
// Runs 100% locally on clients (zero network traffic, works across all Domination mod/CDLC variants)
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

scriptName "spawn_radiotowerorbs";

// [colorRGB, orbitRadius, startAngleDeg, degPerSec, zOffset, bobAmplitude, bobRadPerSec]
private _orbDefs = [
	[[1.00, 0.55, 0.15], 14.5,   0,  28,  2.0, 1.8, 0.90], // Warm amber
	[[0.15, 0.72, 1.00], 16.0,  90,  32, -0.5, 2.2, 1.10], // Cool cyan
	[[0.20, 0.95, 0.48], 15.2, 180, -26,  0.8, 2.0, 0.80], // Soft emerald
	[[0.80, 0.28, 1.00], 17.0, 270, -30, -2.0, 1.6, 1.20]  // Soft violet
];

private _hasSphere = isClass (configFile >> "CfgVehicles" >> "Sign_Sphere25cm_F");

d_mt_orb_objs = [];
d_mt_orb_center = [];
d_mt_orb_efid = -1;

private _fnc_cleanup = {
	if (d_mt_orb_efid != -1) then {
		removeMissionEventHandler ["EachFrame", d_mt_orb_efid];
		d_mt_orb_efid = -1;
	};
	{
		_x params ["_sphere", "_light"];
		if (!isNull _light) then { deleteVehicle _light; };
		if (!isNull _sphere) then { deleteVehicle _sphere; };
	} forEach d_mt_orb_objs;
	d_mt_orb_objs = [];
	d_mt_orb_center = [];
};

private _fnc_spawn = {
	params ["_center"];
	call _fnc_cleanup;
	d_mt_orb_center = +_center;

	{
		_x params ["_col", "_rad", "_startAng", "_spd", "_zOff", "_bobAmp", "_bobSpd"];
		private _initPos = _center vectorAdd [_rad * sin _startAng, _rad * cos _startAng, _zOff];

		private _sphere = objNull;
		if (_hasSphere) then {
			_sphere = "Sign_Sphere25cm_F" createVehicleLocal [0, 0, 0];
			_sphere allowDamage false;
			_sphere enableSimulation false;
			_sphere setObjectTexture [0, format ["#(argb,8,8,3)color(%1,%2,%3,1,co)", _col # 0, _col # 1, _col # 2]];
			_sphere setObjectMaterial [0, "\a3\characters_f_bootcamp\common\data\vrarmoremmisive.rvmat"];
			_sphere setPosASL _initPos;
		};

		private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
		_light setLightColor _col;
		_light setLightAmbient [(_col # 0) * 0.12, (_col # 1) * 0.12, (_col # 2) * 0.12];
		_light setLightIntensity 40;
		_light setLightAttenuation [2, 2.5, 1.5, 0.25, 20, 40];
		_light setLightUseFlare true;
		_light setLightFlareSize 1.25;
		_light setLightFlareMaxDistance 1600;
		_light setLightDayLight false;
		_light setPosASL _initPos;

		d_mt_orb_objs pushBack [_sphere, _light, _rad, _startAng, _spd, _zOff, _bobAmp, _bobSpd];
	} forEach _orbDefs;

	d_mt_orb_efid = addMissionEventHandler ["EachFrame", {
		if (d_mt_orb_center isEqualTo [] || {missionNamespace getVariable ["d_mt_radio_down", true]}) exitWith {};
		private _t = diag_tickTime;
		private _cx = d_mt_orb_center # 0;
		private _cy = d_mt_orb_center # 1;
		private _cz = d_mt_orb_center # 2;
		{
			_x params ["_sphere", "_light", "_rad", "_startAng", "_spd", "_zOff", "_bobAmp", "_bobSpd"];
			private _ang = _startAng + (_t * _spd);
			private _pos = [
				_cx + (_rad * sin _ang),
				_cy + (_rad * cos _ang),
				_cz + _zOff + (_bobAmp * sin ((_t * _bobSpd * 57.2958) + _startAng))
			];
			if (!isNull _sphere) then { _sphere setPosASL _pos; };
			if (!isNull _light) then { _light setPosASL _pos; };
		} forEach d_mt_orb_objs;
	}];
};

while {true} do {
	private _orbPos = missionNamespace getVariable ["d_mt_tower_orb_pos", []];
	private _radioDown = missionNamespace getVariable ["d_mt_radio_down", true];
	private _isDark = sunOrMoon < 0.35;
	private _inRange = _orbPos isNotEqualTo [] && {((positionCameraToWorld [0, 0, 0]) distance2D _orbPos) < 1850};

	private _shouldRun = !_radioDown && {_isDark} && {_inRange};

	if (_shouldRun) then {
		if (d_mt_orb_efid == -1) then {
			[_orbPos] call _fnc_spawn;
		} else {
			if (d_mt_orb_center isNotEqualTo _orbPos) then {
				d_mt_orb_center = +_orbPos;
			};
		};
	} else {
		if (d_mt_orb_efid != -1) then {
			call _fnc_cleanup;
		};
	};

	sleep 2.5;
};
