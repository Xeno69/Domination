//#define __DEBUG__
#include "..\x_setup.sqf"
/*
   mando_chute.sqf v1.1
   by Mandoble

   Moves a chute to the landing position
*/

params ["_man", "_target_pos", "_rad", "_bla", "_chuto", "_is_ammo", "_pside"];

__TRACE_1("","_this")

if (isNull _chuto) exitWith {};

_target_pos = [_target_pos # 0, _target_pos # 1, 0];
if (_rad > 0) then {
	_target_pos = _target_pos getPos [random _rad, random 360];
	_target_pos set [2, 0];
};
private _target_ground_asl = (getTerrainHeightASL _target_pos) max 0;

__TRACE_1("","_target_pos")

private _deg_sec = 90;
private _acc = 8;
private _vz_acc = 4;
private _vh = 0;
private _vz = -2;

if (!isNull _man) then {
	_man allowDamage false;
};

private _timeold = time;
private _max_time = time + 180;
private _dir = getDir _chuto;
private _posASL = getPosASL _chuto;
_chuto setDir _dir;
__TRACE_1("","_posASL")

private _touchdown_agl = [2.5, 2.0] select _is_ammo;
private _dist2D = _posASL distance2D _target_pos;
private _cur_ground_asl = (getTerrainHeightASL _posASL) max 0;
private _agl = (_posASL # 2) - _cur_ground_asl;

while {alive _chuto && {time < _max_time} && {_agl > _touchdown_agl || {_dist2D > 2}}} do {
	private _deltatime = ((time - _timeold) max 0.001) min 0.2;
	_timeold = time;

	_dist2D = _posASL distance2D _target_pos;
	_cur_ground_asl = (getTerrainHeightASL _posASL) max 0;
	_agl = (_posASL # 2) - _cur_ground_asl;
	private _alt_above_target = ((_posASL # 2) - _target_ground_asl) max 0;

	private _difabs = 0;
	if (_dist2D > 0.25) then {
		private _ang = _posASL getDir _target_pos;
		private _dif = _ang - _dir;
		if (_dif < -180) then {_dif = _dif + 360};
		if (_dif > 180) then {_dif = _dif - 360};
		_difabs = abs _dif;
		if (_difabs > 0.01) then {
			private _turn = _dif / _difabs;
			_dir = (((_dir + (_turn * ((_deg_sec * _deltatime) min _difabs))) % 360) + 360) % 360;
		};
	};

	// Dynamic horizontal speed: fast enough to reach target from drop distance, smoothly braking near target to prevent overshoot
	private _t_rem = ((_alt_above_target - 10) max 5) / 2.0;
	private _cruise_spd = ((_dist2D / _t_rem) max 6) min 25;
	private _target_hspd = if (_dist2D <= 0.25) then {
		0
	} else {
		if (_dist2D < 25) then {
			(_dist2D * 0.6) min _cruise_spd
		} else {
			_cruise_spd
		}
	};
	if (_difabs > 60 && {_dist2D > 5}) then {
		_target_hspd = _target_hspd * 0.4;
	};

	if (_vh < _target_hspd) then {
		_vh = (_vh + (_acc * _deltatime)) min _target_hspd;
	} else {
		if (_vh > _target_hspd) then {
			_vh = (_vh - (_acc * _deltatime)) max _target_hspd;
		};
	};

	// Vertical speed: maintain terrain clearance while en route, then descend smoothly onto target
	private _target_vz = if (_dist2D > 12) then {
		private _safe_asl = (_cur_ground_asl max _target_ground_asl) + 18;
		if ((_posASL # 2) < _safe_asl) then {
			((_safe_asl - (_posASL # 2)) * 0.5) min 3
		} else {
			if (_dist2D > (_alt_above_target * 1.5)) then {-1.5} else {-3.0}
		}
	} else {
		if (_dist2D > 2 && {_agl <= 6}) then {
			0
		} else {
			if (_agl > 15) then {
				-4.0
			} else {
				if (_agl > 4) then {-2.5} else {-1.5}
			}
		}
	};

	if (_vz < _target_vz) then {
		_vz = (_vz + (_vz_acc * _deltatime)) min _target_vz;
	} else {
		if (_vz > _target_vz) then {
			_vz = (_vz - (_vz_acc * _deltatime)) max _target_vz;
		};
	};

	private _vx = 0;
	private _vy = 0;
	if (_dist2D > 0.25 && {_vh > 0}) then {
		private _step = _vh * _deltatime;
		if (_difabs < 15 && {_step >= _dist2D}) then {
			// Exact clamp onto target center without overshoot
			_posASL set [0, _target_pos # 0];
			_posASL set [1, _target_pos # 1];
			_vh = 0;
		} else {
			_vx = (sin _dir) * _vh;
			_vy = (cos _dir) * _vh;
			_posASL set [0, (_posASL # 0) + (_vx * _deltatime)];
			_posASL set [1, (_posASL # 1) + (_vy * _deltatime)];
		};
	};
	private _min_z = _cur_ground_asl + ([0.5, 5.0] select (_dist2D > 2));
	_posASL set [2, ((_posASL # 2) + (_vz * _deltatime)) max _min_z];

	_chuto setPosASL _posASL;
	_chuto setDir _dir;
	_chuto setVelocity [_vx, _vy, _vz];

	_dist2D = _posASL distance2D _target_pos;
	_cur_ground_asl = (getTerrainHeightASL _posASL) max 0;
	_agl = (_posASL # 2) - _cur_ground_asl;

	sleep 0.02;
};
__TRACE("Loop over")

if (_is_ammo) then {
	if (!isNull _chuto) then {
		deleteVehicle _chuto;
	};
	private _box = createVehicle [d_the_box, [0, 0, 0], [], 0, "NONE"];
	_box setPos [_target_pos # 0, _target_pos # 1, 0];
	clearWeaponCargoGlobal _box;
	clearMagazineCargoGlobal _box;
	clearBackpackCargoGlobal _box;
	clearItemCargoGlobal _box;
	[_box, _pside] remoteExecCall ["d_fnc_air_box", [0, -2] select isDedicated];
	if (isNil "d_airboxes") then {
		d_airboxes = [];
	};
	_box setVariable ["d_airboxtime", time + 1800];
	d_airboxes pushBack _box;
	_box enableRopeAttach false;
	_box enableSimulationGlobal false;
	_box addEventHandler ["killed",{
		deleteVehicle (_this # 0);
	}];
#ifndef __TT__
	private _mname = format ["d_ab_%1", _box call d_fnc_markername];
	[_mname, _box, "ICON", "ColorBlue", [0.5, 0.5], localize "STR_DOM_MISSIONSTRING_523", 0, d_dropped_box_marker] call d_fnc_CreateMarkerGlobal;
	_box setVariable ["d_mname", _mname];
#else
	private _mbegin = ["d_ab_opf_%1", "d_ab_blu_%1"] select (_pside == blufor);
	private _mname = format [_mbegin, _box call d_fnc_markername];
	[_mname, _box, "ICON", "ColorBlue", [0.5, 0.5], localize "STR_DOM_MISSIONSTRING_523", 0, d_dropped_box_marker] call d_fnc_CreateMarkerGlobal;
	_mname remoteExecCall ["deleteMarkerLocal", [blufor, opfor] select (_pside == blufor)];
	_box setVariable ["d_mname", _mname];
#endif
} else {
	if (!isNull _man) then {
		detach _man;
		if (!isNull _chuto) then {
			deleteVehicle _chuto;
		};
		private _land_pos = [_posASL # 0, _posASL # 1, 0];
		_man setPos _land_pos;
		_man setDir _dir;
		_man setVectorUp (surfaceNormal _land_pos);
		_man setVelocity [0, 0, 0];
		_man engineOn false;
		sleep 0.5;
		if (!isNull _man && {(getPosATL _man) # 2 < -0.5}) then {
			private _fix_pos = getPosATL _man;
			_fix_pos set [2, 0.2];
			_man setPosATL _fix_pos;
			_man setVectorUp (surfaceNormal _fix_pos);
			_man setVelocity [0, 0, 0];
		};
	} else {
		if (!isNull _chuto) then {
			deleteVehicle _chuto;
		};
	};
};
if (!isNull _man) then {
	sleep 2;
	_man allowDamage true;
};
