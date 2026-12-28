// *****************************************************
// ** JBOY_UpDown.sqf
// ** Version 1.1
// ** by JohnnyBoy
// ** AI will toggle between two stances with a delay between.  Good for defenders to duck behind walls or windows, then pop back up.
// **  Call:  null = [dude, ["Up","Middle"]] execVM "JBOY\JBOY_UpDown.sqf";
// ** To start with an eventhandler, put this in unit's init:
// this addeventhandler ["FiredNear",{ [_this select 0, ["Up","Middle"]] execVM "JBOY\JBOY_UpDown.sqf";}];
// this addeventhandler ["FiredNear",{ [_this select 0, ["Middle","Down"]] execVM "JBOY\JBOY_UpDown.sqf";}];
//
// *****************************************************
//Zen_JBOY_UpDown

//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

__TRACE_1("","_this")

params [
	["_dude", objNull, [objNull]],
	["_stances", ["UP", "MIDDLE"], [[]]],
	["_dudeOStance", "AUTO", [""]],
	["_type", 1, [0]]
];

if (isNull _dude || {!alive _dude || {count _stances < 2 || {_dude getVariable ["d_zen_updown_active", false]}}}) exitWith {};

_dude setVariable ["d_zen_updown_active", true];

private _s0 = _stances # 0;
private _s1 = _stances # 1;
private _useFirst = (unitPos _dude != _s0);
private _iterations = 0;

while {alive _dude && {_iterations < 12}} do {
	if (isNull objectParent _dude) then {
		_dude setUnitPos ([_s1, _s0] select _useFirst);
		_useFirst = !_useFirst;
	};

	sleep (1.5 + random 6);

	if (!alive _dude) exitWith {};

	if (isNull (_dude findNearestEnemy _dude)) then {
		_iterations = _iterations + 1;
	};
	__TRACE_1("","_iterations")
};

if (!isNull _dude) then {
	_dude setVariable ["d_zen_updown_active", nil];
	if (alive _dude) then {
		_dude setUnitPos _dudeOStance;
		private _ehCode = if (_type == 0) then {
			{
				params ["_u"];
				_u removeEventHandler ["FiredNear", _thisEventHandler];
				if !(_u getVariable ["d_zen_updown_active", false]) then {
					[_u, ["DOWN", "MIDDLE"], unitPos _u, 0] spawn d_fnc_Zen_JBOY_UpDown;
				};
			}
		} else {
			{
				params ["_u"];
				_u removeEventHandler ["FiredNear", _thisEventHandler];
				if !(_u getVariable ["d_zen_updown_active", false]) then {
					[_u, ["UP", "MIDDLE"], unitPos _u, 1] spawn d_fnc_Zen_JBOY_UpDown;
				};
			}
		};
		_dude setVariable ["d_zen_fneh", _dude addEventHandler ["FiredNear", _ehCode]];
	};
};