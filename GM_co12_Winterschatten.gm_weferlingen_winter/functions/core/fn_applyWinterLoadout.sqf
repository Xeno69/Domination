/*
	WS_fnc_applyWinterLoadout
	Ruestet Spieler mit authentischer 1983-Bundeswehr-Winterausruestung (Parka / Winterbezug)
	sowie einsatzwichtigem SpecOps-Material (Rauch, Fernglas, Verbandmaterial, Sprengladungen) aus.
*/

params [["_unit", player, [objNull]]];
if (!local _unit) exitWith {};

// 1. Optionalen GM-Winterparka & Winter-Helmbezug anlegen (Inhalt der Uniform bleibt erhalten)
private _winterUniform = [
	[
		"gm_ge_army_uniform_soldier_parka_80_win",
		"gm_ge_army_uniform_soldier_parka_80_ols",
		"gm_ge_army_uniform_soldier_80_win"
	],
	["gm_ge_army_uniform", "parka"],
	"",
	"CfgWeapons"
] call WS_fnc_resolveClass;

if (_winterUniform != "" && { uniform _unit != _winterUniform }) then {
	private _uItems = uniformItems _unit;
	_unit forceAddUniform _winterUniform;
	{ _unit addItemToUniform _x; } forEach _uItems;
};

private _winterHelmet = [
	[
		"gm_ge_headgear_m62_cover_win",
		"gm_ge_headgear_winterhat_80_oli",
		"gm_ge_headgear_beret_grn_recon"
	],
	["gm_ge_headgear", "win"],
	"",
	"CfgWeapons"
] call WS_fnc_resolveClass;

if (_winterHelmet != "") then {
	_unit addHeadgear _winterHelmet;
};

// 2. 1983-Navigationsausruestung (Karte, Kompass, Uhr, Fernglas)
if !("ItemMap" in assignedItems _unit) then { _unit linkItem "ItemMap"; };
if !("ItemCompass" in assignedItems _unit) then { _unit linkItem "ItemCompass"; };
if !("ItemWatch" in assignedItems _unit) then { _unit linkItem "ItemWatch"; };

private _coldWarNav = ["WS_Param_ColdWarNav", 1] call BIS_fnc_getParamValue;
if (_coldWarNav == 1) then {
	_unit unlinkItem "ItemGPS";
	_unit removeItems "ItemGPS";
} else {
	if !("ItemGPS" in assignedItems _unit) then { _unit linkItem "ItemGPS"; };
};

// Fernglas falls keines vorhanden
if (binocular _unit == "") then {
	private _bino = [
		["gm_ferod16_oli", "gm_ferod16_des", "Binocular"],
		["gm_ferod16"],
		"Binocular",
		"CfgWeapons"
	] call WS_fnc_resolveClass;
	_unit addWeapon _bino;
};

// 3. Basis-Survival & Exfil-Signalmittel (Rauch, Erste Hilfe, Leuchtstaebe)
for "_i" from 1 to 2 do { _unit addItem "FirstAidKit"; };
_unit addItem "SmokeShell";
_unit addItem "SmokeShellGreen";
_unit addItem "SmokeShellRed";

// 4. Sprengmeister / Truppfuehrer (oder alle bei <= 3 Spielern) erhalten Sprengladungen
private _roleDesc = toLower (roleDescription _unit);
private _playerCount = count (allPlayers - entities "HeadlessClient_F");
if ((_roleDesc find "spreng" >= 0) || (_roleDesc find "fuehrer" >= 0) || (_playerCount <= 3)) then {
	if (backpack _unit == "") then {
		private _bp = [
			["gm_ge_army_backpack_80_oli", "B_FieldPack_oli"],
			["gm_ge_army_backpack"],
			"B_FieldPack_oli",
			"CfgVehicles"
		] call WS_fnc_resolveClass;
		_unit addBackpack _bp;
	};
	_unit addItemToBackpack "DemoCharge_Remote_Mag";
	_unit addItemToBackpack "DemoCharge_Remote_Mag";
};
