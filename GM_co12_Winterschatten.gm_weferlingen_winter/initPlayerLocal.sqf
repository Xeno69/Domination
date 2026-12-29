/*
	initPlayerLocal.sqf
	Client-Initialisierung (inkl. JIP-Unterstuetzung).
*/

params ["_player", "_didJIP"];

if (!hasInterface) exitWith {};

// Schwarzer Bildschirm waehrend Terrain-Anker & Loadout bereitgestellt werden
cutText ["", "BLACK FADED", 10];
setViewDistance 1800;
setObjectViewDistance [1500, 100];

// Warten bis Server die dynamischen Weferlingen-Positionen bereitgestellt hat
waitUntil { !isNil "ws_locationsReady" && { ws_locationsReady } };

// JIP-Spieler an aktuellen Sammelpunkt (respawn_west) oder zum Truppfuehrer setzen
if (_didJIP) then {
	private _targetPos = getMarkerPos "respawn_west";
	private _aliveFriends = (allPlayers - [_player]) select { alive _x && { side group _x == west } };
	if (count _aliveFriends > 0 && { !isNil "ws_phase" && { ws_phase >= 2 } }) then {
		private _leader = _aliveFriends # 0;
		private _nearPos = [getPosATL _leader, 3, 15, 1.5, 0, 0.4, 0] call BIS_fnc_findSafePos;
		_player setPosATL [_nearPos # 0, _nearPos # 1, 0];
	} else {
		private _safeStart = [_targetPos, 2, 10, 1.5, 0, 0.4, 0] call BIS_fnc_findSafePos;
		_player setPosATL [_safeStart # 0, _safeStart # 1, 0];
	};
};

// Authentische 1983-Winterausruestung & GPS-Regel anwenden
[_player] call WS_fnc_applyWinterLoadout;

// Hardcore-Modus: Bei Tod direkt in Zuschauer-Kamera (kein Respawn)
private _respawnMode = ["WS_Param_RespawnMode", 1] call BIS_fnc_getParamValue;
if (_respawnMode == 0) then {
	_player addEventHandler ["Killed", {
		params ["_unit"];
		["Initialize", [_unit, [west], false, true, true, true, true, true, true, true]] call BIS_fnc_EGSpectator;
		hint "Hardcore-Modus aktiv: Kein Respawn. Sie befinden sich im Zuschauermodus.";
	}];
};

// Einsatzbesprechung & Tagebuch anlegen
[] call WS_fnc_briefing;

// Status-Aktion fuer Gruppenfuehrer / Spieler: Aktuelle Skalierung & Alarmstatus pruefen
_player addAction [
	"<t color='#A8D8FF'>[Funk] Lage- & Skalierungsstatus pruefen</t>",
	{
		private _scale = [] call WS_fnc_getScaling;
		private _alarmTxt = switch (ws_alarmLevel) do {
			case 0: { "RUHIG (Unentdeckt)" };
			case 1: { "VERDACHT (NVA-Suchtrupps aktiv)" };
			default { "ALARMSTUFE ROT (QRF & Luftlandung aktiv!)" };
		};
		hintSilent parseText format [
			"<t size='1.15' color='#8CC4FF'>LAGEMELDUNG MARDER</t><br/><br/>" +
			"Aktive Spieler: <t color='#FFFFFF'>%1</t><br/>" +
			"Skalierungsstufe: <t color='#FFE066'>Stufe %2 / 4</t> (Faktor %3x)<br/>" +
			"Gegner-Alarmstatus: <t color='#FF7777'>%4</t><br/>" +
			"Aktuelle Phase: <t color='#FFFFFF'>%5 / 4</t>",
			_scale # 0, _scale # 1, _scale # 2, _alarmTxt, ws_phase
		];
	},
	nil,
	0.5,
	false,
	true,
	"",
	"alive _this"
];

// Intro-Sequenz einblenden
[_didJIP] spawn WS_fnc_intro;
