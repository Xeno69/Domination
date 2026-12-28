//#define __DEBUG__
#include "..\x_setup.sqf"

// Infantry Occupy House
// by Zenophon
// Released under Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)
// http://creativecommons.org/licenses/by-nc/4.0/

// Teleports the units to random windows of the building(s) within the distance
// Faces units in the right direction and orders them to stand up or crouch on a roof
// Units will only fill the building to as many positions as there are windows
// Multiple buildings can be filled either evenly or to the limit of each sequentially
// Usage : Call, execVM
// Params: 1. _center Array, the building(s) nearest this position is used
//         2. _units Array of objects, the units that will garrison the building(s)
//  (opt.) 3. _buildingRadius (_fillRadius) Scalar, radius in which to fill building(s), -1 for only nearest building but if -1 then _targetBuilding must be provided, (default: -1)
//  (opt.) 4. _putOnRoof (_fillRoof) Boolean, true to put units on the roof, false for only inside, (default: false)
//  (opt.) 5. _fillEvenly Boolean, true to fill all buildings in radius evenly, false for one by one, (default: false)
//  (opt.) 6. _sortHeight (_fillTopDown) Boolean, true to fill from the top of the building down, (default: false)
//  (opt.) 7. _doMove (_disableTeleport) Boolean, true to order AI units to move to the position instead of teleporting, (default: false)
//  (opt.) 8. _unitMovementMode Scalar
//                0 - (occupy) unit is free to move immediately (default: 0)
//                1 - (ambush) unit is free to move after a firedNear event is triggered  at 35m
//                2 - (sniper) unit is static, no movement allowed
//                3 - (overwatch) unit is static, free to move after firedNear event at very close range
//  (opt.) 9. _isRequireRoofOverhead Boolean, true to force position selection such that the unit has a roof overhead
//  (opt.) 10. _isAllowSpawnNearEnemy Boolean, true to allow the selected position to be near an enemy (default: false)
//  (opt.) 11. _isDryRun Boolean, true to dry run, for testing only no units are moved, still returns array of units that could not be garrisoned at given pos (default: false)
//  (opt.) 12. _distanceFromBuildingCenter Scalar, distance a unit may be placed from the center of a building (usually safer) or -1 for any (default: -1)
//  (opt.) 13. _targetBuilding Object, target building may be passeda
// Return: Array of objects, the units that were not garrisoned

#define EYE_HEIGHT 1.53
#define CHECK_DISTANCE 5
#define FOV_ANGLE 10
#define ROOF_CHECK 4
#define ROOF_EDGE 2

params [
	["_center", [0,0,0], [[]], 3],
	["_units", [objNull], [[]]],
	["_buildingRadius", 5, [0, objNull]],
	["_putOnRoof", false, [true]],
	["_fillEvenly", false, [true]],
	["_sortHeight", false, [true]],
	["_doMove", false, [true]],
	["_unitMovementMode", 0, [0]],
	["_isRequireRoofOverhead", false, [true]],
	["_isAllowSpawnNearEnemy", false, [true]],
	["_isDryRun", false, [true]],
	["_distanceFromBuildingCenter", -1, [0, objNull]],
	["_targetBuilding", objNull]
];

__TRACE_1("","_this")

if (_center isEqualTo [0,0,0]) exitWith {
	[0, "Zen_Occupy House Error : Invalid position given."] call d_fnc_sideorsyschat;
	diag_log "Zen_Occupy House Error : Invalid position given.";
	[]
};

if (_units isEqualTo [] || {isNull (_units # 0)}) exitWith {
	[0, "Zen_Occupy House Error : No units given."] call d_fnc_sideorsyschat;
	diag_log "Zen_Occupy House Error : No units given.";
	[]
};

private _fnc_spawnPriorityMovement = {
	params ["_u"];
	_u spawn {
		scriptName "spawn_zoh_priority_movement";
		while {alive _this} do {
			sleep (10 + random 5);
			if (!alive _this) exitWith {};
			if (!isNil "d_priority_targets" && {d_priority_targets isNotEqualTo []}) then {
				private _ptarget = d_priority_targets # 0;
				if (!isNull _ptarget && {alive _ptarget}) then {
					_this forceSpeed -1;
					_this doMove (getPosATL _ptarget);
					sleep 3;
					if (alive _this && {alive _ptarget && {[_this, _ptarget] call d_fnc_isvisible}}) then {
						_this doTarget _ptarget;
						_this doSuppressiveFire (getPosASL _ptarget);
					};
				};
			};
		};
	};
};

private _fnc_checkVerticalJumps = {
	params ["_u"];
	_u spawn {
		scriptName "spawn_zoh_check_vertical_jumps";
		sleep 3;
		if (!alive _this) exitWith {};
		private _startposz = (getPosASL _this) # 2;
		sleep 3;
		if (!alive _this) exitWith {};
		if (abs (((getPosASL _this) # 2) - _startposz) > 0.1) then {
			deleteVehicle _this;
		};
	};
};

private _buildingsArrayFiltered = if !(isNull _targetBuilding) then {
	[_targetBuilding]
} else {
	[_center, _buildingRadius] call d_fnc_getbldgswithpositions
};

if (_buildingsArrayFiltered isEqualTo []) exitWith {
	__TRACE_2("Error no buildings were found","_buildingRadius","_center")
	+_units
};

// Pre-build [building, positions] pairs with native sort / in-place Fisher-Yates shuffle
private _buildingPosArray = [];
{
	private _parray = _x buildingPos -1;
	if ((toLowerANSI ((getModelInfo _x) # 0)) find "chapel_v1_f" != -1 && {count _parray > 1}) then {
		_parray deleteAt 1;
	};
	if (_parray isNotEqualTo []) then {
		if (_sortHeight) then {
			private _sorted = _parray apply {[-(_x # 2), _x]};
			_sorted sort true;
			_parray = _sorted apply {_x # 1};
		} else {
			private _cnt = count _parray;
			if (_cnt > 1) then {
				for "_si" from 0 to (_cnt - 2) do {
					private _sj = _si + floor (random (_cnt - _si));
					private _tmp = _parray # _si;
					_parray set [_si, _parray # _sj];
					_parray set [_sj, _tmp];
				};
			};
		};
		_buildingPosArray pushBack [_x, _parray];
	};
} forEach _buildingsArrayFiltered;

if (_buildingPosArray isEqualTo []) exitWith {+_units};

// O(1) lookup HashMap mirroring d_cur_tgt_building_positions_occupied
private _occupiedMap = createHashMap;
if (isNil "d_cur_tgt_building_positions_occupied") then {
	d_cur_tgt_building_positions_occupied = [];
};
{
	_occupiedMap set [_x, true];
} forEach d_cur_tgt_building_positions_occupied;

private _fovZOffset = CHECK_DISTANCE * (tan FOV_ANGLE);
private _canYield = canSuspend;
private _unitCount = count _units;
private _unitIndex = 0;
private _lastBuilding = (_buildingPosArray # 0) # 0;
private _checkCenterDist = (_distanceFromBuildingCenter isEqualType 0) && {_distanceFromBuildingCenter > 0};
private _hasEvents = d_with_MainTargetEvents != 0;

__TRACE_1("placing units count","_unitCount")

private _keepGoing = true;
while {_unitIndex < _unitCount && {_keepGoing}} do {
	private _placedInPass = false;

	{
		if (_unitIndex >= _unitCount) exitWith {};

		_x params ["_theBuilding", "_posArray"];
		_lastBuilding = _theBuilding;

		// Cache per-building bounding box lazily only if needed for civilians
		private _civBoundsCached = false;
		private _minx = 0;
		private _maxx = 0;
		private _miny = 0;
		private _maxy = 0;

		while {_posArray isNotEqualTo [] && {_unitIndex < _unitCount}} do {
			private _housePosBeforeEyeHeight = _posArray deleteAt 0;
			private _curUnit = _units # _unitIndex;
			if (isNull _curUnit || {!alive _curUnit}) then {
				_unitIndex = _unitIndex + 1;
				continue;
			};

			private _terrainZ = getTerrainHeightASL _housePosBeforeEyeHeight;
			private _housePos = [
				_housePosBeforeEyeHeight # 0,
				_housePosBeforeEyeHeight # 1,
				(_housePosBeforeEyeHeight # 2) + _terrainZ + EYE_HEIGHT
			];

			if (_checkCenterDist && {(_housePos distance2D _theBuilding) > _distanceFromBuildingCenter}) then {
				continue;
			};

			private _isCiv = (side _curUnit == civilian);
			if (_isCiv) then {
				if (!_civBoundsCached) then {
					private _bbr = boundingBoxReal _theBuilding;
					private _pmin = _bbr # 0;
					private _pmax = _bbr # 1;
					private _pcenter = getPos _theBuilding;
					_minx = (_pcenter # 0) + (_pmin # 0) + (0.65 * abs (_pmin # 0));
					_maxx = (_pcenter # 0) + (_pmax # 0) - (0.65 * abs (_pmax # 0));
					_miny = (_pcenter # 1) + (_pmin # 1) + (0.65 * abs (_pmin # 1));
					_maxy = (_pcenter # 1) + (_pmax # 1) - (0.65 * abs (_pmax # 1));
					_civBoundsCached = true;
				};
				if ((_housePos # 0) < _minx) then {_housePos set [0, _minx]};
				if ((_housePos # 0) > _maxx) then {_housePos set [0, _maxx]};
				if ((_housePos # 1) < _miny) then {_housePos set [1, _miny]};
				if ((_housePos # 1) > _maxy) then {_housePos set [1, _maxy]};
			};

			if (_housePos in _occupiedMap) then {
				continue;
			};

			private _hx = _housePos # 0;
			private _hy = _housePos # 1;
			private _hz = _housePos # 2;

			// Determine once per position whether this spot is an exposed roof (instead of repeating inside the 36-angle loop)
			private _isRoof = false;
			private _chosenAngle = -1;

			if (_isCiv) then {
				// Civilians skip heavy raycast angle scan, only check roof if roofs are disallowed
				if (!_putOnRoof) then {
					if !(lineIntersects [_housePos, [_hx, _hy, _hz + 25], objNull, objNull]) then {
						private _hitCount = 0;
						for "_k" from 30 to 360 step 30 do {
							if (lineIntersects [_housePos, [_hx + (20 * (sin _k)), _hy + (20 * (cos _k)), _hz], objNull, objNull]) then {
								_hitCount = _hitCount + 1;
								if (_hitCount >= ROOF_CHECK) exitWith {};
							};
						};
						_isRoof = _hitCount < ROOF_CHECK;
					};
				};
				if (!_isRoof || {_putOnRoof}) then {
					_chosenAngle = random 360;
				};
			} else {
				// Check roof status once before scanning angles
				private _hasSkyAbove = !(lineIntersects [_housePos, [_hx, _hy, _hz + 25], objNull, objNull]);
				if (_hasSkyAbove) then {
					private _hitCount = 0;
					for "_k" from 30 to 360 step 30 do {
						if (lineIntersects [_housePos, [_hx + (20 * (sin _k)), _hy + (20 * (cos _k)), _hz], objNull, objNull]) then {
							_hitCount = _hitCount + 1;
							if (_hitCount >= ROOF_CHECK) exitWith {};
						};
					};
					_isRoof = _hitCount < ROOF_CHECK;
				};

				if (_isRoof) then {
					if (_putOnRoof) then {
						for "_k" from 30 to 360 step 30 do {
							private _ex = _hx + (ROOF_EDGE * (sin _k));
							private _ey = _hy + (ROOF_EDGE * (cos _k));
							if !(lineIntersects [[_ex, _ey, _hz], [_ex, _ey, _hz - (EYE_HEIGHT - 1)], objNull, objNull]) exitWith {
								_chosenAngle = _k;
							};
						};
					};
				} else {
					private _startAngle = (round random 10) * (round random 36);
					for "_i" from _startAngle to (_startAngle + 350) step 10 do {
						private _sx = sin _i;
						private _cy = cos _i;
						private _cx = _hx + (CHECK_DISTANCE * _sx);
						private _cyPos = _hy + (CHECK_DISTANCE * _cy);
						private _checkPos = [_cx, _cyPos, _hz];
						if !(lineIntersects [_checkPos, [_cx, _cyPos, _hz + 25], objNull, objNull]) then {
							if !(lineIntersects [_housePos, _checkPos, objNull, objNull]) then {
								if !(lineIntersects [_housePos, [_cx, _cyPos, _hz + _fovZOffset], objNull, objNull]) exitWith {
									_chosenAngle = _i;
								};
							};
						};
					};
				};
			};

			if (_chosenAngle != -1) then {
				if (!_isDryRun) then {
					__TRACE_1("we found a good position and a good direction","_unitIndex")

					_occupiedMap set [_housePos, true];
					d_cur_tgt_building_positions_occupied pushBack _housePos;

					private _watchZ = _hz - _terrainZ;
					_curUnit doWatch [_hx + (CHECK_DISTANCE * (sin _chosenAngle)), _hy + (CHECK_DISTANCE * (cos _chosenAngle)), _watchZ];

					if (_doMove) then {
						_curUnit doMove (ASLToATL [_hx, _hy, _hz - EYE_HEIGHT]);
					} else {
						_curUnit setPosASL [_hx, _hy, _hz - EYE_HEIGHT];
						_curUnit setDir _chosenAngle;
						doStop _curUnit;
						[_curUnit] call _fnc_checkVerticalJumps;
					};

					switch (_unitMovementMode) do {
						case 0: {
							if (_hasEvents) then {
								[_curUnit] call _fnc_spawnPriorityMovement;
							};
						};
						case 1: {
							if (!_doMove) then {
								_curUnit disableAI "TARGET";
								_curUnit forceSpeed 0;
							};
							if (isNil {_curUnit getVariable "zen_fn_idx1"}) then {
								_curUnit setVariable ["zen_fn_idx1", _curUnit addEventHandler ["FiredNear", {
									params ["_unit", "_firer", "_distance"];
									if (d_side_enemy getFriend side (group _firer) < 0.6 && {_distance < 35 && {(_this # 6) isKindOf ["BulletCore", configFile >> "CfgAmmo"]}}) then {
										_unit enableAI "TARGET";
										_unit enableAI "AUTOTARGET";
										_unit enableAI "MOVE";
										_unit forceSpeed -1;
										_unit removeEventHandler ["FiredNear", _thisEventHandler];
									};
								}]];
							};
							if (isNil {_curUnit getVariable "d_zen_hiteh"}) then {
								_curUnit setVariable ["d_zen_hiteh", _curUnit addEventHandler ["Hit", {
									params ["_unit"];
									_unit enableAI "TARGET";
									_unit enableAI "AUTOTARGET";
									_unit enableAI "MOVE";
									_unit forceSpeed -1;
									_unit removeEventHandler ["Hit", _thisEventHandler];
								}]];
							};
							if (_hasEvents) then {
								[_curUnit] call _fnc_spawnPriorityMovement;
							};
						};
						case 2: {
							if (d_snp_aware != 1) then {
								if (_isRoof) then {
									_curUnit setUnitPos "MIDDLE";
									if (isNil {_curUnit getVariable "d_zen_fneh"}) then {
										_curUnit setVariable ["d_zen_fneh", _curUnit addEventHandler ["FiredNear", {
											params ["_u"];
											_u removeEventHandler ["FiredNear", _thisEventHandler];
											if !(_u getVariable ["d_zen_updown_active", false]) then {
												[_u, ["DOWN", "MIDDLE"], unitPos _u, 0] spawn d_fnc_Zen_JBOY_UpDown;
											};
										}]];
									};
								} else {
									_curUnit setUnitPos "UP";
									if (isNil {_curUnit getVariable "d_zen_fneh"}) then {
										_curUnit setVariable ["d_zen_fneh", _curUnit addEventHandler ["FiredNear", {
											params ["_u"];
											_u removeEventHandler ["FiredNear", _thisEventHandler];
											if !(_u getVariable ["d_zen_updown_active", false]) then {
												[_u, ["UP", "MIDDLE"], unitPos _u, 1] spawn d_fnc_Zen_JBOY_UpDown;
											};
										}]];
									};
								};
								if (!_doMove) then {
									_curUnit disableAI "TARGET";
									_curUnit forceSpeed 0;
								};
							};
						};
						case 3: {
							if (!_doMove) then {
								_curUnit disableAI "TARGET";
								_curUnit forceSpeed 0;
							};
							if (_hasEvents) then {
								[_curUnit] call _fnc_spawnPriorityMovement;
							};
							if (isNil {_curUnit getVariable "d_zen_fneh2"}) then {
								_curUnit setVariable ["d_zen_fneh2", _curUnit addEventHandler ["FiredNear", {
									params ["_unit", "_firer", "_distance"];
									if (d_side_enemy getFriend side (group _firer) < 0.6 && {_distance < 13 && {(_this # 6) isKindOf ["BulletCore", configFile >> "CfgAmmo"]}}) then {
										_unit enableAI "TARGET";
										_unit enableAI "AUTOTARGET";
										_unit enableAI "MOVE";
										_unit forceSpeed -1;
										_unit removeEventHandler ["FiredNear", _thisEventHandler];
									};
								}]];
							};
							if (isNil {_curUnit getVariable "d_zen_hiteh"}) then {
								_curUnit setVariable ["d_zen_hiteh", _curUnit addEventHandler ["Hit", {
									params ["_unit"];
									_unit enableAI "TARGET";
									_unit enableAI "AUTOTARGET";
									_unit enableAI "MOVE";
									_unit forceSpeed -1;
									_unit removeEventHandler ["Hit", _thisEventHandler];
								}]];
							};
						};
					};

					if (_isCiv) then {
						_curUnit setVariable ["civ_startpos", getPos _curUnit];
					};
				};

				_unitIndex = _unitIndex + 1;
				_placedInPass = true;
				if (_canYield) then {sleep 0.01};
				if (_fillEvenly) exitWith {};
			};
		};
	} forEach _buildingPosArray;

	if (!_fillEvenly || {!_placedInPass}) then {
		_keepGoing = false;
	};
};

__TRACE("end of forEach _buildingPosArray")

private _unplacedUnits = [];
if (_unitIndex < _unitCount) then {
	if (!_isDryRun && {!isNull _lastBuilding}) then {
		private _bPos = getPosATL _lastBuilding;
		private _searchRad = ((sizeOf (typeOf _lastBuilding)) * 0.4) max 6;
		for "_k" from _unitIndex to (_unitCount - 1) do {
			private _unit = _units # _k;
			if (!isNull _unit && {alive _unit}) then {
				private _safePos = _bPos findEmptyPosition [0, _searchRad, typeOf _unit];
				if (_safePos isEqualTo []) then {
					_safePos = _bPos findEmptyPosition [0, _searchRad * 2, typeOf _unit];
				};
				if (_safePos isNotEqualTo [] && {(_safePos # 0) >= 100 && {(_safePos # 1) >= 100}}) then {
					_unit setVehiclePosition [_safePos, [], 1.5, "NONE"];
					if (side _unit == civilian) then {
						if (_unit call d_fnc_isinhouse) then {
							_unit setVariable ["civ_startpos", getPos _unit];
						} else {
							if (!isNil "d_cur_tgt_civ_units") then {
								private _cidx = d_cur_tgt_civ_units find _unit;
								if (_cidx != -1) then {d_cur_tgt_civ_units deleteAt _cidx};
							};
							deleteVehicle _unit;
						};
					};
				} else {
					if (side _unit == civilian && {!isNil "d_cur_tgt_civ_units"}) then {
						private _cidx = d_cur_tgt_civ_units find _unit;
						if (_cidx != -1) then {d_cur_tgt_civ_units deleteAt _cidx};
					};
					deleteVehicle _unit;
				};
			};
		};
	} else {
		_unplacedUnits = _units select [_unitIndex, _unitCount - _unitIndex];
	};
};

if (_doMove && {!_isDryRun && {_unitIndex > 0}}) then {
	[_units select [0, _unitIndex], _unitMovementMode] spawn {
		scriptName "spawn_zoh_occupyhouse";
		params ["_usedUnits", "_unitMovementMode"];
		private _endTime = time + 300;

		while {_usedUnits isNotEqualTo [] && {time < _endTime}} do {
			sleep 1;
			private _remaining = [];
			{
				if (!isNull _x && {alive _x}) then {
					if (unitReady _x) then {
						doStop _x;
						if (_unitMovementMode == 2) then {
							_x forceSpeed 0;
						};
					} else {
						_remaining pushBack _x;
					};
				};
			} forEach _usedUnits;
			_usedUnits = _remaining;
		};
	};
};

_unplacedUnits

// Changelog
// 7/21/15
	// 1. Added: Error reporting for invalid position and unit array arguments
	// 1. Added: Check and error report if no buildings are found
	// 3. Improved: Parameters 3, 4, and 5 are now optional and check for the correct type
	// 4. Improved: Parameters 6 and 7 check for the correct type
	// 5. Improved: AI should now stay in place better (thanks to JohnnyBoy)

// 7/6/15
	// 1. Added: AI now take cover when fired upon (credit to JohnnyBoy)
	// 2. Added: Parameter to order the AI to move to their position
	// 3. Improved: The order of buildings filled is now random
	// 4. Improved: A few minor optimizations

// 6/30/15
	// 1. Added: Parameter to fill buildings from top to bottom
	// 2. Improved: Optimized

// 7/31/14
	// 1. Added: Parameter to cycle through each building in the radius, giving units to each one
	// 2. Improved: Units on roof are only placed at the edge, and face the edge
	// 3. Improved: Optimized roof check
	// 4. Improved: General script cleanup

// 7/28/14
	// 1. Fixed: Units facing the wrong window
	// 2. Added: Parameter for distance to select multiple buildings
	// 3. Added: Parameter for units being on a roof
	// 4. Improved: Now checks that unit has a good FOV from the windows
	// 5. Improved: Units can no longer face a windows greater than 5 meters away
	// 6. Improved: Units on a roof now crouch
	// 7. Tweaked: Height of human eye to the exact value in ArmA

// 7/24/14
	// Initial Release

// Known Issues
	// None