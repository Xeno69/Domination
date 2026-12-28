//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params ["_unit", ["_players", allPlayers]];

private _last_threatened_ts = (agent teamMember _unit) getVariable ["civ_last_firednear_or_threatened", 0];
private _posUnit = getPos _unit;

// Check for nearby players with raised weapons (only within 6m)
{
	if (_x distance2D _posUnit < 6 && {!(weaponLowered _x)}) exitWith {
		_unit setUnitPos "DOWN";
		_last_threatened_ts = time;
		_unit setVariable ["civ_last_firednear_or_threatened", _last_threatened_ts];
		if (_x distance _unit < 1.75) then {
			private _posPlayer = getPos _x;
			private _fleeVec = _posUnit vectorDiff _posPlayer;
			private _newpos = _posUnit vectorAdd ((vectorNormalized _fleeVec) vectorMultiply 2);
			_unit forceSpeed -1;
			_unit moveTo _newpos;
			_unit setVariable ["civ_last_dangerclose", time];
		};
	};
} forEach _players;

if ((damage _unit) > 0.05) then {
	_unit setUnitPos "DOWN";
};

// Fast exit for calm civilians that have never been threatened
if (_last_threatened_ts == 0) exitWith {};

private _last_dangerclose_ts = (agent teamMember _unit) getVariable ["civ_last_dangerclose", 0];
private _civ_is_walking = (agent teamMember _unit) getVariable ["civ_is_walking", false];
private _civ_startpos = (agent teamMember _unit) getVariable ["civ_startpos", []];

private _elapsed_time_since_threatened = time - _last_threatened_ts;
private _elapsed_time_since_dangerclose = time - _last_dangerclose_ts;

if (_elapsed_time_since_dangerclose > 7 && {_civ_startpos isNotEqualTo [] && {(_posUnit distance2D _civ_startpos) < 2 && {!_civ_is_walking}}}) then {
	_unit forceSpeed 0;
};
if (_elapsed_time_since_threatened > 10 && {_civ_is_walking}) then {
	_unit forceSpeed -1;
};
if (_elapsed_time_since_threatened > 30 && {_elapsed_time_since_threatened <= 45}) then {
	_unit setUnitPos "MIDDLE";
};
if (_elapsed_time_since_threatened > 45) then {
	_unit setUnitPos "AUTO";
	_unit setVariable ["civ_last_firednear_or_threatened", 0];
	if (_civ_startpos isNotEqualTo [] && {(_posUnit distance2D _civ_startpos) > 2}) then {
		_unit forceSpeed -1;
		_unit moveTo _civ_startpos;
	};
};
