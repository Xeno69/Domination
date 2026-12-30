// Handles mouse clicks on the ATC Flight Radar scope (select aircraft or assign target)
#include "..\x_setup.sqf"

disableSerialization;
params ["_map", "_button", "_xPos", "_yPos"];

private _disp = uiNamespace getVariable ["D_ATCRadarDialog", displayNull];
if (isNull _disp) exitWith {};

// Right-click cancels Target Assignment mode
if (_button == 1) exitWith {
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

// ================= TARGET ASSIGNMENT MODE =================
if (missionNamespace getVariable ["d_atc_ui_targetMode", false]) exitWith {
	private _selVeh = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _selVeh || {!alive _selVeh}) exitWith {
		d_atc_ui_targetMode = false;
		(_disp displayCtrl 7806) ctrlShow false;
	};

	// Check if user clicked on a visible hostile air or ground contact -> dynamic target lock!
	private _hostileMode = missionNamespace getVariable ["d_atc_ui_hostileMode", "BOTH"];
	private _bestHostile = objNull;
	private _bestIsAir = false;
	private _bestDist = _snapMeters * 1.4;
	if (_hostileMode in ["BOTH", "AIR"]) then {
		{
			if (!isNull _x && {alive _x}) then {
				private _d = _x distance2D _worldPos;
				if (_d < _bestDist) then {
					_bestDist = _d;
					_bestHostile = _x;
					_bestIsAir = true;
				};
			};
		} forEach (missionNamespace getVariable ["d_atc_ui_hostiles", []]);
	};
	if (_hostileMode in ["BOTH", "LAND"]) then {
		{
			if (!isNull _x && {alive _x}) then {
				private _d = _x distance2D _worldPos;
				if (_d < _bestDist) then {
					_bestDist = _d;
					_bestHostile = _x;
					_bestIsAir = false;
				};
			};
		} forEach (missionNamespace getVariable ["d_atc_ui_hostileGround", []]);
	};

	private _cbTgt = _disp displayCtrl 7840;
	private _tIdx = (lbCurSel _cbTgt) max 0;
	private _tTypes = missionNamespace getVariable ["d_atc_ui_targetTypes", [["CAS", "CAS"]]];
	private _subType = (_tTypes # (_tIdx min (count _tTypes - 1))) # 0;
	private _note = ctrlText (_disp displayCtrl 7841);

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

// ================= NORMAL MODE: CLICK TO SELECT FRIENDLY AIRCRAFT =================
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

if (!isNull _bestAir) then {
	d_atc_ui_selected = _bestAir;
	private _idx = (missionNamespace getVariable ["d_atc_ui_aircraft", []]) find _bestAir;
	if (_idx >= 0) then {
		(_disp displayCtrl 7810) lbSetCurSel _idx;
	};
	playSound "ReadoutClick";
};
