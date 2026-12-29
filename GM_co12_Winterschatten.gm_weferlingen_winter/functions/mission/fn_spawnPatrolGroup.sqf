/*
	WS_fnc_spawnPatrolGroup
	Spawnt eine skalierte Global-Mobilization-OPFOR-Gruppe (Grenztruppen, NVA oder Fallschirmjaeger)
	und weist ihr Patrouillen-, Wach- oder Jagdverhalten zu.

	Parameter:
		0: ARRAY  - Spawnposition
		1: NUMBER - Gruppengroesse
		2: STRING - Typ: "border", "nva", "para"
		3: NUMBER - Patrouillenradius (0 = statischer Wachposten)
		4: STRING - Modus: "PATROL", "SENTRY", "HUNT"
*/

params [
	["_pos", [0,0,0], [[]]],
	["_size", 3, [0]],
	["_archetype", "nva", [""]],
	["_radius", 120, [0]],
	["_mode", "PATROL", [""]]
];

if (!isServer) exitWith { grpNull };

private _scale = [] call WS_fnc_getScaling;
private _cfg = _scale # 3;
private _aiSkill = _cfg get "aiSkill";
private _aiAcc = _cfg get "aiAccuracy";
private _aiSpot = _cfg get "aiSpot";

// GM-Klassen je nach Fraktionstyp sicher aufloesen
private _slClass = switch (_archetype) do {
	case "border": {
		[
			["gm_gc_bgs_squadleader_mpikm72_80_str", "gm_gc_army_squadleader_mpiak74n_80_str"],
			["gm_gc_bgs", "squadleader"],
			"O_Soldier_SL_F"
		] call WS_fnc_resolveClass
	};
	case "para": {
		[
			["gm_gc_army_paratrooper_squadleader_mpiaks74n_80_str", "gm_gc_army_squadleader_mpiak74n_80_str"],
			["gm_gc_army", "paratrooper"],
			"O_Soldier_SL_F"
		] call WS_fnc_resolveClass
	};
	default {
		[
			["gm_gc_army_squadleader_mpiak74n_80_str", "gm_gc_army_squadleader_mpikm72_80_str"],
			["gm_gc_army", "squadleader"],
			"O_Soldier_SL_F"
		] call WS_fnc_resolveClass
	};
};

private _rifleClass = switch (_archetype) do {
	case "border": {
		[
			["gm_gc_bgs_rifleman_mpikm72_80_str", "gm_gc_army_rifleman_mpiak74n_80_str"],
			["gm_gc_bgs", "rifleman"],
			"O_Soldier_F"
		] call WS_fnc_resolveClass
	};
	case "para": {
		[
			["gm_gc_army_paratrooper_rifleman_mpiaks74n_80_str", "gm_gc_army_rifleman_mpiak74n_80_str"],
			["gm_gc_army", "paratrooper"],
			"O_Soldier_F"
		] call WS_fnc_resolveClass
	};
	default {
		[
			["gm_gc_army_rifleman_mpiak74n_80_str", "gm_gc_army_rifleman_mpikm72_80_str"],
			["gm_gc_army", "rifleman"],
			"O_Soldier_F"
		] call WS_fnc_resolveClass
	};
};

private _mgClass = [
	["gm_gc_army_machinegunner_lmgrpk_80_str", "gm_gc_army_machinegunner_pk_80_str", _rifleClass],
	["gm_gc_army", "machinegunner"],
	_rifleClass
] call WS_fnc_resolveClass;

private _atClass = [
	["gm_gc_army_antitank_mpiak74n_rpg7_80_str", "gm_gc_army_antitank_mpikm72_rpg7_80_str", _rifleClass],
	["gm_gc_army", "antitank"],
	_rifleClass
] call WS_fnc_resolveClass;

private _safePos = [_pos, 0, 35, 1.5, 0, 0.5, 0] call BIS_fnc_findSafePos;
private _grp = createGroup [east, true];

for "_i" from 1 to (_size max 1) do {
	private _unitClass = switch (true) do {
		case (_i == 1): { _slClass };
		case (_i == 3): { _mgClass };
		case (_i == 5): { _atClass };
		default { _rifleClass };
	};

	private _u = _grp createUnit [_unitClass, _safePos, [], 4, "NONE"];
	_u setSkill _aiSkill;
	_u setSkill ["aimingAccuracy", _aiAcc];
	_u setSkill ["spotDistance", _aiSpot];
	_u setSkill ["spotTime", _aiSpot];

	// Winter-Helmbezug fuer Optik im Schnee (sofern in GM vorhanden)
	private _winHelm = [
		["gm_gc_army_headgear_m56_cover_win", "gm_gc_headgear_fjh_model4_wht"],
		["gm_gc", "headgear", "win"],
		"",
		"CfgWeapons"
	] call WS_fnc_resolveClass;
	if (_winHelm != "" && { random 1 < 0.7 }) then {
		_u addHeadgear _winHelm;
	};
};

// Wegpunkte je nach Modus
switch (toUpper _mode) do {
	case "SENTRY": {
		_grp setVariable ["ws_isStatic", true];
		_grp setBehaviour "SAFE";
		_grp setCombatMode "YELLOW";
		{
			_x disableAI "PATH";
			_x setUnitPos "UP";
		} forEach units _grp;
	};
	case "HUNT": {
		_grp setBehaviour "AWARE";
		_grp setSpeedMode "FULL";
		_grp setCombatMode "RED";
	};
	default {
		_grp setBehaviour "SAFE";
		_grp setSpeedMode "LIMITED";
		[_grp, _safePos, _radius max 50] call BIS_fnc_taskPatrol;
	};
};

ws_enemyGroups pushBack _grp;
_grp
