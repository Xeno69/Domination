// Fortified Main Target generator (roadblocks, mined approaches with warning signs, inner static emplacements)
// Compatible with all Domination variants (Vanilla, CUP, RHS, VN, GM, Unsung, CSLA, PRACS, SPE, IFA3, JSDF, WS)
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params ["_trg_center", "_radius"];

// Wait until camps, barracks, MHQ, and radiotower + defense perimeter finish spawning (max 25s)
private _waitUntilT = time + 25;
waitUntil {sleep 1; d_mt_done || {!d_mt_is_fortified} || {missionNamespace getVariable ["d_main_target_ready", false]} || {time > _waitUntilT}};
if (d_mt_done || {!d_mt_is_fortified}) exitWith {};

if (isNil "d_mines_created") then {
	d_mines_created = [];
};

private _fnc_pickClass = {
	params ["_candidates"];
	private _res = "";
	{
		if (_x isEqualType "" && {_x isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _x)}) exitWith {
			_res = _x;
		};
	} forEach _candidates;
	_res
};

// Pull faction/mod-native static weapons from Domination's d_veh_a_<side> table (idx 6 = stat_mg, idx 7 = stat_gl)
private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf}}}}}}}}};
private _vehTable = missionNamespace getVariable [format ["d_veh_a_%1", d_enemy_side_short], []];
private _rawMg = if (count _vehTable > 6) then { _vehTable # 6 } else { [] };
private _rawGl = if (count _vehTable > 7) then { _vehTable # 7 } else { [] };

private _statMgList = _rawMg select {
	_x isEqualType "" && {_x isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _x)} && {_x isKindOf "StaticWeapon"} && {!(_isNonVanilla && {((_x select [0, 2]) in ["O_", "B_", "I_"])})}
};
private _statGlList = _rawGl select {
	_x isEqualType "" && {_x isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _x)} && {_x isKindOf "StaticWeapon"} && {!(_isNonVanilla && {((_x select [0, 2]) in ["O_", "B_", "I_"])})}
};
if (_statMgList isEqualTo [] && {_statGlList isNotEqualTo []}) then { _statMgList = +_statGlList; };
if (_statGlList isEqualTo [] && {_statMgList isNotEqualTo []}) then { _statGlList = +_statMgList; };

// Era-appropriate barrier & fortification props (verified against CfgVehicles)
private _isWW2 = d_spe || {d_ifa3};
private _isNam = d_vn || {d_unsung};

private _clsBarrierMain = call {
	if (_isWW2) exitWith { [["Land_CzechHedgehog_01_old_F", "Land_BagFence_Long_F"]] call _fnc_pickClass };
	if (_isNam) exitWith { [["Land_vn_fence_bamboo_02", "Land_BagFence_Long_F"]] call _fnc_pickClass };
	[["Land_CncBarrierMedium4_F", "Land_BagFence_Long_F"]] call _fnc_pickClass
};
private _clsBarrierAlt = call {
	if (_isWW2 || {_isNam}) exitWith { [["Land_BagFence_Long_F"]] call _fnc_pickClass };
	[["Land_CncBarrier_stripes_F", "Land_CncBarrierMedium4_F", "Land_BagFence_Long_F"]] call _fnc_pickClass
};
private _clsWire      = [["Land_Razorwire_F"]] call _fnc_pickClass;
private _clsBagRound  = [["Land_BagFence_Round_F"]] call _fnc_pickClass;
private _clsBagShort  = [["Land_BagFence_Short_F"]] call _fnc_pickClass;
private _clsMineSign  = [["Land_Sign_Mines_F"]] call _fnc_pickClass;
private _clsLight     = if (_isWW2 || {_isNam}) then {
	[["Land_Camping_Light_F", "Campfire_burning_F"]] call _fnc_pickClass
} else {
	[["Land_PortableLight_double_F", "Land_Camping_Light_F"]] call _fnc_pickClass
};

// Collect existing MT key positions to avoid overlapping
private _avoidObjs = [];
if (!isNil "d_currentcamps") then { _avoidObjs append d_currentcamps; };
if (!isNil "d_mt_barracks_obj_ar") then { _avoidObjs append d_mt_barracks_obj_ar; };
if (!isNil "d_mt_mobile_hq_obj" && {!isNull d_mt_mobile_hq_obj}) then { _avoidObjs pushBack d_mt_mobile_hq_obj; };
private _avoidPos = _avoidObjs apply { getPosATL _x };
if (!isNil "d_mt_tower_pos" && {d_mt_tower_pos isNotEqualTo []}) then {
	_avoidPos pushBack d_mt_tower_pos;
};

private _fnc_isClear = {
	params ["_pos", ["_minDist", 30]];
	if (surfaceIsWater _pos) exitWith { false };
	if (_avoidPos findIf { _x distance2D _pos < _minDist } != -1) exitWith { false };
	if ((missionNamespace getVariable ["d_mt_used_zones", []]) findIf { (_pos distance2D (_x # 0)) < ((_x # 1) + (_minDist * 0.5)) } != -1) exitWith { false };
	true
};

private _fnc_relPos = {
	params ["_base", "_dir", "_fwd", "_right"];
	private _p = (_base getPos [_fwd, _dir]) getPos [_right, _dir + 90];
	[_p # 0, _p # 1, 0]
};

private _fnc_placeProp = {
	params ["_class", "_pos", "_dir", ["_checkBldg", true]];
	if (_class isEqualTo "" || {surfaceIsWater _pos}) exitWith { objNull };
	if (_checkBldg && {(nearestTerrainObjects [_pos, ["HOUSE", "BUILDING", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL", "FORTRESS", "BUNKER"], 3.5, false]) isNotEqualTo []}) exitWith { objNull };
	private _obj = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
	_obj setDir _dir;
	_obj setPosATL [_pos # 0, _pos # 1, 0];
	_obj setVectorUp (surfaceNormal _pos);
	d_delvecsmt pushBack _obj;
	_obj
};

private _fnc_spawnStatic = {
	params ["_class", "_pos", "_dir", ["_isASL", false]];
	if (_class isEqualTo "" || {!isClass (configFile >> "CfgVehicles" >> _class)}) exitWith { objNull };
	private _gun = createVehicle [_class, [0, 0, 1000], [], 0, "CAN_COLLIDE"];
	_gun setDir _dir;
	if (_isASL) then {
		_gun setPosASL _pos;
	} else {
		_gun setPosATL [_pos # 0, _pos # 1, 0];
		_gun setVectorUp (surfaceNormal _pos);
	};
	_gun enableWeaponDisassembly false;
	d_delvecsmt pushBack _gun;

	private _grp = [d_side_enemy] call d_fnc_creategroup;
	private _unitlist = ["allmen", d_enemy_side_short] call d_fnc_getunitlistm;
	private _gunnerType = if (_unitlist isNotEqualTo []) then {
		_unitlist # 0
	} else {
		getText (configFile >> "CfgVehicles" >> _class >> "crew")
	};
	if (_gunnerType isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> _gunnerType)}) then {
		private _gunner = ([_pos, [_gunnerType], _grp, false, true] call d_fnc_makemgroup) # 0;
		if (!isNil "_gunner" && {!isNull _gunner}) then {
			_gunner assignAsGunner _gun;
			_gunner moveInGunner _gun;
			d_delinfsm pushBack _gunner;
		};
	};
	_grp allowFleeing 0;
	if (d_with_dynsim == 0) then {
		[_grp, 0] spawn d_fnc_enabledynsim;
	};
	_gun
};

// ============================================================================
// 1. ROADBLOCK CHECKPOINTS ON MAIN APPROACH ROADS (3-5 checkpoints)
// ============================================================================
private _allRoads = _trg_center nearRoads (_radius * 1.02);
private _mainRoads = [];
private _otherRoads = [];

{
	private _rpos = getPosATL _x;
	private _dist = _rpos distance2D _trg_center;
	if (_dist >= (_radius * 0.55) && {_dist <= (_radius * 1.0)} && {!surfaceIsWater _rpos}) then {
		private _rinfo = getRoadInfo _x;
		private _isBridge = _rinfo param [8, false];
		private _rType = _rinfo param [0, ""];
		if (!_isBridge && {(roadsConnectedTo _x) isNotEqualTo []} && {[_rpos, 32] call _fnc_isClear}) then {
			if ((nearestTerrainObjects [_rpos, ["HOUSE", "BUILDING", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL"], 9, false]) isEqualTo []) then {
				if (_rType in ["MAIN ROAD", "ROAD"]) then {
					_mainRoads pushBack _x;
				} else {
					if (_rType isEqualTo "TRACK") then {
						_otherRoads pushBack _x;
					};
				};
			};
		};
	};
} forEach _allRoads;

_mainRoads = _mainRoads call BIS_fnc_arrayShuffle;
_otherRoads = _otherRoads call BIS_fnc_arrayShuffle;
private _candidateRoads = _mainRoads + _otherRoads;

private _targetCount = ((round (_radius / 120)) max 3) min 5;
private _selectedCheckpoints = [];

{
	if (count _selectedCheckpoints >= _targetCount) exitWith {};
	private _rpos = getPosATL _x;
	if (_selectedCheckpoints findIf { (_x # 1) distance2D _rpos < 160 } == -1) then {
		private _conn = roadsConnectedTo _x;
		private _rdir = if (_conn isNotEqualTo []) then {
			_rpos getDir (getPosATL (_conn # 0))
		} else {
			_trg_center getDir _rpos
		};
		// Orient outward (away from city center, facing approaching players)
		private _outDir = _trg_center getDir _rpos;
		private _diff = abs (((_rdir - _outDir + 540) % 360) - 180);
		if (_diff > 90) then {
			_rdir = (_rdir + 180) % 360;
		};
		_selectedCheckpoints pushBack [_x, _rpos, _rdir];
		_avoidPos pushBack _rpos;
	};
} forEach _candidateRoads;

private _isNight = sunOrMoon < 0.5;
private _cpIndex = 0;

{
	if (d_mt_done || {!d_mt_is_fortified}) exitWith {};
	_x params ["", "_rpos", "_rdir"];
	_cpIndex = _cpIndex + 1;

	// Staggered chicane barriers across the road
	[_clsBarrierMain, [_rpos, _rdir, 4.5, -2.6] call _fnc_relPos, _rdir, false] call _fnc_placeProp;
	[_clsBarrierAlt, [_rpos, _rdir, 1.5, 2.6] call _fnc_relPos, _rdir, false] call _fnc_placeProp;
	[_clsBarrierMain, [_rpos, _rdir, -3.5, -2.6] call _fnc_relPos, _rdir, false] call _fnc_placeProp;

	// Flanking razorwire on road shoulders
	[_clsWire, [_rpos, _rdir, 3.5, -6.8] call _fnc_relPos, _rdir, true] call _fnc_placeProp;
	[_clsWire, [_rpos, _rdir, 2.0, 6.8] call _fnc_relPos, _rdir, true] call _fnc_placeProp;

	// Sandbag nest + faction-native static weapon on right shoulder facing outward
	private _gunPos = [_rpos, _rdir, -4.2, 4.2] call _fnc_relPos;
	if ((nearestTerrainObjects [_gunPos, ["HOUSE", "BUILDING"], 3.5, false]) isNotEqualTo []) then {
		_gunPos = [_rpos, _rdir, -4.2, -4.2] call _fnc_relPos;
	};
	[_clsBagRound, [_gunPos, _rdir, 1.8, 0] call _fnc_relPos, (_rdir + 180) % 360, false] call _fnc_placeProp;
	[_clsBagShort, [_gunPos, _rdir, 0.4, -1.7] call _fnc_relPos, (_rdir + 90) % 360, false] call _fnc_placeProp;
	[_clsBagShort, [_gunPos, _rdir, 0.4, 1.7] call _fnc_relPos, (_rdir + 90) % 360, false] call _fnc_placeProp;

	if (_statMgList isNotEqualTo []) then {
		private _cpGun = if (random 1 < 0.7 || {_statGlList isEqualTo []}) then {
			selectRandom _statMgList
		} else {
			selectRandom _statGlList
		};
		[_cpGun, _gunPos, _rdir, false] call _fnc_spawnStatic;
	};

	if (_isNight && {_clsLight isNotEqualTo ""}) then {
		[_clsLight, [_rpos, _rdir, -6.0, -3.5] call _fnc_relPos, _rdir, true] call _fnc_placeProp;
	};

	// Checkpoint guard squad (2-3 infantry)
	private _guardPos = [_rpos, _rdir, -7.5, 0] call _fnc_relPos;
	private _guardGrp = [d_side_enemy] call d_fnc_creategroup;
	private _guardList = +(["allmen", d_enemy_side_short] call d_fnc_getunitlistm);
	private _guardCnt = 2 + floor random 2;
	if (count _guardList > _guardCnt) then {
		_guardList resize _guardCnt;
	};
	if (_guardList isNotEqualTo []) then {
		private _guards = [_guardPos, _guardList, _guardGrp, true, true] call d_fnc_makemgroup;
		d_delinfsm append _guards;
	};
	_guardGrp setCombatMode "RED";
	_guardGrp allowFleeing 0;
	[_guardGrp, _guardPos] call d_fnc_taskDefend;
	if (d_with_dynsim == 0) then {
		[_guardGrp, 0] spawn d_fnc_enabledynsim;
	};

	// Rough map markers (slightly offset area + icon), auto-deleted via d_delete_marker_meh
	private _mpos = _rpos getPos [12 + random 22, random 360];
	private _maArea = format ["d_mt_fort_a_%1_%2", d_current_target_index, _cpIndex];
	[_maArea, _mpos, "ELLIPSE", "ColorRed", [45, 45], "", 0, "", "FDiagonal", 0.35] call d_fnc_CreateMarkerGlobal;
	d_delete_marker_meh pushBack _maArea;

	private _maIcon = format ["d_mt_fort_i_%1_%2", d_current_target_index, _cpIndex];
	[_maIcon, _mpos, "ICON", "ColorRed", [0.6, 0.6], localize "STR_DOM_MISSIONSTRING_2173", 0, "mil_triangle"] call d_fnc_CreateMarkerGlobal;
	[_maIcon, "STR_DOM_MISSIONSTRING_2173"] remoteExecCall ["d_fnc_setmatxtloc", [0, -2] select isDedicated];
	d_delete_marker_meh pushBack _maIcon;

	sleep 0.25;
} forEach _selectedCheckpoints;

// ============================================================================
// 2. MINED APPROACHES WITH VISIBLE WARNING SIGNS (up to 2 checkpoints)
// ============================================================================
if (d_mt_done || {!d_mt_is_fortified}) exitWith {};

private _minedCps = (+_selectedCheckpoints) call BIS_fnc_arrayShuffle;
private _minedCount = 0;

if (isClass (configFile >> "CfgVehicles" >> "ATMine")) then {
	{
		if (_minedCount >= 2 || {d_mt_done} || {!d_mt_is_fortified}) exitWith {};
		_x params ["", "_rpos", "_rdir"];

		// Place mine strip 14-24m outward from roadblock, staying inside cleanup radius
		private _stripCenter = [_rpos, _rdir, 19, 0] call _fnc_relPos;
		if (!surfaceIsWater _stripCenter && {_stripCenter distance2D _trg_center <= (_radius + 80)}) then {
			// Visible mine warning signs on both shoulders facing approaching players
			[_clsMineSign, [_rpos, _rdir, 26, -4.5] call _fnc_relPos, _rdir, true] call _fnc_placeProp;
			[_clsMineSign, [_rpos, _rdir, 26, 4.5] call _fnc_relPos, _rdir, true] call _fnc_placeProp;

			// 5 AT mines staggered across the approach road & shoulders
			private _offsets = [
				[15, -3.2],
				[17,  0.5],
				[19,  3.4],
				[21, -1.2],
				[23,  2.2]
			];
			{
				private _mpos = [_rpos, _rdir, _x # 0, _x # 1] call _fnc_relPos;
				if (!surfaceIsWater _mpos) then {
					private _mine = createMine ["ATMine", _mpos, [], 0];
					d_side_enemy revealMine _mine;
					d_mines_created pushBack _mine;
				};
			} forEach _offsets;

			_minedCount = _minedCount + 1;
			sleep 0.15;
		};
	} forEach _minedCps;
};

// ============================================================================
// 3. INNER STRONGPOINT STATIC EMPLACEMENTS (2-3 faction-native heavy weapons)
// ============================================================================
if (d_mt_done || {!d_mt_is_fortified}) exitWith {};

private _innerWeapons = [];
if (_statGlList isNotEqualTo []) then { _innerWeapons pushBack (selectRandom _statGlList); };
if (_statMgList isNotEqualTo []) then { _innerWeapons pushBack (selectRandom _statMgList); };
if (_radius >= 280 && {_statGlList isNotEqualTo []}) then {
	_innerWeapons pushBack (selectRandom _statGlList);
};

// Try elevated open rooftops for compact tripod weapons (skip rooftops for WW2/large wheeled guns)
private _roofSpots = [];
if (!_isWW2 && {_innerWeapons isNotEqualTo []}) then {
	private _bldgs = [_trg_center, _radius * 0.6] call d_fnc_getbldgswithpositions;
	if (_bldgs isNotEqualTo []) then {
		_bldgs = _bldgs call BIS_fnc_arrayShuffle;
		{
			if (count _roofSpots >= count _innerWeapons) exitWith {};
			private _bposList = _x buildingPos -1;
			{
				if ((_x # 2) > 3.5) then {
					private _asl = AGLToASL _x;
					if !(lineIntersects [_asl vectorAdd [0, 0, 0.8], _asl vectorAdd [0, 0, 12]]) then {
						if (_roofSpots findIf { _x distance2D _asl < 60 } == -1) exitWith {
							_roofSpots pushBack _asl;
						};
					};
				};
			} forEach _bposList;
		} forEach _bldgs;
	};
};

private _roofIdx = 0;
{
	if (d_mt_done || {!d_mt_is_fortified}) exitWith {};
	private _wClass = _x;
	private _useRoof = !_isWW2 && {_roofIdx < count _roofSpots} && {(sizeOf _wClass) <= 3.5};
	if (_useRoof) then {
		private _aslPos = _roofSpots # _roofIdx;
		_roofIdx = _roofIdx + 1;
		private _dir = _trg_center getDir _aslPos;
		[_wClass, _aslPos, _dir, true] call _fnc_spawnStatic;
	} else {
		// Ground strongpoint nest inside the town
		private _gpos = [_trg_center, _radius * 0.55, 6, 0.25, 0, false, true] call d_fnc_GetRanPointCircleBig;
		if (_gpos isNotEqualTo [] && {[_gpos, 25] call _fnc_isClear}) then {
			private _dir = _trg_center getDir _gpos;
			[_clsBagRound, [_gpos, _dir, 1.9, 0] call _fnc_relPos, (_dir + 180) % 360, false] call _fnc_placeProp;
			[_clsBagShort, [_gpos, _dir, 0.4, -1.8] call _fnc_relPos, (_dir + 90) % 360, false] call _fnc_placeProp;
			[_clsBagShort, [_gpos, _dir, 0.4, 1.8] call _fnc_relPos, (_dir + 90) % 360, false] call _fnc_placeProp;
			[_wClass, _gpos, _dir, false] call _fnc_spawnStatic;
			_avoidPos pushBack _gpos;
		};
	};
	sleep 0.2;
} forEach _innerWeapons;

diag_log [format ["DOM Fortified MT active: %1 checkpoints, %2 mined approaches, %3 inner emplacements", count _selectedCheckpoints, _minedCount, count _innerWeapons]];
