//#define __DEBUG__
//#define __GROUPDEBUG__
#include "..\x_setup.sqf"

params ["_trg_center", "_radius"];

private _civModuleSetVars = {
	_this setVariable ["#capacity", 5];
	_this setVariable ["#usebuilding", true];
	_this setVariable ["#terminal", false];
};

if (isNil "d_cur_tgt_civ_modules_presencesafespot") then { d_cur_tgt_civ_modules_presencesafespot = []; };
if (isNil "d_cur_tgt_civ_modules_presenceunit") then { d_cur_tgt_civ_modules_presenceunit = []; };
if (isNil "d_cur_tgt_civ_units") then { d_cur_tgt_civ_units = []; };
if (isNil "d_cur_tgt_civ_modules_presence") then { d_cur_tgt_civ_modules_presence = []; };

d_civArray_current =+ call {
	switch (d_civ_type) do {
		case 1: { d_africanCivs };
		case 2: { d_asianCivs };
		case 3: { d_euroCivs };
		case 4: { d_civ_faction_tanoa };
		case 5: { d_civ_faction_cup_chernarus };
		case 6: { d_civ_faction_cfp_chernarus_winter };
		case 7: { d_civ_faction_cfp_afghanistan };
		case 8: { d_civ_faction_cfp_african_christian };
		case 9: { d_civ_faction_cfp_african_islamic };
		case 10: { d_civ_faction_cfp_asian };
		case 11: { d_civ_faction_cfp_malden };
		case 12: { d_civ_faction_cfp_middle_east };
		case 13: { d_cupCivsTakistan };
		case 14: { d_asianCivsCUP };
		case 15: { d_asianCivsCFP };
		default { d_civArray };
	};
};

if (d_enable_women_civs == 1) then {
	d_civArray_current = d_civArray_current + d_civ_women_common;
#ifdef __CUP_TAKISTAN__
	d_civArray_current = d_civArray_current + d_civ_women_takistan;
#endif
};

private _civ_units_count_max = 500;

private _safe_building_strings = [
	"church", "chapel", "mosque", "cathedral", "hospital", "medical",
	"school", "land_offices", "land_house", "land_i_house", "land_i_shop",
	"land_i_stone", "cage", "jail"
];

private _blacklist_building_strings = [
	"slum_", "shed_", "d_house_small", "d_house_big", "u_house_small",
	"u_house_big", "u_shop", "i_stone_housebig", "factory", "fuel",
	"reservoir", "warehouse", "pier", "land_scf", "land_sm", "crater",
	"camp", "tower"
];

// Cache civ blacklist as HashMap for O(1) lookups
if (isNil "d_civ_bldg_bl_hm") then {
	d_civ_bldg_bl_hm = createHashMap;
	{ d_civ_bldg_bl_hm set [_x, true]; } forEach d_object_spawn_blacklist_civs;
};

private _buildings_unfiltered = [_trg_center, _radius, d_side_enemy] call d_fnc_getbuildings;

// Single-pass filter separating safe buildings and regular buildings (native find instead of BIS_fnc_inString)
private _safe_buildings = [];
private _other_buildings = [];
private _safespot_candidates = [];

{
	private _mdl = (getModelInfo _x) # 0;
	if !(_mdl in d_civ_bldg_bl_hm) then {
		private _mdlLow = toLowerANSI _mdl;
		private _isSafe = _safe_building_strings findIf { _mdlLow find _x > -1 } != -1;
		if (_isSafe) then {
			_safespot_candidates pushBack _x;
		};
		if (_blacklist_building_strings findIf { _mdlLow find _x > -1 } == -1) then {
			if (_isSafe) then {
				_safe_buildings pushBack _x;
			} else {
				_other_buildings pushBack _x;
			};
		};
	};
} forEach _buildings_unfiltered;

_safe_buildings = _safe_buildings call BIS_fnc_arrayShuffle;
_other_buildings = _other_buildings call BIS_fnc_arrayShuffle;
private _buildings = _safe_buildings + _other_buildings;

diag_log [format ["total possible buildings to spawn civs: %1", count _buildings]];

private _civ_grp_count = d_civ_groupcount;
if (d_civ_groupcount < 0) then {
	private _civ_spawn_factor = [0.05, 0.10, 0.20, 0.30, 0.50] select (((abs d_civ_groupcount) - 1) min 4);
	private _bldg_count = count _buildings_unfiltered;
	private _civ_grp_count_max = floor (_civ_spawn_factor * 100);
	_civ_units_count_max = floor (_civ_grp_count_max * 3.5);
	_civ_grp_count = floor (_bldg_count * _civ_spawn_factor) min _civ_grp_count_max;
	diag_log [format ["civilian bldg_count: %1, civ_grp_count: %2, civ_units_max: %3", _bldg_count, _civ_grp_count, _civ_units_count_max]];
};
diag_log [format ["civilian civ_grp_count: %1", _civ_grp_count]];

// Create a cluster of static civilian agents inside a chosen building
private _placeCivilianCluster = {
	if (_buildings isEqualTo [] || {count d_cur_tgt_civ_units >= _civ_units_count_max}) exitWith {};

	// Pop next prioritized building (safe buildings are already at the front)
	private _bldg = _buildings deleteAt 0;
	if ([_bldg] call d_fnc_ismissionobjective) exitWith {};

	private _nearBldgs = [_bldg, 30] call d_fnc_getbldgswithpositions;
	if (_nearBldgs findIf { [_x] call d_fnc_ismissionobjective } != -1) exitWith {};

	private _posArray = _bldg buildingPos -1;
	private _unit_count = selectRandom [3, 4, 5];
	if (count _posArray > 5 && {random 5 < 1}) then {
		_unit_count = selectRandom [8, 9, 10];
	};
	private _remaining = (_civ_units_count_max - count d_cur_tgt_civ_units) max 0;
	_unit_count = _unit_count min _remaining;
	if (_unit_count <= 0) exitWith {};

	private _units_civ_cluster = [];
	for "_i" from 1 to _unit_count do {
		private _civAgent = createAgent [selectRandomWeighted d_civArray_current, [0, 0, 0], [], 0, "NONE"];
		if (random 2 <= 1) then {
			_civAgent setUnitPos "MIDDLE";
		};
		_civAgent disableAI "FSM";
		_civAgent setBehaviour "CARELESS";
		_civAgent addEventHandler ["FiredNear", {
			params ["_unit", "_firer", "_distance"];
			if (_distance < 30) then {
				private _last_dangerclose_ts = (agent teamMember _unit) getVariable ["civ_last_dangerclose", 0];
				if (_distance < 10 && {_distance > 3}) then {
					_unit setUnitPos "DOWN";
				};
				if (_distance < 3 && {(time - _last_dangerclose_ts) > 1.5}) then {
					_unit setVariable ["civ_last_dangerclose", time];
					_unit forceSpeed -1;
					private _uPos = getPos _unit;
					private _fPos = getPos _firer;
					_unit moveTo [(_uPos # 0) - 1.5 * ((_fPos # 0) - (_uPos # 0)), (_uPos # 1) - 1.5 * ((_fPos # 1) - (_uPos # 1))];
				};
				_unit setVariable ["civ_last_firednear_or_threatened", time];
			};
		}];
		if (d_ai_persistent_corpses == 0) then {
			removeFromRemainsCollector [_civAgent];
		};
		_civAgent addEventHandler ["Killed", {
			private _uPos = getPos (_this # 0);
			if (d_mtmissionobjs findIf { (_x distance2D _uPos) < 25 } != -1) then {
				d_kb_logic1 kbTell [
					d_kb_logic2,
					d_kb_topic_side,
					"PenaltyKilledCivilianNoTextFreeToEngage",
					d_kbtel_chan
				];
			} else {
				call d_fnc_civmodulekilleh;
			};
		}];
		_units_civ_cluster pushBack _civAgent;
	};

	[
		getPos _bldg,
		_units_civ_cluster,
		199,
		false,
		false,
		false,
		false,
		0,
		true,
		false,
		false,
		99,
		_bldg
	] call d_fnc_Zen_OccupyHouse;

	private _validCount = 0;
	{
		private _posX = getPos _x;
		if ((_posX # 0) < 75 && {(_posX # 1) < 75}) then {
			deleteVehicle _x;
		} else {
			d_cur_tgt_civ_units pushBack _x;
			if ((toLowerANSI (typeOf _x)) find "woman" == -1) then {
				[_x, selectRandom d_civ_faces] remoteExecCall ["setIdentity", 0, _x];
			};
			if (d_with_dynsim == 0) then {
				_x enableDynamicSimulation true;
			};
			_validCount = _validCount + 1;
		};
	} forEach _units_civ_cluster;
};

private _civ_clusters_created = 0;
private _maxAttempts = (count _buildings) min 120;
for "_i" from 1 to _maxAttempts do {
	if (_buildings isEqualTo [] || {_civ_clusters_created >= _civ_grp_count || {count d_cur_tgt_civ_units >= _civ_units_count_max}}) exitWith {};
	private _civ_count_before = count d_cur_tgt_civ_units;
	call _placeCivilianCluster;
	if (count d_cur_tgt_civ_units > _civ_count_before) then {
		_civ_clusters_created = _civ_clusters_created + 1;
		sleep 0.08;
	};
};

diag_log [format ["total number of civ clusters created: %1, total static civs: %2", _civ_clusters_created, count d_cur_tgt_civ_units]];

// Create civilian presence module for walking civilians (strictly capped at 5 safe spots)
private _grp_civmodule = createGroup [civilian, true];

{
	if (count d_cur_tgt_civ_modules_presencesafespot >= 5) exitWith {};
	private _msmatch = _grp_civmodule createUnit ["ModuleCivilianPresenceSafeSpot_F", position _x, [], 0, "NONE"];
	_msmatch call _civModuleSetVars;
	d_cur_tgt_civ_modules_presencesafespot pushBack _msmatch;
} forEach (_safespot_candidates call BIS_fnc_arrayShuffle);

if (count d_cur_tgt_civ_modules_presencesafespot < 5) then {
	{
		if (count d_cur_tgt_civ_modules_presencesafespot >= 5) exitWith {};
		if !([_x] call d_fnc_ismissionobjective) then {
			private _ms = _grp_civmodule createUnit ["ModuleCivilianPresenceSafeSpot_F", position _x, [], 0, "NONE"];
			_ms call _civModuleSetVars;
			d_cur_tgt_civ_modules_presencesafespot pushBack _ms;
		};
	} forEach _buildings;
};

if (d_cur_tgt_civ_modules_presencesafespot isNotEqualTo [] && {d_civ_unitcount > 0}) then {
	private _mu1_pos = position (selectRandom d_cur_tgt_civ_modules_presencesafespot);
	private _mu1 = _grp_civmodule createUnit ["ModuleCivilianPresenceUnit_F", _mu1_pos, [], 0, "NONE"];
	d_cur_tgt_civ_modules_presenceunit pushBack _mu1;

	private _m = _grp_civmodule createUnit ["ModuleCivilianPresence_F", [0, 0, 0], [], 0, "NONE"];
	d_cur_tgt_civ_modules_presence pushBack _m;
	_m setVariable ["#area", [_trg_center, 1000, 1000, 0, true, -1]];
	_m setVariable ["#useagents", true];
	_m setVariable ["#usepanicmode", false];
	_m setVariable ["#unitcount", d_civ_unitcount];
	_m setVariable ["#onCreated", {
		d_cur_tgt_civ_units pushBack _this;
		if (d_ai_persistent_corpses == 0) then {
			removeFromRemainsCollector [_this];
		};
		_this addEventHandler ["Killed", {
			call d_fnc_civmodulekilleh;
		}];
		_this setVariable ["civ_is_walking", true];
		_this addEventHandler ["FiredNear", {
			params ["_unit", "", "_distance"];
			if (_distance < 35) then {
				_unit setVariable ["civ_last_firednear_or_threatened", time];
				_unit forceSpeed 0;
				if (_distance < 15) then {
					_unit setUnitPos "DOWN";
				};
			};
		}];
		[_this, selectRandomWeighted d_civArray_current] remoteExecCall ["setIdentity", 0, _this];
		_this setUnitLoadout (selectRandomWeighted d_civArray_current);
	}];
};
