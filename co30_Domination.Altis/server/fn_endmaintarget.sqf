// by Xeno edited by Longtime
//#define __DEBUG__
#include "..\x_setup.sqf"

if (time - d_last_admin_mt_end < 120) exitWith {
	diag_log ["not enough time has elapsed to force end the mt event"];
};
d_last_admin_mt_end = time;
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
d_mt_ca_done = true;
d_campscaptured = d_sum_camps;
if (d_ao_markers == 1) then {
	deleteMarker "d_m_t_rt";
};
if (d_ao_check_for_ai < 2) then {
	d_mt_barracks_down = true;
};

if (d_delinfsm isNotEqualTo []) then {
	deleteVehicle d_delinfsm;
};
