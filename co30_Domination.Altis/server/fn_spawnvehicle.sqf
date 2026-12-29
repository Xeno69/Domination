//#define __DEBUG__
#include "..\x_setup.sqf"
/*
	File: spawnVehicle.sqf
	Author: Joris-Jan van 't Land

	Description:
	Function to spawn a certain vehicle type with all crew (including turrets).
	The vehicle can either become part of an existing group or create a new group.

	Parameter(s):
	0: desired position (Array).
	1: desired azimuth (Number).
	2: type of the vehicle (String).
	3: side or existing group (Side or Group).

	Returns:
	Array:
	0: new vehicle (Object).
	1: all crew (Array of Objects).
	2: vehicle's group (Group).
*/

private ["_grp", "_newGrp"];
params ["_posv1", "_azi", "_typev1", ["_sideorgrp", sideUnknown], ["_addkills", true], ["_nocargo", false]];
__TRACE_1("","_this")

if (!isClass (configFile>>"CfgVehicles">>_typev1)) exitWith {
	diag_log ["ATTENTION: Couldn't spawn vehicle, fn_spawnvehicle.sqf, the following class does not exist (anymore):", _typev1, "_this:", _this];
	[objNull, [], grpNull]
};

if (_sideorgrp isEqualType sideUnknown) then {
	_grp = [_sideorgrp] call d_fnc_creategroup;
	_newGrp = true;
} else {
	_grp = _sideorgrp;
	_newGrp = false;
};

private "_veh";
private _cfg = configFile>>"CfgVehicles">>_typev1>>"simulation";

private _sim = if (isText _cfg) then {
	toLowerANSI getText(_cfg)
} else {
	private _ar = getArray (_cfg);
	toLowerANSI (_ar # 0)
};

__TRACE_1("","_sim")

if (_sim in ["airplane", "helicopter", "airplanex", "helicopterx", "helicopterrtd"]) then {
	if (count _posv1 == 2) then {
		_posv1 pushBack ((_posv1 # 2) max 300);
	} else {
		_posv1 set [2, (_posv1 # 2) max 300];
	};

	_veh = createVehicle [_typev1, _posv1, [], 0, "FLY"];
	_veh call d_fnc_nodamoff;

	_veh setDir _azi;
	if (getTerrainHeightASL _posv1 < 0) then {
		_veh setPosASL _posv1;
	} else {
		_veh setPosATL _posv1;
	};
	
	if (_sim == "airplanex" || {_sim == "airplane"}) then {
		private _v = velocity _veh;
		_veh setVelocity [
			(_v # 1) * sin _azi - (_v # 0) * cos _azi,
			(_v # 0) * sin _azi + (_v # 1) * cos _azi,
			_v # 2
		];
	};
} else {
	private _basePos = [_posv1 # 0, _posv1 # 1, 0];
	private _spawnPos = [];

	if (_sim in ["ship", "shipx", "submarinex"]) then {
		_spawnPos = _basePos findEmptyPosition [0, 50, _typev1];
		if (_spawnPos isEqualTo [] || {!surfaceIsWater _spawnPos}) then {
			_spawnPos = _basePos;
		};
	} else {
		// 1. Fast path: test original spot (with real vehicle clearance & realistic slope limit)
		private _cand = _basePos findEmptyPosition [0, 12, _typev1];
		if (_cand isNotEqualTo [] && {!surfaceIsWater _cand && {(_cand isFlatEmpty [-1, -1, 0.35, 4, 0, false]) isNotEqualTo []}}) then {
			_spawnPos = _cand;
		};

		// 2. Progressive expanding rings around _basePos (no random-walk drift)
		if (_spawnPos isEqualTo []) then {
			{
				_x params ["_minR", "_maxR", "_maxGrad", "_tries"];
				for "_i" from 1 to _tries do {
					private _probe = _basePos getPos [_minR + random (_maxR - _minR), random 360];
					if (!surfaceIsWater _probe && {(_probe isFlatEmpty [-1, -1, _maxGrad, 4, 0, false]) isNotEqualTo []}) then {
						private _emp = _probe findEmptyPosition [0, 10, _typev1];
						if (_emp isNotEqualTo [] && {!surfaceIsWater _emp && {(_emp isFlatEmpty [-1, -1, _maxGrad, 3, 0, false]) isNotEqualTo []}}) then {
							_spawnPos = _emp;
						};
					};
					if (_spawnPos isNotEqualTo []) exitWith {};
				};
				if (_spawnPos isNotEqualTo []) exitWith {};
			} forEach [
				[10, 30, 0.35, 12],
				[20, 55, 0.48, 16],
				[30, 85, 0.62, 16]
			];
		};

		// 3. Nearby road segment in steep/rocky terrain
		if (_spawnPos isEqualTo []) then {
			private _roads = _basePos nearRoads 75;
			if (_roads isNotEqualTo []) then {
				{
					private _emp = (getPosATL _x) findEmptyPosition [0, 12, _typev1];
					if (_emp isNotEqualTo [] && {!surfaceIsWater _emp}) exitWith {
						_spawnPos = _emp;
					};
				} forEach _roads;
			};
		};

		// 4. Relaxed empty-spot fallback without gradient cap
		if (_spawnPos isEqualTo []) then {
			private _emp = _basePos findEmptyPosition [0, 90, _typev1];
			if (_emp isNotEqualTo [] && {!surfaceIsWater _emp}) then {
				_spawnPos = _emp;
			} else {
				diag_log ["fn_spawnvehicle could not find an empty spot, using original position, vtype:", _typev1, "Original position:", _posv1];
				_spawnPos = _basePos;
			};
		};
	};

	_spawnPos = [_spawnPos # 0, _spawnPos # 1, 0];
	_veh = createVehicle [_typev1, _spawnPos, [], 0, "NONE"];
	_veh call d_fnc_nodamoff;
	if (d_del_crew_always == 1) then {
		_veh allowCrewInImmobile [random 100 > 50, true];
	} else {
		_veh allowCrewInImmobile [false, true];
	};
	//_veh setDir _azi;
	//_veh setVehiclePosition [_veh, [], 0, "NONE"];
};

if (d_del_crew_always == 0) then {
	_nocargo = true;
};
private _crew = [_veh, _grp, _nocargo] call d_fnc_spawnCrew;
__TRACE_1("","_crew")
{
	_x call d_fnc_nodamoff;
} forEach _crew;
_grp addVehicle _veh;
_grp deleteGroupWhenEmpty true;

if (d_del_crew_always == 1) then {
	_veh setUnloadInCombat [true, false];
} else {
	_veh setUnloadInCombat [false, false];
	_veh setVariable ["d_crew", _crew];
};

if (unitIsUAV _veh) then {
	_veh allowCrewInImmobile true;
	_veh setVehicleReceiveRemoteTargets true;
	_veh setVehicleReportRemoteTargets true;
	_veh setVehicleRadar 1;
	_veh setAutonomous true;
	_veh enableVehicleSensor ["manSensorComponent",true];
};

if (_newGrp) then {_grp selectLeader (commander _veh)};

if (_addkills) then {
#ifdef __TT__
	if !(_veh isKindOf "Air") then {
		[_veh, 0, 2, [false, true] select d_with_ace] call d_fnc_setekmode;
	} else {
		[_veh, 0, 3, [false, true] select d_with_ace] call d_fnc_setekmode;
	};
#endif
	if (d_with_ai && {d_with_ranked}) then {
		if !(_veh isKindOf "Air") then {
			[_veh, 4, 2] call d_fnc_setekmode;
		} else {
			[_veh, 4, 3] call d_fnc_setekmode;
		};
	};
};

if !(_veh isKindOf "Ship") then {
	_veh setVariable ["d_drowned", true];
	private _gvecs = _grp getVariable ["d_gvecs", []];
	_gvecs pushBack _veh;
	_grp setVariable ["d_gvecs", _gvecs];
};

if (isNil {_veh getVariable "d_cwcg_inited"}) then {
	if (d_with_ranked) then {
		clearWeaponCargoGlobal _veh;
	};
	clearBackpackCargoGlobal _veh;
};

#ifndef __TT__
[_veh] call d_fnc_addceo;
#endif
__TRACE_1("","_veh")
__TRACE_1("","_crew")
__TRACE_1("","_grp")
[_veh, _crew, _grp]
