//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_lpos", "_caller", "_wtype"];

__TRACE_1("","_this")

private _callero = objectFromNetId _caller;
private _side = side (group _callero);

#ifndef __TT__
if (!isServer || {!d_cas_available}) exitWith {};
d_cas_available = false;
publicVariable "d_cas_available";
#else
if (!isServer || {_side == blufor && {!d_cas_available_w}}) exitWith {};
if (_side == opfor && {!d_cas_available_e}) exitWith {};

if (_side == blufor) then {
	d_cas_available_w = false;
	publicVariable "d_cas_available_w";
} else {
	if (_side == opfor) then {
		d_cas_available_e = false;
		publicVariable "d_cas_available_e";
	};
};
#endif

if ((d_with_ranked || {d_database_found}) && {!isNull _callero}) then {
	_callero addScore -(d_ranked_a # 22);
};

#ifndef __TT__
private _planeClass = d_cas_plane;
#else
private _planeClass = d_cas_plane select (_side == opfor);
#endif
__TRACE_1("","_planeClass")

private _planeCfg = configFile >> "CfgVehicles" >> _planeClass;
if !(isClass _planeCfg) exitWith {
#ifndef __TT__
	d_cas_available = true;
	publicVariable "d_cas_available";
#else
	if (_side == opfor) then {
		d_cas_available_e = true;
		publicVariable "d_cas_available_e";
	} else {
		d_cas_available_w = true;
		publicVariable "d_cas_available_w";
	};
#endif
	false
};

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
#ifndef __TT__
	d_cas_available = true;
	publicVariable "d_cas_available";
#else
	if (_side == opfor) then {
		d_cas_available_e = true;
		publicVariable "d_cas_available_e";
	} else {
		d_cas_available_w = true;
		publicVariable "d_cas_available_w";
	};
#endif
	false
};

remoteExecCall ["d_fnc_updatesupportrsc", [0, -2] select isDedicated];

#ifdef __TT__
private _topicside = ["HQ_W", "HQ_E"] select (_side == opfor);
private _logic = [d_hq_logic_blufor2, d_hq_logic_opfor2] select (_side == opfor);
private _logic1 = [d_hq_logic_blufor1, d_hq_logic_opfor1] select (_side == opfor);
private _channel = "SIDE";
#else
private _topicside = d_kb_topic_side;
private _logic = d_kb_logic2;
private _logic1 = d_kb_logic1;
private _channel = d_kbtel_chan;
#endif

if (isNil "_callero" || {isNull _callero}) then {_callero = _logic};
if (d_force_isstreamfriendlyui == 1) then {
	_logic1 kbTell [_callero, _topicside, "CASOnTheWayNoText", _channel];
} else {
	_logic1 kbTell [_callero, _topicside, "CASOnTheWay", _channel];
};

sleep 1;

if (d_force_isstreamfriendlyui == 1) then {
	_logic1 kbTell [_logic, _topicside, "CASUnavailableNoText", _channel];
} else {
	_logic1 kbTell [_logic, _topicside, "CASUnavailable", _channel];
};

private _callerpos = getPos _callero;

private _logico = d_HeliHEmpty createVehicle [10, 10, 10];
_logico setPos _lpos;
__TRACE_1("","_logico")

private _posATL = getPosATL _logico;
private _pos = +_posATL;
_pos set [2, (_pos # 2) + (getTerrainHeightASL _pos)];
private _dir = _callerpos getDir _logico;

private _dis = 2500;
private _disSqr = _dis * _dis;
private _alt = 1200;
private _speed = 400 / 3.6;
private _duration = (sqrt (_dis * _dis + _alt * _alt)) / _speed;

//--- Create plane
private _planePos = _pos getPos [_dis, [_dir + 90, _dir - 90] select (random 100 > 50)];
_planePos set [2, (_pos # 2) + _alt];
([_planePos, _dir, _planeClass, (getNumber (_planeCfg >> "side")) call BIS_fnc_sideType] call d_fnc_spawnVehicle) params ["_plane", "_crew", "_group"];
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

_plane setVariable ["d_who_fired", _caller];
_plane addEventHandler ["fired", {call d_fnc_casfired}];

//--- Approach
private _fire = scriptNull;
private _fireNull = true;
private _time = time;
private _offset = [0, 20] select ("missilelauncher" in _weaponTypes);
private _targetPos = _pos vectorAdd [0, 0, _offset];

d_cas_metadata = [_plane, _planePos, _targetPos, _velocity, _vectorDir, _vectorUp, _time, _duration];

// use eachframe for a smooth approach
["dom_cas_setvelocitytransform", {call d_fnc_moduleCAS_eachframe}] call d_fnc_eachframeadd;

private _fireDistSqr = 1200 * 1200;
waitUntil {
	private _fireProgress = _plane getVariable ["fireProgress", 0];

	//--- Update plane position if target helper moved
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

		d_cas_metadata = [_plane, _planePos, _targetPos, _velocity, _vectorDir, _vectorUp, _time, _duration];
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
			["dom_cas_setvelocitytransform"] call d_fnc_eachframeremove;
		};
	};

	sleep 0.1;
	((!_fireNull && {scriptDone _fire}) || {isNull _logico || {isNull _plane || {!canMove _plane}}})
};

// Always clean up EachFrame handler (prevents leak if plane was destroyed before firing)
["dom_cas_setvelocitytransform"] call d_fnc_eachframeremove;
d_cas_metadata = [];

if (!isNull _fire && {!scriptDone _fire}) then {
	terminate _fire;
};
if (!isNull _plane && {canMove _plane}) then {
	_plane setVelocity (velocity _plane);
	_plane flyInHeight (_alt * 2);
	_plane call d_fnc_vfireflares;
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

[_side, _logic1, _logic, _topicside, _channel] spawn {
	scriptName "spawn_cas_available";
	params ["_side", "_logic1", "_logic", "_topicside", "_channel"];
	switch (d_arty_unlimited) do {
		case 1: {
			sleep 3;
		};
		case 2: {
			sleep d_cas_available_time_low;
		};
		default {
			sleep d_cas_available_time;
		};
	};

#ifndef __TT__
	d_cas_available = true; publicVariable "d_cas_available";
#else
	if (_side == opfor) then {
		d_cas_available_e = true; publicVariable "d_cas_available_e";
	} else {
		d_cas_available_w = true; publicVariable "d_cas_available_w";
	};
#endif
	remoteExecCall ["d_fnc_updatesupportrsc", [0, -2] select isDedicated];
	if (d_force_isstreamfriendlyui == 1) then {
		_logic1 kbTell [_logic, _topicside, "CASAvailableNoText", _channel];
	} else {
		_logic1 kbTell [_logic, _topicside, "CASAvailable", _channel];
	};
};
