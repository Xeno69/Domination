/*
	WS_fnc_alarmSystem
	Ueberwacht Feindkontakte auf dem Server.
	Wird eine Feindgruppe innerhalb von 16 Sekunden nach Sichtung ausgeschaltet,
	bleibt der globale Alarm aus (Stealth-Belohnung). Andernfalls eskaliert die Alarmstufe.
*/

if (!isServer) exitWith {};

// Hilfsfunktion: Leuchtrakete ueber einer Position abschiessen
ws_fnc_fireFlare = {
	params [["_pos", [0,0,0]], ["_color", "white"]];
	private _flareClass = if (_color == "red") then { "F_40mm_Red" } else { "F_40mm_White" };
	private _flarePos = [(_pos # 0) + (random 60 - 30), (_pos # 1) + (random 60 - 30), 135];
	private _flare = createVehicle [_flareClass, _flarePos, [], 0, "NONE"];
	_flare setVelocity [0, 0, -6];
};

// Globale Alarm-Eskalationsfunktion (auch direkt aus Phase 3/4 aufrufbar)
ws_fnc_escalateAlarm = {
	params [
		["_targetLevel", 1, [0]],
		["_alertPos", [0,0,0], [[]]],
		["_reason", "Feindberuehrung", [""]]
	];

	if (!isServer) exitWith {};
	if (_targetLevel <= ws_alarmLevel) exitWith {};

	ws_alarmLevel = _targetLevel;
	publicVariable "ws_alarmLevel";

	diag_log format ["[WS] ALARM ESKALIERT -> Stufe %1 bei %2 (%3)", ws_alarmLevel, _alertPos, _reason];

	if (ws_alarmLevel == 1) then {
		[_alertPos, "white"] call ws_fnc_fireFlare;
		["FUEHRUNG", format ["Achtung Marder! Abgehoerter NVA-Funk: %1. Suchtrupps und Leuchtmittel im Abschnitt!", _reason]] remoteExec ["WS_fnc_radioMsg", 0];

		// Naechste freie Feindgruppe zur Kontaktposition schicken
		private _nearestGrp = grpNull;
		private _bestDist = 900;
		{
			if (!isNull _x && { ({ alive _x } count units _x) > 0 }) then {
				private _d = (getPosATL (leader _x)) distance2D _alertPos;
				if (_d < _bestDist && { !(_x getVariable ["ws_isStatic", false]) }) then {
					_bestDist = _d;
					_nearestGrp = _x;
				};
			};
		} forEach ws_enemyGroups;

		if (!isNull _nearestGrp) then {
			while { count waypoints _nearestGrp > 0 } do { deleteWaypoint [_nearestGrp, 0]; };
			private _wp = _nearestGrp addWaypoint [_alertPos, 35];
			_wp setWaypointType "SAD";
			_wp setWaypointBehaviour "AWARE";
			_wp setWaypointSpeed "NORMAL";
		};
	};

	if (ws_alarmLevel >= 2) then {
		[_alertPos, "red"] call ws_fnc_fireFlare;
		[_alertPos, "white"] call ws_fnc_fireFlare;
		["FUEHRUNG", format ["ALARMSTUFE ROT! %1 — NVA mobilisiert Fallschirmjaeger-QRF im Raum Weferlingen!", _reason]] remoteExec ["WS_fnc_radioMsg", 0];
	};
};

// Kontinuierliche Ueberwachung aller registrierten Feindgruppen
while { !ws_missionEnded } do {
	sleep 3;

	if (ws_alarmLevel >= 2) then {
		// Bei Alarmstufe Rot periodisch Leuchtraketen ueber dem Kampfgebiet abfeuern (Nacht/Daemmerung)
		if (sunOrMoon < 0.65 && { random 1 < 0.14 }) then {
			private _alivePlayers = (allPlayers - entities "HeadlessClient_F") select { alive _x };
			if (count _alivePlayers > 0) then {
				private _p = getPosATL (selectRandom _alivePlayers);
				[_p, selectRandom ["white", "red"]] call ws_fnc_fireFlare;
			};
		};
		continue;
	};

	private _players = (allPlayers - entities "HeadlessClient_F") select { alive _x && { side group _x == west } };
	if (count _players == 0) then { continue; };

	{
		private _grp = _x;
		if (isNull _grp || { ({ alive _x } count units _grp) == 0 }) then { continue; };

		private _spottedPlayer = objNull;
		{
			if ((_grp knowsAbout _x) >= 2.2) exitWith { _spottedPlayer = _x; };
		} forEach _players;

		if (!isNull _spottedPlayer) then {
			private _spotStart = _grp getVariable ["ws_spotStart", -1];
			if (_spotStart < 0) then {
				_grp setVariable ["ws_spotStart", diag_tickTime];
				_grp setVariable ["ws_spotPos", getPosATL _spottedPlayer];
			} else {
				// 16 Sekunden Funk-Verzoegerung: Werden alle Gegner vorher ausgeschaltet, bleibt der Alarm aus!
				if ((diag_tickTime - _spotStart) >= 16) then {
					private _pos = _grp getVariable ["ws_spotPos", getPosATL _spottedPlayer];
					private _nextLevel = if (ws_alarmLevel == 0) then { 1 } else { 2 };
					[_nextLevel, _pos, "NVA-Streife meldet bewaffnete Eindringlinge"] call ws_fnc_escalateAlarm;
					_grp setVariable ["ws_spotStart", -1];
				};
			};
		} else {
			if ((_grp getVariable ["ws_spotStart", -1]) >= 0) then {
				_grp setVariable ["ws_spotStart", -1];
			};
		};
	} forEach ws_enemyGroups;
};
