// Client-side ATC cockpit notification, local map marker, auto-complete, and tower request ping handler
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};
// Never notify dead or unconscious players (no BI Revive lifeState check)
if (!alive player || {player getVariable ["xr_pluncon", false] || {player getVariable ["ace_isunconscious", false]}}) exitWith {};

params [["_mode", "", [""]]];

// Respect player's ATC Radar opt-out setting (still allow PING/EVENT if the player is actively operating ATC Radar themselves)
if !(_mode in ["PING", "EVENT"]) then {
	if (missionNamespace getVariable ["d_atc_optout", false]) exitWith {};
};

// ================= ATC OPERATOR ONLINE / OFFLINE STATUS =================
if (_mode == "STATUS") exitWith {
	params ["", "", ["_isOnline", false], ["_opName", ""]];
	private _txt = if (_isOnline) then {
		format [localize "STR_DOM_MISSIONSTRING_2232", _opName]
	} else {
		format [localize "STR_DOM_MISSIONSTRING_2233", _opName]
	};
	playSound "ReadoutClick";
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		private _hdr = if (_isOnline) then {"ATC RADAR ONLINE"} else {"ATC RADAR OFFLINE"};
		private _sty = if (_isOnline) then {"success"} else {"info"};
		[_hdr, _txt, _sty, 8, "", "atc_status"] call d_fnc_notify;
	};
	systemChat _txt;
};

// ================= TOWER PING (Pilot requests clearance / target / RTB) =================
if (_mode == "PING") exitWith {
	params ["", "", ["_reqType", ""], ["_pilotName", ""], ["_vehName", ""]];
	private _reqLbl = switch (_reqType) do {
		case "REQ_TAKEOFF": {localize "STR_DOM_MISSIONSTRING_2189"};
		case "REQ_LANDING": {localize "STR_DOM_MISSIONSTRING_2190"};
		case "REQ_TARGET": {localize "STR_DOM_MISSIONSTRING_2248"};
		case "STATUS_RTB": {localize "STR_DOM_MISSIONSTRING_2249"};
		default {_reqType};
	};
	playSound "ReadoutClick";
	systemChat format [localize "STR_DOM_MISSIONSTRING_2214", _pilotName, _vehName, _reqLbl];
};

// ================= OPERATOR EVENT (e.g. assigned target destroyed) =================
if (_mode == "EVENT") exitWith {
	params ["", "", ["_evType", ""], ["_pilotName", ""], ["_detail", ""]];
	if (_evType == "TARGET_DESTROYED") then {
		private _txt = format [localize "STR_DOM_MISSIONSTRING_2254", _pilotName, _detail];
		playSound "FD_CP_Clear_F";
		systemChat _txt;
		if (isNull (uiNamespace getVariable ["D_ATCRadarDialog", displayNull]) && {!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}}) then {
			["ATC TARGET DESTROYED", _txt, "success", 7, "", "atc_event"] call d_fnc_notify;
		};
	};
};

// ================= AUTO-COMPLETE ORDER (Pilot feedback) =================
if (_mode == "AUTO_COMPLETE") exitWith {
	params ["", ["_veh", objNull], ["_evType", ""], ["_detail", ""]];
	deleteMarkerLocal "d_atc_order_marker";
	if (isNull _veh || {vehicle player != _veh}) exitWith {};
	private _msg = "";
	if (_evType == "TARGET_DESTROYED") then {
		_msg = format [localize "STR_DOM_MISSIONSTRING_2253", _detail];
	} else {
		if (_evType == "LANDED") then {
			_msg = localize "STR_DOM_MISSIONSTRING_2255";
		};
	};
	if (_msg isEqualTo "") exitWith {};
	playSound "FD_CP_Clear_F";
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		["ATC — COMPLETED", _msg, "success", 7, "", "atc_msg"] call d_fnc_notify;
	};
	_veh vehicleChat _msg;
};

// ================= BROADCAST TO ALL AIRCRAFT =================
if (_mode == "BROADCAST") exitWith {
	params ["", "", ["_msg", ""], ["_atcName", ""]];
	private _txt = format [localize "STR_DOM_MISSIONSTRING_2212", _atcName, _msg];
	playSound "FD_CP_Clear_F";
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		["ATC BROADCAST", _txt, "info", 9, "", "atc_msg"] call d_fnc_notify;
	};
	systemChat _txt;
};

// ================= ORDER TO SPECIFIC AIRCRAFT CREW =================
if (_mode == "ORDER") exitWith {
	params [
		"",
		["_veh", objNull],
		["_orderType", ""],
		["_subType", ""],
		["_targetPos", []],
		["_targetObj", objNull],
		["_note", ""],
		["_atcName", ""]
	];

	if (isNull _veh || {vehicle player != _veh}) exitWith {};

	private _vName = getText (configOf _veh >> "displayName");
	private _msg = "";
	private _snd = "FD_CP_Clear_F";

	switch (_orderType) do {
		case "TAKEOFF": {
			(_subType splitString "|") params [["_rwy", "RWY"], ["_hdg", "000"]];
			_msg = if (_rwy == "PRESENT") then {
				format [localize "STR_DOM_MISSIONSTRING_2217", _atcName, _vName, _hdg]
			} else {
				format [localize "STR_DOM_MISSIONSTRING_2206", _atcName, _vName, _rwy, _hdg]
			};
			deleteMarkerLocal "d_atc_order_marker";
		};
		case "LANDING": {
			(_subType splitString "|") params [["_rwy", "RWY"], ["_hdg", "000"]];
			_msg = format [localize "STR_DOM_MISSIONSTRING_2207", _atcName, _vName, _rwy, _hdg];
			if (_targetPos isNotEqualTo []) then {
				deleteMarkerLocal "d_atc_order_marker";
				private _m = createMarkerLocal ["d_atc_order_marker", _targetPos];
				_m setMarkerTypeLocal "hd_end";
				_m setMarkerColorLocal "ColorWEST";
				_m setMarkerTextLocal format ["ATC LND: %1", _rwy];
			};
		};
		case "HOLD": {
			_msg = format [localize "STR_DOM_MISSIONSTRING_2208", _atcName, _vName, _subType];
			if (_targetPos isNotEqualTo []) then {
				deleteMarkerLocal "d_atc_order_marker";
				private _m = createMarkerLocal ["d_atc_order_marker", _targetPos];
				_m setMarkerTypeLocal "mil_circle";
				_m setMarkerColorLocal "ColorYellow";
				_m setMarkerTextLocal format ["ATC HOLD: %1", _subType];
			};
		};
		case "GOAROUND": {
			_msg = format [localize "STR_DOM_MISSIONSTRING_2209", _atcName, _vName];
			_snd = "FD_CP_Not_Clear_F";
			deleteMarkerLocal "d_atc_order_marker";
		};
		case "TARGET": {
			private _pos = if (!isNull _targetObj && {alive _targetObj}) then {getPosATLVisual _targetObj} else {_targetPos};
			private _grid = if (_pos isNotEqualTo []) then {mapGridPosition _pos} else {"---"};
			private _distKm = if (_pos isNotEqualTo []) then {((_veh distance2D _pos) / 1000) toFixed 1} else {"0.0"};
			private _hdg = if (_pos isNotEqualTo []) then {round (_veh getDir _pos)} else {0};
			private _hdgStr = format ["%1%2%3", ["", "0"] select (_hdg < 100), ["", "0"] select (_hdg < 10), _hdg];
			_msg = format [localize "STR_DOM_MISSIONSTRING_2210", _atcName, _vName, _subType, _grid, _distKm, _hdgStr];
			if (_pos isNotEqualTo [] && {isNull _targetObj || {!(_targetObj isKindOf "Air")}}) then {
				deleteMarkerLocal "d_atc_order_marker";
				private _m = createMarkerLocal ["d_atc_order_marker", _pos];
				_m setMarkerTypeLocal "mil_destroy";
				_m setMarkerColorLocal "ColorRed";
				private _mLbl = if (!isNull _targetObj) then {
					format ["ATC %1: %2", _subType, getText (configOf _targetObj >> "displayName")]
				} else {
					format ["ATC %1", _subType]
				};
				_m setMarkerTextLocal _mLbl;
			} else {
				deleteMarkerLocal "d_atc_order_marker";
			};
		};
		case "CLEAR": {
			_msg = format [localize "STR_DOM_MISSIONSTRING_2211", _atcName, _vName];
			deleteMarkerLocal "d_atc_order_marker";
		};
	};

	if (_msg isEqualTo "") exitWith {};
	if (_note isNotEqualTo "") then {
		_msg = format ["%1 — %2", _msg, _note];
	};

	playSound _snd;
	if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
		private _atcStyle = switch (_orderType) do {
			case "TAKEOFF": {"success"};
			case "HOLD";
			case "TARGET": {"warn"};
			case "GOAROUND": {"alert"};
			default {"info"};
		};
		[format ["ATC — %1", _orderType], _msg, _atcStyle, 10, "", "atc_msg"] call d_fnc_notify;
	};
	_veh vehicleChat _msg;
};
