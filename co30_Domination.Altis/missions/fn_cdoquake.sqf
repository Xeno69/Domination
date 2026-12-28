// by Xeno
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

if (!isNil "d_x_sm_pos" && {d_x_sm_pos isNotEqualTo [] && {isTouchingGround (vehicle player) && {player distance2D (d_x_sm_pos # 0) < 400}}}) then {
	[_this] spawn BIS_fnc_earthquake;
};