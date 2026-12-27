// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (d_sm_resolved || {d_cur_sm_idx == -1}) exitWith {};

d_sm_winner = -500;
d_sm_resolved = true;
