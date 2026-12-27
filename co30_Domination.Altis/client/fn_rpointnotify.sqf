// Notify group members where their group's Rally Point was placed, moved, or removed
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params ["_pos", ["_leaderName", ""], ["_mode", 0], ["_marker", ""]];

private _isIncapOrDead = !alive player || {player getVariable ["xr_pluncon", false]} || {player getVariable ["ace_isunconscious", false]};

if (_mode == 1) exitWith {
	if (_marker isNotEqualTo "") then {
		deleteMarkerLocal _marker;
	};
	if (!isNil "d_last_grp_rp_marker" && {d_last_grp_rp_marker == _marker || {_marker isEqualTo ""}}) then {
		deleteMarkerLocal d_last_grp_rp_marker;
		d_last_grp_rp_marker = nil;
	};
	if (_isIncapOrDead) exitWith {};
	private _msg = format [localize "STR_DOM_MISSIONSTRING_2176", _leaderName];
	systemChat _msg;
	if (!isStreamFriendlyUIEnabled) then {
		hintSilent _msg;
	};
};

if (_pos isEqualTo []) exitWith {};

private _grid = mapGridPosition _pos;
if (_marker isNotEqualTo "") then {
	if (!isNil "d_last_grp_rp_marker" && {d_last_grp_rp_marker != _marker}) then {
		deleteMarkerLocal d_last_grp_rp_marker;
	};
	if (markerPos _marker isEqualTo [0, 0, 0]) then {
		private _m = createMarkerLocal [_marker, _pos];
		_m setMarkerShapeLocal "ICON";
		_m setMarkerTypeLocal "hd_end_noShadow";
		_m setMarkerColorLocal "ColorBlack";
	} else {
		_marker setMarkerPosLocal _pos;
	};
	_marker setMarkerTextLocal format ["%1 (%2)", localize "STR_DOM_MISSIONSTRING_2117", _grid];
	d_last_grp_rp_marker = _marker;
};

if (_isIncapOrDead) exitWith {};

private _dist = round (player distance2D _pos);
private _bearing = round (player getDir _pos);
if (_bearing >= 360) then { _bearing = 0; };
private _bearingStr = if (_bearing < 10) then {
	format ["00%1", _bearing]
} else {
	if (_bearing < 100) then {
		format ["0%1", _bearing]
	} else {
		str _bearing
	}
};
private _card = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"] select (floor (((_bearing + 22.5) % 360) / 45));

private _nearLocs = nearestLocations [_pos, ["NameCityCapital", "NameCity", "NameVillage", "NameLocal"], 2500];
private _locName = "";
{
	private _n = text _x;
	if (_n isNotEqualTo "") exitWith { _locName = _n; };
} forEach _nearLocs;

private _msg = if (_mode == 2) then {
	if (_locName isNotEqualTo "") then {
		format [localize "STR_DOM_MISSIONSTRING_2177", _locName, _grid, _dist, _card, _bearingStr]
	} else {
		format [localize "STR_DOM_MISSIONSTRING_2178", _grid, _dist, _card, _bearingStr]
	}
} else {
	if (_locName isNotEqualTo "") then {
		format [localize "STR_DOM_MISSIONSTRING_2174", _leaderName, _locName, _grid, _dist, _card, _bearingStr]
	} else {
		format [localize "STR_DOM_MISSIONSTRING_2175", _leaderName, _grid, _dist, _card, _bearingStr]
	}
};

systemChat _msg;
if (!isStreamFriendlyUIEnabled) then {
	hintSilent parseText format [
		"<t color='#ffdd44' size='1.2' align='center'>%1</t><br/><br/><t color='#ffffff' size='1.0' align='center'>%2</t>",
		localize "STR_DOM_MISSIONSTRING_2117",
		_msg
	];
	playSound "d_Notebook";
};
