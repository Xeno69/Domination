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
private _isVtol = _vtype isKindOf "VTOL_01_base_F" || {_vtype isKindOf "VTOL_02_base_F"};
private _rad = ((sizeOf _vtype) * 0.55) max 6.5;
if (_isAir) then {_rad = ((sizeOf _vtype) * 0.58) max 11.5};
if (_isVtol) then {_rad = _rad max 20};

private _fnc_isSpotFree = {
	params ["_pos", ["_checkSlope", false], ["_obsMargin", -1]];
	if (_pos isEqualTo [] || {count _pos < 2}) exitWith {false};
	if (!_isCarrier && {!_isShip && {surfaceIsWater _pos}}) exitWith {false};
	if (_checkSlope && {!_isCarrier && {!_isShip && {((surfaceNormal _pos) # 2) < ([0.88, 0.94] select _isAir)}}}) exitWith {false};

	// Check against all spots already reserved during this spawn batch
	private _tooClose = (_usedSpots findIf {
		(_pos distance2D (_x # 0)) < (_rad + (_x # 1) + 3)
	}) != -1;
	if (_tooClose) exitWith {false};

	// Check against real vehicles / crates currently in the world (unsorted nearEntities/nearObjects is faster than nearestObjects)
	private _near = ((_pos nearEntities [["LandVehicle", "Air", "Ship"], _rad + 3.5]) + (_pos nearObjects ["ReammoBox_F", _rad + 3.5])) - [_ignoreObj];
	if (_near isNotEqualTo []) exitWith {false};

	// Check exact 2D edge clearance against buildings, hangars, walls, fences, poles, runway lights, props, trees & rocks (skipped on carrier deck / water)
	if (!_isCarrier && {!_isShip}) then {
		private _margin = if (_obsMargin >= 0) then {_obsMargin} else {[1.5, 3.0] select _isAir};
		private _searchRad = _rad + 28;
		private _posCheck = [_pos # 0, _pos # 1, 0];
		private _obstacles = (nearestObjects [_posCheck, ["Building", "Static", "ThingX"], _searchRad]) + (nearestTerrainObjects [_posCheck, [
			"HIDE", "BUILDING", "HOUSE", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL", "RUIN",
			"BUNKER", "FORTRESS", "FOUNTAIN", "VIEW-TOWER", "LIGHTHOUSE", "QUAY",
			"POWER LINES", "WALL", "FENCE", "TREE", "SMALL TREE", "ROCK", "ROCKS",
			"TRANSMITTER", "STACK", "WATERTOWER", "TOURISM", "CROSS"
		], _searchRad, false, true]);

		private _blocked = (_obstacles findIf {
			if (_x == _ignoreObj || {isObjectHidden _x || {_x isKindOf "HeliH" || {_x isKindOf "Logic" || {_x isKindOf "Helper_Base_F" || {_x isKindOf "ThingEffect" || {_x isKindOf "WeaponHolder" || {_x isKindOf "WeaponHolderSimulated"}}}}}}}) then {
				false
			} else {
				private _mName = toLowerANSI ((getModelInfo _x) # 0);
				if (_mName find "helipad" > -1 || {_mName find "cluttercutter" > -1 || {_mName find "flush_light" > -1 || {_mName find "runway_beton" > -1 || {_mName find "crater" > -1}}}}) then {
					false
				} else {
					private _bb = boundingBoxReal _x;
					private _b0 = _bb # 0;
					private _b1 = _bb # 1;
					private _objW = (_b1 # 0) - (_b0 # 0);
					private _objL = (_b1 # 1) - (_b0 # 1);
					private _objH = (_b1 # 2) - (_b0 # 2);
					// Ignore flat 2D ground decals (<0.18m tall) and giant terrain surface meshes (>120m), but KEEP 0.35m solid runway edge lights!
					if (_objH < 0.18 || {_objW > 120 || {_objL > 120}}) then {
						false
					} else {
						private _topZ = (_x modelToWorld [0, 0, _b1 # 2]) # 2;
						if (_topZ < 0.15) then {
							false
						} else {
							private _loc = _x worldToModel _posCheck;
							private _dx = (((_b0 # 0) - (_loc # 0)) max 0) max ((_loc # 0) - (_b1 # 0));
							private _dy = (((_b0 # 1) - (_loc # 1)) max 0) max ((_loc # 1) - (_b1 # 1));
							// Tall structures (>=1.2m) require full wingspan/rotor clearance; low ground props (e.g. 0.35m runway edge lights) require landing-gear/hull clearance
							private _reqClear = if (_isAir && {_topZ < 1.2}) then {
								((_rad * 0.55) max 8.5) + 1.5
							} else {
								_rad + _margin
							};
							(sqrt (_dx * _dx + _dy * _dy)) < _reqClear
						}
					}
				}
			}
		}) != -1;
		if (_blocked) exitWith {false};
	};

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
		private _rings = if (_isAir) then {
			[[18, 65], [50, 125], [100, 210], [170, 320]]
		} else {
			[[14, 55], [40, 105], [85, 175], [140, 260]]
		};
		private _angStep = [45, 30] select _isAir;
		{
			_x params ["_minR", "_maxR"];
			private _found = false;
			for "_ang" from 0 to (360 - _angStep) step _angStep do {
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
