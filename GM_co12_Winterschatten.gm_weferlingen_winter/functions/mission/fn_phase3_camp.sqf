/*
	WS_fnc_phase3_camp
	Phase 3: Geheimes NVA-Waldfeldlager errichten & skalieren.
	3 Parallel-Aufgaben:
	  A) Schluesselunterlagen aus dem SPW-60PU-12 Fuehrungsfahrzeug sichern
	  B) Richtfunk-Relais & Treibstoffdepot sabotieren (Zeitzuender 30s oder Sprengung)
	  C) Luftabwehr ZSU-23-4 Schilka ausschalten (Anzahl & Besatzung skaliert!)
*/

if (!isServer) exitWith {};

ws_phase = 3;
publicVariable "ws_phase";

// Frisch skalieren (JIP-bewusst!)
private _scale = [] call WS_fnc_getScaling;
private _cfg = _scale # 3;

private _cPos = ws_posCamp;

// 1. Feldlager-Kulisse aufbauen (Tarnnetz, Sandsaecke, Faesser, Beleuchtung)
private _net = createVehicle ["CamoNet_OPFOR_big_F", _cPos, [], 0, "NONE"];
_net setDir 90;

private _fire = createVehicle ["Campfire_burning_F", [_cPos # 0 + 9, _cPos # 1 - 6, 0], [], 0, "NONE"];
private _light = createVehicle ["Land_PortableLight_double_F", [_cPos # 0 - 8, _cPos # 1 + 6, 0], [], 0, "NONE"];
_light setDir 135;

for "_b" from 0 to 3 do {
	private _bPos = _cPos getPos [14, _b * 90 + 45];
	private _sb = createVehicle ["Land_BagFence_Round_F", _bPos, [], 0, "NONE"];
	_sb setDir (_b * 90 + 45);
};

// 2. ZIEL A: Mobiles Fuehrungsfahrzeug SPW-60PU-12 unter dem Tarnnetz
private _cmdClass = [
	["gm_gc_army_btr60pu12_win", "gm_gc_army_btr60pu12", "gm_gc_army_ural4320_rearm"],
	["gm_gc_army", "btr60pu12"],
	"O_Truck_02_box_F"
] call WS_fnc_resolveClass;

private _cmdVeh = createVehicle [_cmdClass, _cPos, [], 0, "NONE"];
_cmdVeh setDir 90;
_cmdVeh lock 2;

// HoldAction fuer Schluesselunterlagen / Chiffriergeraet
[
	_cmdVeh,
	"Schluesselunterlagen & Chiffriercodes sichern (8s)",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa",
	"_this distance _target < 5 && { !ws_intelSecured }",
	"_caller distance _target < 5",
	{},
	{},
	{
		if (ws_intelSecured) exitWith {};
		ws_intelSecured = true;
		publicVariable "ws_intelSecured";
		["MARDER 1", "Schluesselunterlagen und Gefechtsplaene aus dem SPW-60PU-12 gesichert!"] remoteExec ["WS_fnc_radioMsg", 0];
	},
	{},
	[],
	8,
	10,
	true,
	false
] remoteExec ["BIS_fnc_holdActionAdd", 0, true];

// Fallback falls das Fuehrungsfahrzeug versehentlich zerstoert wird (kein Softlock!)
_cmdVeh addEventHandler ["Killed", {
	params ["_veh"];
	if (!ws_intelSecured) then {
		private _wreckFile = createVehicle ["Land_File2_F", (getPosATL _veh) getPos [5, random 360], [], 0, "NONE"];
		[
			_wreckFile,
			"Verbrannte Schluesselmappe aus Wrack bergen",
			"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_search_ca.paa",
			"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_search_ca.paa",
			"_this distance _target < 4 && { !ws_intelSecured }",
			"_caller distance _target < 4",
			{},
			{},
			{
				params ["_t"];
				if (ws_intelSecured) exitWith {};
				ws_intelSecured = true;
				publicVariable "ws_intelSecured";
				deleteVehicle _t;
				["MARDER 1", "Teile der Schluesselunterlagen noch rechtzeitig aus dem Wrack geborgen!"] remoteExec ["WS_fnc_radioMsg", 0];
			},
			{},
			[],
			5,
			10,
			true,
			false
		] remoteExec ["BIS_fnc_holdActionAdd", 0, true];
	};
}];

// 3. ZIEL B: Richtfunk-Relais & Treibstoffdepot (mit 30s-Zeitzuender ODER direkter Zerstoerung)
private _sabPos = [_cPos getPos [20, 200], 0, 25, 6, 0, 0.4, 0] call BIS_fnc_findSafePos;
private _fuelClass = [
	["gm_gc_army_ural4320_refuel_win", "gm_gc_army_ural4320_refuel", "gm_gc_army_ural375d_refuel"],
	["gm_gc_army", "refuel"],
	"O_Truck_02_fuel_F"
] call WS_fnc_resolveClass;

private _fuelTruck = createVehicle [_fuelClass, [_sabPos # 0, _sabPos # 1, 0], [], 0, "NONE"];
_fuelTruck setDir 25;
private _radioTower = createVehicle ["Land_TTowerSmall_1_F", [_sabPos # 0 + 5, _sabPos # 1 + 4, 0], [], 0, "NONE"];

ws_sabotageArmed = false;
publicVariable "ws_sabotageArmed";

// Direkte Zerstoerung erkennen
_fuelTruck addEventHandler ["Killed", {
	if (!ws_sabotageDone) then {
		ws_sabotageDone = true;
		publicVariable "ws_sabotageDone";
		[2, getPosATL (_this # 0), "Explosion im geheimen NVA-Treibstoff- und Richtfunkdepot"] call ws_fnc_escalateAlarm;
	};
}];

// Zeitzuender-HoldAction (30s Countdown -> Spieler koennen vorher verschwinden!)
[
	_fuelTruck,
	"Zeitzuender-Sprengladung anbringen (30s Countdown)",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
	"_this distance _target < 5 && { alive _target } && { !ws_sabotageDone } && { !ws_sabotageArmed }",
	"_caller distance _target < 5 && { alive _target }",
	{},
	{},
	{
		params ["_target"];
		if (ws_sabotageArmed || ws_sabotageDone) exitWith {};
		ws_sabotageArmed = true;
		publicVariable "ws_sabotageArmed";
		[_target] remoteExec ["ws_fnc_startSabotageTimer", 2];
	},
	{},
	[],
	6,
	9,
	true,
	false
] remoteExec ["BIS_fnc_holdActionAdd", 0, true];

// Server-Timer fuer die 30s-Zeitzuender-Sprengung
ws_fnc_startSabotageTimer = {
	params ["_truck"];
	if (!isServer) exitWith {};
	["MARDER 1", "Zeitzuender am Richtfunk- und Treibstoffdepot scharf! 30 Sekunden — sofort in Deckung!"] remoteExec ["WS_fnc_radioMsg", 0];
	[_truck] spawn {
		params ["_t"];
		sleep 20;
		["MARDER 1", "Noch 10 Sekunden bis Detonation!"] remoteExec ["WS_fnc_radioMsg", 0];
		sleep 10;
		if (!isNull _t && { alive _t }) then {
			private _p = getPosATL _t;
			"SatchelCharge_Remote_Ammo" createVehicle _p;
			sleep 0.4;
			_t setDamage 1;
		};
		// Auch Richtfunkmast zerstoeren
		private _towers = nearestObjects [ws_posCamp, ["Land_TTowerSmall_1_F"], 80];
		{ _x setDamage 1; } forEach _towers;

		if (!ws_sabotageDone) then {
			ws_sabotageDone = true;
			publicVariable "ws_sabotageDone";
			[2, ws_posCamp, "Sabotage-Explosion im NVA-Waldlager"] call ws_fnc_escalateAlarm;
		};
	};
};

// 4. ZIEL C: Skalierte Luftabwehr ZSU-23-4 Schilka
private _shilkaCount = _cfg get "campShilkas";
private _shilkaCrewed = _cfg get "campShilkaCrewed";
private _shilkaClass = [
	["gm_gc_army_zsu234v1_win", "gm_gc_army_zsu234v1"],
	["gm_gc_army", "zsu234"],
	"O_APC_Tracked_02_AA_F"
] call WS_fnc_resolveClass;

ws_shilkaList = [];
for "_s" from 1 to _shilkaCount do {
	private _sAngle = if (_s == 1) then { 315 } else { 135 };
	private _sPos = [_cPos getPos [48, _sAngle], 0, 35, 8, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _shilka = objNull;

	if (_shilkaCrewed) then {
		private _sData = [[_sPos # 0, _sPos # 1, 0], _sAngle, _shilkaClass, east] call BIS_fnc_spawnVehicle;
		_shilka = _sData # 0;
		private _sGrp = _sData # 2;
		_sGrp setVariable ["ws_isStatic", true];
		ws_enemyGroups pushBack _sGrp;
	} else {
		// Stufe 1 (2-3 Spieler): Unbemannte/wartungsbereite Schilka -> fair per Sprengladung zerstoerbar
		_shilka = createVehicle [_shilkaClass, [_sPos # 0, _sPos # 1, 0], [], 0, "NONE"];
		_shilka setDir _sAngle;
		_shilka lock 2;
	};

	ws_shilkaList pushBack _shilka;

	// Stealth-Sprengaktion an jeder Schilka (falls Spieler keine PzF dabei haben oder leise rankommen)
	[
		_shilka,
		"Sprengladung an ZSU-23-4 Schilka anbringen (20s Timer)",
		"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
		"_this distance _target < 5.5 && { alive _target } && { !(_target getVariable ['ws_demoArmed', false]) }",
		"_caller distance _target < 5.5 && { alive _target }",
		{},
		{},
		{
			params ["_target"];
			if (_target getVariable ["ws_demoArmed", false]) exitWith {};
			_target setVariable ["ws_demoArmed", true, true];
			[_target] remoteExec ["ws_fnc_detonateShilka", 2];
		},
		{},
		[],
		6,
		8,
		true,
		false
	] remoteExec ["BIS_fnc_holdActionAdd", 0, true];

	// Falls Kranich gerettet wurde -> Schilka-Position exakt auf Karte markieren (Bonus!)
	if (ws_kranichRescued) then {
		private _mS = createMarker [format ["ws_mkr_shilka_%1", _s], getPosATL _shilka];
		_mS setMarkerType "o_antiair";
		_mS setMarkerColor "ColorRed";
		_mS setMarkerText format ["ZSU-23-4 Schilka #%1 (Kranich-Intel)", _s];
	};
};

ws_fnc_detonateShilka = {
	params ["_veh"];
	if (!isServer) exitWith {};
	["MARDER 1", "Sprengladung an der Schilka scharf! 20 Sekunden!"] remoteExec ["WS_fnc_radioMsg", 0];
	[_veh] spawn {
		params ["_v"];
		sleep 20;
		if (!isNull _v && { alive _v }) then {
			"SatchelCharge_Remote_Ammo" createVehicle (getPosATL _v);
			sleep 0.3;
			_v setDamage 1;
			[2, getPosATL _v, "Fla-Panzer ZSU-23-4 im Waldlager gesprengt"] call ws_fnc_escalateAlarm;
		};
	};
};

// 5. Skalierte Lager-Besatzung (Wachen, Waldpatrouillen, gepanzerte Streife)
private _sentries = _cfg get "campSentries";
private _cPatrols = _cfg get "campPatrols";
private _cPatrolSize = _cfg get "campPatrolSize";
private _cArmor = _cfg get "campArmor";

// Lagerwachen in 2er-Teams rund um das Zentrum
private _sentryGroups = ceil (_sentries / 2);
for "_i" from 1 to _sentryGroups do {
	private _ang = (_i * (360 / _sentryGroups));
	private _sp = _cPos getPos [18 + random 14, _ang];
	[_sp, 2, "nva", 0, "SENTRY"] call WS_fnc_spawnPatrolGroup;
};

// Aussere Waldpatrouillen (120-230 m um das Lager)
for "_i" from 1 to _cPatrols do {
	private _ang = (_i * (360 / _cPatrols)) + 20;
	private _pp = _cPos getPos [110 + random 60, _ang];
	[_pp, _cPatrolSize, "nva", 170, "PATROL"] call WS_fnc_spawnPatrolGroup;
};

// Gepanzerte Lager-Streife je nach Spielerzahl
private _fnc_spawnCampArmor = {
	params ["_cls"];
	private _ap = [_cPos getPos [150, random 360], 0, 80, 7, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _ad = [_ap, random 360, _cls, east] call BIS_fnc_spawnVehicle;
	private _ag = _ad # 2;
	_ag setBehaviour "SAFE";
	_ag setSpeedMode "LIMITED";
	[_ag, _cPos, 240] call BIS_fnc_taskPatrol;
	ws_enemyGroups pushBack _ag;
};

if (_cArmor == "brdm" || _cArmor == "bmp_brdm") then {
	private _brdmCls = [["gm_gc_army_brdm2_win", "gm_gc_army_brdm2"], ["gm_gc_army", "brdm2"], "O_MRAP_02_hmg_F"] call WS_fnc_resolveClass;
	[_brdmCls] call _fnc_spawnCampArmor;
};
if (_cArmor == "bmp" || _cArmor == "bmp_brdm") then {
	private _bmpCls = [["gm_gc_army_bmp1sp2_win", "gm_gc_army_bmp1sp2", "gm_gc_army_btr60pb_win"], ["gm_gc_army", "bmp1"], "O_APC_Tracked_02_cannon_F"] call WS_fnc_resolveClass;
	[_bmpCls] call _fnc_spawnCampArmor;
};

// 6. Kartenmarker & 3 Parallel-Tasks fuer Phase 3 erstellen
private _mCamp = createMarker ["ws_mkr_camp", _cPos];
_mCamp setMarkerType "o_hq";
_mCamp setMarkerColor "ColorRed";
_mCamp setMarkerText "Geheimes NVA-Waldlager";

[
	west,
	"ws_task_intel",
	[
		"Sichern Sie die Schluesselunterlagen und Chiffriercodes aus dem gepanzerten Fuehrungsfahrzeug (SPW-60PU-12) unter dem Tarnnetz.",
		"Phase 3a: Schluesselunterlagen aus SPW-60PU-12 sichern",
		"Fuehrungsfahrzeug"
	],
	_cPos,
	"ASSIGNED",
	3,
	true,
	"intel"
] call BIS_fnc_taskCreate;

[
	west,
	"ws_task_sabotage",
	[
		"Sabotieren Sie das Richtfunk-Relais und Treibstoffdepot im Waldlager (per 30s-Zeitzuender-Aktion am Tankwagen oder direkt mit Sprengmitteln).",
		"Phase 3b: Richtfunk- & Treibstoffdepot sabotieren",
		"Sabotage-Ziel"
	],
	_sabPos,
	"CREATED",
	3,
	true,
	"destroy"
] call BIS_fnc_taskCreate;

[
	west,
	"ws_task_shilka",
	[
		format ["Schalten Sie %1 Fla-SFL ZSU-23-4 'Schilka' am Lagerrand aus (per PzF 44 oder 20s-Sprengladung am Fahrzeug), damit unser Hubschrauber einfliegen kann.", _shilkaCount],
		format ["Phase 3c: Luftabwehr (%1x ZSU-23-4 Schilka) ausschalten", _shilkaCount],
		"Luftabwehr"
	],
	_cPos,
	"CREATED",
	3,
	true,
	"destroy"
] call BIS_fnc_taskCreate;

// 7. Fortschritt der 3 Teilziele ueberwachen
private _intelReported = false;
private _sabReported = false;
private _shilkaReported = false;

waitUntil {
	sleep 2;

	if (ws_intelSecured && !_intelReported) then {
		_intelReported = true;
		["ws_task_intel", "SUCCEEDED", true] call BIS_fnc_taskSetState;
	};

	if (ws_sabotageDone && !_sabReported) then {
		_sabReported = true;
		["ws_task_sabotage", "SUCCEEDED", true] call BIS_fnc_taskSetState;
	};

	if (!_shilkaReported && { ({ alive _x } count ws_shilkaList) == 0 }) then {
		_shilkaReported = true;
		ws_shilkasDestroyed = true;
		publicVariable "ws_shilkasDestroyed";
		["ws_task_shilka", "SUCCEEDED", true] call BIS_fnc_taskSetState;
		["FUEHRUNG", "Luftabwehr im Sektor ausgeschaltet! Luftraum fuer PELIKAN (CH-53G) ist frei."] remoteExec ["WS_fnc_radioMsg", 0];
	};

	_intelReported && _sabReported && _shilkaReported
};

["FUEHRUNG", "Alle Primarziele im Waldlager erfuellt! Sofort absetzen zur Not-LZ — NVA-Fallschirmjaeger sind bereits auf dem Weg!"] remoteExec ["WS_fnc_radioMsg", 0];
