//#define __DEBUG__
#include "..\x_setup.sqf"

#define EYE_HEIGHT 1.53

// runs awareness for one unit (optimized: checks pre-filtered players/UAVs instead of unfiltered nearEntities)
if (!alive (_this # 0)) exitWith {};

params [
	"_unit",
	"_targetSideArray",
	"_awarenessRadius",
	"_pursueRadius",
	"_isAggressiveShoot",
	"_isQuickAmmo",
	["_validPlayers", nil],
	["_validUavs", nil],
	["_nightorfog", -1]
];

private _isSniper = _unit getVariable ["d_is_sniper", false];

if (_isSniper && {d_snp_aware > 0}) then {
	_awarenessRadius = if (d_snp_aware == 1) then { 1200 } else { d_snp_aware };
};

if (_awarenessRadius <= 0) exitWith {};
if (_nightorfog < 0) then {
	_nightorfog = call d_fnc_nightfograin;
};

_unit disableAI "TARGET";
private _startingPosition = _unit getVariable "startingPosition";
if (isNil "_startingPosition") then {
	_startingPosition = getPosATL _unit;
	_unit setVariable ["startingPosition", _startingPosition];
};

private _lastMoveOrder = _unit getVariable ["lastMoveOrder", 0];
private _lastAmmoRefill = _unit getVariable ["lastAmmoRefill", 0];
private _executingOccupyCommand = _unit getVariable ["executingOccupyCommand", false];
private _fired = _unit getVariable ["fired", false];
private _bodyPositionNext = _unit getVariable ["bodyPositionNext", 0];

private _detectionRadius = _awarenessRadius min 2000;
if (_nightorfog == 1) then {
	_detectionRadius = if (_isSniper) then {
		(_detectionRadius * 0.6) max (_detectionRadius min 150)
	} else {
		(_detectionRadius * 0.5) max (_detectionRadius min 75)
	};
};
private _moveOrderInterval = 30;
private _ammoRefillInterval = 15;

if (_unit getVariable ["ammoCount", 0] > _unit ammo (primaryWeapon _unit) || {_unit getVariable ["magazineCount", 0] > count (magazinesAmmo _unit)}) then {
	_fired = true;
	_unit setVariable ["fired", true];
	_unit setVariable ["lastFired", time];
	_executingOccupyCommand = false;
	_unit setVariable ["executingOccupyCommand", false];
};

if (_fired && {_isQuickAmmo == 1 || {_isSniper}}) then {
	if ((time - _lastAmmoRefill) > _ammoRefillInterval) then {
		_unit setVehicleAmmo 1;
		private _secW = secondaryWeapon _unit;
		if (_secW isNotEqualTo "") then {
			private _testIsRocket = getText (configFile >> "CfgWeapons" >> _secW >> "cursor");
			if (_testIsRocket in ["missile", "rocket"]) then {
				private _mags = getArray (configFile >> "CfgWeapons" >> _secW >> "magazines");
				if (_mags isNotEqualTo []) then {
					private _rocket = _mags # 0;
					if !(_rocket in backpackItems _unit) then {
						_unit addItemToBackpack _rocket;
					};
				};
			};
		};
		_lastAmmoRefill = time;
		_unit setVariable ["lastAmmoRefill", time];
	};
};

if (!_fired && {_isSniper && {time > _bodyPositionNext}}) then {
	switch (unitPos _unit) do {
		case "AUTO";
		case "UP": {
			_unit setUnitPos "DOWN";
			_unit setVariable ["bodyPositionNext", time + ((ceil random 40) max 7)];
		};
		case "DOWN": {
			_unit setUnitPos "MIDDLE";
			_unit setVariable ["bodyPositionNext", time + 3 + (random 3)];
		};
		case "MIDDLE": {
			_unit setUnitPos "UP";
			_unit setVariable ["bodyPositionNext", time + 3 + (random 3)];
		};
	};
};

// Fallback if called directly without pre-filtered arrays
if (isNil "_validPlayers") then {
	_validPlayers = (allPlayers - entities "HeadlessClient_F") select {
		alive _x && {side (group _x) in _targetSideArray && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}
	};
};
if (isNil "_validUavs") then {
	_validUavs = allUnitsUAV select { alive _x && {side (group _x) in _targetSideArray} };
};

private _Dtargets = [];
private _inAir = (vehicle _unit) isKindOf "Air";

if (!_inAir) then {
	private _nearHearDist = (_detectionRadius * 0.35) min 85;
	{
		private _dist = _x distance2D _unit;
		if (_dist <= _detectionRadius && {alive _x && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}) then {
			if ([_unit, _x] call d_fnc_isvisible) then {
				_unit reveal [_x, [2.5, 3.5] select _isSniper];
				_Dtargets pushBack [_dist, _x];
			} else {
				if (_dist <= _nearHearDist) then {
					if ((_unit knowsAbout _x) < 1.2) then {
						_unit reveal [_x, 1.2];
					};
					_Dtargets pushBack [_dist, _x];
				} else {
					if ((_unit knowsAbout _x) >= 1.5) then {
						_Dtargets pushBack [_dist, _x];
					};
				};
			};
		};
	} forEach _validPlayers;
};

{
	if (alive _x && {_x distance2D _unit < 20}) then {
		_x setCaptive false;
	};
} forEach _validUavs;

if (d_civ_massacre) then {
	{
		if (alive _x && {side _x == civilian}) then {
			_Dtargets pushBack [_x distance2D _unit, _x];
		};
	} forEach (_unit nearEntities ["CAManBase", 75]);
};

private _isDoingSuppressiveFire = false;

if (_Dtargets isNotEqualTo []) then {
	_Dtargets sort true;
	private _targets = _Dtargets apply {_x # 1};
	if (d_priority_targets isNotEqualTo []) then {
		private _prio = d_priority_targets # 0;
		if (!isNull _prio && {alive _prio}) then {
			_targets = [_prio] + (_targets - [_prio]);
		};
	};

	if (_isAggressiveShoot > 0) then {
		{
			if (!(_x getVariable ["xr_pluncon", false]) && {[_unit, _x] call d_fnc_isvisible}) exitWith {
				if (alive _x && {side _x == civilian}) then {
					_x addRating -10000;
					_x forceSpeed -1;
				};
				_unit setVariable ["ammoCount", _unit ammo (primaryWeapon _unit)];
				_unit setVariable ["magazineCount", count (magazinesAmmo _unit)];
				_isDoingSuppressiveFire = true;
				_unit doTarget _x;
				if (_isSniper) then {
					_unit doFire _x;
				} else {
					private _rpg_is_forceable = false;
					private _secMags = secondaryWeaponMagazine _unit;
					if (_secMags isNotEqualTo []) then {
						private _rpg_ammo = _secMags # 0;
						private _laser_lock = getNumber (configFile >> "CfgAmmo" >> _rpg_ammo >> "laserLock");
						if (_laser_lock == 0 && {(toLowerANSI (secondaryWeapon _unit)) find "titan" == -1}) then {
							_rpg_is_forceable = true;
						};
					};
					private _distTgt = _unit distance2D _x;
					if (d_ai_aggressiveshoot == 2
						&& {_rpg_is_forceable}
						&& {!(_unit getVariable ["d_is_force_shooting", false])}
						&& {(time - (_unit getVariable ["d_force_fire_rpg_last_attempt_ts", 0])) > 197}
						&& {_distTgt > 85 && {_distTgt < (650 min _awarenessRadius)}}
						&& {(currentWeapon _unit) isNotEqualTo (secondaryWeapon _unit)}) then {
						[_unit, _x] spawn d_fnc_force_fire_rpg;
					} else {
						if !(_unit getVariable ["d_is_force_shooting", false]) then {
							_unit doSuppressiveFire (getPosASL _x);
						};
					};
				};
			};
		} forEach _targets;
	};

	if (!_isDoingSuppressiveFire && {!(_unit getVariable ["d_is_force_shooting", false])}) then {
		private _target_move_dest = _targets # 0;
		private _inMtBounds = d_cur_tgt_pos isEqualTo [] || {(_target_move_dest distance2D d_cur_tgt_pos) <= ((d_cur_target_radius max 200) + 80)};
		if (_inMtBounds && {d_priority_targets isNotEqualTo [] || {_pursueRadius > 0 && {_target_move_dest distance2D _unit < _pursueRadius}}}) then {
			if ((time - _lastMoveOrder) > _moveOrderInterval) then {
				_unit doMove (getPosATL _target_move_dest);
				_unit setCombatMode "RED";
				(group _unit) setSpeedMode "FULL";
				_unit setVariable ["lastMoveOrder", time];
				_unit setVariable ["executingOccupyCommand", false];
			};
		};
	};
} else {
	if (!_isSniper && {leader _unit == _unit}) then {
		private _grp = group _unit;
		if ((time - _lastMoveOrder) > _moveOrderInterval && {!_executingOccupyCommand && {!isNull _grp && {(getPos _unit distance [0, 0, 0]) > 0 && {(getPosATL _unit distance _startingPosition) > 10}}}}) then {
			_grp setCombatMode "YELLOW";
			_grp setSpeedMode "NORMAL";
			if (count (waypoints _unit) > 0) then {
				[getPosATL _unit, units _unit, 199, false, true, true, true, 1, true] call d_fnc_Zen_OccupyHouse;
				_unit setVariable ["executingOccupyCommand", true];
			} else {
				if (((getPosATL _unit) distance2D _startingPosition) > 3) then {
					[_startingPosition, units _unit, 99, false, false, true, true, 1, true] call d_fnc_Zen_OccupyHouse;
					_unit setVariable ["executingOccupyCommand", true];
				};
			};
			_unit setVariable ["lastMoveOrder", time];
		};
	};
};
