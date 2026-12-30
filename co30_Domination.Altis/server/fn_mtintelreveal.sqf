// Intel reveal for remaining enemy stragglers in the Main Target once all barracks, vehicle MHQ, and camps are cleared
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};
scriptName "spawn_mtintelreveal";

// Clean up any leftover markers from a previous Main Target
if (!isNil "d_mt_intel_markers") then {
	{deleteMarker _x} forEach d_mt_intel_markers;
};
d_mt_intel_markers = [];

private _readySince = -1;
private _revealed = false;
private _unitMarkers = createHashMap;
private _mCounter = 0;

private _fnc_cleanupAll = {
	{deleteMarker _x} forEach d_mt_intel_markers;
	d_mt_intel_markers = [];
};

private _fnc_collectRemaining = {
	if (d_cur_tgt_pos isEqualTo []) exitWith {[]};
	private _scanRad = d_cur_target_radius + 150;
	private _targets = [];
	private _seenVehs = createHashMap;
	{
		if (alive _x && {!isPlayer _x && {side (group _x) == d_side_enemy && {_x distance2D d_cur_tgt_pos <= _scanRad}}}) then {
			private _veh = objectParent _x;
			if (!isNull _veh && {alive _veh && {!(_veh isKindOf "Air") && {!(_veh isKindOf "ParachuteBase")}}}) then {
				private _vid = netId _veh;
				if !(_vid in _seenVehs) then {
					_seenVehs set [_vid, true];
					private _mType = if (_veh isKindOf "Tank" || {_veh isKindOf "Wheeled_APC_F"}) then {
						"o_armor"
					} else {
						if (_veh isKindOf "Car") then {
							"o_motor_inf"
						} else {
							"mil_triangle"
						}
					};
					_targets pushBack [_veh, _vid, _mType, [0.75, 0.75]];
				};
			} else {
				if (isNull _veh) then {
					_targets pushBack [_x, netId _x, "mil_triangle", [0.65, 0.65]];
				};
			};
		};
	} forEach allUnits;
	_targets
};

// Give MT setup a few seconds to finish spawning barracks, MHQ, and camps
sleep 10;

while {!d_target_clear && {!d_mt_done}} do {
	if (!_revealed) then {
		private _barracksClear = missionNamespace getVariable ["d_mt_barracks_down", false];
		private _mhqClear = missionNamespace getVariable ["d_mt_mobile_hq_down", true];
#ifndef __TT__
		private _campsClear = (d_sum_camps == 0) || {d_campscaptured == d_sum_camps};
		private _caRunning = missionNamespace getVariable ["d_mt_ca_running", false];
#else
		private _campsClear = (d_sum_camps == 0) || {d_campscaptured_w == d_sum_camps || {d_campscaptured_e == d_sum_camps}};
		private _caRunning = missionNamespace getVariable ["d_lastchancerunning", false];
#endif

		if (_barracksClear && {_mhqClear && {_campsClear && {!_caRunning}}}) then {
			if (_readySince < 0) then {
				_readySince = time;
			};
			if (time - _readySince >= 60 && {!d_target_clear && {!d_mt_done}}) then {
				private _remTargets = call _fnc_collectRemaining;
				if (_remTargets isNotEqualTo [] && {!d_target_clear && {!d_mt_done}}) then {
					_revealed = true;
					["STR_DOM_MISSIONSTRING_2235", str (count _remTargets), "", true, "INTEL", "mt_intel"] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];
				};
			};
		} else {
			_readySince = -1;
		};
	};

	if (_revealed && {!d_target_clear && {!d_mt_done}}) then {
		private _remTargets = call _fnc_collectRemaining;

		private _aliveIds = createHashMap;
		{
			_x params ["_obj", "_nid", "_mType", "_mSize"];
			_aliveIds set [_nid, true];
			private _pos = getPosATL _obj;
			_pos set [2, 0];
			private _entry = _unitMarkers get _nid;
			if (isNil "_entry") then {
				_mCounter = _mCounter + 1;
				private _mName = format ["d_mt_intel_%1", _mCounter];
				[_mName, _pos, "ICON", "ColorRed", _mSize, "", 0, _mType] call d_fnc_CreateMarkerGlobal;
				d_mt_intel_markers pushBack _mName;
				_unitMarkers set [_nid, [_mName, _pos]];
			} else {
				_entry params ["_mName", "_lastPos"];
				if (_pos distance2D _lastPos > 3) then {
					_mName setMarkerPos _pos;
					_entry set [1, _pos];
				};
			};
		} forEach _remTargets;

		// Remove markers of eliminated or departed enemies
		private _toRemove = [];
		{
			if !(_x in _aliveIds) then {
				private _mName = _y # 0;
				deleteMarker _mName;
				d_mt_intel_markers = d_mt_intel_markers - [_mName];
				_toRemove pushBack _x;
			};
		} forEach _unitMarkers;
		{
			_unitMarkers deleteAt _x;
		} forEach _toRemove;
	};

	sleep ([3, 4] select _revealed);
};

call _fnc_cleanupAll;
