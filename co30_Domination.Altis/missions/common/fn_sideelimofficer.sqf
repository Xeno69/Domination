// by Xeno
//#define __DEBUG__
#include "..\..\x_setup.sqf"

__TRACE_1("","_this")

if !(isServer) exitWith {};

params ["_poss", "_dir", "_type", ["_issniper", false], ["_createarmor", false], ["_createinf", false]];

private ["_fortress"];
if (!_issniper) then {
	_fortress = createVehicle [d_sm_fortress, _poss, [], 0, "NONE"];
	_fortress setDir _dir;
	_fortress setPos _poss;
	d_x_sm_vec_rem_ar pushBack _fortress;
	sleep 2.123;
} else {
	private _nposs = [_poss, 150] call d_fnc_GetRanPointCircle;
	if (_nposs isNotEqualTo [] && {_nposs isNotEqualTo [0,0,0]}) then {
		_poss = _nposs;
	};
};
if (isNil "_type" || {_type isEqualTo "" || {!isClass (configFile >> "CfgVehicles" >> _type)}}) exitWith {
	diag_log ["DOM sideelimofficer: invalid officer/sniper class", _type, "- aborting cleanly"];
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};
private _ogroup = [d_side_enemy] call d_fnc_creategroup;
private _sm_vec = _ogroup createUnit [_type, _poss, [], 0, "NONE"];
if (isNull _sm_vec) exitWith {
	deleteGroup _ogroup;
	waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
	d_sm_winner = 0;
	d_sm_resolved = true;
};
[_sm_vec] joinSilent _ogroup;
_sm_vec allowDamage false;
_sm_vec spawn {
	scriptName "spawn_sideelimo";
	sleep 20;
	if (!isNull _this) then {
		_this setDamage 0;
		_this allowDamage true;
	};
};
_sm_vec call d_fnc_removenvgoggles_fak;
_sm_vec call d_fnc_addkillednormal;
d_x_sm_rem_ar pushBack _sm_vec;
sleep 2.123;
if (!_issniper) then {
	private _bpos = getPosATL _fortress;
	_bpos set [2, 1];
	_sm_vec setFormDir ((direction _fortress) + 90);
	_sm_vec setPos _bpos;
} else {
	_poss set [2, 0];
	[_sm_vec, _poss] call d_fnc_setposagls;
};
sleep 1;
private _leadero = leader _ogroup;
_leadero setRank "COLONEL";
_ogroup allowFleeing 0;
if (!_issniper) then {
	_ogroup setBehaviour "AWARE";
} else {
	_ogroup setBehaviour "CARELESS";
};
if (!_issniper) then {
	_leadero disableAI "PATH";
};
if (d_with_dynsim == 0) then {
	[_sm_vec, 3] spawn d_fnc_enabledynsim;
};
if (_createarmor) then {
	sleep 2.123;
	[selectRandom ["aa", "tank", "tracked_apc"], 1, selectRandom ["tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 1, _poss, 1, 400, true] spawn d_fnc_CreateArmor;
	sleep 1;
	["stat_mg", 1, "stat_gl", 1, "", 0, _poss, 1, 100, false] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.123;
	if (!_issniper) then {
		["specops", 2, "allmen", (floor (random 3)) max 1, _poss, 200, true] spawn d_fnc_CreateInf;
	} else {
		["specops", 1, "allmen", 2, _poss, 200, true] spawn d_fnc_CreateInf;
	};
};
