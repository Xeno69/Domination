/*
	initServer.sqf
	Steuert den gesamten Ablauf von Operation Winterschatten auf dem Server.
*/

if (!isServer) exitWith {};

diag_log "[WS] === Operation Winterschatten (1983) Server-Init gestartet ===";

// Globale Zustandsvariablen (JIP-kompatibel)
ws_locationsReady = false;
publicVariable "ws_locationsReady";

ws_alarmLevel = 0; // 0 = Ruhig, 1 = Verdacht, 2 = Alarmstufe Rot
publicVariable "ws_alarmLevel";

ws_phase = 0;
publicVariable "ws_phase";

ws_kranichRescued = false;
publicVariable "ws_kranichRescued";

ws_kranichDead = false;
publicVariable "ws_kranichDead";

ws_intelSecured = false;
publicVariable "ws_intelSecured";

ws_sabotageDone = false;
publicVariable "ws_sabotageDone";

ws_shilkasDestroyed = false;
publicVariable "ws_shilkasDestroyed";

ws_exfilCalled = false;
publicVariable "ws_exfilCalled";

ws_exfilHeliDead = false;
publicVariable "ws_exfilHeliDead";

ws_missionEnded = false;
publicVariable "ws_missionEnded";

ws_enemyGroups = [];
ws_shilkaList = [];
ws_missionStartTime = diag_tickTime;

// 1. Wetter & Tageszeit gemaess Lobby-Parametern setzen
private _hourParam = ["WS_Param_TimeOfDay", 3] call BIS_fnc_getParamValue;
private _minuteParam = if (_hourParam == 3) then { 30 } else { if (_hourParam == 6) then { 30 } else { 0 } };
setDate [1983, 11, 9, _hourParam, _minuteParam];

private _weatherParam = ["WS_Param_Weather", 0] call BIS_fnc_getParamValue;
switch (_weatherParam) do {
	case 0: {
		0 setOvercast 0.72;
		0 setFog [0.28, 0.018, 25];
		0 setRain 0.25;
	};
	case 1: {
		0 setOvercast 0.95;
		0 setFog [0.55, 0.015, 35];
		0 setRain 0.65;
	};
	case 2: {
		0 setOvercast 0.20;
		0 setFog [0.08, 0.025, 15];
		0 setRain 0;
	};
};
forceWeatherChange;

// 2. Standorte auf gm_weferlingen_winter automatisch ermitteln & validieren
[] call WS_fnc_setupLocations;

// Respawn-Marker an den ermittelten Startpunkt verschieben
"respawn_west" setMarkerPos ws_posStart;

// Alle bereits im Spiel befindlichen Spieler sauber an den Startpunkt setzen
{
	if (side group _x == west) then {
		private _idx = _forEachIndex;
		private _safePos = [ws_posStart, 2 + (_idx * 0.8), 10, 1.2, 0, 0.4, 0] call BIS_fnc_findSafePos;
		_x setPosATL [_safePos # 0, _safePos # 1, 0];
		_x setDir (ws_posStart getDir ws_posBorder);
	};
} forEach (allPlayers - entities "HeadlessClient_F");

ws_locationsReady = true;
publicVariable "ws_locationsReady";

// 3. Alarm- & Stealth-System starten
[] spawn WS_fnc_alarmSystem;

// 4. Hardcore-Niederlagenpruefung (wenn alle Spieler tot & Respawn deaktiviert)
[] spawn {
	private _respawnMode = ["WS_Param_RespawnMode", 1] call BIS_fnc_getParamValue;
	if (_respawnMode != 0) exitWith {};
	sleep 30;
	waitUntil {
		sleep 5;
		private _players = allPlayers - entities "HeadlessClient_F";
		ws_missionEnded || { (count _players > 0) && { { alive _x && { !(lifeState _x == "INCAPACITATED") } } count _players == 0 } }
	};
	if (!ws_missionEnded) then {
		ws_missionEnded = true;
		publicVariable "ws_missionEnded";
		["FUEHRUNG", "Kein Kontakt mehr zu Trupp Marder. Abbruch."] remoteExec ["WS_fnc_radioMsg", 0];
		sleep 6;
		["EndFailed", false] call BIS_fnc_endMissionServer;
	};
};

// 5. Haupt-Missionsablauf sequenziell starten (skaliert vor jeder Phase neu!)
[] spawn {
	// Kurz warten bis erste Spieler geladen haben
	waitUntil { sleep 1; count (allPlayers - entities "HeadlessClient_F") > 0 };
	sleep 4;

	private _scaleInfo = [] call WS_fnc_getScaling;
	diag_log format ["[WS] Missionsstart mit %1 Spielern (Stufe %2, Faktor %3)", _scaleInfo # 0, _scaleInfo # 1, _scaleInfo # 2];

	// Phase 1: Bereitstellungsraum & Grenzuebertritt
	[] call WS_fnc_phase1_border;

	// Phase 2: Kontakt Kranich im DDR-Grenzdorf
	[] call WS_fnc_phase2_kranich;

	// Phase 3: Geheimes NVA-Feldlager (Intel, Sabotage, ggf. Schilka)
	[] call WS_fnc_phase3_camp;

	// Phase 4: Alarmstufe Rot, QRF-Jagd & Exfiltration
	[] call WS_fnc_phase4_exfil;
};
