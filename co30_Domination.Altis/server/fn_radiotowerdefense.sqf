// Radio Tower tactical defense setup: fortified sandbag bunkers, sheltered field generator, emergency flare & QRF escalation
// Strict space verification BEFORE spawning anything — aborts completely if terrain/buildings don't leave enough room!
// Mod/CDLC-safe across Vanilla, CUP, RHS, VN, GM, SPE, CSLA, UNSUNG, PRACS, IFA3, JSDF
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params ["_tower", "_towerPos", "_dobigtower", "_trg_center", "_mtradius"];

if (isNull _tower) exitWith {};

private _utower = _tower getVariable ["d_utower", objNull];
private _ignoreObjs = [_tower, _utower] select {!isNull _x};

// 1. Era/map-appropriate fortification classes (mod-safe via isClass)
private _fnc_pickClass = {
	params ["_cands"];
	private _res = "";
	{
		if (_x isEqualType "" && {_x isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _x)}) exitWith {_res = _x};
	} forEach _cands;
	_res
};

private _isGreen = (!isNil "d_b_small_static_high" && {d_b_small_static_high == "Land_BagBunker_01_small_green_F"})
	|| {d_vn || {d_unsung || {d_gmcwg || {d_spe || {d_ifa3 || {d_csla || {d_jsdf}}}}}}};

private _bunkerCands = if (!isNil "d_b_small_static_high" && {d_b_small_static_high isNotEqualTo ""}) then {
	[d_b_small_static_high, "Land_BagBunker_Small_F", "Land_BagBunker_01_small_green_F"]
} else {
	if (_isGreen) then {["Land_BagBunker_01_small_green_F", "Land_BagBunker_Small_F"]} else {["Land_BagBunker_Small_F", "Land_BagBunker_01_small_green_F"]}
};
private _bunkerClass = [_bunkerCands] call _fnc_pickClass;
private _bagLong = [if (_isGreen) then {["Land_BagFence_01_long_green_F", "Land_BagFence_Long_F"]} else {["Land_BagFence_Long_F", "Land_BagFence_01_long_green_F"]}] call _fnc_pickClass;
private _bagRound = [if (_isGreen) then {["Land_BagFence_01_round_green_F", "Land_BagFence_Round_F"]} else {["Land_BagFence_Round_F", "Land_BagFence_01_round_green_F"]}] call _fnc_pickClass;
private _bagShort = [if (_isGreen) then {["Land_BagFence_01_short_green_F", "Land_BagFence_Short_F"]} else {["Land_BagFence_Short_F", "Land_BagFence_01_short_green_F"]}] call _fnc_pickClass;
private _wireClass = [["Land_Razorwire_F"]] call _fnc_pickClass;
private _genClass = [["Land_Portable_generator_F", "Land_PowerGenerator_F", "Land_DieselGroundPowerUnit_01_F"]] call _fnc_pickClass;
private _camoClass = switch (d_enemy_side_short) do {
	case "E": { [["CamoNet_OPFOR_open_F", "CamoNet_OPFOR_F", "CamoNet_BLUFOR_open_F"]] call _fnc_pickClass };
	case "G": { [["CamoNet_INDP_open_F", "CamoNet_INDP_F", "CamoNet_BLUFOR_open_F"]] call _fnc_pickClass };
	default   { [["CamoNet_BLUFOR_open_F", "CamoNet_BLUFOR_F"]] call _fnc_pickClass };
};
private _fuelPropClass = [["Land_CanisterFuel_F", "Land_MetalBarrel_F"]] call _fnc_pickClass;

// Pick mod/faction-native HIGH static MGs from Domination's d_veh_a_<side> table (works across Vanilla, CUP, RHS, VN, GM, CSLA, UNSUNG, SPE, IFA3, WS, JSDF)
private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf}}}}}}}}};
private _vehTable = missionNamespace getVariable [format ["d_veh_a_%1", d_enemy_side_short], []];
private _rawStatic = [];
if (count _vehTable > 6) then {_rawStatic append (_vehTable # 6)};
if (count _vehTable > 7) then {_rawStatic append (_vehTable # 7)};

private _lowOrNonMgKeys = ["low", "mini", "trench", "spg9", "metis", "kornet", "tow", "fagot", "igla", "stinger", "ags", "zu23", "zpu", "m1919_m2", "57mm", "bunker", "d30", "m119", "2b14", "m252", "gmg", "mk19"];
private _highMgList = _rawStatic select {
	if !(_x isEqualType "" && {_x isNotEqualTo "" && {isClass (configFile >> "CfgVehicles" >> _x)}}) then {
		false
	} else {
		private _lc = toLowerANSI _x;
		private _cfg = configFile >> "CfgVehicles" >> _x;
		private _gAct = toLowerANSI (getText (_cfg >> "Turrets" >> "MainTurret" >> "gunnerAction"));
		(_x isKindOf "StaticWeapon")
		&& {!(_x isKindOf "StaticMortar")
		&& {!(_x isKindOf "StaticATWeapon")
		&& {!(_x isKindOf "StaticAAWeapon")
		&& {!(_x isKindOf "StaticGrenadeLauncher")
		&& {getNumber (_cfg >> "isUav") == 0
		&& {!(_isNonVanilla && {(_x select [0, 2]) in ["O_", "B_", "I_"]})
		&& {_gAct find "low" == -1
		&& {_lowOrNonMgKeys findIf {_lc find _x != -1} == -1}}}}}}}}
	}
};
// Prefer explicitly high-mounted MGs if multiple exist (e.g. O_HMG_01_high_F over O_HMG_01_F)
private _explicitHigh = _highMgList select {
	private _lc = toLowerANSI _x;
	_lc find "high" != -1 || {_lc find "_m2h" != -1 || {_lc find "aatripod" != -1 || {_lc find "lafette" != -1 || {_lc find "m2staticmg" != -1 || {_lc find "m2_hmg" != -1 || {_lc find "dshkm" != -1}}}}}}
};
if (_explicitHigh isNotEqualTo []) then {
	_highMgList = _explicitHigh;
};
_highMgList = _highMgList arrayIntersect _highMgList;

// Abort helper: ensures zero leftover state when space check fails
private _fnc_abort = {
	params ["_reason"];
	diag_log ["DOM radiotowerdefense: skipped -", _reason, "at", _towerPos];
	d_mt_tower_power = false;
	publicVariable "d_mt_tower_power";
	d_mt_tower_gen = objNull;
	publicVariable "d_mt_tower_gen";
	d_mt_tower_top_pos = [];
	publicVariable "d_mt_tower_top_pos";
	d_mt_tower_defense_active = false;
	publicVariable "d_mt_tower_defense_active";
	d_mt_tower_alarm = false;
};

if (_genClass isEqualTo "" || {_bagLong isEqualTo "" && {_bagRound isEqualTo "" && {_bunkerClass isEqualTo ""}}}) exitWith {
	["missing fortification or generator classes"] call _fnc_abort;
};

// 2. STRICT SPACE VERIFICATION (must pass completely BEFORE any object is spawned!)
private _blockTypes = ["BUILDING", "HOUSE", "WALL", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL", "FORTRESS", "BUNKER", "RUIN", "ROCK", "ROCKS", "FENCE"];
private _genBlockTypes = _blockTypes + ["TREE", "SMALL TREE"];
private _preDelVecs = +(missionNamespace getVariable ["d_delvecsmt", []]);

private _fnc_isSpotFree = {
	params ["_pos", "_rad", "_types", "_minSlope"];
	if (surfaceIsWater _pos || {isOnRoad _pos}) exitWith {false};
	if (((surfaceNormal _pos) # 2) < _minSlope) exitWith {false};
	if ((nearestTerrainObjects [_pos, _types, _rad, false, true]) isNotEqualTo []) exitWith {false};
	// Never overlap any previously spawned MT structures (barracks + walls, Mobile HQ, guard compositions, secondary MT target)
	if ((missionNamespace getVariable ["d_mt_used_zones", []]) findIf {(_pos distance2D (_x # 0)) < ((_x # 1) + _rad)} != -1) exitWith {false};
	if ((missionNamespace getVariable ["d_mt_barracks_obj_ar", []]) findIf {!isNull _x && {_pos distance2D _x < (16 + _rad)}} != -1) exitWith {false};
	private _mhqObj = missionNamespace getVariable ["d_mt_mobile_hq_obj", objNull];
	if (!isNull _mhqObj && {_pos distance2D _mhqObj < (18 + _rad)}) exitWith {false};
	if (_preDelVecs findIf {!isNull _x && {!(_x in _ignoreObjs) && {_pos distance2D _x < (6 + _rad)}}} != -1) exitWith {false};
	private _nearObjs = (nearestObjects [_pos, ["House", "Building", "LandVehicle", "Static", "Wall"], _rad]) - _ignoreObjs;
	_nearObjs isEqualTo []
};

private _ringRad = [10.0, 15.5] select _dobigtower;
private _seedAng = random 360;
private _bestAng = -1;
private _bestScore = -1;
private _bestSlots = [];

// Test 4 angular rotations to find an unobstructed layout for bunkers & sandbags
for "_r" from 0 to 3 do {
	private _tryBase = _seedAng + (_r * 11.25);
	private _mainClear = 0;
	private _midClear = 0;
	private _slots = [];

	for "_i" from 0 to 7 do {
		private _ang = _tryBase + (_i * 45);
		private _isMain = (_i % 2) == 0;
		private _rad = [_ringRad - 0.8, _ringRad] select _isMain;
		private _cpos = _towerPos getPos [_rad, _ang];
		private _wingOff = [2.65, [2.7, 3.4] select (_bunkerClass isNotEqualTo "")] select _isMain;
		private _wingBack = [-0.65, -0.5] select _isMain;
		private _leftPos = (_cpos getPos [_wingOff, _ang - 90]) getPos [_wingBack, _ang];
		private _rightPos = (_cpos getPos [_wingOff, _ang + 90]) getPos [_wingBack, _ang];

		private _okCenter = [_cpos, 4.8, _blockTypes, 0.84] call _fnc_isSpotFree;
		private _okLeft = _okCenter && {[_leftPos, 2.8, _blockTypes, 0.80] call _fnc_isSpotFree};
		private _okRight = _okLeft && {[_rightPos, 2.8, _blockTypes, 0.80] call _fnc_isSpotFree};

		if (_okRight) then {
			if (_isMain) then {_mainClear = _mainClear + 1} else {_midClear = _midClear + 1};
			_slots pushBack [_i, _ang, _isMain, _rad, _cpos, _leftPos, _rightPos];
		};
	};

	// Require at least 3 of 4 main bunkers AND at least 3 of 4 wide sandbag emplacements completely clear
	if (_mainClear >= 3 && {_midClear >= 3}) then {
		private _score = (_mainClear * 2) + _midClear;
		if (_score > _bestScore) then {
			_bestScore = _score;
			_bestAng = _tryBase;
			_bestSlots = _slots;
		};
		if (_mainClear == 4 && {_midClear == 4}) exitWith {};
	};
};

if (_bestAng == -1) exitWith {
	["insufficient clear space around tower for bunkers and sandbag emplacements"] call _fnc_abort;
};

// Verify clear, flat, unobstructed ground for the sheltered Generator Bunker (outside the sandbag ring)
private _minGenDist = [17.5, 22.5] select _dobigtower;
private _genPos = [];
for "_t" from 1 to 28 do {
	private _cand = _towerPos getPos [_minGenDist + random 12, random 360];
	if ([_cand, 6.5, _genBlockTypes, 0.85] call _fnc_isSpotFree) then {
		// Ensure all 4 sides of the generator bunker (3.5 m) are dry, off-road and flat
		private _sidesOk = true;
		{
			private _sp = _cand getPos [3.5, _x];
			if (surfaceIsWater _sp || {isOnRoad _sp || {((surfaceNormal _sp) # 2) < 0.82}}) exitWith {
				_sidesOk = false;
			};
		} forEach [0, 90, 180, 270];

		if (_sidesOk && {_cand distance2D _towerPos >= _minGenDist && {_cand distance2D _towerPos <= (_minGenDist + 14)}}) exitWith {
			_genPos = _cand;
		};
	};
};

if (_genPos isEqualTo []) exitWith {
	["insufficient clear space for sheltered generator bunker"] call _fnc_abort;
};

if (isNil "d_mt_used_zones") then {d_mt_used_zones = []};
d_mt_used_zones pushBack [_genPos, 14];

// 3. SPACE VERIFIED — spawn fortified perimeter & sheltered generator bunker
private _topZ = (((boundingBoxReal _tower) # 1 # 2) * 0.88) max 10;
private _towerTopASL = (getPosASL _tower) vectorAdd [0, 0, _topZ];
d_mt_tower_top_pos = _towerTopASL;
publicVariable "d_mt_tower_top_pos";
d_mt_tower_alarm = false;
d_mt_tower_gen = objNull;

private _fnc_placeStatic = {
	params ["_cls", "_pos", "_dir", ["_zOff", 0]];
	if (_cls isEqualTo "" || {surfaceIsWater _pos}) exitWith {objNull};
	private _obj = createVehicle [_cls, _pos, [], 0, "CAN_COLLIDE"];
	_obj setDir _dir;
	_obj setPosATL [_pos # 0, _pos # 1, _zOff];
	_obj setVectorUp (surfaceNormal _pos);
	_obj enableSimulationGlobal false;
	d_mtmissionobjs pushBack _obj;
	_obj
};

private _fnc_spawnBunkerMG = {
	params ["_pos", "_dir"];
	if (_highMgList isEqualTo []) exitWith {objNull};
	private _mgClass = selectRandom _highMgList;
	private _gun = createVehicle [_mgClass, [0, 0, 1000], [], 0, "CAN_COLLIDE"];
	_gun setDir _dir;
	_gun setPosATL [_pos # 0, _pos # 1, 0];
	_gun setVectorUp (surfaceNormal _pos);
	_gun enableWeaponDisassembly false;
	d_delvecsmt pushBack _gun;

	private _grp = [d_side_enemy] call d_fnc_creategroup;
	private _unitlist = ["allmen", d_enemy_side_short] call d_fnc_getunitlistm;
	private _gunnerType = if (_unitlist isNotEqualTo []) then {
		selectRandom _unitlist
	} else {
		getText (configFile >> "CfgVehicles" >> _mgClass >> "crew")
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

{
	_x params ["_i", "_ang", "_isMain", "_rad", "_cpos", "_leftPos", "_rightPos"];

	if (_isMain) then {
		// Covered sandbag bunker facing outward (doorway toward tower) + flanking long sandbag wings + manned high MG
		private _mainObj = if (_bunkerClass isNotEqualTo "") then {
			[_bunkerClass, _cpos, _ang + 180, -0.08] call _fnc_placeStatic
		} else {
			[_bagRound, _cpos, _ang + 180] call _fnc_placeStatic
		};
		if (!isNull _mainObj) then {
			if (_bagLong isNotEqualTo "") then {
				[_bagLong, _leftPos, _ang + 162] call _fnc_placeStatic;
				[_bagLong, _rightPos, _ang + 198] call _fnc_placeStatic;
			};
			if (_bunkerClass isNotEqualTo "" && {_highMgList isNotEqualTo []}) then {
				[_cpos, _ang] call _fnc_spawnBunkerMG;
			};
		};
	} else {
		// Wide 3-part curved sandbag fighting position (center round + 2 angled long wings)
		private _centerBag = [_bagRound, _cpos, _ang + 180] call _fnc_placeStatic;
		if (!isNull _centerBag && {_bagLong isNotEqualTo ""}) then {
			[_bagLong, _leftPos, _ang + 155] call _fnc_placeStatic;
			[_bagLong, _rightPos, _ang + 205] call _fnc_placeStatic;
		};
		// Optional razorwire outer apron in front of two opposing emplacements (only if clear & off-road)
		if (_wireClass isNotEqualTo "" && {_i in [1, 5]}) then {
			private _wpos = _towerPos getPos [_rad + 3.2, _ang];
			if ([_wpos, 2.5, _blockTypes, 0.80] call _fnc_isSpotFree) then {
				[_wireClass, _wpos, _ang] call _fnc_placeStatic;
			};
		};
	};
} forEach _bestSlots;

// Build covered sandbag bunker + camo net shelter around the generator (open entrance faces tower)
private _dirToTower = _genPos getDir _towerPos;
private _dirOut = _dirToTower + 180;

private _genBunker = if (_bunkerClass isNotEqualTo "") then {
	[_bunkerClass, _genPos, _dirToTower, -0.08] call _fnc_placeStatic
} else {
	objNull
};

if (!isNull _genBunker) then {
	if (_bagLong isNotEqualTo "") then {
		[_bagLong, _genPos getPos [3.2, _dirToTower - 90], _dirToTower - 80] call _fnc_placeStatic;
		[_bagLong, _genPos getPos [3.2, _dirToTower + 90], _dirToTower + 80] call _fnc_placeStatic;
	};
	if (_bagRound isNotEqualTo "") then {
		[_bagRound, _genPos getPos [3.1, _dirOut], _dirToTower] call _fnc_placeStatic;
	};
} else {
	if (_bagLong isNotEqualTo "") then {
		[_bagLong, _genPos getPos [2.2, _dirOut], _dirToTower] call _fnc_placeStatic;
		[_bagLong, _genPos getPos [2.2, _dirToTower - 90], _dirToTower - 90] call _fnc_placeStatic;
		[_bagLong, _genPos getPos [2.2, _dirToTower + 90], _dirToTower + 90] call _fnc_placeStatic;
	};
	if (_bagShort isNotEqualTo "") then {
		[_bagShort, (_genPos getPos [1.9, _dirToTower]) getPos [1.4, _dirToTower - 90], _dirOut] call _fnc_placeStatic;
	};
};

if (_camoClass isNotEqualTo "") then {
	[_camoClass, _genPos, _dirOut] call _fnc_placeStatic;
};

if (_fuelPropClass isNotEqualTo "") then {
	private _fpos = (_genPos getPos [0.3, _dirOut]) getPos [0.95, _dirToTower + 90];
	[_fuelPropClass, _fpos, random 360] call _fnc_placeStatic;
};

private _innerGenPos = _genPos getPos [0.25, _dirOut];
private _gen = createVehicle [_genClass, _innerGenPos, [], 0, "CAN_COLLIDE"];
_gen setDir _dirToTower;
_gen setPosATL [_innerGenPos # 0, _innerGenPos # 1, 0];
_gen setVectorUp (surfaceNormal _innerGenPos);
_gen addEventHandler ["Killed", {
	params ["_unit", "_killer"];
	[_unit, _killer] call d_fnc_radiotowergenoff;
}];
d_mtmissionobjs pushBack _gen;
d_mt_tower_gen = _gen;

publicVariable "d_mt_tower_gen";
d_mt_tower_power = true;
publicVariable "d_mt_tower_power";
d_mt_tower_defense_active = true;
publicVariable "d_mt_tower_defense_active";

// 4. Inform living, conscious players that Radio Tower Defense is active & generator can be disabled, then monitor escalation
[_tower, _towerPos, _trg_center, _mtradius] spawn {
	scriptName "spawn_radiotower_defense";
	params ["_tower", "_towerPos", "_trg_center", "_mtradius"];

	sleep 4;

	// Inform living, conscious players once the Main Target intro messages have settled
	if (!isNull _tower && {alive _tower && {!(missionNamespace getVariable ["d_mt_radio_down", true]) && {missionNamespace getVariable ["d_mt_tower_power", false]}}}) then {
		private _livingPl = (allPlayers - entities "HeadlessClient_F") select {
			alive _x
			&& {!(_x isKindOf "VirtualMan_F")
			&& {!(_x getVariable ["xr_pluncon", false])
			&& {!(_x getVariable ["ace_isunconscious", false])}}}
		};
		if (_livingPl isNotEqualTo []) then {
			["defense_active", _towerPos] remoteExecCall ["d_fnc_radiotowerfx_event", _livingPl];
		};
	};

	sleep 2;

	while {
		!isNull _tower
		&& {alive _tower
		&& {!(missionNamespace getVariable ["d_mt_radio_down", true])
		&& {missionNamespace getVariable ["d_mt_tower_power", false]
		&& {!d_mt_tower_alarm}}}}
	} do {
		private _triggered = (damage _tower > 0.02) || {(_tower getVariable ["d_damt", 0]) > 0};

		if (!_triggered) then {
			_triggered = (allPlayers - entities "HeadlessClient_F") findIf {
				alive _x
				&& {!(_x isKindOf "VirtualMan_F")
				&& {!(_x getVariable ["xr_pluncon", false])
				&& {!(_x getVariable ["ace_isunconscious", false])
				&& {_x distance2D _towerPos <= 32
				&& {((getPosATL _x) # 2) < 45}}}}}
			} != -1;
		};

		if (_triggered) exitWith {
			if !(missionNamespace getVariable ["d_mt_tower_power", false]) exitWith {};
			d_mt_tower_alarm = true;

			// Launch red emergency signal flare above the tower
			if (isClass (configFile >> "CfgAmmo" >> "F_40mm_Red")) then {
				private _flarePos = (getPosATL _tower) vectorAdd [0, 0, (((boundingBoxReal _tower) # 1 # 2) max 10) + 18];
				private _flare = createVehicle ["F_40mm_Red", _flarePos, [], 0, "CAN_COLLIDE"];
				_flare setVelocity [random 4 - 2, random 4 - 2, 22];
			};

			// Notify living, conscious players near the Main Target + play 3D alarm sound
			private _mtPlayers = (allPlayers - entities "HeadlessClient_F") select {
				alive _x
				&& {!(_x isKindOf "VirtualMan_F")
				&& {!(_x getVariable ["xr_pluncon", false])
				&& {!(_x getVariable ["ace_isunconscious", false])
				&& {_x distance2D _trg_center <= (_mtradius + 450)}}}}
			};
			if (_mtPlayers isNotEqualTo []) then {
				["alarm", getPosASL _tower] remoteExecCall ["d_fnc_radiotowerfx_event", _mtPlayers];
			};

			// Pull up to 3 nearby enemy infantry patrols (within 250 m) to defend the tower
			private _pulled = 0;
			{
				if (_pulled >= 3) exitWith {};
				if (side _x == d_side_enemy) then {
					private _ldr = leader _x;
					if (
						!isNull _ldr
						&& {alive _ldr
						&& {isNull objectParent _ldr
						&& {_ldr checkAIFeature "PATH"
						&& {_ldr distance2D _towerPos > 25
						&& {_ldr distance2D _towerPos <= 250}}}}}
					) then {
						for "_w" from (count waypoints _x - 1) to 0 step -1 do {
							deleteWaypoint [_x, _w];
						};
						private _wp = _x addWaypoint [_towerPos, 18];
						_wp setWaypointType "SAD";
						_wp setWaypointBehaviour "COMBAT";
						_wp setWaypointSpeed "FULL";
						_x setCombatMode "RED";
						_pulled = _pulled + 1;
					};
				};
			} forEach allGroups;
		};

		sleep 2.5;
	};
};
