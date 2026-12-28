//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_lpos", "_callero", "_wtype", "_enemy"];

__TRACE_1("","_this")

private _planeClass = if (d_cas_plane_ai isEqualType []) then {selectRandom d_cas_plane_ai} else {d_cas_plane_ai};

__TRACE_1("","_planeClass")

private _planeCfg = configFile >> "CfgVehicles" >> _planeClass;
if !(isClass _planeCfg) exitWith {
	false
};

__TRACE_1("","_planeCfg")

#ifndef __IFA3__
//--- Detect gun
private _weaponTypes = switch (_wtype) do {
	case 0: {["machinegun"]};
	case 1: {["rocketlauncher"]};
	case 2: {["machinegun", "rocketlauncher"]};
	default {[]};
};
#else
private _weaponTypes = switch (_wtype) do {
	case 0: {["machinegun"]};
	case 1;
	case 2: {["vehicleweapon"]};
	default {[]};
};
#endif

__TRACE_1("","_weaponTypes")

private _pylweaps = [];
private _cfg = _planeCfg >> "Components" >> "TransportPylonsComponent" >> "pylons";
if (isClass _cfg) then {
	for "_i" from 0 to (count _cfg - 1) do {
		private _curpylon = _cfg select _i;
		private _tweap = getText (configFile >> "CfgMagazines" >> getText (_curpylon >> "attachment") >> "pylonWeapon");
		__TRACE_1("","_tweap")
		if (_tweap isNotEqualTo "") then {
			_pylweaps pushBackUnique _tweap;
		};
	};
};

private _weapons = [];
{
	__TRACE_2("","_x","_x call bis_fnc_itemType")
	if (toLowerANSI ((_x call BIS_fnc_itemType) # 1) in _weaponTypes) then {
		private _modes = getArray (configFile >> "CfgWeapons" >> _x >> "modes");
		__TRACE_1("","_modes")
		if (_modes isNotEqualTo []) then {
			private _mode = _modes # 0;
			if (_mode == "this") then {_mode = _x};
			_weapons pushBack [_x, _mode];
		};
	};
} forEach (getArray (_planeCfg >> "weapons") + _pylweaps);
__TRACE_1("","_weapons")

if (_weapons isEqualTo []) exitWith {
	false
};

private _callerpos = getPos _callero;

private _logico = d_HeliHEmpty createVehicle [10, 10, 10];
_logico setPos _lpos;
if (alive _enemy && {alive _callero && {_callero knowsAbout _enemy >= 1.5 && {_enemy distance2D _logico < 100}}}) then {
	_logico setPos (getPos _enemy);
};
__TRACE_1("","_logico")

private _posATL = getPosATL _logico;
private _pos = +_posATL;
_pos set [2, (_pos # 2) + (getTerrainHeightASL _pos)];
private _dir = _callerpos getDir _logico;

private _dis = 2500;
private _disSqr = _dis * _dis;
private _alt = 1300;
private _speed = 400 / 3.6;
private _duration = (sqrt (_dis * _dis + _alt * _alt)) / _speed;

//--- Create plane
private _planePos = _pos getPos [_dis, [_dir + 90, _dir - 90] select (random 100 > 50)];
_planePos set [2, (_pos # 2) + _alt];
([_planePos, _dir, _planeClass, (getNumber (_planeCfg >> "side")) call BIS_fnc_sideType] call d_fnc_spawnVehicle) params ["_plane", "_crew", "_group"];

__TRACE_3("","_plane","_crew","_group")

_plane setPosASL _planePos;
if (d_with_dynsim == 0) then {
	_plane setVariable ["d_nodyn", true];
};
_plane move (_pos getPos [_dis, _dir]);
_plane disableAI "move";
_plane disableAI "target";
_plane disableAI "autotarget";
_plane setCombatMode "blue";

private _vectorDir = vectorNormalized (_pos vectorDiff _planePos);
private _velocity = _vectorDir vectorMultiply _speed;
_plane setVectorDir _vectorDir;
[_plane, -90 + atan (_dis / _alt), 0] call BIS_fnc_setPitchBank;
private _vectorUp = vectorUp _plane;

//--- Remove all other weapons
private _wpcmls = _weaponTypes + ["countermeasureslauncher"];
{
	if !(toLowerANSI ((_x call BIS_fnc_itemType) # 1) in _wpcmls) then {
		_plane removeWeapon _x;
	};
} forEach (weapons _plane);

//--- Approach
private _fire = scriptNull;
private _fireNull = true;
private _time = time;
private _offset = [0, 20] select ("missilelauncher" in _weaponTypes);
private _targetPos = _pos vectorAdd [0, 0, _offset];

d_cas_metadata_enemy = [_plane, _planePos, _targetPos, _velocity, _vectorDir, _vectorUp, _time, _duration];

// use eachframe for a smooth approach
["dom_cas_setvelocitytransform_enemy", {call d_fnc_moduleCAS_eachframeAI}, 0.1] call d_fnc_eachframeadd;

private _fireDistSqr = 1300 * 1300;
waitUntil {
	private _fireProgress = _plane getVariable ["fireProgress", 0];

	//--- Update plane position when target helper moved
	if (_fireProgress == 0 && {!isNull _logico && {(getPosATL _logico) distanceSqr _posATL > 0.01 || {_callerpos getDir _logico != _dir}}}) then {
		_posATL = getPosATL _logico;
		_pos = +_posATL;
		_pos set [2, (_pos # 2) + (getTerrainHeightASL _pos)];
		_dir = _callerpos getDir _logico;

		_planePos = _pos getPos [_dis, _dir + 180];
		_planePos set [2, (_pos # 2) + _alt];
		_vectorDir = vectorNormalized (_pos vectorDiff _planePos);
		_velocity = _vectorDir vectorMultiply _speed;
		_plane setVectorDir _vectorDir;
		_vectorUp = vectorUp _plane;
		_targetPos = _pos vectorAdd [0, 0, _offset];

		_plane move (_pos getPos [_dis, _dir]);

		d_cas_metadata_enemy = [_plane, _planePos, _targetPos, _velocity, _vectorDir, _vectorUp, _time, _duration];
	};

	//--- Fire!
	if (_fireNull && {(getPosASL _plane) distanceSqr _pos < _fireDistSqr}) then {
		_fireNull = false;
		_fire = [_plane, _weapons] spawn {
			scriptName "spawn_modulcas2";
			params ["_plane", "_weapons"];
			private _planeDriver = driver _plane;
			private _duration = 3;
			private _endTime = time + _duration;
			waitUntil {
				{
					_planeDriver forceWeaponFire _x;
				} forEach _weapons;
				_plane setVariable ["fireProgress", (1 - ((_endTime - time) / _duration)) max 0 min 1];
				sleep 0.1;
				(time > _endTime || {isNull _plane || {!canMove _plane}})
			};
			sleep 1;
			["dom_cas_setvelocitytransform_enemy"] call d_fnc_eachframeremove;
		};
	};

	sleep 0.1;
	((!_fireNull && {scriptDone _fire}) || {isNull _logico || {isNull _plane || {!canMove _plane}}})
};

// Always clean up EachFrame handler (prevents leak if plane was destroyed before firing)
["dom_cas_setvelocitytransform_enemy"] call d_fnc_eachframeremove;
d_cas_metadata_enemy = [];

if (!isNull _fire && {!scriptDone _fire}) then {
	terminate _fire;
};
if (!isNull _plane && {canMove _plane}) then {
	_plane setVelocity (velocity _plane);
	_plane flyInHeight (_alt * 2);
};

if !(isNull _logico) then {
	sleep 1;
	deleteVehicle _logico;
	waitUntil {
		sleep 0.5;
		isNull _plane || {!canMove _plane || {_plane distanceSqr _pos > _disSqr}}
	};
};

//--- Delete plane
if (isNull _plane || {canMove _plane}) then {
	if (!isNull _plane) then {
		deleteVehicleCrew _plane;
		deleteVehicle _plane;
	};
	deleteVehicle (_crew select {!isNull _x});
	deleteGroup _group;
} else {
	[_plane, _crew, _group] spawn {
		scriptName "spawn_modulcas3";
		params ["_plane", "_crew", "_group"];
		sleep 30;
		if (!isNull _plane) then {
			deleteVehicleCrew _plane;
			deleteVehicle _plane;
		};
		deleteVehicle (_crew select {!isNull _x});
		deleteGroup _group;
	};
};

__TRACE("Done")