// Client-side Cruise Missile incoming alert for living, conscious players at the Main Target
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
// Never notify dead or unconscious players (no BI Revive lifeState check)
if (!alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false]}}) exitWith {};

params [["_tgtName", ""], ["_eta", 15], ["_targetVeh", objNull]];

private _isTargeted = !isNull _targetVeh && {objectParent player == _targetVeh};
private _msg = if (_isTargeted) then {
	format [localize "STR_DOM_MISSIONSTRING_2222", _eta]
} else {
	format [localize "STR_DOM_MISSIONSTRING_2221", _tgtName, _eta]
};

[1, _msg] call d_fnc_sideorsyschat;
playSound "d_IncomingChallenge2";

if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
	private _hdrCol = ["#FF9933", "#FF3B3B"] select _isTargeted;
	private _title = if (_isTargeted) then {"!!! CRUISE MISSILE LOCK !!!"} else {"CRUISE MISSILE ALERT"};
	hintSilent parseText format [
		"<t color='%1' size='1.25' font='PuristaBold' align='center' shadow='2'>%2</t><br/><t color='#FFFFFF' size='1.05' align='center' shadow='1'>%3</t>",
		_hdrCol, _title, _msg
	];
};
