// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

params [["_grp", grpNull, [grpNull]], ["_unit", objNull, [objNull]]];
if (isNull _grp || {isNull _unit || {group _unit != _grp}}) exitWith {};

if (local _grp) then {
	_grp selectLeader _unit;
} else {
	[_grp, _unit] remoteExecCall ["selectLeader", groupOwner _grp];
};

if (isPlayer _unit) then {
	private _uid = getPlayerUID _unit;
	if (_uid isNotEqualTo "") then {
		_grp setVariable ["d_cur_leader_uid", _uid, true];
	};
};

{
	if (isPlayer _x) then {
		[_x, _x == _unit] remoteExecCall ["d_fnc_setleader", _x];
	};
} forEach (units _grp);
