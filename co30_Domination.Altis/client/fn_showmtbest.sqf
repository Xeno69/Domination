// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
if (!alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false] || {!isNull (uiNamespace getVariable ["xr_SpectDlg", displayNull])}}}) exitWith {};

d_temp_mt_bestplayers_list = _this;
__TRACE_1("","d_temp_mt_bestplayers_list")

"d_mtbestplayers_rsc" cutRsc ["d_mtbestplayers_rsc", "PLAIN", 0.35, false];
