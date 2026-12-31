// by Xeno (enhanced battlefield illumination flares)
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

// Legacy single-object lightpoint fallback
if (_this isEqualType objNull) exitWith {
	if (isNull _this) exitWith {};
	_this setLightColor [1.0, 0.93, 0.78];
	_this setLightAmbient [0.55, 0.50, 0.40];
	_this setLightIntensity 80000;
	_this setLightUseFlare true;
	_this setLightFlareSize 12;
	_this setLightFlareMaxDistance 2200;
	_this setLightDayLight true;
	_this setLightAttenuation [4, 4, 0.02, 0.035, 450, 750];
};

params [
	["_spawnPosASL", [], [[]]],
	["_fallSpeed", 3.2, [0]],
	["_driftVel", [0, 0], [[]]],
	["_phase", 0, [0]]
];

if (count _spawnPosASL < 3) exitWith {};

private _fnc_createSmoke = {
	params ["_posASL"];
	private _ps = "#particlesource" createVehicleLocal [0, 0, 0];
	_ps setPosASL _posASL;
	_ps setParticleParams [
		["\A3\data_f\ParticleEffects\Universal\Universal", 16, 7, 48, 1],
		"",
		"Billboard",
		1,
		6.0,
		[0, 0, 0.45],
		[0, 0, 0.55],
		0.35,
		1.24,
		1.0,
		0.08,
		[0.55, 2.2, 4.5],
		[[0.95, 0.94, 0.88, 0.42], [0.85, 0.85, 0.84, 0.24], [0.75, 0.75, 0.78, 0]],
		[0.12, 0.08],
		0.3,
		0.25,
		"",
		"",
		""
	];
	_ps setParticleRandom [0.8, [0.18, 0.18, 0.12], [0.25, 0.25, 0.3], 0.5, 0.25, [0, 0, 0, 0.05], 0, 0];
	_ps setDropInterval 0.11;
	_ps
};

private _fnc_createSparks = {
	params ["_posASL"];
	private _ps = "#particlesource" createVehicleLocal [0, 0, 0];
	_ps setPosASL _posASL;
	_ps setParticleParams [
		["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 1],
		"",
		"Billboard",
		1,
		1.35,
		[0, 0, -0.25],
		[0, 0, -2.2],
		0.5,
		1.36,
		1.0,
		0.15,
		[0.20, 0.09, 0.02],
		[[1.0, 0.96, 0.82, 1.0], [1.0, 0.75, 0.35, 0.9], [1.0, 0.40, 0.10, 0]],
		[1],
		0.3,
		0.25,
		"",
		"",
		"",
		0,
		false,
		0.2,
		[[120, 105, 70, 1], [80, 45, 15, 0.6], [0, 0, 0, 0]]
	];
	_ps setParticleRandom [0.4, [0.12, 0.12, 0.1], [0.45, 0.45, 0.6], 0, 0.04, [0, 0, 0, 0], 0, 0];
	_ps setDropInterval 0.14;
	_ps
};

if (isNil "d_active_flares") then {
	d_active_flares = [];
};
if (isNil "d_flare_eh") then {
	d_flare_eh = -1;
};

// Safety cap so stale flares can never accumulate
while {count d_active_flares >= 12} do {
	private _old = d_active_flares deleteAt 0;
	{
		if (!isNull _x) then {deleteVehicle _x};
	} forEach [_old # 0, _old # 1, _old # 2];
};

private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
_light setPosASL _spawnPosASL;
// Warm incandescent military illumination flare (magnesium/sodium white-gold)
_light setLightColor [1.0, 0.93, 0.78];
_light setLightAmbient [0.55, 0.50, 0.40];
_light setLightIntensity 0;
_light setLightUseFlare true;
_light setLightFlareSize 2;
_light setLightFlareMaxDistance 2200;
_light setLightDayLight true;
_light setLightAttenuation [4, 4, 0.02, 0.035, 450, 750];

private _smoke = objNull;
private _sparks = objNull;
if ((positionCameraToWorld [0, 0, 0]) distance2D _spawnPosASL < 1600) then {
	_smoke = [_spawnPosASL] call _fnc_createSmoke;
	_sparks = [_spawnPosASL] call _fnc_createSparks;
};

private _now = time;
private _groundASL = (getTerrainHeightASL _spawnPosASL) max 0;

d_active_flares pushBack [
	_light,               // 0: #lightpoint
	_smoke,               // 1: smoke #particlesource
	_sparks,              // 2: sparks #particlesource
	+_spawnPosASL,        // 3: base position ASL (without pendulum sway)
	_fallSpeed,           // 4: descent speed (m/s)
	+_driftVel,           // 5: horizontal wind drift [vx, vy]
	_phase,               // 6: random phase (deg)
	_now,                 // 7: start time
	_now,                 // 8: last update time
	-1,                   // 9: burnout start time (-1 while descending)
	2.8 + random 1.0,     // 10: ground sputtering burnout duration (s)
	0,                    // 11: last rooftop/surface raycast time
	_groundASL,           // 12: cached surface height ASL
	_fnc_createSmoke,     // 13: helper fn
	_fnc_createSparks     // 14: helper fn
];

if (d_flare_eh < 0) then {
	d_flare_eh = addMissionEventHandler ["EachFrame", {
		if (d_active_flares isEqualTo []) exitWith {
			removeMissionEventHandler ["EachFrame", d_flare_eh];
			d_flare_eh = -1;
		};

		private _now = time;
		private _camPos = positionCameraToWorld [0, 0, 0];

		for "_i" from (count d_active_flares - 1) to 0 step -1 do {
			private _f = d_active_flares # _i;
			private _light = _f # 0;
			private _smoke = _f # 1;
			private _sparks = _f # 2;

			if (isNull _light) then {
				if (!isNull _smoke) then {deleteVehicle _smoke};
				if (!isNull _sparks) then {deleteVehicle _sparks};
				d_active_flares deleteAt _i;
				continue;
			};

			private _dt = ((_now - (_f # 8)) max 0) min 0.25;
			_f set [8, _now];

			private _pos = _f # 3;
			private _fallSpeed = _f # 4;
			private _drift = _f # 5;
			private _phase = _f # 6;
			private _age = _now - (_f # 7);
			private _burnStart = _f # 9;
			private _surfaceASL = _f # 12;

			if (_burnStart < 0) then {
				// Advance steady parachute descent & wind drift
				_pos set [0, (_pos # 0) + (_drift # 0) * _dt];
				_pos set [1, (_pos # 1) + (_drift # 1) * _dt];
				_pos set [2, (_pos # 2) - _fallSpeed * _dt];

				private _terrainASL = (getTerrainHeightASL _pos) max 0;
				_surfaceASL = _terrainASL;

				// Check for rooftops / bridges once close to ground
				if (((_pos # 2) - _terrainASL) < 35) then {
					if (_now - (_f # 11) >= 0.25) then {
						_f set [11, _now];
						private _hits = lineIntersectsSurfaces [
							_pos,
							[_pos # 0, _pos # 1, _terrainASL - 1],
							objNull,
							objNull,
							true,
							1,
							"GEOM",
							"NONE"
						];
						if (_hits isNotEqualTo []) then {
							private _hitZ = ((_hits # 0) # 0) # 2;
							if (_hitZ > _surfaceASL) then {
								_surfaceASL = _hitZ;
							};
						};
						_f set [12, _surfaceASL];
					} else {
						_surfaceASL = (_f # 12) max _terrainASL;
					};
				} else {
					_f set [12, _surfaceASL];
				};

				private _altAbove = (_pos # 2) - _surfaceASL;
				if (_altAbove <= 0.35 || {_age > 120}) then {
					_pos set [2, _surfaceASL + 0.30];
					_burnStart = _now;
					_f set [9, _burnStart];
					if (!isNull _sparks) then {
						deleteVehicle _sparks;
						_sparks = objNull;
						_f set [2, objNull];
					};
					if (!isNull _smoke) then {
						_smoke setDropInterval 0.24;
					};
				};
			};

			private _altAbove = ((_pos # 2) - _surfaceASL) max 0;

			// Gentle parachute pendulum sway while airborne
			private _visPosASL = if (_burnStart < 0) then {
				private _swayAmp = linearConversion [0, 30, _altAbove, 0.05, 1.35, true];
				[
					(_pos # 0) + _swayAmp * sin (_age * 78 + _phase),
					(_pos # 1) + (_swayAmp * 0.65) * cos (_age * 52 + _phase * 1.3),
					_pos # 2
				]
			} else {
				_pos
			};

			_light setPosASL _visPosASL;

			// Distance-culled local smoke & spark particles (with 200m hysteresis)
			private _camDist2D = _camPos distance2D _visPosASL;
			if (_camDist2D < 1600) then {
				if (isNull _smoke && {_burnStart < 0}) then {
					_smoke = [_visPosASL] call (_f # 13);
					_f set [1, _smoke];
				};
				if (isNull _sparks && {_burnStart < 0}) then {
					_sparks = [_visPosASL] call (_f # 14);
					_f set [2, _sparks];
				};
				if (!isNull _smoke) then {_smoke setPosASL _visPosASL};
				if (!isNull _sparks) then {_sparks setPosASL _visPosASL};
			} else {
				if (_camDist2D > 1800) then {
					if (!isNull _smoke) then {
						deleteVehicle _smoke;
						_f set [1, objNull];
					};
					if (!isNull _sparks) then {
						deleteVehicle _sparks;
						_f set [2, objNull];
					};
				};
			};

			// Altitude-balanced brightness: strong battlefield coverage from 180-210m,
			// smoothly tapering near the ground so it illuminates vividly without blinding whiteout
			private _tAlt = (_altAbove / 180) min 1;
			private _baseIntensity = 1400 + 92000 * (_tAlt ^ 1.7);
			private _baseFlareSize = linearConversion [0, 60, _altAbove, 3.8, 12.0, true];

			if (_burnStart >= 0) then {
				private _bElapsed = _now - _burnStart;
				private _bDur = _f # 10;
				if (_bElapsed >= _bDur) then {
					deleteVehicle _light;
					if (!isNull _smoke) then {deleteVehicle _smoke};
					if (!isNull _sparks) then {deleteVehicle _sparks};
					d_active_flares deleteAt _i;
				} else {
					private _bRem = 1 - (_bElapsed / _bDur);
					private _sputter = (0.55 + 0.45 * sin (_bElapsed * 1450 + _phase)) * (_bRem ^ 1.6);
					_light setLightIntensity (_baseIntensity * _sputter);
					_light setLightFlareSize ((_baseFlareSize * _bRem) max 0.1);
				};
			} else {
				private _ign = if (_age < 0.25) then {
					linearConversion [0, 0.25, _age, 0.1, 1.22, true]
				} else {
					if (_age < 0.75) then {
						linearConversion [0.25, 0.75, _age, 1.22, 1.0, true]
					} else {
						1.0
					}
				};
				private _flicker = 0.94 + 0.045 * sin (_age * 620 + _phase) + 0.03 * sin (_age * 1130 + _phase * 2.1);
				_light setLightIntensity (_baseIntensity * _ign * _flicker);
				private _ignSize = if (_age < 0.25) then {
					linearConversion [0, 0.25, _age, 0.2, 1.25, true]
				} else {
					1.0
				};
				_light setLightFlareSize (_baseFlareSize * _ignSize);
			};
		};
	}];
};
