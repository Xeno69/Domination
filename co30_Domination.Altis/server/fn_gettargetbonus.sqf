// by Xeno
#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

private _cur_tar_obj = missionNamespace getVariable format ["d_target_%1", d_current_target_index];

sleep 1.012;

#ifndef __TT__
private _vectypetouse = "";

if (!isNil "_cur_tar_obj" && {!isNull _cur_tar_obj}) then {
	private _vectypesv = _cur_tar_obj getVariable "d_bonusvec";
	if (!isNil "_vectypesv") then {
		_vectypetouse = _vectypesv;
	};
};
if (_vectypetouse isEqualTo "") then {
	_vectypetouse = selectRandom d_mt_bonus_vehicle_array;
};
private _isAir = _vectypetouse isKindOf "Air";
private _isCarrierVec = _isAir && {d_bonus_air_positions_carrier isNotEqualTo [] && {getNumber (configFile >> "CfgVehicles" >> _vectypetouse >> "tailHook") == 1}};
private _endpos = [];
private _dir = 0;
if (_isAir) then {
	if (!_isCarrierVec) then {
		private _res = [_vectypetouse, d_bonus_air_positions, d_bap_counter, [], [], false] call d_fnc_findsafevecpos;
		_endpos = _res # 0;
		_dir = _res # 1;
		d_bap_counter = _res # 2;
	} else {
		private _aslheight = d_the_carrier getVariable "d_asl_height";
		if (isNil "_aslheight") then {
			_aslheight = (getPosASL d_FLAG_BASE) # 2;
		};
		private _cSlots = d_bonus_air_positions_carrier apply {
			private _cp = +(_x # 0);
			_cp set [2, _aslheight];
			[_cp, _x # 1]
		};
		private _res = [_vectypetouse, _cSlots, d_bacp_counter, [], [], true] call d_fnc_findsafevecpos;
		_endpos = _res # 0;
		_endpos set [2, _aslheight];
		_dir = _res # 1;
		d_bacp_counter = _res # 2;
	};
} else {
	private _res = [_vectypetouse, d_bonus_vec_positions, d_bvp_counter, [], [], false] call d_fnc_findsafevecpos;
	_endpos = _res # 0;
	_dir = _res # 1;
	d_bvp_counter = _res # 2;
};

private _spawnPos = if (_isCarrierVec) then {_endpos} else {[_endpos # 0, _endpos # 1, 0]};
private _vec = createVehicle [_vectypetouse, _spawnPos, [], 0, "CAN_COLLIDE"];
_vec allowDamage false;
d_bonus_vecs_db pushBack _vec;
if (unitIsUAV _vec) then {
	private _uavgrp = createVehicleCrew _vec;
	_vec allowCrewInImmobile true;
	if (d_pylon_lodout == 0 && {isClass ((configOf _vec)>>"Components">>"TransportPylonsComponent")}) then {
		_vec remoteExecCall ["d_fnc_addpylon_action", [0, -2] select isDedicated];
	};
	_uavgrp deleteGroupWhenEmpty true;
	[_vec, 7] call d_fnc_setekmode;
} else {
	if (d_with_dynsim == 0) then {
		[_vec, 10] spawn d_fnc_enabledynsim;
	};
};
_vec setVariable ["d_isspecialvec", true, true];
if (_isCarrierVec) then {
	_vec setVariable ["d_oncarrier", true];
};
if (!_isAir) then {
	_vec setVariable ["d_liftit", true, true];
};
_vec setDir _dir;
if (!_isCarrierVec) then {
	if (_vec isKindOf "Ship") then {
		_vec setPosASL [_endpos # 0, _endpos # 1, 0];
	} else {
		_vec setVectorUp (surfaceNormal _endpos);
	};
} else {
	_vec setPosASL _endpos;
	_vec setVectorUp [0, 0, 1];
};
_vec setVelocity [0, 0, 0];
[_vec, 11] call d_fnc_setekmode;
[_vec, _isCarrierVec, _endpos] spawn {
	scriptName "spawn gettargetbonus_settle";
	params ["_vec", "_isCarrierVec", "_endpos"];
	if (_isCarrierVec) then {
		sleep 1;
		if (!isNull _vec) then {
			_vec setPosASL _endpos;
			_vec setVelocity [0, 0, 0];
			_vec setDamage 0;
		};
	} else {
		sleep 2;
		if (!isNull _vec) then {
			if (((vectorUp _vec) # 2) < 0.85) then {
				_vec setVectorUp (surfaceNormal (getPosATL _vec));
			};
			_vec setVelocity [0, 0, 0];
			_vec setDamage 0;
		};
	};
	sleep 4;
	if (!isNull _vec) then {_vec setDamage 0};
	sleep 14;
	if (!isNull _vec) then {
		_vec setDamage 0;
		_vec allowDamage true;
	};
};
if (isNil {_vec getVariable "d_cwcg_inited"}) then {
	if (d_with_ranked) then {
		clearWeaponCargoGlobal _vec;
	};
	clearBackpackCargoGlobal _vec;
};
#else
private _vectypetouse_w = "";
private _vectypetouse_e = "";
private _vectypetouse_w_temp = "";
private _vectypetouse_e_temp = "";

if (!isNil "_cur_tar_obj" && {!isNull _cur_tar_obj}) then {
	private _vectypesv = _cur_tar_obj getVariable "d_bonusvec_w";
	if (!isNil "_vectypesv") then {
		_vectypetouse_w_temp = _vectypesv;
	};
	private _vectypesv = _cur_tar_obj getVariable "d_bonusvec_e";
	if (!isNil "_vectypesv") then {
		_vectypetouse_e_temp = _vectypesv;
	};
};

if (_vectypetouse_w_temp isEqualTo "") then {
	_vectypetouse_w_temp = selectRandom (d_mt_bonus_vehicle_array # 0);
};
if (_vectypetouse_e_temp isEqualTo "") then {
	_vectypetouse_e_temp = selectRandom (d_mt_bonus_vehicle_array # 1);
};

private _vec = objNull;
private _vec2 = objNull;
private ["_d_bonus_air_positions", "_d_bonus_air_positions2", "_d_bvp_counter", "_d_bvp_counter2", "_d_bap_counter", "_d_bap_counter2", "_d_bonus_vec_positions", "_d_bonus_vec_positions2"];

if (d_mt_winner == 1) then {
	_vectypetouse_w = _vectypetouse_w_temp;
	_vec = createVehicle [_vectypetouse_w, d_bonus_create_pos_w, [], 0, "CAN_COLLIDE"];
	d_bonus_vecs_db_w pushBack _vec;
	_vec setVariable ["D_VEC_SIDE", 2];
	_vec setVariable ["d_isspecialvec", true, true];
	_d_bonus_air_positions = d_bonus_air_positions_w;
	_d_bap_counter = d_bap_counter_w;
	_d_bonus_vec_positions = d_bonus_vec_positions_w;
	_d_bvp_counter = d_bvp_counter_w;
} else {
	if (d_mt_winner == 2) then {
		_vectypetouse_e = _vectypetouse_e_temp;
		_vec = createVehicle [_vectypetouse_e, d_bonus_create_pos_e, [], 0, "CAN_COLLIDE"];
		d_bonus_vecs_db_e pushBack _vec;
		_vec setVariable ["D_VEC_SIDE", 1];
		_vec setVariable ["d_isspecialvec", true, true];
		_d_bonus_air_positions = d_bonus_air_positions_e;
		_d_bap_counter = d_bap_counter_e;
		_d_bonus_vec_positions = d_bonus_vec_positions_e;
		_d_bvp_counter = d_bvp_counter_e;
	} else {
		_vectypetouse_w = _vectypetouse_w_temp;
		_vectypetouse_e = _vectypetouse_e_temp;
		_vec = createVehicle [_vectypetouse_w, d_bonus_create_pos_w, [], 0, "CAN_COLLIDE"];
		d_bonus_vecs_db_w pushBack _vec;
		_vec2 = createVehicle [_vectypetouse_e, d_bonus_create_pos_e, [], 0, "CAN_COLLIDE"];
		d_bonus_vecs_db_e pushBack _vec;
		_vec setVariable ["D_VEC_SIDE", 2];
		_vec2 setVariable ["D_VEC_SIDE", 1];
		_vec setVariable ["d_isspecialvec", true, true];
		_vec2 setVariable ["d_isspecialvec", true, true];
		_d_bonus_air_positions = d_bonus_air_positions_w;
		_d_bonus_air_positions2 = d_bonus_air_positions_e;
		_d_bap_counter = d_bap_counter_w;
		_d_bap_counter2 = d_bap_counter_e;
		_d_bonus_vec_positions = d_bonus_vec_positions_w;
		_d_bonus_vec_positions2 = d_bonus_vec_positions_e;
		_d_bvp_counter = d_bvp_counter_w;
		_d_bvp_counter2 = d_bvp_counter_e;
	};
};

private _endpos = [];
private _dir = 0;
if (_vec isKindOf "Air") then {
	_endpos = (_d_bonus_air_positions # _d_bap_counter) # 0;
	_dir = (_d_bonus_air_positions # _d_bap_counter) # 1;
	switch (d_mt_winner) do {
		case 1: {
			d_bap_counter_w = d_bap_counter_w + 1;
			if (d_bap_counter_w > (count d_bonus_air_positions_w - 1)) then {d_bap_counter_w = 0};
		};
		case 2: {
			d_bap_counter_e = d_bap_counter_e + 1;
			if (d_bap_counter_e > (count d_bonus_air_positions_e - 1)) then {d_bap_counter_e = 0};
		};
		case 3: {
			d_bap_counter_w = d_bap_counter_w + 1;
			if (d_bap_counter_w > (count d_bonus_air_positions_w - 1)) then {d_bap_counter_w = 0};
			d_bap_counter_e = d_bap_counter_e + 1;
			if (d_bap_counter_e > (count d_bonus_air_positions_e - 1)) then {d_bap_counter_e = 0};
		};
	};
} else {
	_endpos = (_d_bonus_vec_positions # _d_bvp_counter) # 0;
	_dir = (_d_bonus_vec_positions # _d_bvp_counter) # 1;
	switch (d_mt_winner) do {
		case 1: {
			d_bvp_counter_w = d_bvp_counter_w + 1;
			if (d_bvp_counter_w > (count d_bonus_vec_positions_w - 1)) then {d_bvp_counter_w = 0};
		};
		case 2: {
			d_bvp_counter_e = d_bvp_counter_e + 1;
			if (d_bvp_counter_e > (count d_bonus_vec_positions_e - 1)) then {d_bvp_counter_e = 0};
		};
		case 3: {
			d_bvp_counter_w = d_bvp_counter_w + 1;
			if (d_bvp_counter_w > (count d_bonus_vec_positions_w - 1)) then {d_bvp_counter_w = 0};
			d_bvp_counter_e = d_bvp_counter_e + 1;
			if (d_bvp_counter_e > (count d_bonus_vec_positions_e - 1)) then {d_bvp_counter_e = 0};
		};
	};
	_vec setVariable ["d_liftit", true, true];
	
};

if (!isNull _vec2) then {
	if (_vec2 isKindOf "Air") then {
		_endpos2 = (_d_bonus_air_positions2 # _d_bap_counter2) # 0;
		_dir2 = (_d_bonus_air_positions2 # _d_bap_counter2) # 1;
	} else {
		_endpos2 = (_d_bonus_vec_positions2 # _d_bvp_counter2) # 0;
		_dir2 = (_d_bonus_vec_positions2 # _d_bvp_counter2) # 1;
		_vec2 setVariable ["d_liftit", true, true];
	};
};

_vec setVehiclePosition [_endpos, [], 0, "CAN_COLLIDE"];
_vec setDir _dir;
_vec setVariable ["d_WreckMaxRepair", d_WreckMaxRepair, true];
[_vec, 11] call d_fnc_setekmode;
if (isNil {_vec getVariable "d_cwcg_inited"}) then {
	if (d_with_ranked) then {
		clearWeaponCargoGlobal _vec;
	};
	clearBackpackCargoGlobal _vec;
};
if (unitIsUAV _vec) then {
	private _uavgrp = createVehicleCrew _vec;
	_vec allowCrewInImmobile true;
	if (d_pylon_lodout == 0 && {isClass ((configOf _vec)>>"Components">>"TransportPylonsComponent")}) then {
		_vec remoteExecCall ["d_fnc_addpylon_action", [0, -2] select isDedicated];
	};
	_uavgrp deleteGroupWhenEmpty true;
	[_vec, 7] call d_fnc_setekmode;
} else {
	if (d_with_dynsim == 0) then {
		[_vec, 10] spawn d_fnc_enabledynsim;
	};
};
if (!isNull _vec2) then {
	_vec2 setDir _dir2;
	_vec2 setVehiclePosition [_endpos2, [], 0, "CAN_COLLIDE"];
	_vec2 setVariable ["d_WreckMaxRepair", d_WreckMaxRepair, true];
	[_vec2, 11] call d_fnc_setekmode;
	if (isNil {_vec2 getVariable "d_cwcg_inited"}) then {
		if (d_with_ranked) then {
			clearWeaponCargoGlobal _vec2;
		};
		clearBackpackCargoGlobal _vec2;
	};
	if (unitIsUAV _vec2) then {
		private _uavgrp = createVehicleCrew _vec2;
		_vec2 allowCrewInImmobile true;
		if (d_pylon_lodout == 0 && {isClass ((configOf _vec2)>>"Components">>"TransportPylonsComponent")}) then {
			_vec2 remoteExecCall ["d_fnc_addpylon_action", [0, -2] select isDedicated];
		};
		_uavgrp deleteGroupWhenEmpty true;
		[_vec2, 7] call d_fnc_setekmode;
	} else {
		if (d_with_dynsim == 0) then {
			[_vec2, 10] spawn d_fnc_enabledynsim;
		};
	};
};
#endif

_vec addEventHandler ["getIn", {call d_fnc_sgetinvec}];

_vec addEventHandler ["getOut", {call d_fnc_sgetoutvec}];

if (_vec isKindOf "Air" && {getNumber ((configOf _vec) >> "EjectionSystem" >> "EjectionSeatEnabled") == 1}) then {
	_vec addEventHandler ["getOut", {call d_fnc_aftereject}];
};
#ifdef __TT__
if (!isNull _vec2) then {
		_vec2 addEventHandler ["getIn", {call d_fnc_sgetinvec}];

	_vec2 addEventHandler ["getOut", {call d_fnc_sgetoutvec}];
	
	if (_vec2 isKindOf "Air" && {getNumber ((configOf _vec2) >> "EjectionSystem" >> "EjectionSeatEnabled") == 1}) then {
		_vec2 addEventHandler ["getOut", {call d_fnc_aftereject}];
	};
};
#endif

call d_fnc_targetclearm;

#ifndef __TT__
_vectypetouse remoteExec ["d_fnc_target_clear_client", [0, -2] select isDedicated];
#else
[_vectypetouse_w,_vectypetouse_e] remoteExec ["d_fnc_target_clear_client", [0, -2] select isDedicated];
#endif

