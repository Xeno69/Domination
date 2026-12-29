// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

private _cur_state = call d_fnc_nightfograin;

#ifndef __DEBUG__
private _weatherInterval = 300;
private _leashInterval = 45;
#else
private _weatherInterval = 5;
private _leashInterval = 10;
#endif

private _nextWeatherCheck = time + _weatherInterval;

sleep _leashInterval;

while {true} do {
	// 1. Dynamic night/fog/rain skill adjustment (skips Air vehicles and UAVs)
	if (time >= _nextWeatherCheck) then {
		_nextWeatherCheck = time + _weatherInterval;
		private _new_state = call d_fnc_nightfograin;
		if (_cur_state != _new_state) then {
			_cur_state = _new_state;
			{
				private _objp = objectParent _x;
				if (isNull _objp || {!(_objp isKindOf "Air") && {!unitIsUAV _objp}}) then {
					[_x, _new_state] call d_fnc_changeskill;
				};
				sleep 0.3;
			} forEach ((units d_side_enemy) select {alive _x});
		};
	};

	// 2. Main Target leash (server-only): pull wandering MT ground groups/vehicles back into the AO
	if (isServer && {!(missionNamespace getVariable ["d_mt_done", true]) && {!(missionNamespace getVariable ["d_target_clear", true]) && {(missionNamespace getVariable ["d_cur_tgt_pos", []]) isNotEqualTo []}}}) then {
		private _mtPos = +(missionNamespace getVariable ["d_cur_tgt_pos", []]);
		private _mtRad = (missionNamespace getVariable ["d_cur_target_radius", 300]) max 200;
		private _maxDist = _mtRad + 100;
		private _returnRad = (_mtRad * 0.55) max 80;

		{
			if (side _x == d_side_enemy && {_x getVariable ["d_mt_leash", false] && {!(_x getVariable ["d_PATR_ISLE", false])}}) then {
				private _ldr = leader _x;
				if (!isNull _ldr && {alive _ldr && {simulationEnabled _ldr && {!(_ldr getVariable ["d_is_sniper", false])}}}) then {
					private _veh = vehicle _ldr;
					if (!(_veh isKindOf "Air") && {!(_veh isKindOf "Ship") && {!(_veh isKindOf "StaticWeapon") && {!unitIsUAV _veh && {_veh == _ldr || {canMove _veh}}}}}) then {
						if ((_ldr distance2D _mtPos) > _maxDist && {(time - (_x getVariable ["d_mt_leash_ts", -999])) > 40}) then {
							_x setVariable ["d_mt_leash_ts", time];
							_x allowFleeing 0;

							private _retPos = [_mtPos, _returnRad, 0, 0.7, 0, false, false] call d_fnc_GetRanPointCircle;
							if (_retPos isEqualTo []) then {
								_retPos = [_mtPos # 0, _mtPos # 1, 0];
							};

							_x setBehaviour "AWARE";
							_x setCombatMode "YELLOW";
							_x setSpeedMode (["FULL", "NORMAL"] select (_veh != _ldr));

							private _wps = waypoints _x;
							private _curIdx = currentWaypoint _x;
							if (_curIdx < count _wps) then {
								if ((waypointPosition [_x, _curIdx]) distance2D _mtPos > _maxDist) then {
									[_x, _curIdx] setWaypointPosition [_retPos, 25];
								};
							} else {
								if (_wps isNotEqualTo []) then {
									private _lastIdx = (count _wps) - 1;
									[_x, _lastIdx] setWaypointPosition [_retPos, 25];
									[_x, _lastIdx] setWaypointType "MOVE";
									_x setCurrentWaypoint [_x, _lastIdx];
								} else {
									private _wp = _x addWaypoint [_retPos, 25];
									_wp setWaypointType "MOVE";
								};
							};

							private _aliveUnits = (units _x) select {alive _x};
							if (local _x) then {
								_aliveUnits doMove _retPos;
							} else {
								[_aliveUnits, _retPos] remoteExecCall ["doMove", groupOwner _x];
							};
						};
					};
				};
				sleep 0.05;
			};
		} forEach allGroups;
	};

	sleep _leashInterval;
};