// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

d_mt_spotted = false;
d_mt_radio_down = true;
publicVariable "d_mt_radio_down";
private _towerObj = _this # 0;
private _basePosASL = if (!isNull _towerObj) then {getPosASL _towerObj} else {[]};
private _sparkPos = missionNamespace getVariable ["d_mt_tower_top_pos", []];
if (_sparkPos isEqualTo [] && {!isNull _towerObj}) then {
	private _topZ = (((boundingBoxReal _towerObj) # 1 # 2) * 0.85) max 8;
	_sparkPos = _basePosASL vectorAdd [0, 0, _topZ];
};
d_mt_tower_power = false;
publicVariable "d_mt_tower_power";
d_mt_tower_gen = objNull;
publicVariable "d_mt_tower_gen";
d_mt_tower_top_pos = [];
publicVariable "d_mt_tower_top_pos";
d_mt_tower_defense_active = false;
publicVariable "d_mt_tower_defense_active";
d_mt_tower_alarm = false;
d_mt_tower_obj = objNull;
d_mt_tower_orb_pos = [];
publicVariable "d_mt_tower_orb_pos";
if (_sparkPos isNotEqualTo []) then {
	private _nearPl = (allPlayers - entities "HeadlessClient_F") select {
		alive _x && {!(_x isKindOf "VirtualMan_F") && {_x distance2D _sparkPos <= 950}}
	};
	if (_nearPl isNotEqualTo []) then {
		["tower_down", _sparkPos, _basePosASL] remoteExecCall ["d_fnc_radiotowerfx_event", _nearPl];
	};
};
if (d_ao_markers == 1) then {
	deleteMarker "d_m_t_rt";
};
#ifndef __TT__
if (d_force_isstreamfriendlyui == 1) then {
	[63] call d_fnc_DoKBMsg;
} else {
	[37] call d_fnc_DoKBMsg;
};
#else
[38] call d_fnc_DoKBMsg;
private _killer = _this # 2;
if (isNull _killer) then {
	if (!d_with_ace) then {
		_killer = (_this # 0) getVariable ["d_last_damager", _killer];
	} else {
		_killer = (_this # 0) getVariable ["ace_medical_lastDamageSource", _killer];
	};
};
if (!isNull _killer && {isPlayer [_killer]}) then {
	[d_tt_points # 2, _killer, false] call d_fnc_AddPoints;
	if (side (group _killer) == blufor) then {
		[39, "WEST"] call d_fnc_DoKBMsg;
	} else {
		if (side (group _killer) == opfor) then {
			[39, "EAST"] call d_fnc_DoKBMsg
		};
	};
};
#endif
private _utower = (_this # 0) getVariable "d_utower";
if (!isNil "_utower" && {!isNull _utower}) then {
	private _id = _utower getVariable "d_delete_id";
	if (!isNil "_id") then {
		_utower removeEventHandler ["Deleted", _id];
	};
};
(_this # 0) spawn {
	scriptName "spawn checkmthardtarget";
	if (isNil {_this getVariable "d_faster"}) then {
		sleep (60 + random 60);
	} else {
		sleep 1;
	};
	_this setDamage 0;
	deleteVehicle _this;
};
if (d_database_found) then {
#ifndef __TT__
	private _killer = _this # 2;
	if (isNull _killer) then {
		if (!d_with_ace) then {
			_killer = (_this # 0) getVariable ["d_last_damager", _killer];
		} else {
			_killer = (_this # 0) getVariable ["ace_medical_lastDamageSource", _killer];
		};
	};
#endif
	if (!isNull _killer && {isPlayer [_killer]}) then {
		[_killer, 1] call d_fnc_addppoints;
	};
};
(_this # 0) removeAllEventHandlers "killed";
