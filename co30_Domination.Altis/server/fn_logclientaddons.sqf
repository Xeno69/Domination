// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

params [
	["_pl", objNull, [objNull]],
	["_modsStr", "", [""]],
	["_addonsStr", "", [""]]
];

if (isNull _pl || {!isPlayer _pl}) exitWith {};

private _owner = if (isRemoteExecuted) then {remoteExecutedOwner} else {owner _pl};
if (isMultiplayer && {isRemoteExecuted && {_owner != owner _pl}}) exitWith {};

private _uid = getPlayerUID _pl;
if (_uid isEqualTo "") then {_uid = "unknown"};
private _name = ((name _pl) splitString (toString [10, 13])) joinString " ";

// Clamp payload sizes to protect server memory and RPT disk I/O
_modsStr = _modsStr select [0, 8192];
_addonsStr = _addonsStr select [0, 131072];

private _startWorker = false;

isNil {
	if (isNil "d_client_addons_logged") then {
		d_client_addons_logged = createHashMap;
	};
	private _connKey = format ["%1_%2", _uid, _owner];
	if !(_connKey in d_client_addons_logged) then {
		if (count d_client_addons_logged > 512) then {
			d_client_addons_logged = createHashMap;
		};
		d_client_addons_logged set [_connKey, true];

		if (isNil "d_client_addons_queue") then {
			d_client_addons_queue = [];
		};
		if (count d_client_addons_queue < 64) then {
			d_client_addons_queue pushBack [_name, _uid, _modsStr, _addonsStr];
			if (isNil "d_client_addons_worker_running" || {!d_client_addons_worker_running}) then {
				d_client_addons_worker_running = true;
				_startWorker = true;
			};
		};
	};
};

if (!_startWorker) exitWith {};

0 spawn {
	scriptName "spawn_logclientaddons";

	if (isNil "d_server_addons_hm") then {
		d_server_addons_hm = createHashMap;
		private _srvAddons = activatedAddons;
		for "_i" from 0 to (count _srvAddons - 1) do {
			d_server_addons_hm set [toLower (_srvAddons # _i), true];
			if ((_i mod 250) == 249) then {uiSleep 0.05};
		};
	};

	private _fnc_chunkLines = {
		params ["_items", ["_maxLen", 720]];
		private _lines = [];
		private _cur = "";
		{
			private _item = _x select [0, 160];
			private _sep = ["", ", "] select (_cur isNotEqualTo "");
			if (_cur isNotEqualTo "" && {count _cur + count _sep + count _item > _maxLen}) then {
				_lines pushBack _cur;
				_cur = _item;
			} else {
				_cur = _cur + _sep + _item;
			};
		} forEach _items;
		if (_cur isNotEqualTo "") then {
			_lines pushBack _cur;
		};
		_lines
	};

	private _nlChars = toString [10, 13];
	private _done = false;

	while {!_done} do {
		while {d_client_addons_queue isNotEqualTo []} do {
			(d_client_addons_queue deleteAt 0) params ["_name", "_uid", "_modsStr", "_addonsStr"];

			private _mods = ((_modsStr splitString _nlChars) joinString " ") splitString "|";
			if (count _mods > 128) then {_mods resize 128};

			private _addons = ((_addonsStr splitString _nlChars) joinString "") splitString "|";
			if (count _addons > 4096) then {_addons resize 4096};

			private _totalAddons = count _addons;
			private _extraAddons = [];
			private _matchedCount = 0;

			// Diff against server addons in small yielded batches to prevent frame spikes
			for "_i" from 0 to (_totalAddons - 1) do {
				private _a = _addons # _i;
				if ((toLower _a) in d_server_addons_hm) then {
					_matchedCount = _matchedCount + 1;
				} else {
					_extraAddons pushBack _a;
				};
				if ((_i mod 200) == 199) then {uiSleep 0.05};
			};

			_extraAddons sort true;

			diag_log format [
				"[DOM ClientAddons] Player: %1 (UID: %2) | Mods: %3 | Addons: %4 (server-matched: %5, client-only: %6)",
				_name, _uid, count _mods, _totalAddons, _matchedCount, count _extraAddons
			];
			uiSleep 0.1;

			if (_mods isNotEqualTo []) then {
				private _modLines = [_mods, 720] call _fnc_chunkLines;
				private _cnt = count _modLines;
				{
					diag_log format ["[DOM ClientAddons] %1 (%2) | Mods (%3/%4): %5", _name, _uid, _forEachIndex + 1, _cnt, _x];
					uiSleep 0.1;
				} forEach _modLines;
			};

			if (_extraAddons isNotEqualTo []) then {
				private _extraLines = [_extraAddons, 720] call _fnc_chunkLines;
				private _cnt = count _extraLines;
				{
					diag_log format ["[DOM ClientAddons] %1 (%2) | Client-only addons (%3/%4): %5", _name, _uid, _forEachIndex + 1, _cnt, _x];
					uiSleep 0.1;
				} forEach _extraLines;
			};

			uiSleep 0.25;
		};

		isNil {
			if (d_client_addons_queue isEqualTo []) then {
				d_client_addons_worker_running = false;
				_done = true;
			};
		};
	};
};
