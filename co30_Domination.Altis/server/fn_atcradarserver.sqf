// Central server-side ATC Flight Radar controller (operator seat lock, disconnect cleanup, orders, pilot requests, auto-clear, event log, assist score)
#include "..\x_setup.sqf"

if (!isServer) exitWith {};
if (isNil "d_with_atcradar") then {d_with_atcradar = 1};
if (d_with_atcradar == 0) exitWith {};

params [["_action", "", [""]]];

if (isNil "d_atc_operators") then {d_atc_operators = createHashMap};
if (isNil "d_atc_op_meta") then {d_atc_op_meta = createHashMap};
if (isNil "d_atc_broadcast_cd") then {d_atc_broadcast_cd = createHashMap};
if (isNil "d_atc_log") then {d_atc_log = createHashMap};
if (isNil "d_atc_active_orders") then {d_atc_active_orders = createHashMap};

private _fnc_sideKey = {
	params ["_unit"];
	private _s = side (group _unit);
	if (_s == blufor) exitWith {"W"};
	if (_s == opfor) exitWith {"E"};
	"G"
};

private _fnc_vehKey = {
	private _k = netId _this;
	if (_k isEqualTo "") then {_k = str _this};
	_k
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

private _fnc_pushLog = {
	params ["_sKey", "_msg", ["_colHex", "#cbd5e1"]];
	private _dt = date;
	private _hh = _dt # 3;
	private _mm = _dt # 4;
	private _tStr = format ["%1%2:%3%4", ["", "0"] select (_hh < 10), _hh, ["", "0"] select (_mm < 10), _mm];
	private _arr = d_atc_log getOrDefault [_sKey, []];
	_arr pushBack [_tStr, _msg select [0, 64], _colHex];
	if (count _arr > 6) then {
		_arr deleteRange [0, (count _arr) - 6];
	};
	d_atc_log set [_sKey, _arr];
	publicVariable "d_atc_log";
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
		[_sKey, format ["ATC OFFLINE: %1", _prevName], "#94a3b8"] call _fnc_pushLog;
		[_sKey, false, _prevName, _prevOp] call _fnc_notifySideStatus;
	};
};

private _fnc_startWatchdog = {
	if (!isNil "d_atc_watchdog" && {!scriptDone d_atc_watchdog}) exitWith {};
	d_atc_watchdog = [_fnc_notifySideStatus, _fnc_pushLog] spawn {
		scriptName "spawn_atc_watchdog";
		params ["_fnc_notify", "_fnc_log"];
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
					[_sk, format ["ATC OFFLINE: %1", _prevName], "#94a3b8"] call _fnc_log;
					[_sk, false, _prevName, _prevOp] call _fnc_notify;
				} forEach _toFree;
			};
		};
	};
};

private _fnc_startOrderWatchdog = {
	if (!isNil "d_atc_order_watchdog" && {!scriptDone d_atc_order_watchdog}) exitWith {};
	d_atc_order_watchdog = [_fnc_pushLog, _fnc_isOpValid] spawn {
		scriptName "spawn_atc_order_watchdog";
		params ["_fnc_log", "_fnc_opValid"];
		while {count d_atc_active_orders > 0} do {
			sleep 1.5;
			private _toRemove = [];
			{
				_y params ["_veh", "_sKey", "_oType", "_subType", "_tPos", "_tObj", "_tgtName", "_opUnit", "_opUid", "_opName", "_ordTime", "_hadLiveObj"];

				if (isNull _veh || {!alive _veh}) then {
					_toRemove pushBack _x;
				} else {
					private _curOrd = _veh getVariable ["d_atc_order", []];
					if (_curOrd isEqualTo [] || {(_curOrd # 6) != _ordTime}) then {
						_toRemove pushBack _x;
					} else {
						private _plCrew = (crew _veh) select {alive _x && {isPlayer _x && {!(_x getVariable ["d_atc_optout", false])}}};
						if (_plCrew isEqualTo []) then {
							_toRemove pushBack _x;
						} else {
							private _pilot = currentPilot _veh;
							private _pName = if (!isNull _pilot && {alive _pilot}) then {name _pilot} else {name (_plCrew # 0)};
							private _owners = [];
							{_owners pushBackUnique (owner _x)} forEach _plCrew;

							if (_oType == "TARGET" && {_hadLiveObj && {isNull _tObj || {!alive _tObj}}}) then {
								_veh setVariable ["d_atc_order", nil, true];
								_toRemove pushBack _x;
								["AUTO_COMPLETE", _veh, "TARGET_DESTROYED", _tgtName] remoteExecCall ["d_fnc_atc_notify", _owners];
								[_sKey, format ["SPLASH: %1 destroyed %2", _pName, _tgtName], "#56f58c"] call _fnc_log;

								// Award ATC Assist score & notify active operator (prevent self-farming if operator is inside same aircraft)
								if ([_opUnit, _opUid] call _fnc_opValid && {vehicle _opUnit != _veh}) then {
									if (d_with_ranked || {d_database_found}) then {
										_opUnit addScore 3;
										[17, 3] remoteExecCall ["d_fnc_scoreadded", _opUnit];
									};
									["EVENT", objNull, "TARGET_DESTROYED", _pName, _tgtName] remoteExecCall ["d_fnc_atc_notify", owner _opUnit];
								};
							} else {
								if (_oType == "LANDING" && {(serverTime - _ordTime) >= 6 && {_tPos isNotEqualTo [] && {isTouchingGround _veh && {(speed _veh) < 12 && {((getPosATL _veh) # 2) < 3 && {(_veh distance2D _tPos) < 350}}}}}}) then {
									_veh setVariable ["d_atc_order", nil, true];
									_toRemove pushBack _x;
									["AUTO_COMPLETE", _veh, "LANDED", ""] remoteExecCall ["d_fnc_atc_notify", _owners];
									[_sKey, format ["LANDED: %1 on deck", _pName], "#5cd8ff"] call _fnc_log;
								} else {
									if (_oType == "TAKEOFF" && {(serverTime - _ordTime) >= 6 && {!(isTouchingGround _veh) && {((getPosATL _veh) # 2) >= 25}}}) then {
										_veh setVariable ["d_atc_order", nil, true];
										_toRemove pushBack _x;
										[_sKey, format ["AIRBORNE: %1 departed", _pName], "#56f58c"] call _fnc_log;
									};
								};
							};
						};
					};
				};
			} forEach d_atc_active_orders;

			{
				d_atc_active_orders deleteAt _x;
			} forEach _toRemove;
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
		d_atc_active_orders deleteAt (_veh call _fnc_vehKey);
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
			[_sKey, format ["ATC ONLINE: %1", _callerName], "#56f58c"] call _fnc_pushLog;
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

	private _pilot = currentPilot _veh;
	private _pName = if (!isNull _pilot && {alive _pilot}) then {name _pilot} else {name (_plCrew # 0)};

	if (_orderType == "CLEAR") then {
		_veh setVariable ["d_atc_order", nil, true];
		_veh setVariable ["d_atc_req", nil, true];
		d_atc_active_orders deleteAt (_veh call _fnc_vehKey);
		[_sKey, format ["CLR: %1 order cleared", _pName], "#94a3b8"] call _fnc_pushLog;
	} else {
		private _ordTime = serverTime;
		private _orderData = [_orderType, _subType, _targetPos, _targetObj, _note, _callerName, _ordTime];
		_veh setVariable ["d_atc_order", _orderData, true];
		_veh setVariable ["d_atc_req", nil, true];

		private _hadLiveObj = !isNull _targetObj && {alive _targetObj};
		private _tgtName = if (_hadLiveObj) then {getText (configOf _targetObj >> "displayName")} else {_subType};
		if ((_orderType == "TARGET" && {_hadLiveObj}) || {_orderType in ["LANDING", "TAKEOFF"]}) then {
			d_atc_active_orders set [_veh call _fnc_vehKey, [_veh, _sKey, _orderType, _subType, _targetPos, _targetObj, _tgtName, _caller, _callerUid, _callerName, _ordTime, _hadLiveObj]];
			call _fnc_startOrderWatchdog;
		} else {
			d_atc_active_orders deleteAt (_veh call _fnc_vehKey);
		};

		private _logCol = switch (_orderType) do {
			case "TAKEOFF": {"#56f58c"};
			case "LANDING": {"#5cd8ff"};
			case "HOLD": {"#ffd652"};
			case "GOAROUND": {"#ff5c57"};
			case "TARGET": {"#ffaa3b"};
			default {"#cbd5e1"};
		};
		private _logSub = (_subType splitString "|") param [0, ""];
		private _logMsg = if (_orderType == "TARGET") then {
			format ["TGT %1 -> %2 (%3)", _pName, _logSub, if (_hadLiveObj) then {_tgtName} else {"POS"}]
		} else {
			format ["%1 -> %2 %3", _orderType, _pName, _logSub]
		};
		[_sKey, _logMsg, _logCol] call _fnc_pushLog;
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

	[_sKey, format ["ALL: %1", _msg], "#7dd3fc"] call _fnc_pushLog;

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

// ================= PILOT REQUEST / STATUS / ACKNOWLEDGE =================
if (_action == "PILOT_REQ") exitWith {
	params ["", "", ["_reqType", "", [""]]];
	private _veh = vehicle _caller;
	if (_veh == _caller || {!alive _veh || {!(_veh isKindOf "Air") || {_veh isKindOf "ParachuteBase"}}}) exitWith {};

	if (_reqType == "ACK_CLEAR") exitWith {
		_veh setVariable ["d_atc_order", nil, true];
		_veh setVariable ["d_atc_req", nil, true];
		d_atc_active_orders deleteAt (_veh call _fnc_vehKey);
		[_sKey, format ["ACK: %1 cleared order", _callerName], "#94a3b8"] call _fnc_pushLog;
	};

	if !(_reqType in ["REQ_TAKEOFF", "REQ_LANDING", "REQ_TARGET", "STATUS_RTB"]) exitWith {};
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

	private _rqShort = switch (_reqType) do {
		case "REQ_TAKEOFF": {"REQ T/O"};
		case "REQ_LANDING": {"REQ LND"};
		case "REQ_TARGET": {"RDY TGT"};
		case "STATUS_RTB": {"RTB"};
		default {_reqType};
	};
	private _rqCol = switch (_reqType) do {
		case "STATUS_RTB": {"#c084fc"};
		case "REQ_TARGET": {"#ffaa3b"};
		default {"#ffd652"};
	};
	[_sKey, format ["%1: %2", _rqShort, _callerName], _rqCol] call _fnc_pushLog;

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
		d_atc_active_orders deleteAt (_veh call _fnc_vehKey);
	};
};
