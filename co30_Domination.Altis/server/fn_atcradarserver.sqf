// Central server-side ATC Flight Radar controller (operator seat lock, disconnect cleanup, orders, pilot requests)
#include "..\x_setup.sqf"

if (!isServer) exitWith {};
if (isNil "d_with_atcradar") then {d_with_atcradar = 1};
if (d_with_atcradar == 0) exitWith {};

params [["_action", "", [""]]];

if (isNil "d_atc_operators") then {d_atc_operators = createHashMap};
if (isNil "d_atc_op_meta") then {d_atc_op_meta = createHashMap};
if (isNil "d_atc_broadcast_cd") then {d_atc_broadcast_cd = createHashMap};

private _fnc_sideKey = {
	params ["_unit"];
	private _s = side (group _unit);
	if (_s == blufor) exitWith {"W"};
	if (_s == opfor) exitWith {"E"};
	"G"
};

private _fnc_isOpValid = {
	params ["_op", "_uid"];
	!isNull _op
	&& {alive _op
	&& {isPlayer _op
	&& {_op in allPlayers
	&& {getPlayerUID _op == _uid
	&& {!(_op getVariable ["xr_pluncon", false])
	&& {!(_op getVariable ["ace_isunconscious", false])}}}}}}
};

private _fnc_isVehOptOut = {
	params ["_veh"];
	private _pilot = currentPilot _veh;
	if (!isNull _pilot && {alive _pilot && {isPlayer _pilot && {_pilot getVariable ["d_atc_optout", false]}}}) exitWith {true};
	private _plCrew = (crew _veh) select {alive _x && {isPlayer _x}};
	if (_plCrew isEqualTo []) exitWith {false};
	(_plCrew findIf {!(_x getVariable ["d_atc_optout", false])}) == -1
};

private _fnc_notifySideStatus = {
	params ["_sKey", "_isOnline", ["_opName", ""], ["_excludeUnit", objNull]];
	private _owners = [];
	{
		if (alive _x && {isPlayer _x && {_x != _excludeUnit && {!(_x getVariable ["d_atc_optout", false])}}}) then {
			private _s = side (group _x);
			private _k = if (_s == blufor) then {"W"} else {if (_s == opfor) then {"E"} else {"G"}};
			if (_k == _sKey) then {
				_owners pushBackUnique (owner _x);
			};
		};
	} forEach (allPlayers - entities "HeadlessClient_F");
	if (_owners isNotEqualTo []) then {
		["STATUS", objNull, _isOnline, _opName] remoteExecCall ["d_fnc_atc_notify", _owners];
	};
};

private _fnc_clearSeat = {
	params ["_sKey", ["_notify", true]];
	private _prevMeta = d_atc_op_meta getOrDefault [_sKey, []];
	d_atc_op_meta deleteAt _sKey;
	d_atc_operators set [_sKey, [objNull, ""]];
	publicVariable "d_atc_operators";
	if (_notify && {_prevMeta isNotEqualTo []}) then {
		private _prevOp = _prevMeta # 0;
		private _prevName = if (count _prevMeta > 3) then {_prevMeta # 3} else {""};
		[_sKey, false, _prevName, _prevOp] call _fnc_notifySideStatus;
	};
};

private _fnc_startWatchdog = {
	if (!isNil "d_atc_watchdog" && {!scriptDone d_atc_watchdog}) exitWith {};
	d_atc_watchdog = [_fnc_notifySideStatus] spawn {
		scriptName "spawn_atc_watchdog";
		params ["_fnc_notify"];
		while {count d_atc_op_meta > 0} do {
			sleep 3;
			private _toFree = [];
			{
				_y params ["_op", "_uid", "", ["_opName", ""]];
				if (
					isNull _op
					|| {!alive _op
					|| {!isPlayer _op
					|| {!(_op in allPlayers)
					|| {getPlayerUID _op != _uid
					|| {_op getVariable ["xr_pluncon", false]
					|| {_op getVariable ["ace_isunconscious", false]}}}}}}
				) then {
					_toFree pushBack [_x, _op, _opName];
				};
			} forEach d_atc_op_meta;
			if (_toFree isNotEqualTo []) then {
				{
					_x params ["_sk"];
					d_atc_op_meta deleteAt _sk;
					d_atc_operators set [_sk, [objNull, ""]];
				} forEach _toFree;
				publicVariable "d_atc_operators";
				{
					_x params ["_sk", "_prevOp", "_prevName"];
					[_sk, false, _prevName, _prevOp] call _fnc_notify;
				} forEach _toFree;
			};
		};
	};
};

// ================= DISCONNECT CLEANUP (called from fn_playerdisconnected.sqf) =================
if (_action == "DISCONNECT") exitWith {
	params ["", ["_uid", "", [""]], ["_ownerId", -1]];
	if (_uid isEqualTo "" && {_ownerId isEqualTo -1}) exitWith {};
	private _toFree = [];
	{
		_y params ["_op", "_opUid", "_opOwner"];
		if ((_uid isNotEqualTo "" && {_opUid == _uid}) || {_ownerId isEqualType 0 && {_ownerId > 0 && {_opOwner == _ownerId}}} || {isNull _op}) then {
			_toFree pushBack _x;
		};
	} forEach d_atc_op_meta;
	if (_toFree isNotEqualTo []) then {
		{
			[_x] call _fnc_clearSeat;
		} forEach _toFree;
		diag_log ["DOM ATC Radar: released ATC seat on player disconnect for UID", _uid];
	};
};

// ================= PILOT KILLED CLEANUP (before isPlayer check, as dead unit may lose isPlayer) =================
if (_action == "PILOT_KILLED") exitWith {
	params ["", ["_caller", objNull, [objNull]], ["_veh", objNull, [objNull]]];
	if (isNull _veh || {!(_veh isKindOf "Air")}) exitWith {};
	if (isMultiplayer && {isRemoteExecuted && {!isNull _caller && {alive _caller && {remoteExecutedOwner != owner _caller}}}}) exitWith {};
	private _aliveCrew = (crew _veh) select {alive _x && {isPlayer _x && {_x != _caller}}};
	if (_aliveCrew isEqualTo [] || {!alive _veh || {currentPilot _veh == _caller || {isNull (currentPilot _veh) || {!alive (currentPilot _veh)}}}}) then {
		_veh setVariable ["d_atc_order", nil, true];
		_veh setVariable ["d_atc_req", nil, true];
	};
};

// ================= RELEASE ATC SEAT (before isPlayer check, as dead/respawning unit may lose isPlayer/owner) =================
if (_action == "RELEASE") exitWith {
	params ["", ["_caller", objNull, [objNull]], ["_uid", "", [""]]];
	if (_uid isEqualTo "" && {!isNull _caller && {isPlayer _caller}}) then {
		_uid = getPlayerUID _caller;
	};
	private _remOwner = if (isMultiplayer && {isRemoteExecuted}) then {remoteExecutedOwner} else {-1};
	private _toFree = [];
	{
		_y params ["_op", "_opUid", "_opOwner"];
		if (
			(!isNull _caller && {_op == _caller})
			|| {_uid isNotEqualTo "" && {_opUid == _uid}}
			|| {_remOwner > 0 && {_opOwner == _remOwner}}
			|| {!([_op, _opUid] call _fnc_isOpValid)}
		) then {
			_toFree pushBack _x;
		};
	} forEach d_atc_op_meta;
	if (_toFree isNotEqualTo []) then {
		{
			[_x] call _fnc_clearSeat;
		} forEach _toFree;
	};
};

// All remaining actions require a valid remote player caller
params ["", ["_caller", objNull, [objNull]]];
if (isNull _caller || {!isPlayer _caller}) exitWith {};
if (isMultiplayer && {isRemoteExecuted && {remoteExecutedOwner != owner _caller}}) exitWith {};

private _sKey = [_caller] call _fnc_sideKey;
private _callerUid = getPlayerUID _caller;
private _callerName = ((name _caller) splitString (toString [10, 13])) joinString " ";

// ================= CLAIM ATC SEAT =================
if (_action == "CLAIM") exitWith {
	if (!alive _caller || {_caller getVariable ["xr_pluncon", false] || {_caller getVariable ["ace_isunconscious", false]}}) exitWith {};

	private _curMeta = d_atc_op_meta getOrDefault [_sKey, []];
	if (_curMeta isNotEqualTo []) then {
		_curMeta params ["_curOp", "_curUid"];
		if !([_curOp, _curUid] call _fnc_isOpValid) then {
			[_sKey] call _fnc_clearSeat;
			_curMeta = [];
		};
	};

	if (_curMeta isEqualTo [] || {(_curMeta # 0) == _caller}) then {
		private _isNewClaim = (_curMeta isEqualTo []);
		d_atc_op_meta set [_sKey, [_caller, _callerUid, owner _caller, _callerName]];
		d_atc_operators set [_sKey, [_caller, _callerName]];
		publicVariable "d_atc_operators";
		call _fnc_startWatchdog;
		if (_isNewClaim) then {
			[_sKey, true, _callerName, _caller] call _fnc_notifySideStatus;
		};
	};
};

// ================= ATC ORDER TO AIRCRAFT =================
if (_action == "ORDER") exitWith {
	params [
		"",
		"",
		["_veh", objNull, [objNull]],
		["_orderType", "", [""]],
		["_targetPos", [], [[]]],
		["_targetObj", objNull, [objNull]],
		["_subType", "", [""]],
		["_note", "", [""]]
	];

	// Must be the active ATC operator for this side
	private _curMeta = d_atc_op_meta getOrDefault [_sKey, []];
	if (_curMeta isEqualTo [] || {(_curMeta # 0) != _caller}) exitWith {};
	if (isNull _veh || {!alive _veh || {!(_veh isKindOf "Air")}}) exitWith {};
	if !(_orderType in ["TAKEOFF", "LANDING", "HOLD", "GOAROUND", "TARGET", "CLEAR"]) exitWith {};

	// Verify target aircraft has friendly player crew and has not opted out of ATC
	if ([_veh] call _fnc_isVehOptOut) exitWith {};
	private _plCrew = (crew _veh) select {alive _x && {isPlayer _x && {[_x] call _fnc_sideKey == _sKey && {!(_x getVariable ["d_atc_optout", false])}}}};
	if (_plCrew isEqualTo []) exitWith {};

	_subType = ((_subType splitString (toString [10, 13])) joinString " ") select [0, 32];
	_note = ((_note splitString (toString [10, 13])) joinString " ") select [0, 80];

	if (_orderType == "CLEAR") then {
		_veh setVariable ["d_atc_order", nil, true];
		_veh setVariable ["d_atc_req", nil, true];
	} else {
		private _orderData = [_orderType, _subType, _targetPos, _targetObj, _note, _callerName, serverTime];
		_veh setVariable ["d_atc_order", _orderData, true];
		_veh setVariable ["d_atc_req", nil, true];
	};

	private _owners = [];
	{
		_owners pushBackUnique (owner _x);
	} forEach _plCrew;

	["ORDER", _veh, _orderType, _subType, _targetPos, _targetObj, _note, _callerName] remoteExecCall ["d_fnc_atc_notify", _owners];
};

// ================= BROADCAST TO ALL FRIENDLY AIRCRAFT =================
if (_action == "BROADCAST") exitWith {
	params ["", "", ["_msg", "", [""]]];
	private _curMeta = d_atc_op_meta getOrDefault [_sKey, []];
	if (_curMeta isEqualTo [] || {(_curMeta # 0) != _caller}) exitWith {};

	private _lastCd = d_atc_broadcast_cd getOrDefault [_sKey, -10];
	if (time - _lastCd < 4) exitWith {};
	d_atc_broadcast_cd set [_sKey, time];

	_msg = ((_msg splitString (toString [10, 13])) joinString " ") select [0, 100];
	if (_msg isEqualTo "") exitWith {};

	private _owners = [];
	{
		if (alive _x && {isPlayer _x && {[_x] call _fnc_sideKey == _sKey && {!(_x getVariable ["d_atc_optout", false])}}}) then {
			private _v = vehicle _x;
			if (_v != _x && {_v isKindOf "Air" && {!(_v isKindOf "ParachuteBase")}}) then {
				_owners pushBackUnique (owner _x);
			};
		};
	} forEach (allPlayers - entities "HeadlessClient_F");

	if (_owners isNotEqualTo []) then {
		["BROADCAST", objNull, _msg, _callerName] remoteExecCall ["d_fnc_atc_notify", _owners];
	};
};

// ================= PILOT REQUEST / ACKNOWLEDGE =================
if (_action == "PILOT_REQ") exitWith {
	params ["", "", ["_reqType", "", [""]]];
	private _veh = vehicle _caller;
	if (_veh == _caller || {!alive _veh || {!(_veh isKindOf "Air") || {_veh isKindOf "ParachuteBase"}}}) exitWith {};

	if (_reqType == "ACK_CLEAR") exitWith {
		_veh setVariable ["d_atc_order", nil, true];
		_veh setVariable ["d_atc_req", nil, true];
	};

	if !(_reqType in ["REQ_TAKEOFF", "REQ_LANDING"]) exitWith {};
	if (_caller getVariable ["d_atc_optout", false]) exitWith {};

	private _curMeta = d_atc_op_meta getOrDefault [_sKey, []];
	if (_curMeta isEqualTo []) exitWith {};
	_curMeta params ["_op", "_opUid"];
	if !([_op, _opUid] call _fnc_isOpValid) exitWith {
		[_sKey] call _fnc_clearSeat;
	};

	// Rate-limit per aircraft (5s)
	private _prevReq = _veh getVariable ["d_atc_req", []];
	if (_prevReq isNotEqualTo [] && {serverTime - (_prevReq # 1) < 5}) exitWith {};

	_veh setVariable ["d_atc_req", [_reqType, serverTime, _callerName], true];

	private _vehName = getText (configOf _veh >> "displayName");
	["PING", _veh, _reqType, _callerName, _vehName] remoteExecCall ["d_fnc_atc_notify", owner _op];
};

// ================= PLAYER OPT-OUT SYNC (clear active order/request on opted-out aircraft) =================
if (_action == "OPTOUT_SYNC") exitWith {
	private _veh = vehicle _caller;
	if (_veh == _caller || {!alive _veh || {!(_veh isKindOf "Air") || {_veh isKindOf "ParachuteBase"}}}) exitWith {};
	if ([_veh] call _fnc_isVehOptOut) then {
		_veh setVariable ["d_atc_order", nil, true];
		_veh setVariable ["d_atc_req", nil, true];
	};
};
