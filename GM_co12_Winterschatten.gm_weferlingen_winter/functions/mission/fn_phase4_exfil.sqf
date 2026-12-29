/*
	WS_fnc_phase4_exfil
	Phase 4: Alarmstufe Rot, skalierte NVA-Fallschirmjaeger-Jagd (Boden + Mi-2 Luftlandung)
	und Exfiltration per Bundeswehr CH-53G ("PELIKAN") ab Not-LZ — inkl. Boden-Fallback!
*/

if (!isServer) exitWith {};

ws_phase = 4;
publicVariable "ws_phase";

// Alarmstufe Rot garantieren
[2, ws_posCamp, "Vollalarm im Raum Weferlingen"] call ws_fnc_escalateAlarm;

// Frisch skalieren fuer das grosse Finale!
private _scale = [] call WS_fnc_getScaling;
private _cfg = _scale # 3;

// 1. Not-LZ markieren & unsichtbares Helipad platzieren
private _pad = createVehicle ["Land_HelipadEmpty_F", ws_posLZ, [], 0, "NONE"];

private _mLZ = createMarker ["ws_mkr_lz", ws_posLZ];
_mLZ setMarkerType "hd_pickup";
_mLZ setMarkerColor "ColorWEST";
_mLZ setMarkerText "Not-LZ 'Falke' (Exfiltration)";

[
	west,
	"ws_task_exfil",
	[
		"Schlagen Sie sich zur Not-LZ 'Falke' durch! Vor Ort koennen Sie per Rauchgranate ODER Funk-Aktion den CH-53G 'PELIKAN' zur Abholung rufen. Halten Sie die Stellung gegen anrueckende NVA-Fallschirmjaeger!",
		"Phase 4: Not-LZ 'Falke' erreichen & Exfiltration",
		"Not-LZ Falke"
	],
	ws_posLZ,
	"ASSIGNED",
	4,
	true,
	"takeoff"
] call BIS_fnc_taskCreate;

// 2. Skalierte QRF-Verfolger spawnen (Fallschirmjaeger-Trupps)
private _qrfCount = _cfg get "qrfGroups";
private _qrfSize = _cfg get "qrfGroupSize";
private _qrfHelis = _cfg get "qrfHelis";
private _qrfArmor = _cfg get "qrfArmor";

private _hunterGroups = [];

for "_i" from 1 to _qrfCount do {
	private _spawnDir = (ws_posLZ getDir ws_posCamp) + (-50 + (_i * 35));
	private _qPos = [ws_posLZ getPos [520 + (random 220), _spawnDir], 0, 80, 3, 0, 0.45, 0] call BIS_fnc_findSafePos;
	private _hGrp = [_qPos, _qrfSize, "para", 0, "HUNT"] call WS_fnc_spawnPatrolGroup;
	_hunterGroups pushBack _hGrp;
};

// Gepanzerte Verfolgung ab Stufe 3 (7+ Spieler)
if (_qrfArmor) then {
	private _armorCls = [
		["gm_gc_army_brdm2_win", "gm_gc_army_bmp1sp2_win", "gm_gc_army_brdm2"],
		["gm_gc_army", "brdm2"],
		"O_MRAP_02_hmg_F"
	] call WS_fnc_resolveClass;
	private _aPos = [ws_posLZ getPos [680, ws_posLZ getDir ws_posCamp], 0, 120, 6, 0, 0.35, 0] call BIS_fnc_findSafePos;
	private _aData = [_aPos, 0, _armorCls, east] call BIS_fnc_spawnVehicle;
	private _aGrp = _aData # 2;
	_aGrp setBehaviour "AWARE";
	_aGrp setSpeedMode "NORMAL";
	_hunterGroups pushBack _aGrp;
	ws_enemyGroups pushBack _aGrp;
};

// NVA Mi-2 Fallschirmjaeger-Luftlandung ab Stufe 2 (4+ Spieler)
if (_qrfHelis > 0) then {
	[_qrfHelis, _qrfSize, _hunterGroups] spawn {
		params ["_heliCount", "_dropSize", "_hGroups"];
		sleep 25;

		private _mi2Class = [
			["gm_gc_airforce_mi2p", "gm_gc_airforce_mi2t", "gm_gc_airforce_mi2ch"],
			["gm_gc_airforce", "mi2"],
			"O_Heli_Light_02_unarmed_F"
		] call WS_fnc_resolveClass;

		for "_h" from 1 to _heliCount do {
			private _origin = [ws_posLZ getPos [2200, 75 + (_h * 25)], 0, 100, 10, 0, 0.5, 0] call BIS_fnc_findSafePos;
			private _dropPos = [ws_posLZ getPos [340 + (random 120), 60 + (_h * 45)], 0, 90, 14, 0, 0.3, 0] call BIS_fnc_findSafePos;
			private _dropPad = createVehicle ["Land_HelipadEmpty_F", [_dropPos # 0, _dropPos # 1, 0], [], 0, "NONE"];

			private _hData = [[_origin # 0, _origin # 1, 120], 270, _mi2Class, east] call BIS_fnc_spawnVehicle;
			private _mi2 = _hData # 0;
			private _pilotGrp = _hData # 2;
			_mi2 flyInHeight 65;

			private _dropGrp = [[_origin # 0, _origin # 1, 0], (_dropSize min 5), "para", 0, "HUNT"] call WS_fnc_spawnPatrolGroup;
			{ _x moveInCargo _mi2; } forEach units _dropGrp;
			_hGroups pushBack _dropGrp;

			["FUEHRUNG", "Warnung Marder! Tieffliegende NVA-Hubschrauber (Mi-2) im Anflug auf Ihren Abschnitt — Luftlandetruppen!"] remoteExec ["WS_fnc_radioMsg", 0];

			private _wpDrop = _pilotGrp addWaypoint [_dropPos, 0];
			_wpDrop setWaypointType "TR UNLOAD";
			_wpDrop setWaypointSpeed "FULL";

			private _wpLeave = _pilotGrp addWaypoint [_origin, 0];
			_wpLeave setWaypointType "MOVE";
			_wpLeave setWaypointStatements ["true", "deleteVehicle (vehicle this); { deleteVehicle _x } forEach thisList;"];

			sleep 35;
		};
	};
};

// Dynamische Verfolgungsschleife: QRF rueckt alle 45 Sekunden Richtung Spieler / LZ vor
[_hunterGroups] spawn {
	params ["_groups"];
	while { !ws_missionEnded } do {
		private _aliveP = (allPlayers - entities "HeadlessClient_F") select { alive _x && { side group _x == west } };
		private _targetP = if (ws_exfilCalled) then {
			ws_posLZ
		} else {
			if (count _aliveP > 0) then { getPosATL (selectRandom _aliveP) } else { ws_posLZ }
		};

		{
			if (!isNull _x && { ({ alive _x } count units _x) > 0 }) then {
				while { count waypoints _x > 0 } do { deleteWaypoint [_x, 0]; };
				private _wp = _x addWaypoint [_targetP, 45];
				_wp setWaypointType "SAD";
				_wp setWaypointBehaviour "AWARE";
				_wp setWaypointSpeed "FULL";
			};
		} forEach _groups;

		sleep 45;
	};
};

// 3. Funk-Aktion & Rauchgranaten-Erkennung an der Not-LZ fuer Spieler einrichten
ws_fnc_requestExfilServer = {
	if (!isServer || ws_exfilCalled) exitWith {};
	ws_exfilCalled = true;
	publicVariable "ws_exfilCalled";
};

// Clients erhalten Funk-Aktion sobald sie <= 150 m von der Not-LZ entfernt sind
ws_fnc_addLzClientAction = {
	if (!hasInterface) exitWith {};
	[] spawn {
		waitUntil { sleep 1; !isNull player };
		if (player getVariable ["ws_hasLzAction", false]) exitWith {};
		player setVariable ["ws_hasLzAction", true];
		player addAction [
			"<t color='#66FF99'>[Funk] PELIKAN (CH-53G) jetzt zur Not-LZ rufen</t>",
			{
				[] remoteExec ["ws_fnc_requestExfilServer", 2];
			},
			nil,
			6,
			true,
			true,
			"",
			"!ws_exfilCalled && { alive _this } && { (_this distance2D ws_posLZ) < 150 }"
		];
	};
};
publicVariable "ws_fnc_addLzClientAction";
[] remoteExec ["ws_fnc_addLzClientAction", 0, true];

// Zusaetzlich automatisch Rauchgranaten im Bereich der LZ erkennen!
[] spawn {
	while { !ws_exfilCalled && !ws_missionEnded } do {
		sleep 2;
		private _smokes = ws_posLZ nearObjects ["SmokeShell", 110];
		if (count _smokes > 0) then {
			["MARDER 1", "Rauch an Not-LZ 'Falke' gesetzt! PELIKAN, kommen Sie rein!"] remoteExec ["WS_fnc_radioMsg", 0];
			[] call ws_fnc_requestExfilServer;
		};
	};
};

// Warten bis Exfiltration gerufen wurde
waitUntil { sleep 1.5; ws_exfilCalled };

// 4. Bundeswehr CH-53G ("PELIKAN") aus Westdeutschland einfliegen lassen
private _heliClass = [
	["gm_ge_army_ch53g", "gm_ge_army_ch53gs", "gm_ge_army_bo105m_vbh"],
	["gm_ge_army", "ch53"],
	"B_Heli_Transport_01_F"
] call WS_fnc_resolveClass;

private _heliSpawn = [(ws_posStart # 0) - 1800, ws_posLZ # 1, 90];
private _heliData = [_heliSpawn, 90, _heliClass, west] call BIS_fnc_spawnVehicle;
private _heli = _heliData # 0;
private _heliGrp = _heliData # 2;

_heli allowFleeing 0;
_heliGrp allowFleeing 0;
_heli flyInHeight 40;
{
	_x setSkill 0.9;
	_x disableAI "AUTOCOMBAT";
	_x setBehaviour "CARELESS";
} forEach units _heliGrp;

["PELIKAN (CH-53G)", "Marder, hier PELIKAN! Rauch und Funk bestaetigt. Ueberquere Grenze im Tiefflug — ETA 90 Sekunden. LZ freihalten!"] remoteExec ["WS_fnc_radioMsg", 0];

// Falls PELIKAN abgeschossen wird -> Boden-Exfiltration als Fallback
_heli addEventHandler ["Killed", {
	ws_exfilHeliDead = true;
	publicVariable "ws_exfilHeliDead";
}];

// Anflug zur Not-LZ
private _wpApproach = _heliGrp addWaypoint [ws_posLZ, 0];
_wpApproach setWaypointType "MOVE";
_wpApproach setWaypointSpeed "FULL";
_wpApproach setWaypointStatements ["true", "(vehicle this) land 'GET IN';"];

// Not-Start-Aktion fuer Passagiere (falls jemand zurueckbleibt)
ws_forceTakeoff = false;
publicVariable "ws_forceTakeoff";

[
	_heli,
	[
		"<t color='#FFCC66'>[PELIKAN] Alle an Bord — SOFORT STARTEN!</t>",
		{
			ws_forceTakeoff = true;
			publicVariable "ws_forceTakeoff";
		},
		nil,
		6,
		true,
		true,
		"",
		"(_this in _target) && { !ws_forceTakeoff }"
	]
] remoteExec ["addAction", 0, true];

// Warten bis Hubschrauber gelandet oder abgeschossen wurde
waitUntil {
	sleep 2;
	ws_exfilHeliDead || { !alive _heli } || { ((_heli distance2D ws_posLZ) < 90) && { ((getPosATL _heli) # 2) < 4 } }
};

if (!ws_exfilHeliDead && { alive _heli }) then {
	["PELIKAN (CH-53G)", "PELIKAN am Boden! Aufsitzen, Aufsitzen — wir stehen hier nicht lange!"] remoteExec ["WS_fnc_radioMsg", 0];

	private _landTime = diag_tickTime;
	waitUntil {
		sleep 2;
		private _alivePlayers = (allPlayers - entities "HeadlessClient_F") select { alive _x && { side group _x == west } };
		private _inHeli = { _x in _heli } count _alivePlayers;
		ws_exfilHeliDead
		|| { !alive _heli }
		|| { ws_forceTakeoff && { _inHeli > 0 } }
		|| { (count _alivePlayers > 0) && { _inHeli == count _alivePlayers } }
		|| { ((diag_tickTime - _landTime) > 105) && { _inHeli > 0 } }
	};

	if (!ws_exfilHeliDead && { alive _heli }) then {
		["PELIKAN (CH-53G)", "Alle gesichert! Heben ab — Kurs West Richtung Bundesrepublik!"] remoteExec ["WS_fnc_radioMsg", 0];

		_heli land "NONE";
		while { count waypoints _heliGrp > 0 } do { deleteWaypoint [_heliGrp, 0]; };
		private _wpHome = _heliGrp addWaypoint [_heliSpawn, 0];
		_wpHome setWaypointType "MOVE";
		_wpHome setWaypointSpeed "FULL";
		_heli flyInHeight 75;

		waitUntil {
			sleep 2;
			ws_exfilHeliDead || { !alive _heli } || { ((getPosATL _heli) # 0) < (ws_posBorder # 0) } || { (_heli distance2D ws_posLZ) > 1300 }
		};

		if (!ws_exfilHeliDead && { alive _heli }) then {
			ws_missionEnded = true;
			publicVariable "ws_missionEnded";
			["ws_task_exfil", "SUCCEEDED", true] call BIS_fnc_taskSetState;
			["FUEHRUNG", "Willkommen daheim, Marder! Hervorragende Arbeit — Debriefing folgt."] remoteExec ["WS_fnc_radioMsg", 0];
			sleep 6;
			["EndSuccessFull", true] call BIS_fnc_endMissionServer;
		};
	};
};

// 5. FALLBACK: Falls PELIKAN abgeschossen wurde -> Durchbruch zu Fuss ueber die Grenze!
if (!ws_missionEnded) then {
	["FUEHRUNG", "MAYDAY! PELIKAN wurde abgeschossen! Sofort zu Fuss nach Westen ueber die innerdeutsche Grenze absetzen!"] remoteExec ["WS_fnc_radioMsg", 0];
	["ws_task_exfil", ws_posStart] call BIS_fnc_taskSetDestination;
	["ws_task_exfil", [
		"PELIKAN wurde abgeschossen! Schlagen Sie sich mit den Unterlagen zu Fuss zurueck nach Westen ueber die innerdeutsche Grenze (westlich der Grenzlinie) durch!",
		"Phase 4 (NOTFALL): Durchbruch ueber die Grenze (BRD)",
		"Grenzdurchbruch West"
	]] call BIS_fnc_taskSetDescription;

	waitUntil {
		sleep 3;
		private _aliveP = (allPlayers - entities "HeadlessClient_F") select { alive _x && { side group _x == west } };
		(count _aliveP > 0) && { ({ ((getPosATL _x) # 0) < ((ws_posBorder # 0) - 180) } count _aliveP) == count _aliveP }
	};

	ws_missionEnded = true;
	publicVariable "ws_missionEnded";
	["ws_task_exfil", "SUCCEEDED", true] call BIS_fnc_taskSetState;
	["FUEHRUNG", "Marder auf bundesdeutschem Gebiet aufgenommen! Die Unterlagen sind sicher!"] remoteExec ["WS_fnc_radioMsg", 0];
	sleep 5;
	["EndSuccessGround", true] call BIS_fnc_endMissionServer;
};
