// Central enemy AI skill assignment (infantry, ground vehicle crews, static weapons, snipers)
// Air vehicle crews / pilots are intentionally NOT handled here and keep their original skills.
#include "..\x_setup.sqf"

params [
	"_unit",
	["_type", 0],        // 0 = infantry, 1 = ground vehicle crew, 2 = static weapon, 3 = sniper
	["_nightorfog", -1], // 0 = day/clear, 1 = night/fog/rain, -1 = auto-detect
	["_skipNightInit", false]
];

if (isNull _unit) exitWith {};
if (_nightorfog < 0) then {
	_nightorfog = call d_fnc_nightfograin;
};

// Dynamic player-count scaling: softens AI for small teams (1 player -> 0.72, 4 players -> ~0.81, 10+ players -> 1.0)
private _pCount = call d_fnc_PlayersNumber;
private _pFactor = linearConversion [1, 10, (_pCount max 1) min 10, 0.72, 1.0, true];

private _isLowFps = diag_fps < 29 && {d_skillfps == 0};
private _isVehicle = _type in [1, 2];

private _subskill = if (_isVehicle) then {
	if (_isLowFps) then {
		0.05 + (random 0.03)
	} else {
		switch (d_EnemySkill) do {
			case 0: {0.05 + (random 0.03)};
			case 1: {0.06 + (random 0.05)};
			case 2: {0.08 + (random 0.08)};
			case 3: {0.10 + (random 0.14)};
			case 4: {0.13 + (random 0.18)};
			default {0.08 + (random 0.08)};
		}
	}
} else {
	if (_isLowFps) then {
		0.06 + (random 0.04)
	} else {
		switch (d_EnemySkill) do {
			case 0: {0.05 + (random 0.04)};
			case 1: {0.06 + (random 0.06)};
			case 2: {0.08 + (random 0.10)};
			case 3: {0.12 + (random 0.16)};
			case 4: {0.15 + (random 0.23)};
			default {0.08 + (random 0.10)};
		}
	}
};

_subskill = (_subskill * _pFactor) max 0.04;

private _ability = ((d_skill_array # 0) + (random (d_skill_array # 1))) * (0.85 + (0.15 * _pFactor));
_unit setUnitAbility _ability;

// Spot distance by difficulty (snipers and static weapons retain higher spotting)
private _spotDist = switch (_type) do {
	case 2: {1};
	case 3: {
		switch (d_EnemySkill) do {
			case 0: {0.35 + (random 0.10)};
			case 1: {0.42 + (random 0.12)};
			case 2: {0.52 + (random 0.15)};
			case 3: {0.65 + (random 0.18)};
			case 4: {0.75 + (random 0.20)};
			default {0.52 + (random 0.15)};
		}
	};
	case 1: {
		switch (d_EnemySkill) do {
			case 0: {0.20 + (random 0.08)};
			case 1: {0.25 + (random 0.10)};
			case 2: {0.32 + (random 0.13)};
			case 3: {0.45 + (random 0.15)};
			case 4: {0.55 + (random 0.20)};
			default {0.32 + (random 0.13)};
		}
	};
	default {
		switch (d_EnemySkill) do {
			case 0: {0.18 + (random 0.07)};
			case 1: {0.22 + (random 0.08)};
			case 2: {0.28 + (random 0.12)};
			case 3: {0.40 + (random 0.15)};
			case 4: {0.50 + (random 0.20)};
			default {0.28 + (random 0.12)};
		}
	};
};

// Aiming accuracy (static weapons capped to avoid laser-accurate turrets)
if (_type == 2) then {
	_unit setSkill ["aimingAccuracy", _subskill min ((random [0.05, 0.09, 0.12]) * _pFactor)];
} else {
	_unit setSkill ["aimingAccuracy", _subskill];
};

// Aiming speed (explicitly throttled so high-FPS servers don't produce instant 180-deg snap shots)
private _aimSpeed = if (_isVehicle) then {
	(_subskill + 0.07) min 0.45
} else {
	(_subskill + 0.08) min 0.50
};
_unit setSkill ["aimingSpeed", _aimSpeed];

// Aiming shake & reload speed reduced for Very Low / Low / Normal
if (d_EnemySkill in [0, 1, 2]) then {
	_unit setSkill ["aimingShake", _subskill * 0.6];
	_unit setSkill ["reloadSpeed", _subskill * 0.7];
};

_unit setSkill ["spotDistance", _spotDist];
_unit setSkill ["spotTime", if (_isVehicle) then {0.32 + _subskill} else {_subskill}];

// Moderate courage improves suppression/cover behavior (fleeing is prevented via allowFleeing 0 + MT leash)
private _courage = switch (d_EnemySkill) do {
	case 0: {0.18 + (random 0.08)};
	case 1: {0.22 + (random 0.08)};
	case 2: {0.25 + (random 0.10)};
	case 3: {0.38 + (random 0.12)};
	case 4: {0.50 + (random 0.15)};
	default {0.25 + (random 0.10)};
};
_unit setSkill ["courage", _courage];

if (!_skipNightInit) then {
	[_unit, _nightorfog, true] call d_fnc_changeskill;
};
