// Finds a guaranteed collision-free spawn position & direction for a bonus vehicle
//#define __DEBUG__
#include "..\x_setup.sqf"

params [
	["_vtype", "", [""]],
	["_slots", [], [[]]],
	["_startIdx", 0, [0]],
	["_usedSpots", [], [[]]],
	["_preferPos", [], [[]]],
	["_isCarrier", false, [false]],
	["_ignoreObj", objNull, [objNull]]
];

private _isAir = _vtype isKindOf "Air";
private _isShip = _vtype isKindOf "Ship";
private _rad = ((sizeOf _vtype) * 0.55) max 6.5;
if (_isAir) then {_rad = _rad max 11};
if (_vtype isKindOf "VTOL_01_base_F" || {_vtype isKindOf "VTOL_02_base_F"}) then {_rad = _rad max 16};

private _fnc_isSpotFree = {
	params ["_pos", ["_checkSlope", false]];
	if (_pos isEqualTo [] || {count _pos < 2}) exitWith {false};
	if (!_isCarrier && {!_isShip && {surfaceIsWater _pos}}) exitWith {false};
	if (_checkSlope && {!_isCarrier && {!_isShip && {((surfaceNormal _pos) # 2) < 0.88}}}) exitWith {false};

	// Check against all spots already reserved during this spawn batch
	private _tooClose = (_usedSpots findIf {
		(_pos distance2D (_x # 0)) < (_rad + (_x # 1) + 3)
	}) != -1;
	if (_tooClose) exitWith {false};

	// Check against real vehicles / crates currently in the world (unsorted nearEntities/nearObjects is faster than nearestObjects)
	private _near = ((_pos nearEntities [["LandVehicle", "Air", "Ship"], _rad + 3.5]) + (_pos nearObjects ["ReammoBox_F", _rad + 3.5])) - [_ignoreObj];
	if (_near isNotEqualTo []) exitWith {false};

	true
};

private _chosenPos = [];
private _chosenDir = 0;
private _nextIdx = _startIdx;
private _cnt = count _slots;

// 1. Prefer saved field position if supplied (e.g. bonus vehicle saved >700m from base)
if (_preferPos isNotEqualTo []) then {
	_preferPos params ["_pPos", ["_pDir", 0]];
	if ([_pPos, false] call _fnc_isSpotFree) then {
		_chosenPos = +_pPos;
		_chosenDir = _pDir;
	} else {
		// Saved spot is occupied -> search safe nearby position
		{
			_x params ["_minR", "_maxR"];
			private _cand = _pPos findEmptyPosition [_minR, _maxR, _vtype];
			if (_cand isNotEqualTo [] && {[_cand, true] call _fnc_isSpotFree}) exitWith {
				_chosenPos = _cand;
				_chosenDir = _pDir;
			};
		} forEach [[10, 45], [35, 95], [85, 160]];
	};
};

// 2. Try every defined base / carrier slot starting at _startIdx
if (_chosenPos isEqualTo [] && {_cnt > 0}) then {
	for "_i" from 0 to (_cnt - 1) do {
		private _idx = (_startIdx + _i) % _cnt;
		private _slot = _slots # _idx;
		private _sPos = +(_slot # 0);
		private _sDir = _slot # 1;
		if ([_sPos, false] call _fnc_isSpotFree) exitWith {
			_chosenPos = _sPos;
			_chosenDir = _sDir;
			_nextIdx = (_idx + 1) % _cnt;
		};
	};
};

// 3. All predefined slots occupied -> find a collision-free overflow spot nearby
if (_chosenPos isEqualTo []) then {
	private _anchor = if (_cnt > 0) then {
		private _s = _slots # (_startIdx % _cnt);
		_chosenDir = _s # 1;
		_nextIdx = ((_startIdx % _cnt) + 1) % _cnt;
		+(_s # 0)
	} else {
		if (_preferPos isNotEqualTo []) then {+(_preferPos # 0)} else {[worldSize * 0.5, worldSize * 0.5, 0]}
	};

	if (!_isCarrier) then {
		// Search multiple radial anchors around the base parking area with findEmptyPosition
		private _rings = [[14, 55], [40, 105], [85, 175], [140, 260]];
		{
			_x params ["_minR", "_maxR"];
			private _found = false;
			for "_ang" from 0 to 315 step 45 do {
				private _probe = _anchor getPos [_minR, _ang];
				private _cand = _probe findEmptyPosition [0, _maxR - _minR, _vtype];
				if (_cand isNotEqualTo [] && {[_cand, true] call _fnc_isSpotFree}) exitWith {
					_chosenPos = _cand;
					_found = true;
				};
			};
			if (_found) exitWith {};
		} forEach _rings;
	};

	// Deterministic spiral fallback if findEmptyPosition returned nothing (e.g. crowded carrier deck or tight island)
	if (_chosenPos isEqualTo []) then {
		private _stepDist = (_rad * 2.3) max 16;
		private _found = false;
		for "_ring" from 1 to 10 do {
			private _r = _ring * _stepDist;
			for "_ang" from 0 to 330 step 30 do {
				private _cand = _anchor getPos [_r, _ang];
				if (_isCarrier && {count _anchor >= 3}) then {
					_cand set [2, _anchor # 2];
				};
				if ([_cand, !_isCarrier] call _fnc_isSpotFree) exitWith {
					_chosenPos = _cand;
					_found = true;
				};
			};
			if (_found) exitWith {};
		};
	};

	// Absolute last-resort fallback: offset safely away from anchor
	if (_chosenPos isEqualTo []) then {
		private _off = ((count _usedSpots) + 1) * ((_rad * 2.2) max 18);
		_chosenPos = _anchor getPos [_off, ((count _usedSpots) * 47) % 360];
		if (_isCarrier && {count _anchor >= 3}) then {
			_chosenPos set [2, _anchor # 2];
		};
	};
};

// Reserve this spot so subsequent vehicles in the same batch cannot overlap it
_usedSpots pushBack [_chosenPos, _rad];

[_chosenPos, _chosenDir, _nextIdx]
