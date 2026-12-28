// by Xeno / Domination Team Proximity HUD
//#define __DEBUG__
#include "..\x_setup.sqf"

disableSerialization;

if (!isNil "d_teamhudsel_first" && {d_teamhudsel_first}) exitWith {
	d_teamhudsel_first = false;
};

private _selIdx = (_this # 0) # 1;
if (_selIdx == -1) exitWith {};

if (d_teamhud_mode != _selIdx) then {
	d_teamhud_mode = _selIdx;
	profileNamespace setVariable ["dom_teamhud_mode", d_teamhud_mode];
	saveProfileNamespace;

	d_teamhud_lastscan = -10;
	d_teamhud_cache = [];

	if (d_teamhud_mode == 0) then {
		["dom_teamhud"] call d_fnc_eachframeremove;
		if (!isNil "d_teamhud_layer") then {
			d_teamhud_layer cutText ["", "PLAIN"];
		};
		d_teamhud_visible = false;
		d_teamhud_activecount = 0;
		d_teamhud_alpha = 0;
		d_teamhud_lastalpha = -1;
		uiNamespace setVariable ["d_teamhud_builtDisp", displayNull];
		systemChat (localize "STR_DOM_MISSIONSTRING_2229");
	} else {
		d_teamhud_lastgeom = [];
		d_teamhud_slotstate = [];
		d_teamhud_lastrange = -1;
		d_teamhud_lastalpha = -1;
		uiNamespace setVariable ["d_teamhud_builtDisp", displayNull];
		d_teamhud_layer cutRsc ["d_team_hud", "PLAIN", 0, false];
		["dom_teamhud"] call d_fnc_eachframeremove;
		["dom_teamhud", {call d_fnc_teamhud_update}] call d_fnc_eachframeadd;
		if (d_teamhud_mode == 1) then {
			systemChat (localize "STR_DOM_MISSIONSTRING_2230");
		} else {
			systemChat (localize "STR_DOM_MISSIONSTRING_2231");
		};
	};
};
