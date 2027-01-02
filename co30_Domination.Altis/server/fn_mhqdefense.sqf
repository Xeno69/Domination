// Active defense reaction for the enemy Mobile Forces HQ at the Main Target:
// - Monitors damage, capture progress, or close player approach
// - Triggers alarm & alert notification, night illumination flare (or red signal flare by day)
// - Rallies nearby enemy infantry & vehicle patrols (within 240 m) and shares attacker intel
// - Dispatches a one-time emergency QRF counterattack squad (+ light vehicle when armor is enabled)
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params ["_mhq", "_mhqPos", "_trg_center", "_mtradius"];

if (isNull _mhq) exitWith {};

scriptName "spawn_mhq_defense";

// Wait briefly until Main Target initial spawn settles
sleep 6;

private _alarmTriggered = false;

while {
	!_alarmTriggered
	&& {!isNull _mhq
	&& {alive _mhq
	&& {!(missionNamespace getVariable ["d_mt_mobile_hq_down", true])
	&& {!(missionNamespace getVariable ["d_mt_done", true])}}}}
} do {
	private _allPl = (allPlayers - entities "HeadlessClient_F") select {
		alive _x
		&& {!(_x isKindOf "VirtualMan_F")
		&& {!(_x getVariable ["xr_pluncon", false])
		&& {!(_x getVariable ["ace_isunconscious", false])}}}
	};

	private _triggered = (damage _mhq > 0.02)
		|| {(_mhq getVariable ["d_damt", 0]) > 0}
		|| {(_mhq getVariable ["d_taketime", 0]) > 0};

	if (!_triggered) then {
		_triggered = (_allPl findIf {
			_x distance2D _mhqPos <= 28 && {((getPosATL _x) # 2) < 35}
		}) != -1;
	};

	if (_triggered) exitWith {
		_alarmTriggered = true;
		_mhq setVariable ["d_mhq_alarm", true, true];

		// 1. Alert living, conscious players near the Main Target + 3D alarm sound
		private _mtPlayers = _allPl select {_x distance2D _trg_center <= (_mtradius + 450)};
		if (_mtPlayers isNotEqualTo []) then {
			["mhq_alarm", getPosASL _mhq] remoteExecCall ["d_fnc_radiotowerfx_event", _mtPlayers];
		};

		// 2. Illumination flare at night (or red emergency signal flare in daylight)
		if (sunOrMoon < 0.8) then {
			private _gASL = (getTerrainHeightASL _mhqPos) max 0;
			private _fPosASL = [_mhqPos # 0, _mhqPos # 1, _gASL + 145 + random 20];
			private _w = wind;
			private _dx = ((_w # 0) * 0.35) max -1.8 min 1.8;
			private _dy = ((_w # 1) * 0.35) max -1.8 min 1.8;
			[_fPosASL, 3.0, [_dx, _dy], random 360] remoteExecCall ["d_fnc_flare40", [0, -2] select isDedicated];
		} else {
			if (isClass (configFile >> "CfgAmmo" >> "F_40mm_Red")) then {
				private _flarePos = (getPosATL _mhq) vectorAdd [0, 0, 12];
				private _flare = createVehicle ["F_40mm_Red", _flarePos, [], 0, "CAN_COLLIDE"];
				_flare setVelocity [random 4 - 2, random 4 - 2, 22];
			};
		};

		// Identify close attackers to reveal to defending forces
		private _attackers = _allPl select {_x distance2D _mhqPos <= 160 && {((getPosATL _x) # 2) < 50}};

		// 3. Rally up to 3 nearby enemy infantry groups and 1 vehicle group (within 240 m) to defend the MHQ
		private _pulledInf = 0;
		private _pulledVeh = 0;
		{
			if (_pulledInf >= 3 && {_pulledVeh >= 1}) exitWith {};
			if (side _x == d_side_enemy && {!(_x getVariable ["d_PATR_ISLE", false])}) then {
				private _ldr = leader _x;
				if (!isNull _ldr && {alive _ldr && {_ldr distance2D _mhqPos > 22 && {_ldr distance2D _mhqPos <= 240}}}) then {
					private _inVeh = !isNull objectParent _ldr;
					private _veh = objectParent _ldr;
					private _isValidVeh = _inVeh && {!(_veh isKindOf "Air") && {!(_veh isKindOf "StaticWeapon") && {canMove _veh}}};

					if (!_inVeh && {_pulledInf < 3 && {_ldr checkAIFeature "PATH"}}) then {
						for "_w" from (count waypoints _x - 1) to 0 step -1 do {
							deleteWaypoint [_x, _w];
						};
						private _wp = _x addWaypoint [_mhqPos, 18];
						_wp setWaypointType "SAD";
						_wp setWaypointBehaviour "COMBAT";
						_wp setWaypointSpeed "FULL";
						_x setCombatMode "RED";
						_x setCurrentWaypoint _wp;
						private _grp = _x;
						{_grp reveal [_x, 4]} forEach _attackers;
						_pulledInf = _pulledInf + 1;
					} else {
						if (_isValidVeh && {_pulledVeh < 1}) then {
							for "_w" from (count waypoints _x - 1) to 0 step -1 do {
								deleteWaypoint [_x, _w];
							};
							private _wp = _x addWaypoint [_mhqPos, 35];
							_wp setWaypointType "SAD";
							_wp setWaypointBehaviour "COMBAT";
							_wp setWaypointSpeed "NORMAL";
							_x setCombatMode "RED";
							_x setCurrentWaypoint _wp;
							private _grp = _x;
							{_grp reveal [_x, 4]} forEach _attackers;
							_pulledVeh = _pulledVeh + 1;
						};
					};
				};
			};
		} forEach allGroups;

		// 4. One-time Emergency QRF counterattack squad (infantry + optional light vehicle)
		// Pick spawn direction opposite the attackers (or towards MT center) so QRF never pops on top of players
		private _qrfDir = if (_attackers isNotEqualTo []) then {
			((_attackers # 0) getDir _mhqPos)
		} else {
			_mhqPos getDir _trg_center
		};

		private _infSpawnPos = [];
		for "_try" from 1 to 18 do {
			private _cand = _mhqPos getPos [55 + random 40, (_qrfDir + (random 120) - 60) % 360];
			if (
				!surfaceIsWater _cand
				&& {(_allPl findIf {_x distance2D _cand < 45}) == -1}
			) then {
				private _flat = _cand isFlatEmpty [-1, -1, 0.55, 3, 0, false];
				if (_flat isNotEqualTo []) exitWith {
					_infSpawnPos = _flat;
				};
			};
		};

		if (_infSpawnPos isNotEqualTo []) then {
			private _infPool = ["allmen", d_enemy_side_short] call d_fnc_getunitlistm;
			if (_infPool isNotEqualTo []) then {
				private _qrfGrp = [d_side_enemy] call d_fnc_creategroup;
				_qrfGrp deleteGroupWhenEmpty true;
				private _qrfCnt = 4 + floor random 2;
				private _qrfUnits = [_infSpawnPos, _infPool, _qrfGrp, true, false, _qrfCnt, false] call d_fnc_makemgroup;
				if (_qrfUnits isNotEqualTo []) then {
					d_delinfsm append _qrfUnits;
					_qrfGrp setVariable ["d_mt_leash", true];
					_qrfGrp setBehaviour "COMBAT";
					_qrfGrp setCombatMode "RED";
					_qrfGrp setSpeedMode "FULL";
					_qrfGrp setFormation "WEDGE";
					{_qrfGrp reveal [_x, 4]} forEach _attackers;

					private _wp = _qrfGrp addWaypoint [_mhqPos, 20];
					_wp setWaypointType "SAD";
					_wp setWaypointCompletionRadius 25;
					_qrfGrp setCurrentWaypoint _wp;
					_qrfGrp call d_fnc_addgrp2hc;
				};
			};
		};

		// Optional light QRF vehicle when armor is enabled
		if (d_WithLessArmor != 1) then {
			private _vehSpawnPos = [];
			for "_try" from 1 to 18 do {
				private _cand = _mhqPos getPos [80 + random 55, (_qrfDir + (random 140) - 70) % 360];
				if (
					!surfaceIsWater _cand
					&& {(_allPl findIf {_x distance2D _cand < 65}) == -1}
				) then {
					private _roads = _cand nearRoads 45;
					if (_roads isNotEqualTo []) exitWith {
						_vehSpawnPos = getPosATL (_roads # 0);
					};
					private _flat = _cand isFlatEmpty [-1, -1, 0.4, 6, 0, false];
					if (_flat isNotEqualTo []) exitWith {
						_vehSpawnPos = _flat;
					};
				};
			};

			if (_vehSpawnPos isNotEqualTo []) then {
				private _vCat = selectRandom ["jeep_mg", "jeep_gl", "wheeled_apc"];
				private _vClass = [_vCat, d_enemy_side_short] call d_fnc_getunitlistv;
				if (!(_vClass isEqualType "") || {_vClass isEqualTo ""}) then {
					_vClass = ["jeep_mg", d_enemy_side_short] call d_fnc_getunitlistv;
				};
				if (_vClass isEqualType "" && {_vClass isNotEqualTo ""}) then {
					private _vGrp = [d_side_enemy] call d_fnc_creategroup;
					_vGrp deleteGroupWhenEmpty true;
					private _reta = [1, _vehSpawnPos, _vClass, _vGrp, _vehSpawnPos getDir _mhqPos, false, false, false, true] call d_fnc_makevgroup;
					private _qVecs = _reta # 0;
					private _qCrew = _reta # 1;
					if (_qVecs isNotEqualTo [] && {!isNull (_qVecs # 0)}) then {
						d_delvecsmt append _qVecs;
						d_delinfsm append _qCrew;
						_vGrp setVariable ["d_mt_leash", true];
						_vGrp setVariable ["d_is_v_gr", true];
						_vGrp setBehaviour "COMBAT";
						_vGrp setCombatMode "RED";
						_vGrp setSpeedMode "NORMAL";
						{_vGrp reveal [_x, 4]} forEach _attackers;

						private _wp = _vGrp addWaypoint [_mhqPos, 30];
						_wp setWaypointType "SAD";
						_wp setWaypointCompletionRadius 35;
						_vGrp setCurrentWaypoint _wp;
						_vGrp call d_fnc_addgrp2hc;
					};
				};
			};
		};
	};

	sleep 2;
};
