//#define __DEBUG__
#include "..\x_setup.sqf"

/*
Guided Missile script V.1.1 created by Barbuse, dec 2016
To use this script add the following code into a trigger:
nul=[target, startLocation, missileType, missileLaunchingHeight] execVM "guidedMissile.sqf"
For exemple, if the target is laser designated by the player:
nul=[laserTarget player, getPos startLocation, "M_Scalpel_AT", 500] execVM "guidedMissile.sqf"
*/

//initializing parameters
params ["_target", "_startPos", "_missileType", "_missileHeight", "_instigator"];
__TRACE_1("","_this")

//if no valid target is found -> exit
private _targetIsArr = _target isEqualType [];
if ((_targetIsArr && {_target isEqualTo []}) || {!_targetIsArr && {isNull _target}}) exitWith {};

private _missileSpeed = 1300;
private _spawnPos = +_startPos;
_spawnPos set [2, _missileHeight];

// Pre-convert AGL/ATL array target once to ASL for accurate guidance over hills
private _targetASLStatic = if (_targetIsArr) then {AGLToASL _target} else {[]};

//creating missile
private _missile = _missileType createVehicle _spawnPos;
if (isNull _missile) exitWith {};
_missile setShotParents [_instigator, _instigator];
__TRACE_3("","_missile","getPos _missile","_missile distance _target")

private _endTime = time + 10;

//adjusting missile vector while flying (33 Hz, pure native 3D vector math, no busy-wait spinlock)
while {alive _missile && {time < _endTime}} do {
	private _tPos = if (_targetIsArr) then {
		_targetASLStatic
	} else {
		if (isNull _target) exitWith {[]};
		getPosASL _target
	};
	if (_tPos isEqualTo []) exitWith {};

	private _mPos = getPosASL _missile;
	if (_mPos distance2D _tPos <= 1) exitWith {};

	private _diff = _tPos vectorDiff _mPos;
	private _dist = vectorMagnitude _diff;
	if (_dist > 5) then {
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

	sleep 0.03;
};
__TRACE_1("","alive _missile")
if (alive _missile) then {
	_missile setDamage 1;
};
