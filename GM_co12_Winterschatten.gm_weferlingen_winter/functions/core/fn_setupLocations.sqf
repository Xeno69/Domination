/*
	WS_fnc_setupLocations
	Ermittelt automatisch reale, sichere und stimmige Einsatzorte auf gm_weferlingen_winter
	entlang der innerdeutschen Grenze (West -> Grenze -> DDR-Dorf Kranich -> Waldlager -> Not-LZ).

	Optional: Falls im Eden-Editor Marker namens
		ws_override_start, ws_override_border, ws_override_kranich, ws_override_camp, ws_override_lz
	gesetzt wurden, werden diese bevorzugt verwendet!
*/

if (!isServer) exitWith {};

private _worldHalf = worldSize / 2;
private _mapCenter = [_worldHalf, _worldHalf, 0];

// Hilfsfunktion: Pruefen ob ein manueller Eden-Override-Marker existiert
private _fnc_getOverride = {
	params ["_mkr"];
	private _p = getMarkerPos _mkr;
	if (_p isEqualTo [0,0,0]) then { [] } else { [_p # 0, _p # 1, 0] }
};

// 1. Alle benannten Orte auf der Karte auslesen
private _allLocs = nearestLocations [_mapCenter, ["NameVillage", "NameCity", "NameCityCapital", "NameLocal"], _worldHalf * 1.4];

private _fnc_findTownByNames = {
	params ["_names"];
	private _found = locationNull;
	{
		private _target = toLower _x;
		private _idx = _allLocs findIf { (toLower (text _x)) == _target };
		if (_idx >= 0) exitWith { _found = _allLocs # _idx; };
	} forEach _names;
	_found
};

// Bevorzugte historische Grenzorte in Weferlingen
private _westLoc = [["Grasleben", "Mackendorf", "Querenhorst", "Saalsdorf", "Mariental"]] call _fnc_findTownByNames;
private _eastLoc = [["Doehren", "Döhren", "Walbeck", "Weferlingen", "Eschenrode", "Seggerde", "Siestedt"]] call _fnc_findTownByNames;

// Falls Ortsnamen abweichen: Westlichsten/Oestlichsten Ort nahe Kartenmitte waehlen
private _westPos = if (!isNull _westLoc) then {
	locationPosition _westLoc
} else {
	private _westCandidates = _allLocs select { (locationPosition _x) # 0 < (_worldHalf - 1500) };
	if (count _westCandidates > 0) then { locationPosition (_westCandidates # 0) } else { [_worldHalf - 3500, _worldHalf, 0] }
};

private _eastPos = if (!isNull _eastLoc) then {
	locationPosition _eastLoc
} else {
	private _eastCandidates = _allLocs select { (locationPosition _x) # 0 > (_worldHalf + 1500) };
	if (count _eastCandidates > 0) then { locationPosition (_eastCandidates # 0) } else { [_worldHalf + 2500, _worldHalf, 0] }
};

private _kranichVillageName = if (!isNull _eastLoc) then { text _eastLoc } else { "Grenzdorf Ost" };

// 2. Innerdeutsche Grenze zwischen West- und Ost-Ort lokalisieren
ws_posBorder = ["ws_override_border"] call _fnc_getOverride;
if (count ws_posBorder == 0) then {
	private _midPoint = [((_westPos # 0) + (_eastPos # 0)) / 2, ((_westPos # 1) + (_eastPos # 1)) / 2, 0];

	// Nach echten GM-Grenzwachtuermen oder Grenzzaeunen im Mittelkorridor suchen
	private _borderObjs = nearestTerrainObjects [_midPoint, ["WALL", "FENCE", "BUILDING", "HOUSE", "HIDE"], 2200, true];
	private _tower = objNull;
	{
		private _model = toLower (str _x);
		if ((_model find "bt9" >= 0) || (_model find "bt11" >= 0) || (_model find "border" >= 0) || (_model find "gm_fence_border" >= 0)) exitWith {
			_tower = _x;
		};
	} forEach _borderObjs;

	if (!isNull _tower) then {
		private _tp = getPosATL _tower;
		ws_posBorder = [_tp # 0, _tp # 1, 0];
		diag_log format ["[WS] Echte GM-Grenzanlage gefunden bei %1 (%2)", ws_posBorder, _tower];
	} else {
		ws_posBorder = [_midPoint, 0, 300, 4, 0, 0.4, 0] call BIS_fnc_findSafePos;
		ws_posBorder = [ws_posBorder # 0, ws_posBorder # 1, 0];
	};
};

// 3. Westdeutscher Startpunkt (ca. 800-1100 m westlich der Grenze im Wald)
ws_posStart = ["ws_override_start"] call _fnc_getOverride;
if (count ws_posStart == 0) then {
	private _searchStart = [(ws_posBorder # 0) - 950, (ws_posBorder # 1) + (random 400 - 200), 0];
	private _bestStart = selectBestPlaces [_searchStart, 450, "forest * (1 - houses) * (1 - sea)", 35, 8];
	private _picked = if (count _bestStart > 0) then { (_bestStart # 0) # 0 } else { _searchStart };
	private _safe = [_picked, 0, 180, 6, 0, 0.35, 0] call BIS_fnc_findSafePos;
	ws_posStart = [_safe # 0, _safe # 1, 0];
};

// 4. DDR-Dorf fuer Informant "Kranich" (mit begehbarem Gebaeude)
ws_posKranich = ["ws_override_kranich"] call _fnc_getOverride;
if (count ws_posKranich == 0) then {
	// Sicherstellen, dass Dorf mindestens 900 m oestlich der Grenze liegt
	if ((_eastPos # 0) < (ws_posBorder # 0) + 700) then {
		private _altEast = _allLocs select {
			private _p = locationPosition _x;
			(_p # 0) > (ws_posBorder # 0) + 900 && { (_p distance2D ws_posBorder) < 4200 }
		};
		if (count _altEast > 0) then {
			private _chosen = _altEast # 0;
			_eastPos = locationPosition _chosen;
			_kranichVillageName = text _chosen;
		};
	};
	ws_posKranich = [_eastPos # 0, _eastPos # 1, 0];
};

// 5. Geheimes NVA-Waldfeldlager (ca. 1600-2400 m oestlich/nordoestlich von Kranich, abgelegen im Wald)
ws_posCamp = ["ws_override_camp"] call _fnc_getOverride;
if (count ws_posCamp == 0) then {
	private _campDir = selectRandom [55, 75, 105, 125];
	private _campSeed = ws_posKranich getPos [1850, _campDir];
	// Innerhalb der Kartengrenzen halten
	_campSeed = [((_campSeed # 0) max 1500) min (worldSize - 1500), ((_campSeed # 1) max 1500) min (worldSize - 1500), 0];

	private _bestCamp = selectBestPlaces [_campSeed, 650, "(meadow + 0.5 * forest) * (1 - houses) * (1 - sea) * (1 - hills)", 40, 10];
	private _campCenter = _campSeed;
	{
		private _cand = _x # 0;
		private _flat = _cand isFlatEmpty [16, -1, 0.35, 16, 0, false, objNull];
		if (count _flat > 0 && { (_cand distance2D ws_posKranich) > 1000 }) exitWith {
			_campCenter = [_flat # 0, _flat # 1, 0];
		};
	} forEach _bestCamp;

	private _safeCamp = [_campCenter, 0, 220, 14, 0, 0.35, 0] call BIS_fnc_findSafePos;
	ws_posCamp = [_safeCamp # 0, _safeCamp # 1, 0];
};

// 6. Exfiltrations-LZ (weite freie Wiese ca. 1200-1650 m von Lager entfernt, Richtung Westen)
ws_posLZ = ["ws_override_lz"] call _fnc_getOverride;
if (count ws_posLZ == 0) then {
	private _lzAngle = (ws_posCamp getDir ws_posStart) + (selectRandom [-35, 35]);
	private _lzSeed = ws_posCamp getPos [1400, _lzAngle];
	_lzSeed = [((_lzSeed # 0) max 1200) min (worldSize - 1200), ((_lzSeed # 1) max 1200) min (worldSize - 1200), 0];

	private _bestLZ = selectBestPlaces [_lzSeed, 600, "meadow * (1 - forest) * (1 - trees) * (1 - houses) * (1 - sea)", 40, 12];
	private _lzCenter = _lzSeed;
	{
		private _cand = _x # 0;
		private _flat = _cand isFlatEmpty [22, -1, 0.25, 20, 0, false, objNull];
		if (count _flat > 0 && { (_cand distance2D ws_posCamp) > 850 }) exitWith {
			_lzCenter = [_flat # 0, _flat # 1, 0];
		};
	} forEach _bestLZ;

	private _safeLZ = [_lzCenter, 0, 250, 18, 0, 0.28, 0] call BIS_fnc_findSafePos;
	ws_posLZ = [_safeLZ # 0, _safeLZ # 1, 0];
};

ws_kranichVillageName = _kranichVillageName;

publicVariable "ws_posStart";
publicVariable "ws_posBorder";
publicVariable "ws_posKranich";
publicVariable "ws_kranichVillageName";
publicVariable "ws_posCamp";
publicVariable "ws_posLZ";

// Taktische Grundmarker auf der Karte setzen (Grenzlinie + Start)
private _mStart = createMarker ["ws_mkr_start", ws_posStart];
_mStart setMarkerType "mil_start";
_mStart setMarkerColor "ColorWEST";
_mStart setMarkerText "Bereitstellung Marder (BRD)";

private _mBorder = createMarker ["ws_mkr_border", ws_posBorder];
_mBorder setMarkerType "mil_warning";
_mBorder setMarkerColor "ColorRed";
_mBorder setMarkerText "Grenzabschnitt (Vermutete Luecke)";

diag_log format [
	"[WS] Standorte ermittelt -> Start: %1 | Grenze: %2 | Kranich (%3): %4 | Lager: %5 | LZ: %6",
	ws_posStart, ws_posBorder, ws_kranichVillageName, ws_posKranich, ws_posCamp, ws_posLZ
];
