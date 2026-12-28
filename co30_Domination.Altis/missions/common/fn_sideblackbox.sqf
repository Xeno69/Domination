// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\..\x_setup.sqf"

if !(isServer) exitWith {};

params ["_poss", ["_radius", 120], ["_createarmor", false], ["_createinf", false]];

private _crash_pos = +_poss;
if (_radius > 20) then {
	private _cand = [_poss, _radius * 0.75] call d_fnc_GetRanPointCircle;
	if (_cand isNotEqualTo [] && {!surfaceIsWater _cand}) then {
		_crash_pos = _cand;
	};
};
_crash_pos set [2, 0];

private _wreck_cls = if (!isNil "d_sm_wrecktype" && {d_sm_wrecktype isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> d_sm_wrecktype)}) then {
	d_sm_wrecktype
} else {
	"Land_Wreck_Plane_Transport_01_F"
};
private _wreck = createVehicle [_wreck_cls, _crash_pos, [], 0, "NONE"];
_wreck setDir (random 360);
_wreck setPos _crash_pos;
_wreck lock true;
d_x_sm_vec_rem_ar pushBack _wreck;

private _bb_pos = _crash_pos getPos [4.5, random 360];
_bb_pos set [2, 0];
private _spawn_bbox = {
	params ["_pos"];
	private _obj = createVehicle ["Land_Suitcase_F", _pos, [], 0, "CAN_COLLIDE"];
	_obj setPosATL [_pos # 0, _pos # 1, (_pos # 2) max 0.05];
	_obj setDir (random 360);
	_obj allowDamage false;
	d_x_sm_vec_rem_ar pushBack _obj;
	[_obj, 6] remoteExecCall ["d_fnc_addactionssm", [0, -2] select isDedicated, _obj];
	_obj
};

private _bbox = [_bb_pos] call _spawn_bbox;

d_sm_bb_carrier = objNull;
publicVariable "d_sm_bb_carrier";

if (d_with_ranked || {d_database_found}) then {d_sm_p_pos = nil};

private _bb_mar = "";
if (_radius > 20) then {
	_bb_mar = ["d_sm_bb_marker", _poss, "ELLIPSE", "ColorYellow", [_radius, _radius], "", 0, "", "BDiagonal", 0.4] call d_fnc_CreateMarkerGlobal;
};

if (_createarmor) then {
	sleep 2.1;
	[selectRandom ["aa", "tracked_apc", "wheeled_apc"], 1, selectRandom ["jeep_mg", "jeep_gl"], 2, "", 0, _crash_pos, 1, 350, true] spawn d_fnc_CreateArmor;
};
if (_createinf) then {
	sleep 2.1;
	["specops", 2, "allmen", (floor (random 3)) max 1, _crash_pos, 200, true] spawn d_fnc_CreateInf;
};

private _ambush_spawned = false;
private _delivered = false;
private _last_carrier_pos = +_bb_pos;
private _last_carrier_in_air = false;
private _has_carrier = false;
#ifdef __TT__
private _winner_side = 0;
#endif

private _fnc_drop_bbox = {
	_has_carrier = false;
	if (_last_carrier_in_air || {(_last_carrier_pos # 2) > 15} || {(_last_carrier_pos # 2) < 0}) then {
		_last_carrier_pos set [2, 0.05];
	};
	if (surfaceIsWater _last_carrier_pos) then {
		_last_carrier_pos = +_bb_pos;
	};
	_bbox = [_last_carrier_pos] call _spawn_bbox;
	d_sm_bb_carrier = objNull;
	publicVariable "d_sm_bb_carrier";
	private _sm_mar_name = format ["d_XMISSIONM%1", d_cur_sm_idx + 1];
	if (markerPos _sm_mar_name isNotEqualTo [0, 0, 0]) then {
		_sm_mar_name setMarkerPos _last_carrier_pos;
	};
	["STR_DOM_MISSIONSTRING_2142"] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
};

while {!_delivered && {!d_sm_resolved}} do {
	if (!isNull d_sm_bb_carrier) then {
		_has_carrier = true;
		if (!isNull _bbox) then {
			deleteVehicle _bbox;
			_bbox = objNull;
		};
		if (_bb_mar isNotEqualTo "") then {
			deleteMarker _bb_mar;
			_bb_mar = "";
		};

		if (!_ambush_spawned) then {
			_ambush_spawned = true;
			["STR_DOM_MISSIONSTRING_2141"] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
			// Spawn ambush squads intercepting the carrier
			for "_i" from 1 to 2 do {
				private _apos = [];
				for "_try" from 1 to 20 do {
					private _cand = (getPos d_sm_bb_carrier) getPos [220 + random 150, random 360];
					if (!surfaceIsWater _cand) exitWith {_apos = _cand};
				};
				if (_apos isNotEqualTo []) then {
					private _agrp = [d_side_enemy] call d_fnc_creategroup;
					_agrp deleteGroupWhenEmpty true;
					private _aunits = [_apos, ["specops", d_enemy_side_short] call d_fnc_getunitlistm, _agrp, true, true] call d_fnc_makemgroup;
					_agrp allowFleeing 0;
					private _awp = _agrp addWaypoint [getPos d_sm_bb_carrier, 30];
					_awp setWaypointType "SAD";
					_awp setWaypointBehaviour "AWARE";
					_awp setWaypointSpeed "FULL";
					d_x_sm_rem_ar append _aunits;
				};
			};
		};

		if (alive d_sm_bb_carrier && {!((d_sm_bb_carrier) getVariable ["xr_pluncon", false]) && {!((d_sm_bb_carrier) getVariable ["ace_isunconscious", false])}}) then {
			_last_carrier_pos = getPosATL d_sm_bb_carrier;
			_last_carrier_in_air = (vehicle d_sm_bb_carrier) isKindOf "Air";
#ifndef __TT__
			if (d_sm_bb_carrier distance2D d_FLAG_BASE < 50 || {!isNil "d_flag_airfield" && {d_sm_bb_carrier distance2D d_flag_airfield < 50}}) exitWith {
				_delivered = true;
			};
#else
			if (d_sm_bb_carrier distance2D d_WFLAG_BASE < 50) exitWith {
				_delivered = true;
				_winner_side = 2;
			};
			if (d_sm_bb_carrier distance2D d_EFLAG_BASE < 50) exitWith {
				_delivered = true;
				_winner_side = 1;
			};
#endif
		} else {
			// Carrier died or went unconscious -> drop black box
			call _fnc_drop_bbox;
		};
	} else {
		if (_has_carrier) then {
			// Carrier disconnected while holding the black box -> drop/respawn cleanly
			call _fnc_drop_bbox;
		};
	};

	sleep 2.5;
};

if (_bb_mar isNotEqualTo "") then {deleteMarker _bb_mar};
if (!isNull _bbox) then {
	remoteExecCall ["", _bbox];
	deleteVehicle _bbox;
};

if (!d_sm_resolved && {_delivered}) then {
#ifndef __TT__
	if (d_with_ranked || {d_database_found}) then {
		(getPosATL d_FLAG_BASE) remoteExecCall ["d_fnc_smsvpos", [0, -2] select isDedicated];
	};
	d_sm_winner = 2;
#else
	if (d_with_ranked || {d_database_found}) then {
		(getPosATL ([d_WFLAG_BASE, d_EFLAG_BASE] select (_winner_side == 1))) remoteExecCall ["d_fnc_smsvpos", [0, -2] select isDedicated];
	};
	d_sm_winner = _winner_side;
#endif
};

d_sm_bb_carrier = nil;
publicVariable "d_sm_bb_carrier";

d_sm_resolved = true;
