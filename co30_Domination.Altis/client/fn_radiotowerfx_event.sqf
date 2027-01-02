// One-shot client effects for Main Target key structure events:
// - Radio Tower generator shutdown ("gen_off"), defense intel ("defense_active"), alarm ("alarm")
// - Dramatic destruction particle FX for Radio Tower ("tower_down"), Barracks ("barracks_down"), Vehicle MHQ ("mhq_down")
// Uses 100% vanilla Arma 3 particle textures (Universal / Refract) — compatible with all mods & CDLCs
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params [["_mode", "", [""]], ["_pos1", []], ["_pos2", []]];

private _fnc_canHear = {
	alive player
	&& {!(player getVariable ["xr_pluncon", false])
	&& {!(player getVariable ["ace_isunconscious", false])}}
};

// Reusable electric spark shower + flickering blue-white light
private _fnc_sparks = {
	params ["_posASL", ["_scale", 1.0], ["_playSnd", true]];
	if (_posASL isEqualTo []) exitWith {};
	if (((positionCameraToWorld [0, 0, 0]) distance2D _posASL) > 850) exitWith {};

	if (_playSnd && {alive player && {!(player getVariable ["xr_pluncon", false]) && {!(player getVariable ["ace_isunconscious", false])}}}) then {
		playSound3D ["a3\sounds_f\sfx\special_sfx\sparkles_wreck_1.wss", objNull, false, _posASL, 2.5 * _scale, 1, 240];
	};

	[_posASL, _scale] spawn {
		scriptName "spawn_mt_sparks";
		params ["_posASL", "_scale"];

		private _posAGL = ASLToAGL _posASL;
		private _ps = "#particlesource" createVehicleLocal _posAGL;
		_ps setParticleParams [
			["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 1],
			"",
			"Billboard",
			1,
			0.85,
			[0, 0, 0.2],
			[0, 0, 2.8 * _scale],
			0,
			16,
			7.9,
			0.05,
			[0.16 * _scale, 0.04 * _scale],
			[[1, 0.94, 0.78, 1], [1, 0.58, 0.16, 0.95], [0.35, 0.72, 1, 0]],
			[1],
			0.2,
			0.2,
			"",
			"",
			""
		];
		_ps setParticleRandom [0.28, [0.5 * _scale, 0.5 * _scale, 0.5 * _scale], [4.4 * _scale, 4.4 * _scale, 3.2 * _scale], 0, 0.06, [0, 0, 0, 0], 0, 0];
		_ps setDropInterval (0.010 / _scale);

		private _flash = "#lightpoint" createVehicleLocal [0, 0, 0];
		_flash setLightColor [0.70, 0.88, 1.0];
		_flash setLightAmbient [0.25, 0.36, 0.52];
		_flash setLightAttenuation [1, 2, 1.5, 0.2, 10, 28];
		_flash setPosASL _posASL;

		for "_i" from 1 to 6 do {
			_flash setLightIntensity (160 * _scale);
			sleep 0.055;
			_flash setLightIntensity (12 * _scale);
			sleep 0.065;
		};

		deleteVehicle _ps;
		deleteVehicle _flash;
	};
};

// Reusable expanding shockwave refract ring + fireball burst
private _fnc_fireBurst = {
	params ["_posASL", ["_scale", 1.0], ["_withRefract", true]];
	if (_posASL isEqualTo []) exitWith {};

	[_posASL, _scale, _withRefract] spawn {
		scriptName "spawn_mt_fireburst";
		params ["_posASL", "_scale", "_withRefract"];

		private _posAGL = ASLToAGL _posASL;
		private _created = [];

		// Expanding heat-refraction shockwave
		if (_withRefract) then {
			private _ref = "#particlesource" createVehicleLocal _posAGL;
			_ref setParticleParams [
				["\A3\data_f\ParticleEffects\Universal\Refract", 1, 0, 1],
				"",
				"Billboard",
				1,
				0.42,
				[0, 0, 1.2],
				[0, 0, 0.5],
				0,
				10,
				7.9,
				0,
				[2.5 * _scale, 22 * _scale],
				[[0.15, 0.15, 0.15, 0.75], [0.1, 0.1, 0.1, 0.35], [0, 0, 0, 0]],
				[0.125],
				0,
				0,
				"",
				"",
				""
			];
			_ref setDropInterval 0.12;
			_created pushBack _ref;
		};

		// Intense fireball plume
		private _fire = "#particlesource" createVehicleLocal _posAGL;
		_fire setParticleParams [
			["\A3\data_f\ParticleEffects\Universal\Universal", 16, 10, 32, 0],
			"",
			"Billboard",
			1,
			1.15 * _scale,
			[0, 0, 0.8],
			[0, 0, 6.5 * _scale],
			0,
			9.5,
			7.9,
			0.12,
			[2.6 * _scale, 6.8 * _scale, 9.5 * _scale],
			[[1, 0.92, 0.65, 1], [1, 0.50, 0.10, 0.85], [0.55, 0.12, 0.04, 0.45], [0.08, 0.08, 0.08, 0]],
			[1, 0.5],
			0.2,
			0.2,
			"",
			"",
			""
		];
		_fire setParticleRandom [0.25, [1.8 * _scale, 1.8 * _scale, 1.0 * _scale], [3.6 * _scale, 3.6 * _scale, 4.2 * _scale], 0.5, 0.4, [0, 0, 0, 0], 0, 0];
		_fire setDropInterval 0.025;
		_created pushBack _fire;

		// Bright explosion flash light
		private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
		_light setLightColor [1.0, 0.58, 0.18];
		_light setLightAmbient [0.35, 0.18, 0.05];
		_light setLightAttenuation [2, 2, 1, 0.05, 18, 55 * _scale];
		_light setLightIntensity (850 * _scale);
		_light setPosASL (_posASL vectorAdd [0, 0, 2.5]);
		_created pushBack _light;

		sleep 0.35;
		if (_withRefract && {!isNull (_created # 0)}) then {
			deleteVehicle (_created # 0);
		};
		_light setLightIntensity (380 * _scale);
		sleep 0.35;
		_light setLightIntensity (120 * _scale);
		deleteVehicle _fire;
		sleep 0.35;
		deleteVehicle _light;
	};
};

// Reusable rising smoke column + floating glowing embers + lingering ruin fire glow
private _fnc_smokeAndEmbers = {
	params ["_posASL", ["_duration", 7.0], ["_scale", 1.0], ["_darkness", 0.08]];
	if (_posASL isEqualTo []) exitWith {};

	[_posASL, _duration, _scale, _darkness] spawn {
		scriptName "spawn_mt_smoke_embers";
		params ["_posASL", "_duration", "_scale", "_darkness"];

		private _posAGL = ASLToAGL _posASL;

		// Thick rising smoke plume
		private _smoke = "#particlesource" createVehicleLocal _posAGL;
		_smoke setParticleParams [
			["\A3\data_f\ParticleEffects\Universal\Universal", 16, 7, 48, 1],
			"",
			"Billboard",
			1,
			7.5 * _scale,
			[0, 0, 1.0],
			[0, 0, 5.2 * _scale],
			0.4,
			9.4,
			7.9,
			0.18,
			[2.2 * _scale, 6.5 * _scale, 12.5 * _scale],
			[[_darkness, _darkness, _darkness, 0.85], [_darkness + 0.06, _darkness + 0.06, _darkness + 0.06, 0.55], [0.22, 0.22, 0.22, 0]],
			[0.12, 0.08],
			0.4,
			0.4,
			"",
			"",
			""
		];
		_smoke setParticleRandom [1.2, [2.0 * _scale, 2.0 * _scale, 0.8], [1.6 * _scale, 1.6 * _scale, 2.2 * _scale], 0.8, 0.5, [0, 0, 0, 0], 0, 0];
		_smoke setDropInterval 0.08;

		// Floating glowing embers rising into the air
		private _embers = "#particlesource" createVehicleLocal _posAGL;
		_embers setParticleParams [
			["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 1],
			"",
			"Billboard",
			1,
			3.2,
			[0, 0, 1.0],
			[0, 0, 6.0 * _scale],
			0,
			8.8,
			7.9,
			0.25,
			[0.12 * _scale, 0.04 * _scale],
			[[1, 0.85, 0.35, 1], [1, 0.42, 0.08, 0.85], [0.8, 0.15, 0.02, 0]],
			[1],
			0.6,
			0.6,
			"",
			"",
			""
		];
		_embers setParticleRandom [0.8, [2.4 * _scale, 2.4 * _scale, 1.2], [2.6 * _scale, 2.6 * _scale, 3.4 * _scale], 0, 0.05, [0, 0, 0, 0], 0, 0];
		_embers setDropInterval 0.035;

		// Flickering warm fire glow in the ruins
		private _glow = "#lightpoint" createVehicleLocal [0, 0, 0];
		_glow setLightColor [1.0, 0.42, 0.08];
		_glow setLightAmbient [0.25, 0.10, 0.02];
		_glow setLightAttenuation [2, 2, 1.2, 0.15, 10, 32 * _scale];
		_glow setPosASL (_posASL vectorAdd [0, 0, 1.6]);

		private _endT = diag_tickTime + _duration;
		while {diag_tickTime < _endT} do {
			private _rem = (_endT - diag_tickTime) / (_duration max 0.1);
			_glow setLightIntensity ((55 + random 65) * _scale * _rem);
			sleep 0.18;
		};

		deleteVehicle _smoke;
		deleteVehicle _embers;
		deleteVehicle _glow;
	};
};

// ================= GENERATOR SHUTDOWN =================
if (_mode == "gen_off") exitWith {
	if (_pos1 isNotEqualTo []) then {[_pos1, 0.95, true] call _fnc_sparks};
	if (_pos2 isNotEqualTo []) then {[_pos2, 1.15, false] call _fnc_sparks};

	if !(call _fnc_canHear) exitWith {};
	private _msg = localize "STR_DOM_MISSIONSTRING_2219";
	[1, _msg] call d_fnc_sideorsyschat;
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		["RADIO TOWER", _msg, "success", 9, "", "rt_msg"] call d_fnc_notify;
	};
};

// ================= RADIO TOWER DESTROYED =================
if (_mode == "tower_down") exitWith {
	if (_pos1 isEqualTo []) exitWith {};
	if (((positionCameraToWorld [0, 0, 0]) distance2D _pos1) > 950) exitWith {};

	// Dual electrical short-circuit spark cascade (top & base) + shockwave fireball + thick black electronic smoke
	[_pos1, 1.6, true] call _fnc_sparks;
	if (_pos2 isNotEqualTo []) then {
		[_pos2, 1.3, false] call _fnc_sparks;
	};
	[_pos1, 1.15, true] call _fnc_fireBurst;
	[_pos1, 7.5, 1.05, 0.06] call _fnc_smokeAndEmbers;

	// Delayed secondary electrical arc burst at the top of the tower
	[_pos1, _fnc_sparks] spawn {
		scriptName "spawn_mt_tower_arc2";
		params ["_pos", "_fncSparks"];
		sleep 1.05;
		[_pos, 1.25, true] call _fncSparks;
	};
};

// ================= BARRACKS BUILDING DESTROYED =================
if (_mode == "barracks_down") exitWith {
	if (_pos1 isEqualTo []) exitWith {};
	if (((positionCameraToWorld [0, 0, 0]) distance2D _pos1) > 950) exitWith {};

	// Main explosion fireball + shockwave + building collapse dust cloud + lingering smoke & embers + ammo cook-off
	[_pos1, 1.25, true] call _fnc_fireBurst;
	[_pos1, 8.5, 1.15, 0.14] call _fnc_smokeAndEmbers;

	// Ground-level masonry dust blast expanding outward
	[_pos1, _fnc_fireBurst, _fnc_sparks, _fnc_canHear] spawn {
		scriptName "spawn_mt_barracks_fx";
		params ["_posASL", "_fncFire", "_fncSparks", "_fncHear"];

		private _posAGL = ASLToAGL _posASL;
		private _dust = "#particlesource" createVehicleLocal _posAGL;
		_dust setParticleParams [
			["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 1],
			"",
			"Billboard",
			1,
			3.8,
			[0, 0, 0.5],
			[0, 0, 2.2],
			0.3,
			10.6,
			7.9,
			0.15,
			[3.2, 8.5, 14.0],
			[[0.46, 0.42, 0.36, 0.72], [0.50, 0.46, 0.40, 0.40], [0.52, 0.48, 0.42, 0]],
			[0.15],
			0.5,
			0.5,
			"",
			"",
			""
		];
		_dust setParticleRandom [0.6, [3.2, 3.2, 0.6], [7.5, 7.5, 2.8], 0.5, 0.6, [0, 0, 0, 0], 0, 0];
		_dust setDropInterval 0.035;

		sleep 0.9;
		deleteVehicle _dust;

		// Secondary ammo crate cook-off flash & sparks
		sleep 0.35;
		private _secPos = _posASL vectorAdd [random 4 - 2, random 4 - 2, 0.8];
		if (call _fncHear) then {
			playSound3D ["a3\sounds_f\weapons\explosion\expl_shell_1.wss", objNull, false, _secPos, 2.6, 1.05, 420];
		};
		[_secPos, 0.75, false] call _fncFire;
		[_secPos, 1.1, false] call _fncSparks;
	};
};

// ================= VEHICLE MOBILE HQ DESTROYED =================
if (_mode == "mhq_down") exitWith {
	if (_pos1 isEqualTo []) exitWith {};
	if (((positionCameraToWorld [0, 0, 0]) distance2D _pos1) > 950) exitWith {};

	// Massive fuel/depot fireball + shockwave + towering black oil smoke + 2 staggered fuel barrel eruptions
	[_pos1, 1.50, true] call _fnc_fireBurst;
	[_pos1, 11.0, 1.35, 0.04] call _fnc_smokeAndEmbers;
	[_pos1, 1.4, true] call _fnc_sparks;

	[_pos1, _fnc_fireBurst, _fnc_sparks, _fnc_canHear] spawn {
		scriptName "spawn_mt_mhq_fx";
		params ["_posASL", "_fncFire", "_fncSparks", "_fncHear"];

		// First fuel-drum secondary eruption
		sleep 0.85;
		private _sec1 = _posASL vectorAdd [random 6 - 3, random 6 - 3, 1.0];
		if (call _fncHear) then {
			playSound3D ["a3\sounds_f\weapons\explosion\expl_shell_2.wss", objNull, false, _sec1, 2.8, 0.95, 480];
		};
		[_sec1, 1.05, true] call _fncFire;
		[_sec1, 1.2, false] call _fncSparks;

		// Second staggered secondary eruption
		sleep 1.15;
		private _sec2 = _posASL vectorAdd [random 6 - 3, random 6 - 3, 1.0];
		if (call _fncHear) then {
			playSound3D ["a3\sounds_f\weapons\explosion\expl_shell_1.wss", objNull, false, _sec2, 2.5, 0.90, 450];
		};
		[_sec2, 0.90, false] call _fncFire;
		[_sec2, 1.0, false] call _fncSparks;
	};
};

// ================= RADIO TOWER DEFENSE INTEL =================
if (_mode == "defense_active") exitWith {
	if !(call _fnc_canHear) exitWith {};
	if (_pos1 isNotEqualTo []) then {
		d_mt_rt_intel_shown = +_pos1;
	};
	private _msg = localize "STR_DOM_MISSIONSTRING_2224";
	[1, _msg] call d_fnc_sideorsyschat;
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		["RADIO TOWER INTEL", _msg, "info", 10, "", "rt_msg"] call d_fnc_notify;
	};
};

// ================= RADIO TOWER ALARM =================
if (_mode == "alarm") exitWith {
	if !(call _fnc_canHear) exitWith {};

	if (_pos1 isNotEqualTo [] && {((positionCameraToWorld [0, 0, 0]) distance2D _pos1) <= 450}) then {
		playSound3D ["a3\sounds_f\sfx\alarm_independent.wss", objNull, false, _pos1, 3.0, 1, 380];
	};
	private _msg = localize "STR_DOM_MISSIONSTRING_2220";
	[1, _msg] call d_fnc_sideorsyschat;
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		["RADIO TOWER ALARM", _msg, "alert", 9, "", "rt_msg"] call d_fnc_notify;
	};
};

// ================= MOBILE HQ ALARM =================
if (_mode == "mhq_alarm") exitWith {
	if !(call _fnc_canHear) exitWith {};

	if (_pos1 isNotEqualTo [] && {((positionCameraToWorld [0, 0, 0]) distance2D _pos1) <= 450}) then {
		playSound3D ["a3\sounds_f\sfx\alarm_independent.wss", objNull, false, _pos1, 3.0, 1, 380];
	};
	private _msg = localize "STR_DOM_MISSIONSTRING_2241";
	[1, _msg] call d_fnc_sideorsyschat;
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		["MOBILE HQ ALARM", _msg, "alert", 9, "", "mhq_msg"] call d_fnc_notify;
	};
};
