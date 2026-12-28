//#define __DEBUG__
#include "..\x_setup.sqf" 

/*
	File: objectMapper.sqf
	Author: Joris-Jan van 't Land

	Description:
	Takes an array of data about a dynamic object template and creates the objects.

	Parameter(s):
	_this select 0: position of the template - Array [X, Y, Z]
	_this select 1: azimuth of the template in degrees - Number 
	_this select 2: objects for the template - Array / composition class - String / tag list - Array
	_this select 3: (optional) randomizer value (how much chance each object has of being created. 0.0 is 100% chance) - Number

	Returns:
	Created objects (Array)
*/

params ["_pos", "_azi", "_objs", ["_rdm", 0], ["_loc", false]];

//_pos = _this param [0, [0, 0], [[]]];
//_azi = _this param [1, 0, [-1]];

if (_rdm < 0.0) then {
	_rdm = 0;
} else {
	if (_rdm > 1) then {
		_rdm = 1;
	};
};

if (isNil "d_struct_patches_ar") then {
	d_struct_patches_ar = getArray(configFile>>"CfgPatches">>"A3_Structures_F_Ind_Transmitter_Tower">>"units") apply {toLowerANSI _x};
};

//See if an object array, specific composition class or tag array was given
private ["_script"];
private _cfgObjectComps = configFile >> "CfgObjectCompositions";

if (_objs isEqualType "") then {
	//Composition class was given
	_script = getText(_cfgObjectComps >> _objs >> "objectScript");
	_objs = [];
} else {
	_objs params ["_testSample"];
	if !(_testSample isEqualType[]) then {
		//Tag list was given
		private _queryTags = +_objs;
		_objs = [];
		
		//Make a list of candidates which match all given tags
		private _candidates = [];
		
		for "_i" from 0 to ((count _cfgObjectComps) - 1) do {
			private _candidate = _cfgObjectComps select _i;
			private _candidateTags = getArray(_candidate >> "tags");
			
			//Are all tags in this candidate?
			if ({_x in _candidateTags} count _queryTags == count _queryTags) then {
				_candidates pushBack getText(_candidate >> "objectScript");
			};
		};
		
		//Select a random candidate
		_script = selectRandom _candidates;
	};
};

//If the object array is in a script, call it
if (!isNil "_script") then {
	_objs = call (compile (preprocessFileLineNumbers _script));
};

//Make sure there are definitions in the final object array
if (count _objs == 0) exitWith {
	__TRACE("[d_fnc_objectMapper] No elements in the object composition array!")
};

private _newObjs = [];

_pos params ["_posX", "_posY"];

// Precompute rotation matrix and type filter once outside the object loop
private _cosAzi = cos _azi;
private _sinAzi = sin _azi;
private _checkfunc = if (!d_iscup_island) then {
	{ _this isKindOf "StaticWeapon" || {_this isKindOf "BagBunker_base_F"} }
} else {
	{ _this isKindOf "StaticWeapon" || {_this isKindOf "BagBunker_base_F" || {_this isKindOf "Tank_F" || {_this isKindOf "Car_F" || {_this == "Land_tent_east"}}}} }
};

{
	//Check randomizer for each object
	if (_rdm == 0 || {random 1 > _rdm}) then  {
		private ["_fuel", "_damage", "_orientation", "_varName", "_init", "_simulation", "_ASL"];
		_x params ["_type", "_relPos", "_azimuth"];
		
		//Optionally map certain features for backwards compatibility
		private _cnt = count _x;
		if (_cnt > 3) then {_fuel = _x # 3};
		if (_cnt > 4) then {_damage = _x # 4};
		if (_cnt > 5) then {_orientation = _x # 5};
		if (_cnt > 6) then {_varName = _x # 6};
		if (_cnt > 7) then {_init = _x # 7};
		if (_cnt > 8) then {_simulation = _x # 8};
		if (_cnt > 9) then {_ASL = _x # 9};
		if (isNil "_ASL") then {_ASL = false;};
	
		//Rotate the relative position using precomputed cos/sin
		_relPos params ["_rx", "_ry", ["_z", 0]];
		private _newPos = [_posX + (_cosAzi * _rx + _sinAzi * _ry), _posY + (-_sinAzi * _rx + _cosAzi * _ry), _z];
	
		private _dosurface = true;
		private _isSimple = false;
		private "_newObj";
		if (_type call _checkfunc) then {
			_newObj = createVehicle [_type, _newPos, [], 0, "CAN_COLLIDE"];
			_newObj setDir (_azi + _azimuth);
			_newObj setPos _newPos;
			_newPos = getPos _newObj;
			if (_newPos # 2 < 0) then {
				_newObj setPos [_newPos # 0, _newPos # 1, 0];
				_newObj setVectorUp (surfaceNormal (getPos _newObj));
			};
			if (d_iscup_island) then {
				if (!(_type isKindOf "StaticWeapon") && {_type isKindOf "Tank_F" || {_type isKindOf "Car_F" || {_type == "Land_tent_east"}}}) then {
					_newObj lock true;
					if (d_EnableSimulationCamps == 0) then {
						_newObj enableSimulationGlobal false;
						_newObj allowDamage false;
					};
					clearWeaponCargoGlobal _newObj;
					clearMagazineCargoGlobal _newObj;
					clearItemCargoGlobal _newObj;
					clearBackpackCargoGlobal _newObj;
				} else {
					if (d_with_dynsim == 0) then {
						[_newObj, 4] spawn d_fnc_enabledynsim;
					};
				};
			} else {
				if (d_with_dynsim == 0) then {
					[_newObj, 4] spawn d_fnc_enabledynsim;
				};
			};
		} else {
			_isSimple = true;
			if (_type isKindOf "Car") then {
				_newPos = _newPos vectorAdd [0, 0, 0.1];
			};
			_newObj = [_type, _newPos, 0, true, false, _loc] call d_fnc_createSimpleObject;
			_newObj setDir (_azi + _azimuth);
			_newPos = getPosWorld _newObj;
			if (d_iscup_island) then {
				_newPos = _newPos vectorAdd [0, 0, (boundingCenter _newObj) # 2];
				if (_type == "Land_ConcreteWall_01_l_8m_F") then {
					_newPos = _newPos vectorAdd [0, 0, -0.3];
				};
			};
			_newObj setPosWorld _newPos;
			if (toLowerANSI _type in d_struct_patches_ar) then {
				_dosurface = false;
			};
		};
		if (_dosurface) then {
			_newObj setVectorUp (surfaceNormal (getPos _newObj));
		} else {
			_newObj setVectorUp [0, 0, 1];
		};
		
		// Skip simulation/fuel/damage/init calls on simple objects or empty strings
		if (!_isSimple) then {
			if (!isNil "_fuel" && {_fuel != 1}) then {_newObj setFuel _fuel};
			if (!isNil "_damage" && {_damage != 0}) then {_newObj setDamage _damage;};
			if (!isNil "_simulation") then {_newObj enableSimulation _simulation; _newObj setVariable ["BIS_DynO_simulation", _simulation];};
		};
		if (!isNil "_orientation" && {_orientation isNotEqualTo []}) then {
			([_newObj] + _orientation) call BIS_fnc_setPitchBank;
		};
		if (!isNil "_varName" && {_varName isNotEqualTo ""}) then {
			_newObj setVehicleVarName _varName;
			call (compile (_varName + " = _newObj;"));
		};
		if (!isNil "_init" && {_init isNotEqualTo ""}) then {
			_newObj call (compile ("this = _this; " + _init));
		};
	
		_newObjs pushBack _newObj;
	};
} forEach _objs;

if (isServer) then {
	_newObjs call d_fnc_addbarrelsfun;
};

_newObjs