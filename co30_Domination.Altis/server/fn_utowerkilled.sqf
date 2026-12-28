// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_utower"];

private _tower = _utower getVariable "d_tower";
if (!isNil "_tower" && {!isNull _tower}) then {
	_tower setVariable ["d_faster", true];
	_tower setDamage 1;
} else {
	if (!isNull _tower) then {
		d_mt_spotted = false;
		d_mt_radio_down = true;
		publicVariable "d_mt_radio_down";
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
		if (d_ao_markers == 1) then {
			deleteMarker "d_m_t_rt";
		};
		[37] call d_fnc_DoKBMsg;
		deleteVehicle _tower;
	};
};
