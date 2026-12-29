/*
	onPlayerRespawn.sqf
	Stellt nach einem Respawn die Winterausruestung und Aktionen sauber wieder her.
*/

params ["_newUnit", "_oldUnit", "_respawn", "_respawnDelay"];

if (!hasInterface) exitWith {};

// Hardcore-Modus pruefen
private _respawnMode = ["WS_Param_RespawnMode", 1] call BIS_fnc_getParamValue;
if (_respawnMode == 0) exitWith {
	_newUnit setDamage 1;
};

[_newUnit] call WS_fnc_applyWinterLoadout;

// Lage-Aktion wieder hinzufuegen
_newUnit addAction [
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

// Nach kurzer Wartezeit zum aktuellen Sammelpunkt (respawn_west) setzen
private _respPos = getMarkerPos "respawn_west";
if !(_respPos isEqualTo [0,0,0]) then {
	private _safePos = [_respPos, 1, 8, 1.2, 0, 0.4, 0] call BIS_fnc_findSafePos;
	_newUnit setPosATL [_safePos # 0, _safePos # 1, 0];
};
