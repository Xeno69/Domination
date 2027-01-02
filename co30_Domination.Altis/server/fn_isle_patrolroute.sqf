// Tactical road-ring patrol route generator for isle defense convoys around the wider Main Target area
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params ["_grp", ["_startPos", []], ["_turnDir", 0], ["_leadDir", -1]];

if (isNull _grp) exitWith {};

if (_startPos isEqualTo []) then {
	private _ldr = leader _grp;
	if (!isNull _ldr) then {
		_startPos = getPosATL _ldr;
	};
};
if (_startPos isEqualTo []) exitWith {};

// Clear any previous waypoints cleanly
for "_i" from (count waypoints _grp - 1) to 0 step -1 do {
	deleteWaypoint [_grp, _i];
};

private _anchor = if (!isNil "d_cur_tgt_pos" && {d_cur_tgt_pos isEqualType [] && {count d_cur_tgt_pos >= 2 && {d_cur_tgt_pos isNotEqualTo [0, 0, 0]}}}) then {
	+d_cur_tgt_pos
} else {
	+(d_with_isledefense # 0)
};

private _mtRad = if (!isNil "d_cur_target_radius" && {d_cur_target_radius isEqualType 0 && {d_cur_target_radius > 0}}) then {
	d_cur_target_radius
} else {
	500
};

_grp setVariable ["d_convoy_mt_pos", +_anchor];

private _fnc_isFarFromBase = {
	params ["_p"];
#ifndef __TT__
	_p distance2D d_FLAG_BASE >= 1800
#else
	_p distance2D d_WFLAG_BASE >= 1800 && {_p distance2D d_EFLAG_BASE >= 1800}
#endif
};

private _fnc_pickRoadPos = {
	params ["_probe", "_searchRad"];
	private _roads = _probe nearRoads _searchRad;
	if (_roads isEqualTo []) exitWith {[]};

	private _bestMain = [];
	private _bestMainDist = 1e9;
	private _bestAny = [];
	private _bestAnyDist = 1e9;

	{
		private _ri = getRoadInfo _x;
		if (_ri isNotEqualTo [] && {!(_ri # 2)}) then {
			private _rType = _ri # 0;
			if (_rType in ["MAIN ROAD", "ROAD", "TRACK"]) then {
				private _rp = getPosATL _x;
				if (!surfaceIsWater _rp && {[_rp] call _fnc_isFarFromBase}) then {
					private _d = _rp distance2D _probe;
					if (_rType in ["MAIN ROAD", "ROAD"]) then {
						if (_d < _bestMainDist) then {
							_bestMainDist = _d;
							_bestMain = _rp;
						};
					} else {
						if (_d < _bestAnyDist) then {
							_bestAnyDist = _d;
							_bestAny = _rp;
						};
					};
				};
			};
		};
	} forEach _roads;

	if (_bestMain isNotEqualTo []) exitWith {_bestMain};
	_bestAny
};

private _innerR = (_mtRad + 650) max 1000;
private _outerR = (_mtRad + 2800) max 3200;
private _baseDir = _anchor getDir _startPos;
if (_turnDir == 0) then {_turnDir = selectRandom [-1, 1]};
private _wpPositions = [];
private _lastPos = _startPos;
private _numSteps = 5 + floor random 2;

// First waypoint must be forward of the convoy's current heading to prevent 180-degree U-turn deadlocks on narrow roads
if (_leadDir >= 0) then {
	for "_fwdTry" from 1 to 5 do {
		private _fwdDist = 650 + (_fwdTry * 160);
		private _fwdProbe = (_startPos getPos [_fwdDist, _leadDir + (random 30) - 15]) call d_fnc_WorldBoundsCheck;
		if (!surfaceIsWater _fwdProbe && {[_fwdProbe] call _fnc_isFarFromBase}) then {
			private _rp = [_fwdProbe, 350] call _fnc_pickRoadPos;
			if (_rp isNotEqualTo []) then {
				private _angDiff = abs ((((_startPos getDir _rp) - _leadDir + 540) % 360) - 180);
				if (_angDiff <= 75 && {_rp distance2D _startPos >= 450}) then {
					_wpPositions pushBack _rp;
					_lastPos = _rp;
					break;
				};
			};
		};
	};
};

for "_s" from 1 to _numSteps do {
	private _chosen = [];
	private _stepAngle = (_baseDir + (_turnDir * _s * (55 + random 18))) % 360;

	for "_try" from 1 to 6 do {
		private _ang = (_stepAngle + (random 30) - 15) % 360;
		private _rad = _innerR + random (_outerR - _innerR);
		private _probe = (_anchor getPos [_rad, _ang]) call d_fnc_WorldBoundsCheck;

		if (!surfaceIsWater _probe && {[_probe] call _fnc_isFarFromBase}) then {
			private _rp = [_probe, 450] call _fnc_pickRoadPos;
			if (_rp isNotEqualTo [] && {_rp distance2D _lastPos >= 550}) then {
				_chosen = _rp;
				break;
			};
		};
	};

	// Fallback for 3rd-party maps with sparse or missing road networks
	if (_chosen isEqualTo []) then {
		for "_try" from 1 to 6 do {
			private _ang = (_stepAngle + (random 40) - 20) % 360;
			private _rad = _innerR + random (_outerR - _innerR);
			private _probe = (_anchor getPos [_rad, _ang]) call d_fnc_WorldBoundsCheck;
			if (!surfaceIsWater _probe && {[_probe] call _fnc_isFarFromBase && {_probe distance2D _lastPos >= 550}}) then {
				private _flat = _probe isFlatEmpty [-1, -1, 0.45, 5, 0, false];
				if (_flat isNotEqualTo []) then {
					_chosen = _flat;
					break;
				};
			};
		};
	};

	if (_chosen isNotEqualTo []) then {
		_wpPositions pushBack _chosen;
		_lastPos = _chosen;
	};
};

// If the MT ring was mostly ocean/water, fall back to isle defense area roads
if (count _wpPositions < 2) exitWith {
	[_grp, _startPos, [d_with_isledefense # 0, d_with_isledefense # 1, d_with_isledefense # 2, d_with_isledefense # 3]] spawn d_fnc_MakePatrolWPX;
};

_grp setBehaviour "SAFE";
_grp setSpeedMode "NORMAL";
_grp setFormation "COLUMN";
_grp setCombatMode "YELLOW";

private _firstWp = [];
{
	private _wp = _grp addWaypoint [_x, 0];
	_wp setWaypointType "MOVE";
	_wp setWaypointCompletionRadius 40;
	_wp setWaypointSpeed "NORMAL";
	_wp setWaypointFormation "COLUMN";
	_wp setWaypointBehaviour "SAFE";
	if (_firstWp isEqualTo []) then {_firstWp = _wp};
} forEach _wpPositions;

private _cycleWp = _grp addWaypoint [_wpPositions # 0, 0];
_cycleWp setWaypointType "CYCLE";
_cycleWp setWaypointCompletionRadius 40;

if (_firstWp isNotEqualTo []) then {
	_grp setCurrentWaypoint _firstWp;
};
