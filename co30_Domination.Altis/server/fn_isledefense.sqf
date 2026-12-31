// by Xeno (upgraded fast watchdog, auto-unstuck, and Main Target re-routing for isle defense convoys)
//#define __DEBUG__
#include "..\x_setup.sqf"

#ifndef __DEBUG__
sleep 60.321;
#else
sleep 5;
d_all_igrps_vecs = [];
#endif

d_old_old_start = [0, 0, 0];

private _fnc_hasPlayerNear = {
	params ["_pos", "_dist"];
	if (_pos isEqualTo []) exitWith {false};
	((allPlayers - entities "HeadlessClient_F") findIf {!(_x isKindOf "VirtualMan_F") && {_x distance2D _pos < _dist}}) != -1
};

private _fnc_cleanupConvoy = {
	params ["_agrp", "_units", "_vecs", ["_escortGrp", grpNull]];
	{
		if (!isNull _x) then {
			_x call d_fnc_DelVecAndCrew;
			sleep 0.01;
		};
	} forEach _vecs;
	sleep 0.05;
	{
		if (!isNull _x) then {deleteVehicle _x};
	} forEach _units;
	if (!isNull _escortGrp) then {
		{deleteVehicle _x} forEach (units _escortGrp);
		deleteGroup _escortGrp;
	};
	if (!isNull _agrp) then {
		{deleteVehicle _x} forEach (units _agrp);
		deleteGroup _agrp;
	};
};

private _fnc_tryUnstuck = {
	params ["_agrp", "_moveVecs"];
	private _leadVeh = _moveVecs # 0;
	private _roads = (getPosATL _leadVeh) nearRoads 150;
	if (_roads isNotEqualTo [] && {local _leadVeh}) then {
		private _r = _roads # 0;
		private _rPos = getPosATL _r;
		private _conn = roadsConnectedTo [_r, true];
		private _rDir = if (_conn isNotEqualTo []) then {_r getDir (_conn # 0)} else {getDir _leadVeh};
		{
			if (local _x) then {
				private _off = _rPos getPos [22 * _forEachIndex, (_rDir + 180) % 360];
				private _emp = _off findEmptyPosition [0, 18, typeOf _x];
				if (_emp isNotEqualTo [] && {!surfaceIsWater _emp}) then {
					_x setVelocity [0, 0, 0];
					_x setDir _rDir;
					_x setPosATL _emp;
				};
			};
		} forEach _moveVecs;
	};
	// Advance waypoint so AI stops retrying a blocked corner
	private _wps = waypoints _agrp;
	if (count _wps > 1) then {
		private _curIdx = currentWaypoint _agrp;
		private _nextIdx = (_curIdx + 1) % (count _wps - 1);
		_agrp setCurrentWaypoint [_agrp, _nextIdx];
	};
};

private _isle_grps = [];
for "_i" from 1 to (d_with_isledefense # 4) do {
	_isle_grps pushBack (call d_fnc_make_isle_grp);
	sleep 3.012;
};
__TRACE_1("","_isle_grps")

while {true} do {
#ifndef __DEBUG__
	sleep 45;
#else
	sleep 10;
#endif
	private _hasMT = !isNil "d_cur_tgt_pos" && {d_cur_tgt_pos isEqualType [] && {count d_cur_tgt_pos >= 2 && {d_cur_tgt_pos isNotEqualTo [0, 0, 0]}}};

	{
		__TRACE_1("","_x")
		if (count _x == 4) then {
			_x params ["_agrp", "_units", "_vecs", "_escortGrp"];
			private _scheduleReplace = -1;
#ifdef __DEBUG__
			d_all_igrps_vecs append _vecs;
#endif
			private _hasCrew = !isNull _agrp && {((units _agrp) findIf {alive _x}) != -1};
			private _moveVecs = _vecs select {!isNull _x && {alive _x && {canMove _x}}};

			if (!_hasCrew || {_moveVecs isEqualTo []}) then {
				_scheduleReplace = time + 90 + random 60;
			} else {
				private _inCombat = _agrp getVariable ["d_convoy_combat", false];
				private _vLeadUnit = leader _agrp;
				private _leadVeh = if (!isNull _vLeadUnit && {alive _vLeadUnit && {(vehicle _vLeadUnit) in _moveVecs}}) then {
					vehicle _vLeadUnit
				} else {
					_moveVecs # 0
				};

				// Re-route or recycle convoy when the active Main Target moves to a new region
				if (_hasMT && {!_inCombat}) then {
					private _routeMt = _agrp getVariable ["d_convoy_mt_pos", [0, 0, 0]];
					if (_routeMt distance2D d_cur_tgt_pos > 1500) then {
						if (_leadVeh distance2D d_cur_tgt_pos > 5500 && {!([getPosATL _leadVeh, 1200] call _fnc_hasPlayerNear)}) then {
							_scheduleReplace = time;
						} else {
							[_agrp, getPosATL _leadVeh, 0, getDir _leadVeh] call d_fnc_isle_patrolroute;
						};
					};
				};

				// Fast stuck detection & straggler recovery across ALL movable vehicles (paused while fighting)
				if (_scheduleReplace < 0 && {!_inCombat}) then {
					private _leadPos = getPosATL _leadVeh;
					private _leadDir = getDir _leadVeh;
					private _maxStrikes = 0;
					private _followerSlot = 0;

					{
						private _v = _x;
						private _prevPos = _v getVariable ["d_cur_pos", [0, 0, 0]];
						private _moved = _v distance2D _prevPos;
						private _sep = if (_v == _leadVeh) then {0} else {_v distance2D _leadVeh};
						if (_v != _leadVeh) then {_followerSlot = _followerSlot + 1};

						if (_moved < 35 || {_sep > 350}) then {
							private _strikes = (_v getVariable ["d_stuck_strikes", 0]) + 1;
							_v setVariable ["d_stuck_strikes", _strikes];
							if (_strikes > _maxStrikes) then {_maxStrikes = _strikes};

							// If a follower split off or froze behind while leader kept driving, snap it neatly back into column
							if (_v != _leadVeh && {_strikes >= 2 && {local _v && {!([getPosATL _v, 800] call _fnc_hasPlayerNear) && {!([_leadPos, 800] call _fnc_hasPlayerNear)}}}}) then {
								private _rejoinPos = _leadPos getPos [26 * _followerSlot, (_leadDir + 180) % 360];
								private _rejoinRoads = _rejoinPos nearRoads 60;
								if (_rejoinRoads isNotEqualTo []) then {
									_rejoinPos = getPosATL (_rejoinRoads # 0);
								};
								private _emp = _rejoinPos findEmptyPosition [0, 18, typeOf _v];
								if (_emp isNotEqualTo [] && {!surfaceIsWater _emp}) then {
									_v setVelocity [0, 0, 0];
									_v setDir _leadDir;
									_v setPosATL _emp;
									_v setVariable ["d_stuck_strikes", 0];
									_v setVariable ["d_cur_pos", getPosASL _v];
									private _cmdr = effectiveCommander _v;
									if (!isNull _cmdr && {alive _cmdr && {!isNull _vLeadUnit && {_cmdr != _vLeadUnit}}}) then {
										_cmdr doFollow _vLeadUnit;
									};
								};
							};
						} else {
							_v setVariable ["d_stuck_strikes", 0];
							_v setVariable ["d_cur_pos", getPosASL _v];
						};
					} forEach _moveVecs;

					private _leadStrikes = _leadVeh getVariable ["d_stuck_strikes", 0];
					if (_leadStrikes == 2 && {!([_leadPos, 800] call _fnc_hasPlayerNear)}) then {
						[_agrp, _moveVecs] call _fnc_tryUnstuck;
					};
					if (_leadStrikes >= 4 || {_maxStrikes >= 5}) then {
						_scheduleReplace = time + 30 + random 30;
					};
				};
			};

			if (_scheduleReplace >= 0) then {
				_x pushBack _scheduleReplace;
			};
		} else {
			if (count _x >= 5 && {time >= (_x # 4)}) then {
				_x params ["_agrp", "_units", "_vecs", "_escortGrp"];
				private _leadPos = [];
				private _lead = if (!isNull _agrp) then {leader _agrp} else {objNull};
				if (!isNull _lead && {alive _lead}) then {
					_leadPos = getPosATL _lead;
				} else {
					private _idx = _units findIf {!isNull _x && {alive _x}};
					if (_idx != -1) then {
						_leadPos = getPosATL (_units # _idx);
					} else {
						_idx = _vecs findIf {!isNull _x && {alive _x}};
						if (_idx != -1) then {
							_leadPos = getPosATL (_vecs # _idx);
						};
					};
				};

				if !([_leadPos, 1000] call _fnc_hasPlayerNear) then {
					[_agrp, _units, _vecs, _escortGrp] call _fnc_cleanupConvoy;
					_isle_grps set [_forEachIndex, call d_fnc_make_isle_grp];
					sleep 3.012;
				};
			};
		};
		sleep 1.5;
	} forEach _isle_grps;
};
