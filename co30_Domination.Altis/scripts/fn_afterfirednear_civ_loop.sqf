//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

// Optimized civilian behavior monitor: 1s cycle, safe array pruning, single allPlayers snapshot per tick
while {!d_mt_done} do {
	sleep 1.0;
	if (isNil "d_cur_tgt_civ_units" || {d_cur_tgt_civ_units isEqualTo []}) then {
		sleep 2;
		continue;
	};

	private _players = (allPlayers - entities "HeadlessClient_F") select {
		alive _x && {!(vehicle _x isKindOf "Air")}
	};

	private _hadDead = false;
	{
		if (isNull _x || {!alive _x}) then {
			_hadDead = true;
		} else {
			if (simulationEnabled _x) then {
				[_x, _players] call d_fnc_afterfirednear_civ_global;
			};
		};
	} forEach d_cur_tgt_civ_units;

	if (_hadDead) then {
		d_cur_tgt_civ_units = d_cur_tgt_civ_units select {!isNull _x && {alive _x}};
	};
};
