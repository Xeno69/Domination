// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

d_sm_winner = _this # 0;
d_current_sm_bonus_vec = _this # 1;

__TRACE("Starting")

if (d_MissionType == 2 || {d_bonus_vec_type in [1, 3]}) exitWith {
	[d_sm_winner, "FAKE_VEC"] remoteExecCall ["d_fnc_sm_res_client", [0, -2] select isDedicated];
#ifndef __TT__
	d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MissionAccomplished",d_kbtel_chan];
#else
	if (d_sm_winner == 1) then {
		d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2,"HQ_W","MissionFailure","SIDE"];
		d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2,"HQ_E","MissionAccomplished","SIDE"];
	} else {
		d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2,"HQ_W","MissionAccomplished","SIDE"];
		d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2,"HQ_E","MissionFailure","SIDE"];
	};
#endif

	if !(isServer && {!isDedicated}) then {d_sm_winner = 0};
	d_sm_bonus_wait = nil;
};

#ifdef __TT__
switch (d_sm_winner) do {
	case 1: {
		d_points_opfor = d_points_opfor + (d_tt_points # 4);
		{
			_x addScore (d_tt_points # 4);
		} forEach ((allPlayers - entities "HeadlessClient_F") select {!isNull _x && {!(_x isKindOf "VirtualMan_F") && {opfor getFriend side (group _x) >= 0.6}}});
	};
	case 2: {
		d_points_blufor = d_points_blufor + (d_tt_points # 4);
		{
			_x addScore (d_tt_points # 4);
		} forEach ((allPlayers - entities "HeadlessClient_F") select {!isNull _x && {!(_x isKindOf "VirtualMan_F") && {blufor getFriend side (group _x) >= 0.6}}});
	};
};	
#endif

#ifndef __TT__
private _vec_type = "";
if (d_current_sm_bonus_vec isEqualTo "") then {
	_vec_type = selectRandomWeighted d_sm_bonus_vehicle_array_cur;
	if (isNil "_vec_type" || {_vec_type isEqualTo ""}) then {
		d_sm_bonus_vehicle_array_cur =+ d_sm_bonus_vehicle_array;
		_vec_type = selectRandomWeighted d_sm_bonus_vehicle_array_cur;
	};
	if (isNil "_vec_type") then {_vec_type = ""};
	private _idxx = d_sm_bonus_vehicle_array_cur find _vec_type;
	if (_idxx != -1) then {
		d_sm_bonus_vehicle_array_cur deleteAt (_idxx + 1);
		d_sm_bonus_vehicle_array_cur deleteAt _idxx;
		if (count d_sm_bonus_vehicle_array_cur <= 0) then {
			d_sm_bonus_vehicle_array_cur =+ d_sm_bonus_vehicle_array;
		};
	};
} else {
	_vec_type = d_current_sm_bonus_vec;
	d_current_sm_bonus_vec = "";
};
if (_vec_type isEqualTo "" || {!isClass (configFile >> "CfgVehicles" >> _vec_type)}) exitWith {
	[d_sm_winner, "FAKE_VEC"] remoteExecCall ["d_fnc_sm_res_client", [0, -2] select isDedicated];
	d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MissionAccomplished",d_kbtel_chan];
	if !(isServer && {!isDedicated}) then {d_sm_winner = 0};
	d_sm_bonus_wait = nil;
};

__TRACE_1("","_vec_type")

d_last_bonus_vec = _vec_type;
#else
private _airval = 50;
private _chance = floor (random 100);

private _btype_e = "";
private _btype_w = "";
private ["_d_bonus_create_pos", "_vec_type", "_d_bonus_air_positions", "_d_bonus_vec_positions", "_d_bvp_counter", "_d_bap_counter", "_d_bonus_vec_positions2", "_d_bonus_create_pos2", "_vec_type2", "_d_bonus_air_positions2", "_d_bvp_counter2", "_d_bap_counter2"];

switch (d_sm_winner) do {
	case 1: {
		if (d_current_sm_bonus_vec # 1 isEqualTo "") then {
			_vec_type = selectRandomWeighted d_sm_bonus_vehicle_array_o;
			private _idxx = d_sm_bonus_vehicle_array_o find _vec_type;
			if (_idxx != -1) then {
				d_sm_bonus_vehicle_array_o deleteAt (_idxx + 1);
				d_sm_bonus_vehicle_array_o deleteAt _idxx;
				if (count d_sm_bonus_vehicle_array_o <= 0) then {
					d_sm_bonus_vehicle_array_o =+ d_sm_bonus_vehicle_array # 1;
				};
			};
		} else {
			_vec_type = d_current_sm_bonus_vec # 1;
		};
		_d_bonus_create_pos = d_bonus_create_pos_e;
		_d_bonus_air_positions = d_bonus_air_positions_e;
		_d_bonus_vec_positions = d_bonus_vec_positions_e;
		_d_bvp_counter = d_bvp_counter_e;
		_d_bap_counter = d_bap_counter_e;
	};
	case 2: {
		if (d_current_sm_bonus_vec # 0 isEqualTo "") then {
			_vec_type = selectRandomWeighted d_sm_bonus_vehicle_array_b;
			private _idxx = d_sm_bonus_vehicle_array_b find _vec_type;
			if (_idxx != -1) then {
				d_sm_bonus_vehicle_array_b deleteAt (_idxx + 1);
				d_sm_bonus_vehicle_array_b deleteAt _idxx;
				if (count d_sm_bonus_vehicle_array_b <= 0) then {
					d_sm_bonus_vehicle_array_b =+ d_sm_bonus_vehicle_array # 0;
				};
			};
		} else {
			_vec_type = d_current_sm_bonus_vec # 0;
		};
		_d_bonus_create_pos = d_bonus_create_pos_w;
		_d_bonus_air_positions = d_bonus_air_positions_w;
		_d_bonus_vec_positions = d_bonus_vec_positions_w;
		_d_bvp_counter = d_bvp_counter_w;
		_d_bap_counter = d_bap_counter_w;
	};
	case 123: {
		if (d_current_sm_bonus_vec # 1 isEqualTo "") then {
			_vec_type = selectRandomWeighted d_sm_bonus_vehicle_array_o;
			private _idxx = d_sm_bonus_vehicle_array_o find _vec_type;
			if (_idxx != -1) then {
				d_sm_bonus_vehicle_array_o deleteAt (_idxx + 1);
				d_sm_bonus_vehicle_array_o deleteAt _idxx;
				if (count d_sm_bonus_vehicle_array_o <= 0) then {
					d_sm_bonus_vehicle_array_o =+ d_sm_bonus_vehicle_array # 1;
				};
			};
		} else {
			_vec_type = d_current_sm_bonus_vec # 1;
		};
		_d_bonus_create_pos = d_bonus_create_pos_e;
		_d_bonus_air_positions = d_bonus_air_positions_e;
		_d_bonus_vec_positions = d_bonus_vec_positions_e;
		_d_bvp_counter = d_bvp_counter_e;
		_d_bap_counter = d_bap_counter_e;
		
		if (d_current_sm_bonus_vec # 0 isEqualTo "") then {
			_vec_type2 = selectRandomWeighted d_sm_bonus_vehicle_array_b;
			private _idxx = d_sm_bonus_vehicle_array_b find _vec_type2;
			if (_idxx != -1) then {
				d_sm_bonus_vehicle_array_b deleteAt (_idxx + 1);
				d_sm_bonus_vehicle_array_b deleteAt _idxx;
				if (count d_sm_bonus_vehicle_array_b <= 0) then {
					d_sm_bonus_vehicle_array_b =+ d_sm_bonus_vehicle_array # 0;
				};
			};
		} else {
			_vec_type2 = d_current_sm_bonus_vec # 0;
		};
		
		_d_bonus_create_pos2 = d_bonus_create_pos_w;
		_d_bonus_air_positions2 = d_bonus_air_positions_w;
		_d_bonus_vec_positions2 = d_bonus_vec_positions_w;
		_d_bvp_counter2 = d_bvp_counter_w;
		_d_bap_counter2 = d_bap_counter_w;
	};
};
__TRACE_3("","_d_bonus_create_pos","_vec_type","_d_bvp_counter")
__TRACE_2("","_d_bonus_vec_positions","_d_bonus_air_positions")
d_current_sm_bonus_vec = ["",""];
#endif
sleep 1.012;

private _endpos = [];
private _dir = 0;
#ifndef __TT__
private _isAir = _vec_type isKindOf "Air";
private _isCarrierVec = _isAir && {d_bonus_air_positions_carrier isNotEqualTo [] && {getNumber (configFile >> "CfgVehicles" >> _vec_type >> "tailHook") == 1}};

// Find a verified collision-free (vehicles + buildings) position BEFORE creating the vehicle
if (_isAir) then {
	if (!_isCarrierVec) then {
		private _res = [_vec_type, d_bonus_air_positions, d_bap_counter, [], [], false] call d_fnc_findsafevecpos;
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
		private _res = [_vec_type, _cSlots, d_bacp_counter, [], [], true] call d_fnc_findsafevecpos;
		_endpos = _res # 0;
		_endpos set [2, _aslheight];
		_dir = _res # 1;
		d_bacp_counter = _res # 2;
	};
} else {
	private _res = [_vec_type, d_bonus_vec_positions, d_bvp_counter, [], [], false] call d_fnc_findsafevecpos;
	_endpos = _res # 0;
	_dir = _res # 1;
	d_bvp_counter = _res # 2;
};

// Spawn directly on the verified obstacle-free ground spot so landing gear settles natively (no mid-air drop/clip)
private _spawnPos = if (_isCarrierVec) then {_endpos} else {[_endpos # 0, _endpos # 1, 0]};
private _vec = createVehicle [_vec_type, _spawnPos, [], 0, "CAN_COLLIDE"];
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

__TRACE_1("","_vec")
__TRACE_1("","_endpos")

_vec setDir _dir;
if (!_isCarrierVec) then {
	if (_vec isKindOf "Ship") then {
		_vec setPosASL [_endpos # 0, _endpos # 1, 0];
	} else {
		_vec setVectorUp (surfaceNormal _endpos);
	};
	_vec setVelocity [0, 0, 0];
} else {
	_vec setPosASL _endpos;
	_vec setVectorUp [0, 0, 1];
	_vec setVelocity [0, 0, 0];
};
if (isNil {_vec getVariable "d_cwcg_inited"}) then {
	if (d_with_ranked) then {
		clearWeaponCargoGlobal _vec;
	};
	clearBackpackCargoGlobal _vec;
};

_vec setVariable ["d_WreckMaxRepair", d_WreckMaxRepair, true];
[_vec, 11] call d_fnc_setekmode;
[_vec, _isCarrierVec, _endpos] spawn {
	scriptName "spawn getbonus2";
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
	if (!isNull _vec) then {
		_vec setDamage 0;
	};
	sleep 24;
	if (!isNull _vec) then {
		_vec setDamage 0;
		_vec allowDamage true;
		_vec lock false;
	};
};
#else
private _vec2 = objNull;
private _endpos2 = [];
private _dir2 = 0;
private _used_spots = [];

if (_vec_type isKindOf "Air") then {
	private _res = [_vec_type, _d_bonus_air_positions, _d_bap_counter, _used_spots, [], false] call d_fnc_findsafevecpos;
	_endpos = _res # 0;
	_dir = _res # 1;
	switch (d_sm_winner) do {
		case 1: {d_bap_counter_e = _res # 2};
		case 2: {d_bap_counter_w = _res # 2};
		case 123: {d_bap_counter_e = _res # 2};
	};
} else {
	private _res = [_vec_type, _d_bonus_vec_positions, _d_bvp_counter, _used_spots, [], false] call d_fnc_findsafevecpos;
	_endpos = _res # 0;
	_dir = _res # 1;
	switch (d_sm_winner) do {
		case 1: {d_bvp_counter_e = _res # 2};
		case 2: {d_bvp_counter_w = _res # 2};
		case 123: {d_bvp_counter_e = _res # 2};
	};
};

if (d_sm_winner == 123) then {
	if (_vec_type2 isKindOf "Air") then {
		private _res2 = [_vec_type2, _d_bonus_air_positions2, _d_bap_counter2, _used_spots, [], false] call d_fnc_findsafevecpos;
		_endpos2 = _res2 # 0;
		_dir2 = _res2 # 1;
		d_bap_counter_w = _res2 # 2;
	} else {
		private _res2 = [_vec_type2, _d_bonus_vec_positions2, _d_bvp_counter2, _used_spots, [], false] call d_fnc_findsafevecpos;
		_endpos2 = _res2 # 0;
		_dir2 = _res2 # 1;
		d_bvp_counter_w = _res2 # 2;
	};
};

private _vec = createVehicle [_vec_type, [_endpos # 0, _endpos # 1, 0], [], 0, "CAN_COLLIDE"];
_vec allowDamage false;
d_bonus_vecs_db_e pushBack _vec;
_vec setVariable ["d_isspecialvec", true, true];
switch (d_sm_winner) do {
	case 1: {_vec setVariable ["D_VEC_SIDE", 1]};
	case 2: {_vec setVariable ["D_VEC_SIDE", 2]};
	case 123: {_vec setVariable ["D_VEC_SIDE", 1]};
};
if !(_vec isKindOf "Air") then {
	_vec setVariable ["d_liftit", true, true];
};

if (d_sm_winner == 123) then {
	_vec2 = createVehicle [_vec_type2, [_endpos2 # 0, _endpos2 # 1, 0], [], 0, "CAN_COLLIDE"];
	_vec2 allowDamage false;
	d_bonus_vecs_db_w pushBack _vec2;
	_vec2 setVariable ["d_isspecialvec", true, true];
	_vec2 setVariable ["D_VEC_SIDE", 2];
	if !(_vec2 isKindOf "Air") then {
		_vec2 setVariable ["d_liftit", true, true];
	};
};

__TRACE_2("","_dir","_vec")

_vec setDir _dir;
if (_vec isKindOf "Ship") then {
	_vec setPosASL [_endpos # 0, _endpos # 1, 0];
} else {
	_vec setVectorUp (surfaceNormal _endpos);
};
_vec setVelocity [0, 0, 0];
_vec setVariable ["d_WreckMaxRepair", d_WreckMaxRepair, true];
[_vec, 11] call d_fnc_setekmode;
_vec spawn {
	scriptName "spawn getbonus3";
	sleep 2;
	if (isNull _this) exitWith {};
	if (((vectorUp _this) # 2) < 0.85) then {
		_this setVectorUp (surfaceNormal (getPosATL _this));
	};
	_this setVelocity [0, 0, 0];
	_this setDamage 0;
	sleep 28;
	if (!isNull _this) then {
		_this setDamage 0;
		_this allowDamage true;
		_this lock false;
	};
};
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
	if (_vec2 isKindOf "Ship") then {
		_vec2 setPosASL [_endpos2 # 0, _endpos2 # 1, 0];
	} else {
		_vec2 setVectorUp (surfaceNormal _endpos2);
	};
	_vec2 setVelocity [0, 0, 0];
	_vec2 setVariable ["d_WreckMaxRepair", d_WreckMaxRepair, true];
	[_vec2, 11] call d_fnc_setekmode;
	_vec2 spawn {
		scriptName "spawn getbonus4";
		sleep 2;
		if (isNull _this) exitWith {};
		if (((vectorUp _this) # 2) < 0.85) then {
			_this setVectorUp (surfaceNormal (getPosATL _this));
		};
		_this setVelocity [0, 0, 0];
		_this setDamage 0;
		sleep 28;
		if (!isNull _this) then {
			_this setDamage 0;
			_this allowDamage true;
			_this lock false;
		};
	};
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

__TRACE_1("Calling res client","d_sm_winner")
[d_sm_winner, _vec_type] remoteExecCall ["d_fnc_sm_res_client", [0, -2] select isDedicated];
#ifndef __TT__
d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MissionAccomplished",d_kbtel_chan];
#else
if (d_sm_winner == 1) then {
	d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2,"HQ_W","MissionFailure","SIDE"];
	d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2,"HQ_E","MissionAccomplished","SIDE"];
} else {
	if (d_sm_winner == 2) then {
		d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2,"HQ_W","MissionAccomplished","SIDE"];
		d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2,"HQ_E","MissionFailure","SIDE"];
	} else {
		if (d_sm_winner == 123) then {
			d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2,"HQ_W","MissionAccomplished","SIDE"];
			d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2,"HQ_E","MissionAccomplished","SIDE"];
		} else {
			d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2,"HQ_W","MissionFailure","SIDE"];
			d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2,"HQ_E","MissionFailure","SIDE"];
		};
	};
};
#endif

if !(isServer && {!isDedicated}) then {d_sm_winner = 0};

__TRACE("End")
d_sm_bonus_wait = nil;