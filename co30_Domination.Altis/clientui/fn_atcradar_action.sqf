// Handles UI buttons, filters, zoom, clearances, broadcasts, and dialog unload for ATC Flight Radar
#include "..\x_setup.sqf"

disableSerialization;
params [["_cmd", "", [""]]];

private _disp = uiNamespace getVariable ["D_ATCRadarDialog", displayNull];

if (_cmd == "UNLOAD") exitWith {
	uiNamespace setVariable ["D_ATCRadarDialog", nil];
	d_atc_ui_targetMode = false;
	d_atc_ui_lastZoomTxt = "";
	["RELEASE", player] remoteExecCall ["d_fnc_atcradarserver", 2];
};

if (isNull _disp) exitWith {};

private _map = _disp displayCtrl 7805;

if (_cmd == "RANGE") exitWith {
	params ["", ["_meters", 10000]];
	private _center = missionNamespace getVariable ["d_atc_ui_basePos", getPosATL player];
	if (_meters <= 0) then {
		_map ctrlMapAnimAdd [0.25, 0.85, [worldSize / 2, worldSize / 2, 0]];
	} else {
		private _scale = (_meters / (worldSize max 8192)) min 0.9 max 0.025;
		_map ctrlMapAnimAdd [0.25, _scale, _center];
	};
	ctrlMapAnimCommit _map;
};

if (_cmd == "CENTER_BASE") exitWith {
	private _center = missionNamespace getVariable ["d_atc_ui_basePos", getPosATL player];
	_map ctrlMapAnimAdd [0.25, ctrlMapScale _map, _center];
	ctrlMapAnimCommit _map;
};

if (_cmd == "CENTER_SEL") exitWith {
	private _sel = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (!isNull _sel && {alive _sel}) then {
		_map ctrlMapAnimAdd [0.25, ctrlMapScale _map, getPosATLVisual _sel];
		ctrlMapAnimCommit _map;
	};
};

if (_cmd == "FILTER") exitWith {
	params ["", ["_key", ""], ["_val", true]];
	if (isNil "d_atc_ui_filters") then {d_atc_ui_filters = createHashMap};
	d_atc_ui_filters set [_key, _val];
};

if (_cmd == "SELECT_LB") exitWith {
	if (missionNamespace getVariable ["d_atc_ui_refreshing", false]) exitWith {};
	params ["", ["_idx", -1]];
	private _list = missionNamespace getVariable ["d_atc_ui_aircraft", []];
	if (_idx >= 0 && {_idx < count _list}) then {
		d_atc_ui_selected = _list # _idx;
	};
};

if (_cmd == "TOGGLE_TARGET_MODE") exitWith {
	private _sel = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _sel || {!alive _sel}) exitWith {};
	d_atc_ui_targetMode = !(missionNamespace getVariable ["d_atc_ui_targetMode", false]);
	(_disp displayCtrl 7806) ctrlShow d_atc_ui_targetMode;
	playSound "ReadoutClick";
};

if (_cmd == "SEND_ORDER") exitWith {
	params ["", ["_orderType", ""]];
	private _sel = missionNamespace getVariable ["d_atc_ui_selected", objNull];
	if (isNull _sel || {!alive _sel}) exitWith {};

	d_atc_ui_targetMode = false;
	(_disp displayCtrl 7806) ctrlShow false;

	private _rwyIdx = (lbCurSel (_disp displayCtrl 7830)) max 0;
	private _rwys = missionNamespace getVariable ["d_atc_ui_runways", []];
	private _subType = "";
	private _targetPos = [];
	private _isRwyOrder = false;

	private _isVtolOrHeli = (_sel isKindOf "Helicopter")
		|| {getNumber ((configOf _sel) >> "vtol") > 0}
		|| {_sel isKindOf "VTOL_Base_F"};

	if (_orderType == "TAKEOFF" && {_isVtolOrHeli}) then {
		// Helicopters & VTOLs take off directly from their current position (no runway required)
		private _curHdg = round (getDir _sel);
		private _hdgStr = format ["%1%2%3", ["", "0"] select (_curHdg < 100), ["", "0"] select (_curHdg < 10), _curHdg];
		_subType = format ["PRESENT|%1", _hdgStr];
		_targetPos = getPosATLVisual _sel;
		_isRwyOrder = false;
	} else {
		if (_rwys isNotEqualTo [] && {_rwyIdx < count _rwys}) then {
			(_rwys # _rwyIdx) params ["", "_shortLbl", "_padPos", "_padHdg", "_usesRwy"];
			_isRwyOrder = _usesRwy;
			if (_orderType in ["TAKEOFF", "LANDING"]) then {
				private _hdgStr = format ["%1%2%3", ["", "0"] select (_padHdg < 100), ["", "0"] select (_padHdg < 10), _padHdg];
				_subType = format ["%1|%2", _shortLbl, _hdgStr];
				_targetPos = _padPos;
			} else {
				if (_orderType == "HOLD") then {
					_subType = _shortLbl;
					_targetPos = getPosATLVisual _sel;
				};
			};
		};
	};

	// Warn controller if issuing runway takeoff/landing while runway is occupied
	private _rwyMarker = missionNamespace getVariable ["d_atc_ui_rwyMarker", "d_runwaymarker"];
	if (_isRwyOrder && {_orderType in ["TAKEOFF", "LANDING"] && {(markerColor _rwyMarker) == "ColorRed"}}) then {
		systemChat (localize "STR_DOM_MISSIONSTRING_2215");
		playSound "FD_CP_Not_Clear_F";
	} else {
		playSound "ReadoutClick";
	};

	private _note = ctrlText (_disp displayCtrl 7841);
	["ORDER", player, _sel, _orderType, _targetPos, objNull, _subType, _note] remoteExecCall ["d_fnc_atcradarserver", 2];
};

if (_cmd == "BROADCAST") exitWith {
	private _msg = ctrlText (_disp displayCtrl 7841);
	if (_msg isEqualTo "") then {
		private _rwyMarker = missionNamespace getVariable ["d_atc_ui_rwyMarker", "d_runwaymarker"];
		_msg = if ((markerColor _rwyMarker) == "ColorRed") then {
			localize "STR_DOM_MISSIONSTRING_2201"
		} else {
			localize "STR_DOM_MISSIONSTRING_2200"
		};
	};
	["BROADCAST", player, _msg] remoteExecCall ["d_fnc_atcradarserver", 2];
	(_disp displayCtrl 7841) ctrlSetText "";
	playSound "ReadoutClick";
};
