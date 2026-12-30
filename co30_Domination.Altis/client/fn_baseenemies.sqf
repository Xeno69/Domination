// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

if (d_force_isstreamfriendlyui == 1 || {isStreamFriendlyUIEnabled}) exitWith {};

if (_this # 0 == 0) exitWith {
	[localize "STR_DOM_MISSIONSTRING_676", localize "STR_DOM_MISSIONSTRING_677", "alert", 10, "", "base_enemy"] call d_fnc_notify;
};
if (_this # 0 == 2) exitWith {
	[localize "STR_DOM_MISSIONSTRING_676", localize "STR_DOM_MISSIONSTRING_1409", "warn", 10, "", "base_enemy"] call d_fnc_notify;
};
[localize "STR_DOM_MISSIONSTRING_678", localize "STR_DOM_MISSIONSTRING_679", "success", 10, "", "base_enemy"] call d_fnc_notify;
