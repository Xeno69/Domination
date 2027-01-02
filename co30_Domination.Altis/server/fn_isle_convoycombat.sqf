// Coordinated combat response, escort infantry dismount/remount, and night flares for isle defense convoys
// Uses only Global-Argument commands so it works seamlessly whether groups stay on Server or move to Headless Client.
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params ["_agrp", "_vecs", ["_escortGrp", grpNull]];

if (isNull _agrp) exitWith {};

scriptName "spawn_isle_convoycombat";

private _inCombat = false;
private _lastContact = -999;
private _lastFlare = -999;
private _escortDismounted = false;
private _remountUntil = 0;
private _forceRoad = (missionNamespace getVariable ["d_IsleDefForceFollowRoad", 0]) == 0;
private _prevCrewAlive = count ((units _agrp) select {alive _x});
private _prevEscortAlive = if (!isNull _escortGrp) then {count ((units _escortGrp) select {alive _x})} else {0};
private _prevDmgScore = 0;
{
	if (!isNull _x) then {
		_prevDmgScore = _prevDmgScore + (damage _x) + ([0, 1] select (!canMove _x));
	};
} forEach _vecs;

while {true} do {
	sleep 3;

	private _crewAlive = if (!isNull _agrp) then {(units _agrp) select {alive _x}} else {[]};
	private _escortAlive = if (!isNull _escortGrp) then {(units _escortGrp) select {alive _x}} else {[]};

	if (_crewAlive isEqualTo [] && {_escortAlive isEqualTo []}) exitWith {};

	private _aliveVecs = _vecs select {!isNull _x && {alive _x}};
	private _vLead = if (!isNull _agrp) then {leader _agrp} else {objNull};
	private _eLead = if (!isNull _escortGrp) then {leader _escortGrp} else {objNull};

	// Check for enemy contact
	private _enemy = objNull;
	if (!isNull _vLead && {alive _vLead}) then {
		private _cand = _vLead findNearestEnemy _vLead;
		if (!isNull _cand && {alive _cand && {_cand distance2D _vLead < 580 && {_agrp knowsAbout _cand >= 1.2}}}) then {
			_enemy = _cand;
		};
	};
	if (isNull _enemy && {!isNull _eLead && {alive _eLead}}) then {
		private _cand = _eLead findNearestEnemy _eLead;
		if (!isNull _cand && {alive _cand && {_cand distance2D _eLead < 520 && {_escortGrp knowsAbout _cand >= 1.2}}}) then {
			_enemy = _cand;
		};
	};

	// Detect sudden ambush damage, new immobilization, or casualties even before shooter is identified
	private _crewCount = count _crewAlive;
	private _escortCount = count _escortAlive;
	private _tookCasualty = (_crewCount < _prevCrewAlive) || {_escortCount < _prevEscortAlive};
	_prevCrewAlive = _crewCount;
	_prevEscortAlive = _escortCount;

	private _curDmgScore = 0;
	{
		if (!isNull _x) then {
			_curDmgScore = _curDmgScore + (damage _x) + ([0, 1] select (!canMove _x));
		};
	} forEach _vecs;
	private _newVecDmg = (_curDmgScore - _prevDmgScore) > 0.08;
	_prevDmgScore = _curDmgScore;

	private _underThreat = !isNull _enemy || {_tookCasualty} || {_newVecDmg};

	if (_underThreat) then {
		_lastContact = time;

		if (_remountUntil > 0) then {
			_remountUntil = 0;
			if (!isNull _agrp && {!isNull _vLead && {alive _vLead}}) then {
				_crewAlive doFollow _vLead;
			};
		};

		if (!_inCombat) then {
			_inCombat = true;
			if (!isNull _agrp) then {
				_agrp setVariable ["d_convoy_combat", true];
				_agrp setBehaviour "COMBAT";
				_agrp setCombatMode "RED";
				_agrp setSpeedMode "NORMAL";
			};
			{
				if (local _x) then {
					_x limitSpeed 42;
					if (_x getVariable ["d_uturn_relax", false]) then {
						_x forceFollowRoad _forceRoad;
						_x setVariable ["d_uturn_relax", false];
					};
				};
			} forEach _aliveVecs;
		};

		// Share target intel between vehicle crew and escort infantry
		if (!isNull _enemy) then {
			if (!isNull _agrp) then {_agrp reveal [_enemy, 4]};
			if (!isNull _escortGrp) then {_escortGrp reveal [_enemy, 4]};
		};

		// At night, launch an illumination flare above the ambush / contact point
		if (sunOrMoon < 0.7 && {time - _lastFlare > 95}) then {
			private _flareCenter = if (!isNull _enemy) then {
				getPosATL _enemy
			} else {
				if (!isNull _vLead && {alive _vLead}) then {getPosATL _vLead} else {[]}
			};
			if (_flareCenter isNotEqualTo []) then {
				_lastFlare = time;
				private _gASL = (getTerrainHeightASL _flareCenter) max 0;
				private _fPosASL = [_flareCenter # 0, _flareCenter # 1, _gASL + 145 + random 25];
				private _w = wind;
				private _dx = ((_w # 0) * 0.35) max -1.8 min 1.8;
				private _dy = ((_w # 1) * 0.35) max -1.8 min 1.8;
				[_fPosASL, 3.1, [_dx, _dy], random 360] remoteExecCall ["d_fnc_flare40", [0, -2] select isDedicated];
			};
		};

		// Dismount escort infantry to flank and engage while vehicles provide covering fire
		if (!isNull _escortGrp && {_escortAlive isNotEqualTo []}) then {
			private _mounted = _escortAlive select {!isNull objectParent _x};
			if (_mounted isNotEqualTo []) then {
				{
					if (local _x) then {unassignVehicle _x};
				} forEach _mounted;
				doGetOut _mounted;
				_mounted orderGetIn false;
				_escortDismounted = true;

				for "_w" from (count waypoints _escortGrp - 1) to 0 step -1 do {
					deleteWaypoint [_escortGrp, _w];
				};

				private _refPos = if (!isNull _vLead && {alive _vLead}) then {getPosATL _vLead} else {getPosATL (_escortAlive # 0)};
				private _flankPos = if (!isNull _enemy) then {
					private _ePos = getPosATL _enemy;
					private _dirToEnemy = _refPos getDir _ePos;
					private _flankDir = _dirToEnemy + (selectRandom [-55, 55]);
					_ePos getPos [35 + random 25, _flankDir]
				} else {
					_refPos getPos [40 + random 25, random 360]
				};

				_escortGrp setBehaviour "COMBAT";
				_escortGrp setCombatMode "RED";
				_escortGrp setSpeedMode "FULL";
				_escortGrp setFormation "WEDGE";

				private _sadWp = _escortGrp addWaypoint [_flankPos, 15];
				_sadWp setWaypointType "SAD";
				_sadWp setWaypointCompletionRadius 35;
			};
		};
	} else {
		// Stand down after 90 seconds with no enemy contact and remount surviving escort infantry
		if (_inCombat && {time - _lastContact > 90}) then {
			_inCombat = false;
			if (!isNull _agrp) then {
				_agrp setVariable ["d_convoy_combat", false];
				_agrp setBehaviour "SAFE";
				_agrp setCombatMode "YELLOW";
				_agrp setSpeedMode "NORMAL";
			};

			if (_escortDismounted && {!isNull _escortGrp && {_escortAlive isNotEqualTo []}}) then {
				private _carriers = _aliveVecs select {canMove _x && {(_x emptyPositions "cargo") > 0}};
				if (_carriers isNotEqualTo []) then {
					private _primaryCarrier = _carriers # 0;
					if ((leader _escortGrp) distance2D _primaryCarrier < 280) then {
						for "_w" from (count waypoints _escortGrp - 1) to 0 step -1 do {
							deleteWaypoint [_escortGrp, _w];
						};
						// Do NOT call `_escortGrp addVehicle` (would conflict with `_agrp` driving the vehicle)
						{
							if (local _x) then {_x assignAsCargo _primaryCarrier};
						} forEach _escortAlive;
						_escortGrp setBehaviour "AWARE";
						_escortGrp setSpeedMode "NORMAL";
						_escortAlive orderGetIn true;

						private _getInWp = _escortGrp addWaypoint [getPosATL _primaryCarrier, 0];
						_getInWp setWaypointType "GETIN";
						_getInWp waypointAttachVehicle _primaryCarrier;
						_escortGrp setCurrentWaypoint _getInWp;
						_escortDismounted = false;

						// Pause vehicles briefly on the road so surviving infantry can climb aboard
						if (!isNull _agrp && {_crewAlive isNotEqualTo []}) then {
							doStop _crewAlive;
							_remountUntil = time + 30;
						};
					};
				};
			};
		};

		// Resume road patrol once escort infantry are seated or remount window expires
		if (_remountUntil > 0) then {
			private _allSeated = isNull _escortGrp || {_escortAlive isEqualTo []} || {(_escortAlive findIf {isNull objectParent _x}) == -1};
			if (_allSeated || {time >= _remountUntil}) then {
				_remountUntil = 0;
				if (!isNull _agrp && {!isNull _vLead && {alive _vLead}}) then {
					_crewAlive doFollow _vLead;
				};
			};
		};

		// Active convoy cohesion: pace lead vehicle & allow stuck/reversed followers to U-turn and catch up
		if (!_inCombat && {_remountUntil == 0 && {!isNull _agrp && {!isNull _vLead && {alive _vLead}}}}) then {
			private _moveVecs = _aliveVecs select {canMove _x};
			if (count _moveVecs >= 2) then {
				private _leadVeh = vehicle _vLead;
				if !(_leadVeh in _moveVecs) then {_leadVeh = _moveVecs # 0};
				private _followers = _moveVecs - [_leadVeh];
				private _maxLag = 0;
				private _leadSpd = abs (speed _leadVeh);

				{
					private _f = _x;
					private _lag = _f distance2D _leadVeh;
					if (_lag > _maxLag) then {_maxLag = _lag};

					private _fSpd = abs (speed _f);
					private _dirToLead = _f getDir _leadVeh;
					private _angDiff = abs ((((getDir _f) - _dirToLead + 540) % 360) - 180);

					// If a follower is stopped/reversed (e.g. blocked from U-turning by forceFollowRoad),
					// temporarily relax forceFollowRoad so it can turn around and rejoin the column
					if (_lag > 75 && {_fSpd < 4 && {_angDiff > 95}}) then {
						if (local _f && {_forceRoad && {!(_f getVariable ["d_uturn_relax", false])}}) then {
							_f forceFollowRoad false;
							_f setVariable ["d_uturn_relax", true];
						};
						private _cmdr = effectiveCommander _f;
						if (!isNull _cmdr && {alive _cmdr && {_cmdr != _vLead}}) then {
							_cmdr doFollow _vLead;
						};
					} else {
						if (_f getVariable ["d_uturn_relax", false] && {_angDiff < 60 || {_fSpd > 10}}) then {
							if (local _f) then {
								_f forceFollowRoad _forceRoad;
							};
							_f setVariable ["d_uturn_relax", false];
						};
						if (_lag > 100 && {_fSpd < 2 && {_leadSpd > 8}}) then {
							private _cmdr = effectiveCommander _f;
							if (!isNull _cmdr && {alive _cmdr && {_cmdr != _vLead}}) then {
								_cmdr doFollow _vLead;
							};
						};
					};
				} forEach _followers;

				// If the lead vehicle itself stalls on a tight corner with forceFollowRoad true,
				// briefly relax forceFollowRoad so it can negotiate the bend and resume the column
				if (_leadSpd < 2) then {
					private _leadStall = (_leadVeh getVariable ["d_lead_stall", 0]) + 1;
					_leadVeh setVariable ["d_lead_stall", _leadStall];
					if (_leadStall >= 4 && {local _leadVeh && {_forceRoad && {!(_leadVeh getVariable ["d_uturn_relax", false])}}}) then {
						_leadVeh forceFollowRoad false;
						_leadVeh setVariable ["d_uturn_relax", true];
					};
				} else {
					_leadVeh setVariable ["d_lead_stall", 0];
					if (_leadVeh getVariable ["d_uturn_relax", false] && {_leadSpd > 8}) then {
						if (local _leadVeh) then {
							_leadVeh forceFollowRoad _forceRoad;
						};
						_leadVeh setVariable ["d_uturn_relax", false];
					};
				};

				// Pace the lead vehicle when followers lag behind, restore full patrol speed once reformed
				if (_maxLag > 110) then {
					if (local _leadVeh) then {
						_leadVeh limitSpeed (if (_maxLag > 200) then {16} else {24});
					};
					_agrp setSpeedMode "LIMITED";
				} else {
					if (_maxLag <= 75) then {
						if (local _leadVeh) then {
							_leadVeh limitSpeed 42;
						};
						_agrp setSpeedMode "NORMAL";
					};
				};
			};
		};
	};
};
