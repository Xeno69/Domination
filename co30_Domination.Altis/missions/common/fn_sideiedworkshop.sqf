// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_radius", 150], ["_createarmor", false], ["_createinf", false]];

if (_radius < 40) then {_radius = 150};

if (_createarmor) then {
	sleep 2.1;
	[selectRandom ["aa", "tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, "", 0, _poss, 1, 350, true] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 2, "allmen", (floor (random 3)) max 1, _poss, 180, true] spawn d_fnc_CreateInf;
};

private _houseArray = nearestTerrainObjects [_poss, ["House"], _radius, false, true];
{
	_x setDamage 0;
} forEach _houseArray;

private _ied = objNull;
private _ied_pos = [];
private _created = false;

while {!_created && {_houseArray isNotEqualTo [] && {!d_sm_resolved}}} do {
	private _idx = floor random (count _houseArray);
	private _house = _houseArray # _idx;
	_houseArray deleteAt _idx;
	if (!isNil "_house" && {!isNull _house}) then {
		private _bpos_ar = [_house] call BIS_fnc_buildingPositions;
		if (_bpos_ar isNotEqualTo []) then {
			_ied_pos = selectRandom _bpos_ar;
			_ied_pos set [2, (_ied_pos # 2) + 0.05];
			_ied = createVehicle ["Land_MetalCase_01_large_F", _ied_pos, [], 0, "CAN_COLLIDE"];
			if (!isNull _ied) then {
				_ied setPos _ied_pos;
				_ied setDir (random 360);
				_created = true;
			};
		};
	};
};

// Fallback: if no enterable building was found in radius, spawn a small bunker house
if (!_created && {!d_sm_resolved}) then {
	private _fpos = _poss findEmptyPosition [0, 50, d_sm_fortress];
	if (_fpos isEqualTo [] || {surfaceIsWater _fpos}) then {_fpos = +_poss};
	_fpos set [2, 0];
	private _fort = createVehicle [d_sm_fortress, _fpos, [], 0, "NONE"];
	_fort setDir (random 360);
	d_x_sm_vec_rem_ar pushBack _fort;
	private _bpos_ar = [_fort] call BIS_fnc_buildingPositions;
	_ied_pos = if (_bpos_ar isNotEqualTo []) then {selectRandom _bpos_ar} else {_fpos};
	_ied = createVehicle ["Land_MetalCase_01_large_F", _ied_pos, [], 0, "CAN_COLLIDE"];
	_ied setPos _ied_pos;
	_created = true;
};

if (d_sm_resolved || {isNull _ied}) exitWith {
	if (!isNull _ied) then {deleteVehicle _ied};
	if (!d_sm_resolved) then {
		waitUntil {sleep 0.5; d_cur_sm_idx != -1 && {!d_sm_resolved}};
		d_sm_winner = -2;
		d_sm_resolved = true;
	};
};

d_x_sm_vec_rem_ar pushBack _ied;

// Decorative prop right beside the IED case (era-appropriate)
private _lpos = _ied modelToWorld [0.55, 0, 0];
private _prop_cls = if (d_spe || {d_ifa3 || {d_vn || {d_unsung || {d_gmcwg || {d_csla}}}}}) then {
	"Land_File2_F"
} else {
	"Land_Laptop_unfolded_F"
};
private _laptop = createVehicle [_prop_cls, _lpos, [], 0, "CAN_COLLIDE"];
_laptop setPosATL _lpos;
_laptop setDir ((getDir _ied) + 35);
d_x_sm_vec_rem_ar pushBack _laptop;

// Garrison CQB defenders near the workshop
private _unitstog = [
	_ied_pos,
	selectRandom [3, 4, 5],
	35,
	false,
	false,
	false,
	false,
	0
] call d_fnc_garrisonUnits;
if (!isNil "_unitstog" && {_unitstog isNotEqualTo []}) then {
	d_x_sm_rem_ar append _unitstog;
};

// Booby-trap mines in surrounding houses
private _num_mines = ((floor (random 10)) max 6) min (count _houseArray);
for "_i" from 0 to (_num_mines - 1) do {
	private _idx = floor random (count _houseArray);
	private _house = _houseArray # _idx;
	_houseArray deleteAt _idx;
	if (!isNil "_house" && {!isNull _house}) then {
		private _pos_b = [_house] call BIS_fnc_buildingPositions;
		if (_pos_b isNotEqualTo []) then {
			private _mp = selectRandom _pos_b;
			_mp set [2, (_mp # 2) + 0.01];
			private _mine = createMine [selectRandom ["APERSBoundingMine", "APERSTripMine", "APERSMine"], _mp, [], 0];
			d_side_enemy revealMine _mine;
			d_x_sm_vec_rem_ar pushBack _mine;
		};
	};
};

d_sm_ied_defused = false;
publicVariable "d_sm_ied_defused";
d_sm_ied_destroyed = false;
_ied setVariable ["d_ied_dmg", 0];
_ied addEventHandler ["HandleDamage", {
	params ["_obj", "_sel", "_dmg"];
	if (missionNamespace getVariable ["d_sm_ied_defused", false]) exitWith {0};
	if (_sel isEqualTo "" && {_dmg > 0}) then {
		private _tot = (_obj getVariable ["d_ied_dmg", 0]) + _dmg;
		_obj setVariable ["d_ied_dmg", _tot];
		if (_tot >= 0.5) then {d_sm_ied_destroyed = true};
	};
	0
}];
_ied addEventHandler ["Explosion", {
	params ["", "_dmg"];
	if (_dmg > 0.15) then {d_sm_ied_destroyed = true};
}];
[_ied, 7] remoteExecCall ["d_fnc_addactionssm", [0, -2] select isDedicated, _ied];

private _ied_mar = ["d_sm_ied_marker", _poss, "ELLIPSE", "ColorRed", [_radius, _radius], "", 0, "", "BDiagonal", 0.4] call d_fnc_CreateMarkerGlobal;

private _mtimes = [time + 480, time + 840, time + 1140, time + 1380];
private _curmtime = 0;
private _cmnpos =+ _poss;
private _cursize = _radius;
private _curalpha = 0.5;

while {!d_sm_ied_defused && {!d_sm_ied_destroyed && {alive _ied && {!d_sm_resolved}}}} do {
	if (_curmtime < 4 && {time > (_mtimes # _curmtime)}) then {
		_cmnpos = _cmnpos getPos [(_cmnpos distance2D _ied) / 2, _cmnpos getDir _ied];
		_ied_mar setMarkerAlphaLocal _curalpha;
		_curalpha = _curalpha + 0.1;
		_ied_mar setMarkerPosLocal _cmnpos;
		_cursize = (_cursize * 0.72) max 25;
		_ied_mar setMarkerSize [_cursize, _cursize];
		_curmtime = _curmtime + 1;
	};
	sleep 2.5;
};

deleteMarker _ied_mar;
if (!isNull _ied) then {
	remoteExecCall ["", _ied];
	_ied removeAllEventHandlers "HandleDamage";
	_ied removeAllEventHandlers "Explosion";
};

if (!d_sm_resolved) then {
	if (d_sm_ied_defused) then {
		d_sm_winner = 2;
	} else {
		// Premature destruction triggers secondary blast -> mission failed
		if (!isNull _ied) then {deleteVehicle _ied};
		createVehicle ["Bo_GBU12_LGB", _ied_pos, [], 0, "CAN_COLLIDE"];
		d_sm_winner = -1400;
	};
};

d_sm_ied_destroyed = nil;
d_sm_ied_defused = nil;
publicVariable "d_sm_ied_defused";

d_sm_resolved = true;
