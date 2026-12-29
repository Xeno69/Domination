//#define __DEBUG__
#include "..\x_setup.sqf"

// Awareness loop (optimized): snapshots living players/UAVs per sweep, skips frozen dynsim AI
while {!d_mt_done} do {
	if (d_mt_spotted || {d_enable_awareness}) then {
		if (d_mt_spotted && {!d_enable_awareness}) then {
			d_enable_awareness = true;
		};

		d_cur_tgt_enemy_units = d_cur_tgt_enemy_units select {!isNil "_x" && {!isNull _x && {alive _x}}};
		if (d_cur_tgt_enemy_units isEqualTo []) then {
			sleep 2;
			continue;
		};

		private _validPlayers = (allPlayers - entities "HeadlessClient_F") select {
			alive _x && {side (group _x) == d_side_player && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}
		};
		private _validUavs = allUnitsUAV select {
			alive _x && {side (group _x) == d_side_player}
		};

		private _nightorfog = call d_fnc_nightfograin;
		{
			if (d_mt_done) exitWith {};
			if (!isNull _x && {alive _x && {simulationEnabled _x}}) then {
				[_x, [d_side_player], d_ai_awareness_rad, d_ai_pursue_rad, d_ai_aggressiveshoot, d_ai_quickammo, _validPlayers, _validUavs, _nightorfog] call d_fnc_hallyg_dlegion_Snipe_awareness_global;
				sleep 0.1;
			};
		} forEach d_cur_tgt_enemy_units;

		sleep 0.2;
	} else {
		sleep 5;
	};
};
