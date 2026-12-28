// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_radius", 200], ["_createarmor", false], ["_createinf", false]];

if (d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf || {d_ws}}}}}}}}}}) exitWith {
	diag_log "DOM sidedowneduav: disabled in non-vanilla mod/CDLC variant";
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};

if (_radius < 50) then {_radius = 200};

private _uav_class = switch (d_own_side_short) do {
	case "W": {"B_UAV_02_F"};
	case "E": {"O_UAV_02_F"};
	case "G": {"I_UAV_02_F"};
	default {"B_UAV_02_F"};
};

private _uav_pos = [_poss, _radius * 0.75] call d_fnc_GetRanPointCircle;
if (_uav_pos isEqualTo [] || {surfaceIsWater _uav_pos}) then {
	_uav_pos = _poss;
};
private _flat = _uav_pos findEmptyPosition [0, 50, _uav_class];
if (_flat isNotEqualTo [] && {!surfaceIsWater _flat}) then {
	_uav_pos = _flat;
};
_uav_pos set [2, 0];

private _uav = createVehicle [_uav_class, _uav_pos, [], 0, "NONE"];
_uav setDir (random 360);
_uav setPos _uav_pos;
_uav setFuel 0;
_uav lock true;
_uav allowDamage false;
_uav setHitPointDamage ["HitEngine", 1];
_uav spawn {
	scriptName "spawn_sidedowneduav_dam";
	sleep 5;
	if (!isNull _this) then {_this allowDamage true};
};
d_x_sm_vec_rem_ar pushBack _uav;

private _moduleGroup = createGroup sideLogic;
_moduleGroup deleteGroupWhenEmpty true;
private _smokeMod = _moduleGroup createUnit ["ModuleSmokeOrange_F", _uav_pos, [], 0, "CAN_COLLIDE"];
_smokeMod setPos _uav_pos;
[_smokeMod] call BIS_fnc_initModules;

d_sm_uav_data_recovered = false;
publicVariable "d_sm_uav_data_recovered";
[_uav, 3] remoteExecCall ["d_fnc_addactionssm", [0, -2] select isDedicated, _uav];

if (_createarmor) then {
	sleep 2.1;
	[selectRandom ["aa", "tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, "", 0, _uav_pos, 1, 350, true] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 2, "allmen", (floor (random 3)) max 1, _uav_pos, 200, true] spawn d_fnc_CreateInf;
};

private _search_mar = ["d_sm_uav_marker", _poss, "ELLIPSE", "ColorOrange", [_radius, _radius], "", 0, "", "BDiagonal", 0.4] call d_fnc_CreateMarkerGlobal;

private _mtimes = [time + 480, time + 840, time + 1140, time + 1380];
private _curmtime = 0;
private _cmnpos =+ _poss;
private _cursize = _radius;
private _curalpha = 0.5;
private _notified_recovered = false;

while {!d_sm_resolved} do {
	if (d_sm_uav_data_recovered && {!_notified_recovered}) then {
		_notified_recovered = true;
		deleteMarker _search_mar;
		if (!isNull _smokeMod) then {deleteVehicle _smokeMod};
		private _sm_mar_name = format ["d_XMISSIONM%1", d_cur_sm_idx + 1];
		if (markerPos _sm_mar_name isNotEqualTo [0, 0, 0] && {!isNull _uav}) then {
			_sm_mar_name setMarkerPos (getPosATL _uav);
		};
		["STR_DOM_MISSIONSTRING_2124"] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
	};

	if (!alive _uav) exitWith {};

	if (!_notified_recovered && {_curmtime < 4 && {time > (_mtimes # _curmtime)}}) then {
		_cmnpos = _cmnpos getPos [(_cmnpos distance2D _uav) / 2, _cmnpos getDir _uav];
		_search_mar setMarkerAlphaLocal _curalpha;
		_curalpha = _curalpha + 0.1;
		_search_mar setMarkerPosLocal _cmnpos;
		_cursize = (_cursize * 0.72) max 25;
		_search_mar setMarkerSize [_cursize, _cursize];
		_curmtime = _curmtime + 1;
	};

	sleep 2.5;
};

deleteMarker _search_mar;
if (!isNull _smokeMod) then {deleteVehicle _smokeMod};

if (!d_sm_resolved) then {
	if (d_sm_uav_data_recovered) then {
		d_sm_winner = 2;
	} else {
		d_sm_winner = -1600;
	};
};

d_sm_uav_data_recovered = nil;
publicVariable "d_sm_uav_data_recovered";

d_sm_resolved = true;
