// by Longtime (optimized)
//#define __DEBUG__
//#include "..\x_setup.sqf"

// get array of buildings, return only buildings with defined positions inside
params ["_center", "_buildingRadius", "_sideHostile", ["_minimumNumberOfPositions", 0, [0]]];

private _buildingsArray = if (_buildingRadius isEqualType objNull) then {
	[_buildingRadius]
} else {
	if (_buildingRadius < 0) then {
		[nearestBuilding _center]
	} else {
		// "House" inherits from "Building", so a single unsorted scan replaces dual nearestObjects + arrayIntersect
		nearestObjects [_center, ["House"], _buildingRadius, true]
	};
};

if (_buildingsArray isEqualTo []) exitWith {
	diag_log "Error fn_getbuildings : No buildings found.";
	[]
};

private _checkHostile = !isNil "_sideHostile";
private _buildingsArrayFiltered = [];

{
	if !(_x isKindOf "Cargo_base_F") then {
		private _bpos = _x buildingPos -1;
		if (_bpos isNotEqualTo [] && {_minimumNumberOfPositions == 0 || {count _bpos >= _minimumNumberOfPositions}}) then {
			if (!_checkHostile || {!([_x, _sideHostile] call d_fnc_isbldghostile)}) then {
				_buildingsArrayFiltered pushBack _x;
			};
		};
	};
} forEach _buildingsArray;

_buildingsArrayFiltered
