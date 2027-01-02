// Handles mouse clicks on the ATC Flight Radar scope (select aircraft or assign target)
#include "..\x_setup.sqf"

disableSerialization;
params ["_map", "_button", "_xPos", "_yPos"];

private _disp = uiNamespace getVariable ["D_ATCRadarDialog", displayNull];
if (isNull _disp) exitWith {};

// Right-click cancels Target Assignment mode and disengages auto-track when panning the map
if (_button == 1) exitWith {
	if (missionNamespace getVariable ["d_atc_ui_trackMode", false]) then {
		["SET_TRACK", false] call d_fnc_atcradar_action;
	};
	if (missionNamespace getVariable ["d_atc_ui_targetMode", false]) then {
		d_atc_ui_targetMode = false;
		(_disp displayCtrl 7806) ctrlShow false;
		playSound "ReadoutClick";
	};
};

if (_button != 0) exitWith {};

private _worldPos = _map ctrlMapScreenToWorld [_xPos, _yPos];
_worldPos set [2, 0];

// Screen-proportional hit tolerance in meters
private _snapMeters = ((ctrlMapScale _map) * worldSize * 0.025) max 85;

// Helper: find closest visible hostile air or ground vehicle at clicked map position
private _fnc_findClickedHostile = {
	private _hostileMode = missionNamespace getVariable ["d_atc_ui_hostileMode", "BOTH"];
	private _best = objNull;
	private _isAir = false;
	private _bestD = _snapMeters * 1.4;
	if (_hostileMode in ["BOTH", "AIR"]) then {
		{
			if (!isNull _x && {alive _x}) then {
				private _d = _x distance2D _worldPos;
				if (_d < _bestD) then {
					_bestD = _d;
					_best = _x;
					_isAir = true;
				};
			};
		} forEach (missionNamespace getVariable ["d_atc_ui_hostiles", []]);
	};
	if (_hostileMode in ["BOTH", "LAND"]) then {
		{
			if (!isNull _x && {alive _x}) then {
				private _d = _x distance2D _worldPos;
				if (_d < _bestD) then {
					_bestD = _d;
					_best = _x;
					_isAir = false;
				};
			};
		} forEach (missionNamespace getVariable ["d_atc_ui_hostileGround", []]);
	};
	[_best, _isAir]
};

private _sKey = missionNamespace getVariable ["d_atc_ui_sideKey", "W"];
private _opInfo = (missionNamespace getVariable ["d_atc_operators", createHashMap]) getOrDefault [_sKey, [objNull, ""]];
private _isOperator = (_opInfo # 0) == player;
private _fnc_isOptOut = missionNamespace getVariable ["d_atc_fnc_isOptOut", {false}];

// ================= TARGET ASSIGNMENT MODE =================
if (missionNamespace getVariable ["d_atc_ui_targetMode", false]) exitWith {
	private _selVeh = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _selVeh || {!alive _selVeh || {!_isOperator || {[_selVeh] call _fnc_isOptOut}}}) exitWith {
		d_atc_ui_targetMode = false;
		(_disp displayCtrl 7806) ctrlShow false;
	};

	(call _fnc_findClickedHostile) params ["_bestHostile", "_bestIsAir"];

	private _cbTgt = _disp displayCtrl 7840;
	private _tIdx = (lbCurSel _cbTgt) max 0;
	private _tTypes = missionNamespace getVariable ["d_atc_ui_targetTypes", [["CAS", "CAS"]]];
	private _subType = (_tTypes # (_tIdx min (count _tTypes - 1))) # 0;
	private _note = ctrlText (_disp displayCtrl 7841);

	private _canAttack = [_selVeh] call (missionNamespace getVariable ["d_atc_fnc_canAttack", {false}]);

	// Only allow locking onto hostile vehicles (or issuing CAS/INTERCEPT strikes) if selected aircraft has attack ordnance
	if ((!isNull _bestHostile || {_subType in ["CAS", "INTERCEPT"]}) && {!_canAttack}) exitWith {
		d_atc_ui_targetMode = false;
		(_disp displayCtrl 7806) ctrlShow false;
		systemChat format [localize "STR_DOM_MISSIONSTRING_2236", getText (configOf _selVeh >> "displayName")];
		playSound "FD_CP_Not_Clear_F";
	};

	if (!isNull _bestHostile) then {
		if (_bestIsAir) then {
			_subType = "INTERCEPT";
		} else {
			if (_subType == "INTERCEPT") then {_subType = "CAS"};
			if (_note isEqualTo "") then {
				_note = getText (configOf _bestHostile >> "displayName");
			};
		};
		_worldPos = [];
	};

	["ORDER", player, _selVeh, "TARGET", _worldPos, _bestHostile, _subType, _note] remoteExecCall ["d_fnc_atcradarserver", 2];

	d_atc_ui_targetMode = false;
	(_disp displayCtrl 7806) ctrlShow false;
	playSound "ReadoutClick";
};

// ================= NORMAL MODE: SELECT FRIENDLY AIRCRAFT OR DIRECT-CLICK HOSTILE TARGET =================
private _bestAir = objNull;
private _bestDist = _snapMeters * 1.3;
{
	if (!isNull _x && {alive _x}) then {
		private _d = _x distance2D _worldPos;
		if (_d < _bestDist) then {
			_bestDist = _d;
			_bestAir = _x;
		};
	};
} forEach (missionNamespace getVariable ["d_atc_ui_aircraft", []]);

if (!isNull _bestAir) exitWith {
	if ([_bestAir] call _fnc_isOptOut) exitWith {};
	d_atc_ui_selected = _bestAir;
	private _idx = (missionNamespace getVariable ["d_atc_ui_selectable", []]) find _bestAir;
	if (_idx >= 0) then {
		(_disp displayCtrl 7810) lbSetCurSel _idx;
	};
	playSound "ReadoutClick";
};

// Direct mouse-click target assignment on any visible hostile vehicle (only if an armed attack aircraft is selected)
private _selVeh = missionNamespace getVariable ["d_atc_ui_selected", objNull];
if (_isOperator && {!isNull _selVeh && {alive _selVeh && {!([_selVeh] call _fnc_isOptOut)}}}) then {
	(call _fnc_findClickedHostile) params ["_bestHostile", "_bestIsAir"];
	if (!isNull _bestHostile) then {
		private _canAttack = [_selVeh] call (missionNamespace getVariable ["d_atc_fnc_canAttack", {false}]);
		if (_canAttack) then {
			private _subType = if (_bestIsAir) then {"INTERCEPT"} else {"CAS"};
			private _note = ctrlText (_disp displayCtrl 7841);
			if (!_bestIsAir && {_note isEqualTo ""}) then {
				_note = getText (configOf _bestHostile >> "displayName");
			};
			["ORDER", player, _selVeh, "TARGET", [], _bestHostile, _subType, _note] remoteExecCall ["d_fnc_atcradarserver", 2];
			playSound "ReadoutClick";
		} else {
			systemChat format [localize "STR_DOM_MISSIONSTRING_2236", getText (configOf _selVeh >> "displayName")];
			playSound "FD_CP_Not_Clear_F";
		};
	};
};
