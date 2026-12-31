// by Xeno (refined 11x11 circular grid with intensity shading and single trigger-free scanner)
//#define __DEBUG__
#include "..\x_setup.sqf"

__TRACE("Start")

d_cmakemtgmarker_sqf_running = true;

if (isNil "d_cur_tgt_pos" || {d_cur_tgt_pos isEqualTo []}) exitWith {
	diag_log "Attention!!!!! cmakemtgmarker d_cur_tgt_pos is empty!!!!!!";
	d_cmakemtgmarker_sqf_running = nil;
};

if (isNil "d_mttarget_radius_patrol" || {d_mttarget_radius_patrol isEqualTo []}) exitWith {
	diag_log "Attention!!!!! cmakemtgmarker d_mttarget_radius_patrol is empty!!!!!!";
	d_cmakemtgmarker_sqf_running = nil;
};

// Clean up any previous MT grid scanner and markers cleanly
if (!isNil "d_mt_grid_handle" && {!scriptDone d_mt_grid_handle}) then {
	terminate d_mt_grid_handle;
};
d_mt_grid_handle = scriptNull;

if (!isNil "d_mt_grid_markers") then {
	{deleteMarkerLocal _x} forEach d_mt_grid_markers;
};
d_mt_grid_markers = [];

if (!isNil "d_mt_marker_triggers") then {
	{
		private _mname = _x getVariable "d_trigmarker";
		if (!isNil "_mname") then {deleteMarkerLocal _mname};
		deleteVehicle _x;
	} forEach d_mt_marker_triggers;
};
d_mt_marker_triggers = [];

__TRACE_1("","d_cur_tgt_pos")

private _tgtPos = +d_cur_tgt_pos;
private _rad = d_mttarget_radius_patrol;
private _gridN = 11;
private _halfN = 5;
private _tileSize = (_rad * 2) / _gridN;
private _tileHalf = _tileSize * 0.5;
private _x0 = (_tgtPos # 0) - _rad;
private _y0 = (_tgtPos # 1) - _rad;

// Flat 11x11 lookup table (121 slots): active circular cells hold [markerName, baseAlpha, lastState], corners hold []
private _cells = [];
_cells resize (_gridN * _gridN);
private _activeIdxs = [];
private _marCounter = 0;

for "_r" from 0 to (_gridN - 1) do {
	private _dr = _r - _halfN;
	private _cy = _y0 + ((_r + 0.5) * _tileSize);
	for "_c" from 0 to (_gridN - 1) do {
		private _dc = _c - _halfN;
		private _distCells = sqrt ((_dc * _dc) + (_dr * _dr));
		private _idx = (_r * _gridN) + _c;
		if (_distCells <= 5.45) then {
			private _cx = _x0 + ((_c + 0.5) * _tileSize);
			private _normDist = (_distCells / 5.5) min 1;
			private _baseAlpha = (d_e_marker_color_alpha - (0.30 * _normDist)) max 0.45;
			private _marName = format ["d_dommtmxe_%1", _marCounter];
			if (markerPos _marName isNotEqualTo [0, 0, 0]) then {
				deleteMarkerLocal _marName;
			};
			[_marName, [_cx, _cy], "RECTANGLE", "ColorGreen", [_tileHalf, _tileHalf], "", 0, "", "Solid", _baseAlpha * 0.85] call d_fnc_CreateMarkerLocal;
			d_mt_grid_markers pushBack _marName;
			_cells set [_idx, [_marName, _baseAlpha, 0]];
			_activeIdxs pushBack _idx;
			_marCounter = _marCounter + 1;
		} else {
			_cells set [_idx, []];
		};
	};
};

// Crisp round outer boundary ring around the Main Target area
private _ringName = "d_dommtmxe_ring";
if (markerPos _ringName isNotEqualTo [0, 0, 0]) then {
	deleteMarkerLocal _ringName;
};
[_ringName, _tgtPos, "ELLIPSE", "ColorGreen", [_rad, _rad], "", 0, "", "Border", 0.72] call d_fnc_CreateMarkerLocal;
d_mt_grid_markers pushBack _ringName;

// Single lightweight trigger-free scanner loop (updates only changed cells every 1.5s)
d_mt_grid_handle = [_tgtPos, _x0, _y0, _tileSize, _gridN, _cells, _activeIdxs, _ringName, d_current_target_index] spawn {
	scriptName "spawn_mt_grid_scanner";
	params ["_tgtPos", "_x0", "_y0", "_tileSize", "_gridN", "_cells", "_activeIdxs", "_ringName", "_tgtIdx"];

	private _totalSlots = _gridN * _gridN;
	private _ringHasEnemy = false;

	// Guard against rare MP packet reordering where d_target_clear=false arrives moments after createnexttargetclient
	private _syncEnd = time + 5;
	waitUntil {sleep 0.2; !(missionNamespace getVariable ["d_target_clear", false]) || {d_current_target_index != _tgtIdx} || {time > _syncEnd}};

	while {d_current_target_index == _tgtIdx && {!(missionNamespace getVariable ["d_target_clear", false])}} do {
		private _counts = [];
		_counts resize [_totalSlots, 0];

		{
			if (alive _x && {!isPlayer _x && {side (group _x) == d_side_enemy && {!captive _x}}}) then {
				private _v = objectParent _x;
				if (isNull _v || {!(_v isKindOf "Air") || {((getPosATLVisual _v) # 2) < 15}}) then {
					private _p = getPosATLVisual _x;
					private _c = floor (((_p # 0) - _x0) / _tileSize);
					if (_c >= 0 && {_c < _gridN}) then {
						private _r = floor (((_p # 1) - _y0) / _tileSize);
						if (_r >= 0 && {_r < _gridN}) then {
							private _idx = (_r * _gridN) + _c;
							_counts set [_idx, (_counts # _idx) + 1];
						};
					};
				};
			};
		} forEach allUnits;

		private _anyEnemy = false;
		{
			private _cell = _cells # _x;
			private _cnt = _counts # _x;
			private _newState = if (_cnt >= 3) then {
				2
			} else {
				if (_cnt > 0) then {1} else {0}
			};
			if (_newState > 0) then {_anyEnemy = true};

			if (_newState != (_cell # 2)) then {
				_cell set [2, _newState];
				private _mName = _cell # 0;
				private _bAlpha = _cell # 1;
				switch (_newState) do {
					case 2: {
						_mName setMarkerColorLocal "ColorRed";
						_mName setMarkerAlphaLocal ((_bAlpha * 1.15) min 1.0);
					};
					case 1: {
						_mName setMarkerColorLocal "ColorOrange";
						_mName setMarkerAlphaLocal ((_bAlpha * 1.02) min 0.92);
					};
					default {
						_mName setMarkerColorLocal "ColorGreen";
						_mName setMarkerAlphaLocal (_bAlpha * 0.85);
					};
				};
			};
		} forEach _activeIdxs;

		if (_anyEnemy isNotEqualTo _ringHasEnemy) then {
			_ringHasEnemy = _anyEnemy;
			_ringName setMarkerColorLocal (["ColorGreen", "ColorRed"] select _anyEnemy);
		};

		sleep 1.5;
	};
};

d_cmakemtgmarker_sqf_running = nil;
