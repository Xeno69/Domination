/*
	WS_fnc_getScaling
	Berechnet die dynamische Missionsskalierung anhand der aktuell aktiven Spieler (2-12)
	sowie des gewaehlten Lobby-Skalierungsmultiplikators.

	Rueckgabe:
		[
			_playerCount,   // Aktive Spieler (min. 1)
			_tier,          // Stufe 1..4
			_mult,          // Lobby-Faktor (0.75 / 1.0 / 1.3 / 1.6)
			_cfg            // HashMap mit allen skalierten Parametern fuer Phase 1-4
		]
*/

private _players = (count (allPlayers - entities "HeadlessClient_F")) max 1;
private _multPct = ["WS_Param_ScaleMult", 100] call BIS_fnc_getParamValue;
private _mult = _multPct / 100;

// Effektive Spielerzahl fuer Stufenberechnung
private _eff = (_players * _mult) max 1;

private _tier = 1;
if (_eff > 3.5) then { _tier = 2; };
if (_eff > 6.5) then { _tier = 3; };
if (_eff > 9.5) then { _tier = 4; };

private _cfg = switch (_tier) do {
	// STUFE 1: 2-3 Spieler (Stealth-Kleinsttrupp)
	case 1: {
		createHashMapFromArray [
			["borderPatrols", 2],
			["borderGroupSize", 2],
			["borderUAZ", 1],
			["borderBRDM", 0],

			["kranichGroups", 1],
			["kranichGroupSize", 4],
			["kranichHouseGuards", 2],
			["kranichVeh", "none"],

			["campSentries", 4],
			["campPatrols", 2],
			["campPatrolSize", 3],
			["campShilkas", 1],
			["campShilkaCrewed", false], // Fuer 2-3 Spieler unbemannt/Wartung -> mit Sprengladung ausschaltbar
			["campArmor", "none"],

			["qrfGroups", 1],
			["qrfGroupSize", 4],
			["qrfHelis", 0],
			["qrfArmor", false],

			["aiSkill", 0.45],
			["aiAccuracy", 0.25],
			["aiSpot", 0.50]
		]
	};

	// STUFE 2: 4-6 Spieler (Klassischer Fernspaehtrupp)
	case 2: {
		createHashMapFromArray [
			["borderPatrols", 3],
			["borderGroupSize", 3],
			["borderUAZ", 1],
			["borderBRDM", 1],

			["kranichGroups", 2],
			["kranichGroupSize", 4],
			["kranichHouseGuards", 3],
			["kranichVeh", "uaz"],

			["campSentries", 6],
			["campPatrols", 3],
			["campPatrolSize", 4],
			["campShilkas", 1],
			["campShilkaCrewed", true],
			["campArmor", "brdm"],

			["qrfGroups", 2],
			["qrfGroupSize", 5],
			["qrfHelis", 1],
			["qrfArmor", false],

			["aiSkill", 0.52],
			["aiAccuracy", 0.30],
			["aiSpot", 0.56]
		]
	};

	// STUFE 3: 7-9 Spieler (Verstaerkter Zug / 2 Trupps)
	case 3: {
		createHashMapFromArray [
			["borderPatrols", 4],
			["borderGroupSize", 4],
			["borderUAZ", 2],
			["borderBRDM", 1],

			["kranichGroups", 3],
			["kranichGroupSize", 4],
			["kranichHouseGuards", 4],
			["kranichVeh", "brdm"],

			["campSentries", 8],
			["campPatrols", 4],
			["campPatrolSize", 5],
			["campShilkas", 1],
			["campShilkaCrewed", true],
			["campArmor", "bmp"],

			["qrfGroups", 3],
			["qrfGroupSize", 5],
			["qrfHelis", 1],
			["qrfArmor", true],

			["aiSkill", 0.58],
			["aiAccuracy", 0.35],
			["aiSpot", 0.62]
		]
	};

	// STUFE 4: 10-12 Spieler (Volle Doppeltrupp-Operation)
	default {
		createHashMapFromArray [
			["borderPatrols", 5],
			["borderGroupSize", 4],
			["borderUAZ", 2],
			["borderBRDM", 2],

			["kranichGroups", 3],
			["kranichGroupSize", 5],
			["kranichHouseGuards", 5],
			["kranichVeh", "btr"],

			["campSentries", 10],
			["campPatrols", 5],
			["campPatrolSize", 6],
			["campShilkas", 2],
			["campShilkaCrewed", true],
			["campArmor", "bmp_brdm"],

			["qrfGroups", 4],
			["qrfGroupSize", 6],
			["qrfHelis", 2],
			["qrfArmor", true],

			["aiSkill", 0.65],
			["aiAccuracy", 0.40],
			["aiSpot", 0.68]
		]
	};
};

[_players, _tier, _mult, _cfg]
