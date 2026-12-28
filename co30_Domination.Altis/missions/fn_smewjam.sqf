// by Antigravity (Domination expansion)
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

if (!isNil "d_sm_ew_pp_ar") then {
	{
		_x ppEffectEnable false;
		ppEffectDestroy _x;
	} forEach d_sm_ew_pp_ar;
	d_sm_ew_pp_ar = nil;
};

if (isNil "d_sm_ew_was_gps") then {
	d_sm_ew_was_gps = shownGPS;
};
private _pp_grain = ppEffectCreate ["FilmGrain", 2050];
private _pp_chrom = ppEffectCreate ["ChromAberration", 2051];
d_sm_ew_pp_ar = [_pp_grain, _pp_chrom];

if (!isStreamFriendlyUIEnabled) then {
	[1, localize "STR_DOM_MISSIONSTRING_2132"] call d_fnc_sideorsyschat;
};

_pp_grain ppEffectEnable true;
_pp_grain ppEffectAdjust [0.22, 1.5, 2.5, 0.3, 0.5, false];
_pp_grain ppEffectCommit 0.8;

_pp_chrom ppEffectEnable true;
_pp_chrom ppEffectAdjust [0.008, 0.008, true];
_pp_chrom ppEffectCommit 0.8;

while {(missionNamespace getVariable ["d_sm_ew_in_zone", false]) && {!isNil "d_sm_curptrigger" && {!(missionNamespace getVariable ["d_sm_ew_disabled", true])}}} do {
	if (shownGPS) then {
		showGPS false;
	};
	if (!isNull (getConnectedUAV player)) then {
		player connectTerminalToUAV objNull;
	};
	sleep 1.5;
};

if (!isNil "d_sm_ew_pp_ar") then {
	{
		_x ppEffectEnable false;
		ppEffectDestroy _x;
	} forEach d_sm_ew_pp_ar;
	d_sm_ew_pp_ar = nil;
};

if (missionNamespace getVariable ["d_sm_ew_was_gps", false]) then {
	showGPS true;
};
d_sm_ew_was_gps = nil;
