//#define __DEBUG__
#include "..\x_setup.sqf"

// guide a bomb with just one guidance "push" ie-- no guidance after being launched
// see also fn_moduleCAS_guidedmissile.sqf for a continuously guided bomb

//initializing parameters
params ["_target", "_startPos", "_missileType", ["_missileHeight", 500], "_instigator", ["_missileSpeed", 1300], ["_perSecondsChecks", 100], ["_minimalGuidance", false]];
__TRACE_1("","_this")

private _targetPos = if (_target isEqualType []) then {
	_target
} else {
	if (isNull _target) then {[]} else {getPosASL _target}
};

//if no valid target or ammo is found -> exit
if (_targetPos isEqualTo [] || {_missileType isEqualTo ""}) exitWith {};

private _spawnPos = +_startPos;
if (_missileHeight > 0) then {
	_spawnPos set [2, _missileHeight];
};

//creating missile
private _missile = _missileType createVehicle _spawnPos;
if (isNull _missile) exitWith {};
_missile setShotParents [_instigator, _instigator];

private _diff = _targetPos vectorDiff (getPosASL _missile);
private _dist = vectorMagnitude _diff;
if (_dist > 0.1) then {
	private _vDir = _diff vectorMultiply (1 / _dist);
	private _vSide = _vDir vectorCrossProduct [0, 0, 1];
	private _vUp = if (vectorMagnitude _vSide > 0.001) then {
		vectorNormalized (_vSide vectorCrossProduct _vDir)
	} else {
		[0, 1, 0]
	};
	_missile setVectorDirAndUp [_vDir, _vUp];
	_missile setVelocity (_vDir vectorMultiply _missileSpeed);
};

if (canSuspend) then {
	sleep 7;
	if (alive _missile) then {
		_missile setDamage 1;
	};
} else {
	_missile spawn {
		scriptName "spawn_guidedmissile2_cleanup";
		sleep 7;
		if (alive _this) then {
			_this setDamage 1;
		};
	};
};
