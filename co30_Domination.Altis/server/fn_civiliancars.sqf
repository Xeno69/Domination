//#define __DEBUG__
#include "..\x_setup.sqf"

//create civilian vehicles (optimized)
//adapted from script by h8ermaker https://www.youtube.com/watch?v=pE47H8lG8uc

private _make_veh = {
	params ["_pos", "_veh_type", "_direction", "_roadBeg", "_roadEnd", "_roadLen"];
	private _veh = _veh_type createVehicle _pos;
	// distance of vehicle center from road centerline
	_roadBeg params ["_x1", "_y1"];
	_roadEnd params ["_x2", "_y2"];
	(getPos _veh) params ["_x0", "_y0"];
	private _distanceFromCenterLineOfRoad = if (_roadLen > 0) then {
		abs ((_y2 - _y1) * _x0 - (_x2 - _x1) * _y0 + (_x2 * _y1) - (_y2 * _x1)) / _roadLen
	} else { 0 };

	if (_distanceFromCenterLineOfRoad < 0.75 || {_distanceFromCenterLineOfRoad > 5 || {count (_veh nearRoads 15) > 2}}) exitWith {
		deleteVehicle _veh;
	};

	d_cur_tgt_civ_vehicles pushBack _veh;
	clearItemCargoGlobal _veh;
	clearMagazineCargoGlobal _veh;
	clearWeaponCargoGlobal _veh;
	clearBackpackCargoGlobal _veh;
	if (d_enable_civ_vehs_locked == 1) then {
		_veh lockInventory true;
		_veh lockCargo true;
		_veh lock true;
		_veh setVehicleLock "LOCKED";
	};
	_veh allowDamage false;
	if (_direction isNotEqualTo []) then {
		_veh setDir _direction;
	};
	// prevent unrealistic car explosions and enhance glass shattering
	_veh addEventHandler ["HandleDamage", {
		params ["_unit", "_selection", "_damage", "_source", "_projectile", "_hitIndex", "_instigator", "_hitPoint", "_directHit", "_context"];
		private _selLow = toLowerANSI _selection;
		if (_selLow find "glass" > -1 || {_selLow find "sklo" > -1}) then {
			private _ammoConfig = configFile >> "CfgAmmo" >> _projectile;
			private _isExplosive = getNumber (_ammoConfig >> "indirectHitRange") > 0.2 || {!_directHit} || {(toLowerANSI _projectile) find "he" > -1};
			if (_isExplosive && {random 100 > 50}) then {
				99
			} else {
				if (_unit getHit _selection <= 2 && {(_unit getHitIndex _hitIndex) < 1}) then {
					if (_unit getHit _selection > 0.9) then {
						_damage = 0.9;
					} else {
						_damage = (_damage * 3) min 0.9;
					};
				};
			};
		} else {
			if (_damage > 0.89) then {
				_damage = 0.89;
			};
		};
		_damage
	}];
	if (d_enable_civ_vehs_damaged_appearance == 1) then {
		_veh setVariable ["d_damage_this_vehicle", true];
	};
};

if (d_enable_civ_vehs > 0) then {
	private _road_seg_list_raw = _trg_center nearRoads d_enable_civ_vehs_rad;
	private _road_seg_list = [];

	// Single-pass road filter: cheap checks first, single getRoadInfo call per segment
	{
		private _rInfo = getRoadInfo _x;
		if (!(_rInfo # 2) && {!(_rInfo # 8)}) then {
			private _conn = roadsConnectedTo _x;
			if (count _conn == 2) then {
				private _rBeg = _rInfo # 6;
				private _rEnd = _rInfo # 7;
				private _rLen = _rBeg distance2D _rEnd;
				if (_rLen > 5 && {count (_x nearRoads 15) < 2 && {((nearestBuilding _x) distance2D _x) > 10}}) then {
					_road_seg_list pushBack [_x, _conn # 0, _rInfo # 1, _rBeg, _rEnd, _rLen];
				};
			};
		};
	} forEach _road_seg_list_raw;

	_road_seg_list = _road_seg_list call BIS_fnc_arrayShuffle;

	private _max_car_count = 499;
	private _expected_car_spawn_count = (round ((count _road_seg_list) * d_enable_civ_vehs / 100) * 2.5) min _max_car_count;
	diag_log [format ["creating %1 cars (calculated max cars is %2, road segment count is %3 out of a raw road count of %4)", _expected_car_spawn_count, _max_car_count, count _road_seg_list, count _road_seg_list_raw]];

	private _spawned_count = 0;
	private _tries = 0;
	private _roadIdx = 0;
	private _roadTotal = count _road_seg_list;

	while {_tries < 999 && {_spawned_count < _expected_car_spawn_count && {_roadIdx < _roadTotal}}} do {
		_tries = _tries + 1;
		(_road_seg_list # _roadIdx) params ["_current_road", "_connected_road", "_road_seg_width", "_roadBeg", "_roadEnd", "_road_seg_length"];
		_roadIdx = _roadIdx + 1;

		if (!isNull _current_road) then {
			private _veh_type = selectRandomWeighted d_civ_vehicles_weighted;
			private _direction = (_current_road getDir _connected_road) + random [-7, 0, 7];

			private _pos_flat_empty = [];
			private _tmp_pos = getPosASL _current_road;
			for "_att" from 1 to 12 do {
				if (_tmp_pos findEmptyPosition [1.25, 2.5, _veh_type] isNotEqualTo []) exitWith {
					_pos_flat_empty = _tmp_pos;
				};
				_tmp_pos = _tmp_pos getPos [random 3, random 360];
				_tmp_pos set [2, getTerrainHeightASL _tmp_pos];
			};

			if (_pos_flat_empty isNotEqualTo []) then {
				private _num_cars_in_road_segment = (floor ((_road_seg_length * 0.75) / 5.25)) min 5;
				if (_num_cars_in_road_segment > 0) then {
					private _distance_between_cars = (_road_seg_length / _num_cars_in_road_segment) + 0.75;
					private _pos_middle_right = [_pos_flat_empty # 0, _pos_flat_empty # 1, (_pos_flat_empty # 2) - (getTerrainHeightASL _pos_flat_empty)] getPos [_road_seg_width * 0.35, _direction + 90];
					private _last_pos = _pos_middle_right getPos [_road_seg_length / 2, _direction - 180];
					for "_i" from 1 to _num_cars_in_road_segment do {
						private _pos_veh = _last_pos getPos [_distance_between_cars, _direction];
						private _dir_slightly_randomized = _direction + random [-7, 0, 7];
						private _pos_veh_slightly_randomized = _pos_veh getPos [random [0, 0.05, 0.1], _dir_slightly_randomized];
						if (random 100 < 80) then {
							_veh_type = selectRandomWeighted d_civ_vehicles_weighted;
							private _civ_veh_count_before = count d_cur_tgt_civ_vehicles;
							[_pos_veh_slightly_randomized, _veh_type, _dir_slightly_randomized, _roadBeg, _roadEnd, _road_seg_length] call _make_veh;
							if (count d_cur_tgt_civ_vehicles > _civ_veh_count_before) then {
								_spawned_count = _spawned_count + 1;
							};
						};
						_last_pos = _pos_veh;
					};
				};
			};
		};
		if (_tries % 4 == 0) then { sleep 0.02; };
	};
	diag_log [format ["spawned %1 civilian cars in total, expected target was %2 cars", _spawned_count, _expected_car_spawn_count]];

	// Finalize parked cars asynchronously so main target spawning continues without stalling for 3s
	d_cur_tgt_civ_vehicles spawn {
		scriptName "spawn_civiliancars_finalize";
		sleep 3;
		{
			if (!isNull _x) then {
				_x allowDamage true;
				if (_x getVariable ["d_damage_this_vehicle", false]) then {
					_x setDamage (random [0.3, 0.55, 0.89]);
				};
				if (d_with_dynsim == 0) then {
					_x enableDynamicSimulation true;
				};
			};
		} forEach _this;
	};
};
