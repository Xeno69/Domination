// by Xeno / Domination Team Proximity HUD
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

disableSerialization;

private _saved = profileNamespace getVariable "dom_teamhud_mode";
if (isNil "_saved") then {
	// Auto-disable by default if client already runs DUI Squad Radar or ShackTac UI
	private _hasExtRadar = isClass (configFile >> "CfgPatches" >> "diwako_dui_radar")
		|| {isClass (configFile >> "CfgPatches" >> "sthud")
		|| {isClass (configFile >> "CfgPatches" >> "STUI_Core")}};
	d_teamhud_mode = [1, 0] select _hasExtRadar;
} else {
	d_teamhud_mode = ((floor _saved) max 0) min 2;
};

d_teamhud_layer = "d_teamhud_layer" call BIS_fnc_rscLayer;
d_teamhud_iconcache = createHashMap;
d_teamhud_cache = [];
d_teamhud_lastscan = -10;
d_teamhud_alpha = 0;
d_teamhud_lastalpha = -1;
d_teamhud_visible = false;
d_teamhud_lastrange = -1;
d_teamhud_lastgeom = [];
d_teamhud_geomvals = [0.5, 0.85, 0.068, 0.09, 0.75];
d_teamhud_slotstate = [];
d_teamhud_activecount = 0;
uiNamespace setVariable ["d_teamhud_builtDisp", displayNull];
uiNamespace setVariable ["d_teamhud_ctrls", [controlNull, controlNull, [], [], controlNull, controlNull, []]];

if (d_teamhud_mode > 0) then {
	d_teamhud_layer cutRsc ["d_team_hud", "PLAIN", 0, false];
	["dom_teamhud", {call d_fnc_teamhud_update}] call d_fnc_eachframeadd;
};
