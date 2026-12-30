// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer || {d_all_sm_res}) exitWith{};

{
	_x setDamage 0;
} forEach d_house_objects2;
d_house_objects2 = [];

private _endsmfnc = {
	d_all_sm_res = true; publicVariable "d_all_sm_res";
#ifndef __TT__
	d_kb_logic1 kbTell [d_kb_logic2, d_kb_topic_side, "AllSMissionsResolved", d_kbtel_chan];
#else
	d_hq_logic_blufor1 kbTell [d_hq_logic_blufor2, "HQ_W", "AllSMissionsResolved", "SIDE"];
	d_hq_logic_opfor1 kbTell [d_hq_logic_opfor2, "HQ_E", "AllSMissionsResolved", "SIDE"];
#endif
	deleteVehicle d_sm_triggervb;
	d_sm_triggervb = nil;
};

if (d_number_side_missions == 0 || {d_MissionType == 2 && {d_current_mission_counter >= d_number_side_missions || {d_current_mission_counter >= count d_side_missions_random}}}) exitWith {
	call _endsmfnc;
};

if (d_current_mission_counter >= d_number_side_missions || {d_current_mission_counter >= count d_side_missions_random}) then {
	private _last_sm_idx = if (d_side_missions_random isNotEqualTo [] && {d_current_mission_counter > 0}) then {
		d_side_missions_random # ((d_current_mission_counter - 1) min (count d_side_missions_random - 1))
	} else {
		-1
	};
	d_side_missions_random = d_sm_array call BIS_fnc_arrayShuffle;
	if (count d_side_missions_random > 1 && {(d_side_missions_random # 0) == _last_sm_idx}) then {
		private _swap_idx = 1 + floor (random (count d_side_missions_random - 1));
		d_side_missions_random set [0, d_side_missions_random # _swap_idx];
		d_side_missions_random set [_swap_idx, _last_sm_idx];
	};
	d_current_mission_counter = 0;
	__TRACE_1("Reshuffled side missions","d_side_missions_random")
};

#ifndef __SMDEBUG__
if (d_MissionType != 2) then {
	while {!d_main_target_ready} do {sleep 2.321};
};
#endif

private _cur_sm_idx = d_side_missions_random # d_current_mission_counter;
d_current_mission_counter = d_current_mission_counter + 1;

//_cur_sm_idx = _this # 0;
//_cur_sm_idx = 50270;

__TRACE_1("","_cur_sm_idx")

if (_cur_sm_idx < 50000) then {
	execVM format ["missions\%3\%2%1.sqf", _cur_sm_idx, d_sm_fname, d_sm_folder];
} else {
	[_cur_sm_idx] call d_fnc_getbymarkersm;
};

sleep 7.012;
[_cur_sm_idx] call d_fnc_s_sm_up;

// If server disabled Side Mission targets in ATC Radar, flag all SM vehicles cleanly (including delayed spawns)
if (missionNamespace getVariable ["d_atcradar_show_sm", 1] == 0) then {
	0 spawn {
		scriptName "spawn_atc_ignore_sm";
		{
			if (!isNull _x && {!(_x getVariable ["d_atc_ignore", false])}) then {
				_x setVariable ["d_atc_ignore", true, true];
			};
		} forEach d_x_sm_vec_rem_ar;
		for "_i" from 1 to 3 do {
			sleep 6;
			if (d_sm_resolved) exitWith {};
			{
				if (!isNull _x && {!(_x getVariable ["d_atc_ignore", false])}) then {
					_x setVariable ["d_atc_ignore", true, true];
				};
			} forEach d_x_sm_vec_rem_ar;
		};
	};
};

private _smTypeL = toLowerANSI d_x_sm_type;
if (random 100 > 50 && {!(_smTypeL in ["convoy", "deliver", "prisoners", "evac", "specops", "searescue", "boatraid", "minesnaval"])}) then {
	d_sm_check_trigger = [d_x_sm_pos # 0, [30, 30, 0, false], ["ANYPLAYER", "PRESENT", false], ["this", "0 spawn d_fnc_smsurprise; deleteVehicle d_sm_check_trigger", ""]] call d_fnc_createtriggerlocal;
};

if !(_smTypeL in ["searescue", "boatraid", "minesnaval"]) then {
	d_sm_check_trigger22 = [d_x_sm_pos # 0, [50, 50, 0, false], ["ANYPLAYER", "PRESENT", true], ["this", "0 spawn d_fnc_clear_smtrees", ""]] call d_fnc_createtriggerlocal;
};
