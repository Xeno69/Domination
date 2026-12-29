/*
	WS_fnc_resolveClass
	Prueft bevorzugte Global-Mobilization-Klassennamen gegen CfgVehicles / CfgWeapons.
	Falls eine spezifische Variante in einer GM-Version abweicht, wird automatisch
	eine passende GM-Klasse per Substring-Filter gefunden (kein Missing-Class-Fehler).

	Parameter:
		0: ARRAY  - Bevorzugte Klassennamen (in Prioritaetsreihenfolge)
		1: ARRAY  - Substring-Filter fuer automatische Suche, z.B. ["gm_gc_army", "rifleman"]
		2: STRING - Fallback-Klasse (Basis-Arma-3, nur im Notfall)
		3: STRING - Config-Wurzel (Standard: "CfgVehicles")
*/

params [
	["_preferred", [], [[]]],
	["_filters", [], [[]]],
	["_fallback", "O_Soldier_F", [""]],
	["_root", "CfgVehicles", [""]]
];

if (isNil "ws_classCache") then {
	ws_classCache = createHashMap;
};

private _cacheKey = format ["%1|%2|%3", _root, _preferred joinString ",", _filters joinString ","];
if (_cacheKey in ws_classCache) exitWith {
	ws_classCache get _cacheKey
};

private _cfgRoot = configFile >> _root;
private _resolved = "";

// 1. Bevorzugte Klassen der Reihe nach pruefen
{
	private _cls = _cfgRoot >> _x;
	if (isClass _cls) then {
		private _scope = getNumber (_cls >> "scope");
		if (_root != "CfgVehicles" || { _scope >= 1 }) exitWith {
			_resolved = _x;
		};
	};
} forEach _preferred;

// 2. Falls keine exakte Klasse passte: dynamisch passende GM-Klasse suchen
if (_resolved == "" && { count _filters > 0 }) then {
	private _lowerFilters = _filters apply { toLower _x };
	private _matches = (format [
		"isClass _x && { getNumber (_x >> 'scope') >= 2 }"
	]) configClasses _cfgRoot;

	{
		private _name = toLower (configName _x);
		private _ok = true;
		{
			if (_name find _x < 0) exitWith { _ok = false; };
		} forEach _lowerFilters;
		if (_ok) exitWith {
			_resolved = configName _x;
		};
	} forEach _matches;
};

// 3. Notfall-Fallback
if (_resolved == "") then {
	diag_log format ["[WS] WARNUNG: Keine GM-Klasse gefunden fuer %1 (Filter: %2). Nutze Fallback: %3", _preferred, _filters, _fallback];
	_resolved = _fallback;
};

ws_classCache set [_cacheKey, _resolved];
_resolved
