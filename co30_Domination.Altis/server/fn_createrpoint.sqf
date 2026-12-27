// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_pos", "_caller", ["_mode", 0]];

if (isNull _caller) exitWith {};

private _grp = group _caller;
private _marker = _grp getVariable "d_rally_point";
private _others = ((units _grp) - [_caller]) select {isPlayer _x};
private _otherOwners = [];
{
	_otherOwners pushBackUnique (owner _x);
} forEach _others;

if (_mode == 0) then {
	if (!isNil "_marker") then {
		deleteMarker _marker;
	};

	_marker = createMarker ["d_grp_" + str _grp, _pos, 3, _caller];
	_grp setVariable ["d_rally_point", _marker, true];
	_grp setVariable ["d_rally_point_pos", _pos, true];
	_marker setMarkerShape "ICON";
	_marker setMarkerType "hd_end_noShadow";
	_marker setMarkerText format ["%1 (%2)", localize "STR_DOM_MISSIONSTRING_2117", mapGridPosition _pos];
	_marker setMarkerColor "ColorBlack";

	if (_otherOwners isNotEqualTo []) then {
		[_pos, name _caller, 0, _marker] remoteExecCall ["d_fnc_rpointnotify", _otherOwners];
	};
} else {
	private _oldMarker = if (!isNil "_marker") then {_marker} else {""};
	if (_oldMarker isNotEqualTo "") then {
		deleteMarker _oldMarker;
	};
	_grp setVariable ["d_rally_point", nil, true];
	_grp setVariable ["d_rally_point_pos", nil, true];

	if (_otherOwners isNotEqualTo []) then {
		[[], name _caller, 1, _oldMarker] remoteExecCall ["d_fnc_rpointnotify", _otherOwners];
	};
};
