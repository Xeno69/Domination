// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

if (!hasInterface) exitWith {};

//__TRACE("start")
if (alive player && {alive (player getVariable "xr_cursorTarget")}) then {
	if (xr_pl_can_revive) then {
		if (xr_help_bonus > 0) then {
			if (xr_max_lives != -1) then {
				if (d_with_ranked) then {
					["REVIVE", format [localize "STR_DOM_MISSIONSTRING_916", xr_help_bonus, d_ranked_a # 21], "success", 7, "\a3\ui_f\data\igui\cfg\actions\heal_ca.paa", "xr_revive_done"] call d_fnc_notify;
					[player, 7] remoteExecCall ["d_fnc_addscore", 2];
				} else {
					["REVIVE", format [localize "STR_DOM_MISSIONSTRING_915", xr_help_bonus], "success", 7, "\a3\ui_f\data\igui\cfg\actions\heal_ca.paa", "xr_revive_done"] call d_fnc_notify;
					if (d_database_found) then {
						[player, 7] remoteExecCall ["d_fnc_addscore", 2];
					 };
				};
				if (xr_max_lives > -1) then {
					private _lives = (player getVariable "xr_lives") + xr_help_bonus;
					//__TRACE_1("","_lives")
					player setVariable ["xr_lives", _lives, true];
					[getPlayerUID player, _lives] remoteExecCall ["d_fnc_ChangeRLifes", 2];
				};
			} else {
				if (d_database_found) then {
					[player, 7] remoteExecCall ["d_fnc_addscore", 2];
				};
			};
		};
		(player getVariable "xr_cursorTarget") setVariable ["xr_pluncon", false, true];
		if (xr_revivemsg) then {
			[xr_name_player, name (player getVariable "xr_cursorTarget"), player] remoteExecCall ["xr_fnc_rmsg", d_own_sides_o];
			systemChat format [localize "STR_DOM_MISSIONSTRING_914a", name (player getVariable "xr_cursorTarget")];
		};
		if (d_database_found) then {
			[getPlayerUID player, 0] remoteExecCall ["d_fnc_db_update", 2];
		};
	} else {
		remoteExecCall ["xr_fnc_xcpr", player getVariable "xr_cursorTarget"];
	};
	[player] call d_fnc_medicequip;
};
//__TRACE("end")