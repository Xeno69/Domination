// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

__TRACE_1("","_this")
if (alive player && {!(player getVariable ["xr_pluncon", false]) && {!(player getVariable ["ace_isunconscious", false]) && {isNull (uiNamespace getVariable ["xr_SpectDlg", displayNull])}}}) then {
	playSound "d_Notebook";
};
if (d_with_ranked || {d_database_found}) then {
	d_sm_running = false
};
_this spawn d_fnc_sidemissionwinner;