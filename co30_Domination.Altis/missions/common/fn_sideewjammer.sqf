// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_dir", 0], ["_radius", 1200], ["_createarmor", false], ["_createinf", false]];

if (_radius < 150) then {_radius = 1200};

private _radar_cls = if (!isNil "d_sm_small_radar" && {d_sm_small_radar isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> d_sm_small_radar)}) then {
	d_sm_small_radar
} else {
	"Land_Radar_Small_F"
};
private _radar = createVehicle [_radar_cls, _poss, [], 0, "NONE"];
_radar setDir _dir;
_radar setPos _poss;
_radar setVectorUp [0, 0, 1];
_radar allowDamage false;
_radar spawn {
	scriptName "spawn_sideewjammer_dam";
	sleep 5;
	if (!isNull _this) then {
		_this allowDamage true;
		_this addEventHandler ["handleDamage", {call d_fnc_CheckSMShotHD}];
	};
};
d_x_sm_vec_rem_ar pushBack _radar;

private _tpos = _poss getPos [12, _dir];
private _tflat = _tpos findEmptyPosition [0, 15, "Land_DataTerminal_01_F"];
if (_tflat isNotEqualTo [] && {!surfaceIsWater _tflat}) then {_tpos = _tflat};
_tpos set [2, 0];
private _terminal = createVehicle ["Land_DataTerminal_01_F", _tpos, [], 0, "NONE"];
_terminal setDir _dir;
_terminal setPos _tpos;
_terminal allowDamage false;
[_terminal, 3] call BIS_fnc_dataTerminalAnimate;
d_x_sm_vec_rem_ar pushBack _terminal;

if (!isNil "d_sm_camo_net" && {d_sm_camo_net isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> d_sm_camo_net)}) then {
	private _camonet = createVehicle [d_sm_camo_net, _tpos, [], 0, "NONE"];
	_camonet setDir (_dir + 180);
	_camonet setPos _tpos;
	d_x_sm_vec_rem_ar pushBack _camonet;
};

d_sm_ew_disabled = false;
publicVariable "d_sm_ew_disabled";

[_terminal, 4] remoteExecCall ["d_fnc_addactionssm", [0, -2] select isDedicated, _terminal];
[[_poss, _radius], 1] remoteExecCall ["d_fnc_createtrigsm", [0, -2] select isDedicated, _radar];

private _ew_mar = ["d_sm_ew_marker", _poss, "ELLIPSE", "ColorRed", [_radius, _radius], "", 0, "", "BDiagonal", 0.35] call d_fnc_CreateMarkerGlobal;

if (_createarmor) then {
	sleep 2.1;
	[selectRandom ["aa", "tank", "tracked_apc"], 1, selectRandom ["tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, _poss, 1, 350, true] spawn d_fnc_CreateArmor;
	sleep 1;
	["stat_mg", 1, "stat_gl", 1, "", 0, _poss, 1, 100, false] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 2, "allmen", (floor (random 3)) max 1, _poss, 220, true] spawn d_fnc_CreateInf;
};

while {!d_sm_ew_disabled && {alive _radar && {!d_sm_resolved}}} do {
	sleep 2.5;
};

deleteMarker _ew_mar;
remoteExecCall ["", _radar];
remoteExecCall ["", _terminal];

d_sm_ew_disabled = true;
publicVariable "d_sm_ew_disabled";
if (!isNull _radar) then {_radar removeAllEventHandlers "handleDamage"};
[_terminal, 0] call BIS_fnc_dataTerminalAnimate;

if (!d_sm_resolved) then {
	d_sm_winner = 2;
};

sleep 2;
d_sm_ew_disabled = nil;
publicVariable "d_sm_ew_disabled";

d_sm_resolved = true;
