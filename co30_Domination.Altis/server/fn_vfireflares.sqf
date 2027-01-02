// by Xeno (upgraded reliable multi-salvo defensive countermeasure flare dispenser for paradrop/transport aircraft)
//#define __DEBUG__
#include "..\x_setup.sqf"

params [["_vec", objNull], ["_bursts", 8], ["_interval", 0.9]];

if (isNull _vec || {!alive _vec || {!canMove _vec}}) exitWith {};
if (_vec getVariable ["d_firing_flares", false]) exitWith {};

// Locate countermeasure flare launcher across pilot [-1] and all turret paths (Vanilla, CUP, RHS, VN, GM, etc.)
private _turrets = [[-1]] + (allTurrets [_vec, false]);
private _launcher = "";
private _turretPath = [-1];

{
	private _tp = _x;
	private _tWeaps = _vec weaponsTurret _tp;
	private _fIdx = _tWeaps findIf {
		private _lw = toLowerANSI _x;
		_x isKindOf ["CMFlareLauncher", configFile >> "CfgWeapons"]
		|| {_lw find "cmflare" != -1}
		|| {_lw find "flarelauncher" != -1}
	};
	if (_fIdx != -1) exitWith {
		_launcher = _tWeaps # _fIdx;
		_turretPath = _tp;
	};
} forEach _turrets;

if (_launcher isEqualTo "") exitWith {};

// Verify aircraft actually has flare magazines/ammo loaded for this turret
private _hasAmmo = (_vec ammo _launcher) > 0;
if (!_hasAmmo) then {
	private _compatMags = (getArray (configFile >> "CfgWeapons" >> _launcher >> "magazines")) apply {toLowerANSI _x};
	_hasAmmo = ((magazinesAllTurrets _vec) findIf {
		(_x # 1) isEqualTo _turretPath && {(_x # 2) > 0 && {(toLowerANSI (_x # 0)) in _compatMags}}
	}) != -1;
};
if (!_hasAmmo) exitWith {};

// Resolve an actual fire mode defined on this flare launcher (prefer multi-flare Burst/AIBurst)
private _rawModes = getArray (configFile >> "CfgWeapons" >> _launcher >> "modes");
private _mode = "";
if (_rawModes isNotEqualTo []) then {
	private _lowModes = _rawModes apply {toLowerANSI _x};
	{
		private _mIdx = _lowModes find _x;
		if (_mIdx != -1) exitWith {
			_mode = _rawModes # _mIdx;
		};
	} forEach ["burst", "aiburst", "burst2", "single"];
	if (_mode isEqualTo "") then {
		_mode = _rawModes # 0;
	};
	if (toLowerANSI _mode == "this") then {
		_mode = _launcher;
	};
} else {
	_mode = _launcher;
};

_vec setVariable ["d_firing_flares", true];

[_vec, _launcher, _mode, _turretPath, _bursts, _interval] spawn {
	scriptName "spawn launch vec flares";
	params ["_vec", "_launcher", "_mode", "_turretPath", "_bursts", "_interval"];

	for "_i" from 1 to _bursts do {
		if (isNull _vec || {!alive _vec || {!canMove _vec}}) exitWith {};
		private _op = if (_turretPath isEqualTo [-1]) then {driver _vec} else {_vec turretUnit _turretPath};
		if (isNull _op || {!alive _op}) then {_op = driver _vec};
		if (isNull _op || {!alive _op}) exitWith {};

		if (_turretPath isEqualTo [-1] || {_op == driver _vec}) then {
			_op forceWeaponFire [_launcher, _mode];
		} else {
			_op forceWeaponFire [_launcher, _mode];
			_vec fireAtTarget [objNull, _launcher];
		};

		private _nextT = time + _interval + (random 0.25);
		waitUntil {sleep 0.1; time >= _nextT || {isNull _vec} || {!alive _vec}};
	};

	if (!isNull _vec) then {
		_vec setVariable ["d_firing_flares", false];
	};
};
