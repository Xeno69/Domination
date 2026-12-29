/*
	WS_fnc_phase2_kranich
	Phase 2: DDR-Grenzdorf sichern, BND-Informant "Kranich" befreien oder
	seine versteckte Kartenmappe bergen (kein Softlock falls Kranich faellt).
*/

if (!isServer) exitWith {};

ws_phase = 2;
publicVariable "ws_phase";

ws_kranichIntelFound = false;
publicVariable "ws_kranichIntelFound";

// Frisch skalieren (inkl. JIP-Spieler!)
private _scale = [] call WS_fnc_getScaling;
private _cfg = _scale # 3;

// 1. Geeignetes begehbares Haus im Dorf fuer Kranich & Kartenmappe finden
private _houses = (nearestObjects [ws_posKranich, ["House"], 260]) select {
	count (_x buildingPos -1) >= 2 && { !(isObjectHidden _x) }
};

private _kranichPos = ws_posKranich;
private _mapPos = [ws_posKranich # 0 + 3, ws_posKranich # 1 + 2, 0];
private _targetHouse = objNull;

if (count _houses > 0) then {
	_targetHouse = selectRandom _houses;
	private _bPositions = _targetHouse buildingPos -1;
	_kranichPos = _bPositions # 0;
	_mapPos = if (count _bPositions > 1) then { _bPositions # 1 } else { _bPositions # 0 };
} else {
	private _safeV = [ws_posKranich, 0, 80, 3, 0, 0.4, 0] call BIS_fnc_findSafePos;
	_kranichPos = [_safeV # 0, _safeV # 1, 0];
	_mapPos = [(_safeV # 0) + 2, (_safeV # 1) + 1, 0];
};

// 2. Informant "Kranich" spawnen (gefangener BND-Kontakt)
private _civClass = [
	["gm_gc_civ_man_01_80_blu", "gm_gc_civ_man_02_80_brn", "C_man_1"],
	["gm_gc_civ_man"],
	"C_man_1"
] call WS_fnc_resolveClass;

private _kGrp = createGroup [civilian, true];
ws_kranich = _kGrp createUnit [_civClass, [0,0,0], [], 0, "NONE"];
ws_kranich setPosATL _kranichPos;
ws_kranich setCaptive true;
ws_kranich disableAI "MOVE";
ws_kranich setUnitPos "MIDDLE";
publicVariable "ws_kranich";

ws_kranich addEventHandler ["Killed", {
	ws_kranichDead = true;
	publicVariable "ws_kranichDead";
	if (!ws_kranichRescued && !ws_kranichIntelFound) then {
		["FUEHRUNG", "Verdammt! Kranich ist gefallen — suchen Sie im Gebaeude nach seiner versteckten Kartenmappe!"] remoteExec ["WS_fnc_radioMsg", 0];
	};
}];

// Server-Handler fuer Kranich-Befreiung (Dedicated-Server-sicher fuer lokale KI-Befehle)
ws_fnc_onKranichRescued = {
	params ["_target", "_caller"];
	if (!isServer || ws_kranichRescued) exitWith {};
	ws_kranichRescued = true;
	publicVariable "ws_kranichRescued";
	if (!isNull _target && { alive _target }) then {
		_target enableAI "MOVE";
		_target setUnitPos "AUTO";
		if (!isNull _caller) then {
			[_target] joinSilent (group _caller);
		};
	};
	["KRANICH", "Endlich! Die NVA hat mein Versteck ausgehoben! Das geheime Waldlager liegt im Osten — ich markiere Ihnen die Position und die Fla-Stellungen auf der Karte!"] remoteExec ["WS_fnc_radioMsg", 0];
};

// HoldAction zum Befreien & Befragen von Kranich (auf allen Clients + JIP)
[
	ws_kranich,
	"Informant 'Kranich' befreien & befragen",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa",
	"_this distance _target < 3 && { alive _target } && { !ws_kranichRescued }",
	"_caller distance _target < 3 && { alive _target }",
	{},
	{},
	{
		params ["_target", "_caller"];
		[_target, _caller] remoteExec ["ws_fnc_onKranichRescued", 2];
	},
	{},
	[],
	5,
	10,
	true,
	false
] remoteExec ["BIS_fnc_holdActionAdd", 0, true];

// 3. Backup-Intel: Versteckte Kartenmappe im Haus (stellt Missionsfortschritt immer sicher)
private _folder = createVehicle ["Land_File1_F", [0,0,0], [], 0, "NONE"];
_folder setPosATL [_mapPos # 0, _mapPos # 1, (_mapPos # 2) + 0.05];

[
	_folder,
	"Versteckte Kartenmappe von 'Kranich' sichern",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_search_ca.paa",
	"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_search_ca.paa",
	"_this distance _target < 3 && { !ws_kranichIntelFound } && { !ws_kranichRescued }",
	"_caller distance _target < 3",
	{},
	{},
	{
		params ["_target"];
		ws_kranichIntelFound = true;
		publicVariable "ws_kranichIntelFound";
		deleteVehicle _target;
		["MARDER 1", "Kartenmappe gesichert! Wir haben die Koordinaten des geheimen NVA-Waldlagers."] remoteExec ["WS_fnc_radioMsg", 0];
	},
	{},
	[],
	4,
	9,
	true,
	false
] remoteExec ["BIS_fnc_holdActionAdd", 0, true];

// 4. Skalierte NVA-Besatzung im Grenzdorf spawnen
private _houseGuards = _cfg get "kranichHouseGuards";
private _vGroups = _cfg get "kranichGroups";
private _vGroupSize = _cfg get "kranichGroupSize";
private _vVeh = _cfg get "kranichVeh";

// Hauswachen direkt um das Zielgebaeude
private _guardPos = [_kranichPos, 5, 18, 1.5, 0, 0.5, 0] call BIS_fnc_findSafePos;
[_guardPos, _houseGuards, "nva", 0, "SENTRY"] call WS_fnc_spawnPatrolGroup;

// NVA-Dorfpatrouillen
for "_i" from 1 to _vGroups do {
	private _pPos = [ws_posKranich, 35, 160, 2, 0, 0.4, 0] call BIS_fnc_findSafePos;
	[_pPos, _vGroupSize, "nva", 160, "PATROL"] call WS_fnc_spawnPatrolGroup;
};

// Skaliertes Dorf-Sicherungsfahrzeug
if (_vVeh != "none") then {
	private _vehClass = switch (_vVeh) do {
		case "uaz": {
			[["gm_gc_army_uaz469_cargo_win", "gm_gc_army_uaz469_cargo"], ["gm_gc_army", "uaz469"], "O_G_Offroad_01_F"] call WS_fnc_resolveClass
		};
		case "brdm": {
			[["gm_gc_army_brdm2_win", "gm_gc_army_brdm2"], ["gm_gc_army", "brdm2"], "O_MRAP_02_hmg_F"] call WS_fnc_resolveClass
		};
		default {
			[["gm_gc_army_btr60pb_win", "gm_gc_army_btr60pb", "gm_gc_army_bmp1sp2_win"], ["gm_gc_army", "btr60"], "O_APC_Wheeled_02_rcws_v2_F"] call WS_fnc_resolveClass
		};
	};

	private _vp = [ws_posKranich, 40, 140, 6, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _vData = [_vp, random 360, _vehClass, east] call BIS_fnc_spawnVehicle;
	private _vGrp = _vData # 2;
	_vGrp setBehaviour "SAFE";
	_vGrp setSpeedMode "LIMITED";
	[_vGrp, ws_posKranich, 220] call BIS_fnc_taskPatrol;
	ws_enemyGroups pushBack _vGrp;
};

// 5. Marker & Task 2 anlegen
private _mKranich = createMarker ["ws_mkr_kranich", ws_posKranich];
_mKranich setMarkerType "mil_circle";
_mKranich setMarkerColor "ColorOrange";
_mKranich setMarkerText format ["Kontakt 'Kranich' (%1)", ws_kranichVillageName];

[
	west,
	"ws_task_kranich",
	[
		format ["Suchen Sie im Dorf %1 nach unserem Informanten 'Kranich' oder bergen Sie seine versteckte Kartenmappe. Achtung: NVA-Sicherungskraefte durchkaemmen den Ort.", ws_kranichVillageName],
		format ["Phase 2: Kontakt 'Kranich' in %1 sichern", ws_kranichVillageName],
		"Kontakt Kranich"
	],
	ws_posKranich,
	"ASSIGNED",
	2,
	true,
	"meet"
] call BIS_fnc_taskCreate;

// 6. Warten bis Kranich befreit ODER Kartenmappe gefunden wurde
waitUntil {
	sleep 2;
	ws_kranichRescued || ws_kranichIntelFound
};

["ws_task_kranich", "SUCCEEDED", true] call BIS_fnc_taskSetState;

// Bei Rettung von Kranich: kleiner Vorsprung & Checkpunkt-Update
private _respMode = ["WS_Param_RespawnMode", 1] call BIS_fnc_getParamValue;
if (_respMode == 1) then {
	private _midCP = [((ws_posKranich # 0) + (ws_posCamp # 0)) / 2, ((ws_posKranich # 1) + (ws_posCamp # 1)) / 2, 0];
	private _safeCP = [_midCP, 0, 220, 4, 0, 0.4, 0] call BIS_fnc_findSafePos;
	"respawn_west" setMarkerPos [_safeCP # 0, _safeCP # 1, 0];
	"respawn_west" setMarkerText "Sammelpunkt Ostwald";
};

sleep 3;
["FUEHRUNG", "Standort des geheimen NVA-Waldlagers bestaetigt und auf Karte uebertragen. Beginnen Sie Phase 3: Aufklaerung, Diebstahl und Sabotage!"] remoteExec ["WS_fnc_radioMsg", 0];
