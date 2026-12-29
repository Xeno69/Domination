/*
	WS_fnc_phase1_border
	Phase 1: Bereitstellungsraum (BRD) einrichten, skalierte Grenztruppen-Streifen spawnen
	und unentdeckten Grenzuebertritt in die DDR ueberwachen.
*/

if (!isServer) exitWith {};

ws_phase = 1;
publicVariable "ws_phase";

private _scale = [] call WS_fnc_getScaling;
private _cfg = _scale # 3;

// 1. Bundeswehr-Bereitstellungskiste & Begleitfahrzeug (Iltis) am Startpunkt
private _cratePos = [ws_posStart, 3, 12, 2, 0, 0.4, 0] call BIS_fnc_findSafePos;
private _crate = createVehicle ["Box_NATO_AmmoOrd_F", [_cratePos # 0, _cratePos # 1, 0], [], 0, "NONE"];
clearWeaponCargoGlobal _crate;
clearMagazineCargoGlobal _crate;
clearItemCargoGlobal _crate;
clearBackpackCargoGlobal _crate;

_crate addItemCargoGlobal ["FirstAidKit", 24];
_crate addItemCargoGlobal ["Medikit", 2];
_crate addMagazineCargoGlobal ["DemoCharge_Remote_Mag", 12];
_crate addMagazineCargoGlobal ["SatchelCharge_Remote_Mag", 4];
_crate addMagazineCargoGlobal ["SmokeShell", 16];
_crate addMagazineCargoGlobal ["SmokeShellGreen", 12];
_crate addMagazineCargoGlobal ["SmokeShellRed", 12];
_crate addMagazineCargoGlobal ["HandGrenade", 12];

// Munition passend zu allen Waffen der Spieler automatisch nachfuellen
{
	private _pWep = primaryWeapon _x;
	if (_pWep != "") then {
		private _mags = getArray (configFile >> "CfgWeapons" >> _pWep >> "magazines");
		if (count _mags > 0) then { _crate addMagazineCargoGlobal [_mags # 0, 8]; };
	};
	private _sWep = secondaryWeapon _x;
	if (_sWep != "") then {
		private _sMags = getArray (configFile >> "CfgWeapons" >> _sWep >> "magazines");
		if (count _sMags > 0) then { _crate addMagazineCargoGlobal [_sMags # 0, 4]; };
	};
} forEach (allPlayers - entities "HeadlessClient_F");

// Ein Bundeswehr-Iltis zum raschen Vorruecken bis zur Waldgrenze
private _iltisClass = [
	["gm_ge_army_iltis_cargo_win", "gm_ge_army_iltis_cargo"],
	["gm_ge_army", "iltis"],
	""
] call WS_fnc_resolveClass;

if (_iltisClass != "") then {
	private _vehPos = [ws_posStart, 8, 22, 4, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _iltis = createVehicle [_iltisClass, [_vehPos # 0, _vehPos # 1, 0], [], 0, "NONE"];
	_iltis setDir (ws_posStart getDir ws_posBorder);
};

// 2. Skalierte DDR-Grenztruppen entlang des Grenzabschnitts spawnen
private _patrolCount = _cfg get "borderPatrols";
private _patrolSize = _cfg get "borderGroupSize";
private _uazCount = _cfg get "borderUAZ";
private _brdmCount = _cfg get "borderBRDM";

// Statischer Grenzposten mit Lagerfeuer/Scheinwerfer nahe der vermuteten Luecke
private _postPos = [(ws_posBorder # 0) + 70, (ws_posBorder # 1) + 90, 0];
private _lamp = createVehicle ["Land_PortableLight_single_F", _postPos, [], 0, "NONE"];
_lamp setDir 270;
[_postPos, 2, "border", 0, "SENTRY"] call WS_fnc_spawnPatrolGroup;

// Fussstreifen Nord-Sued entlang der Grenze
for "_i" from 1 to _patrolCount do {
	private _offsetY = -420 + (_i * (840 / (_patrolCount + 1)));
	private _spawnP = [(ws_posBorder # 0) + 90 + (random 120), (ws_posBorder # 1) + _offsetY, 0];
	[_spawnP, _patrolSize, "border", 220, "PATROL"] call WS_fnc_spawnPatrolGroup;
};

// Motorisierte UAZ-469 Grenzstreifen
private _uazClass = [
	["gm_gc_army_uaz469_cargo_win", "gm_gc_army_uaz469_cargo", "gm_gc_bgs_uaz469_cargo"],
	["gm_gc", "uaz469"],
	"O_G_Offroad_01_F"
] call WS_fnc_resolveClass;

for "_i" from 1 to _uazCount do {
	private _uPos = [[(ws_posBorder # 0) + 160, (ws_posBorder # 1) + (random 600 - 300), 0], 0, 120, 5, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _vehData = [_uPos, 0, _uazClass, east] call BIS_fnc_spawnVehicle;
	private _uGrp = _vehData # 2;
	_uGrp setBehaviour "SAFE";
	_uGrp setSpeedMode "LIMITED";
	[_uGrp, [(ws_posBorder # 0) + 180, ws_posBorder # 1, 0], 450] call BIS_fnc_taskPatrol;
	ws_enemyGroups pushBack _uGrp;
};

// Gepanzerte BRDM-2 (SPW-40P) Winter-Streife ab Stufe 2
private _brdmClass = [
	["gm_gc_army_brdm2_win", "gm_gc_army_brdm2"],
	["gm_gc_army", "brdm2"],
	"O_MRAP_02_hmg_F"
] call WS_fnc_resolveClass;

for "_i" from 1 to _brdmCount do {
	private _bPos = [[(ws_posBorder # 0) + 260, (ws_posBorder # 1) + (random 700 - 350), 0], 0, 140, 6, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _vehData = [_bPos, 180, _brdmClass, east] call BIS_fnc_spawnVehicle;
	private _bGrp = _vehData # 2;
	_bGrp setBehaviour "SAFE";
	_bGrp setSpeedMode "LIMITED";
	[_bGrp, [(ws_posBorder # 0) + 260, ws_posBorder # 1, 0], 550] call BIS_fnc_taskPatrol;
	ws_enemyGroups pushBack _bGrp;
};

// 3. Task 1 erstellen & Funkspruch senden
[
	west,
	"ws_task_border",
	[
		"Durchbrechen Sie die innerdeutsche Grenze moeglichst unentdeckt nach Osten auf DDR-Gebiet. Beobachten Sie die Grenztruppen-Streifen mit dem Fernglas und vermeiden Sie unnoetige Feuergefechte.",
		"Phase 1: Innerdeutsche Grenze durchbrechen",
		"Grenzabschnitt"
	],
	ws_posBorder,
	"ASSIGNED",
	1,
	true,
	"walk"
] call BIS_fnc_taskCreate;

["FUEHRUNG", format [
	"Marder, hier Fuehrung. Zeit 0330. Sie haben Gruen fuer Grenzuebertritt. Skalierung aktiv: %1 Mann (Stufe %2). Funkdisziplin halten — Ende.",
	_scale # 0, _scale # 1
]] remoteExec ["WS_fnc_radioMsg", 0];

// 4. Warten bis mindestens ein Spieler tief genug auf DDR-Gebiet eingedrungen ist
waitUntil {
	sleep 3;
	private _players = (allPlayers - entities "HeadlessClient_F") select { alive _x && { side group _x == west } };
	({ ((getPosATL _x) # 0) > ((ws_posBorder # 0) + 260) || { (_x distance2D ws_posKranich) < 900 } } count _players) > 0
};

["ws_task_border", "SUCCEEDED", true] call BIS_fnc_taskSetState;

// Versteckten Wald-Checkpoint oestlich der Grenze als neuen Respawn setzen (Standard-Modus)
private _respMode = ["WS_Param_RespawnMode", 1] call BIS_fnc_getParamValue;
if (_respMode == 1) then {
	private _cp1 = [[(ws_posBorder # 0) + 320, ws_posBorder # 1, 0], 0, 140, 4, 0, 0.4, 0] call BIS_fnc_findSafePos;
	"respawn_west" setMarkerPos [_cp1 # 0, _cp1 # 1, 0];
	"respawn_west" setMarkerText "Versteckter Wald-Sammelpunkt (DDR)";
};

if (ws_alarmLevel == 0) then {
	["FUEHRUNG", "Sauberer Grenzuebertritt, Marder! Keine Reaktion im DDR-Grenznetz. Ruecken Sie nun zum Kontaktpunkt vor."] remoteExec ["WS_fnc_radioMsg", 0];
} else {
	["FUEHRUNG", "Grenze ueberwunden, aber der Abschnitt ist unruhig! Ziehen Sie rasch ins Hinterland Richtung Kontaktpunkt ab."] remoteExec ["WS_fnc_radioMsg", 0];
};
