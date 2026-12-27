// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

__TRACE("in updategrpmarker")

if (!hasInterface) exitWith {};

__TRACE("in updategrpmarker has interface")

private _mar = (group player) getVariable "d_rally_point";
private _pos = (group player) getVariable "d_rally_point_pos";
__TRACE_2("","_mar","_pos")

if (!isNil "d_last_grp_rp_marker" && {isNil "_mar" || {d_last_grp_rp_marker != _mar}}) then {
	deleteMarkerLocal d_last_grp_rp_marker;
	d_last_grp_rp_marker = nil;
};

if (!isNil "_mar" && {!isNil "_pos"}) then {
	if (markerPos _mar isEqualTo [0,0,0]) then {
		private _marker = createMarkerLocal [_mar, _pos];
		_marker setMarkerShapeLocal "ICON";
		_marker setMarkerTypeLocal "hd_end_noShadow";
		_marker setMarkerColorLocal "ColorBlack";
	} else {
		_mar setMarkerPosLocal _pos;
	};
	_mar setMarkerTextLocal format ["%1 (%2)", localize "STR_DOM_MISSIONSTRING_2117", mapGridPosition _pos];
	d_last_grp_rp_marker = _mar;
	if (player != leader group player) then {
		[_pos, "", 2, _mar] call d_fnc_rpointnotify;
	};
};
