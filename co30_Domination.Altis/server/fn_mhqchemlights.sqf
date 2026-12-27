// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer || {d_spe}) exitWith {};

params [["_mhq", objNull], ["_deploy", false]];

if (isNull _mhq) exitWith {};

private _oldHandle = _mhq getVariable ["d_MHQ_ChemHandle", scriptNull];
if (!isNull _oldHandle) then {
	terminate _oldHandle;
	_mhq setVariable ["d_MHQ_ChemHandle", nil];
};

private _oldEntries = _mhq getVariable ["d_MHQ_Chemlights", []];
if (_oldEntries isNotEqualTo []) then {
	{
		_x params [["_anchor", objNull], ["_chem", objNull]];
		if (!isNull _chem) then {deleteVehicle _chem};
		if (!isNull _anchor) then {deleteVehicle _anchor};
	} forEach _oldEntries;
	_mhq setVariable ["d_MHQ_Chemlights", nil];
};

if (!_deploy || {!alive _mhq || {_mhq isKindOf "Ship"}}) exitWith {};

private _colors = ["Chemlight_green", "Chemlight_blue", "Chemlight_red", "Chemlight_yellow"] select {
	isClass (configFile >> "CfgAmmo" >> _x)
};
if (_colors isEqualTo []) exitWith {};

private _anchorClass = if (isClass (configFile >> "CfgVehicles" >> "Sign_Sphere10cm_F")) then {
	"Sign_Sphere10cm_F"
} else {
	"Land_HelipadEmpty_F"
};
if (!isClass (configFile >> "CfgVehicles" >> _anchorClass)) exitWith {};

private _mhqPosASL = getPosASL _mhq;
private _mhqTerrainZ = getTerrainHeightASL _mhqPosASL;
private _onElevatedSurface = ((_mhqPosASL # 2) - _mhqTerrainZ) > 0.6;
private _camo = _mhq getVariable ["d_MHQ_Camo", objNull];
private _dir = getDir _mhq;

(boundingBoxReal _mhq) params ["_bMin", "_bMax"];
private _halfW = ((abs (_bMax # 0)) max (abs (_bMin # 0))) + 2.5;
private _halfL = ((abs (_bMax # 1)) max (abs (_bMin # 1))) + 2.5;
private _rad = ((_halfW max _halfL) max 5.5) min 11;

private _entries = [];
private _countColors = count _colors;

for "_i" from 0 to (_countColors - 1) do {
	private _cls = _colors # _i;
	private _ang = _dir + 45 + (_i * (360 / _countColors));
	private _px = (_mhqPosASL # 0) + (_rad * sin _ang);
	private _py = (_mhqPosASL # 1) + (_rad * cos _ang);
	private _terrainZ = getTerrainHeightASL [_px, _py];
	private _overWater = surfaceIsWater [_px, _py];

	private _posASL = [_px, _py, _terrainZ];
	private _surfNormal = surfaceNormal [_px, _py];
	private _skip = false;

	if (_onElevatedSurface || {_overWater}) then {
		private _hits = lineIntersectsSurfaces [
			[_px, _py, (_mhqPosASL # 2) + 1.5],
			[_px, _py, _terrainZ - 0.5],
			_mhq,
			_camo,
			true,
			1,
			"GEOM",
			"NONE"
		];
		if (_hits isNotEqualTo []) then {
			_posASL = (_hits # 0) # 0;
			_surfNormal = (_hits # 0) # 1;
			if (_overWater && {(_posASL # 2) < 0.05}) then {
				_skip = true;
			};
		} else {
			if (_overWater) then {
				_skip = true;
			};
		};
	};

	if (!_skip) then {
		private _anchor = createVehicle [_anchorClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
		_anchor allowDamage false;
		_anchor setPosASL _posASL;
		_anchor setDir (random 360);
		_anchor setVectorUp _surfNormal;
		_anchor hideObjectGlobal true;
		_anchor enableSimulationGlobal false;

		private _chem = createVehicle [_cls, ASLToAGL _posASL, [], 0, "CAN_COLLIDE"];
		_chem attachTo [_anchor, [0, 0, 0.02]];

		_entries pushBack [_anchor, _chem, _cls];
	};
};

if (_entries isEqualTo []) exitWith {};

_mhq setVariable ["d_MHQ_Chemlights", _entries];

// Vanilla Chemlights have timeToLive = 900s; refresh before expiry while MHQ stays deployed
private _handle = [_mhq, _entries] spawn {
	scriptName "spawn_mhqchemlights";
	params ["_mhq", "_entries"];
	private _nextRefresh = time + 780;
	while {true} do {
		sleep 30;
		if (isNull _mhq || {!alive _mhq || {!(_mhq getVariable ["d_MHQ_Deployed", false])}}) exitWith {
			{
				_x params [["_anchor", objNull], ["_chem", objNull]];
				if (!isNull _chem) then {deleteVehicle _chem};
				if (!isNull _anchor) then {deleteVehicle _anchor};
			} forEach _entries;
			if (!isNull _mhq) then {
				_mhq setVariable ["d_MHQ_Chemlights", nil];
				_mhq setVariable ["d_MHQ_ChemHandle", nil];
			};
		};
		if (time >= _nextRefresh || {_entries findIf {isNull (_x # 1)} > -1}) then {
			{
				_x params [["_anchor", objNull], ["_chem", objNull], ["_cls", ""]];
				if (!isNull _anchor && {_cls != ""}) then {
					private _newChem = createVehicle [_cls, ASLToAGL (getPosASL _anchor), [], 0, "CAN_COLLIDE"];
					_newChem attachTo [_anchor, [0, 0, 0.02]];
					if (!isNull _chem) then {deleteVehicle _chem};
					_x set [1, _newChem];
				};
			} forEach _entries;
			_nextRefresh = time + 780;
		};
	};
};

_mhq setVariable ["d_MHQ_ChemHandle", _handle];
