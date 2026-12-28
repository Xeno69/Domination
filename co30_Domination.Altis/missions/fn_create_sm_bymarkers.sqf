// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

// example, number must be unique (d_smm|uniqe number|), otherwise it will overwrite the previous entry
// d_smm|1|convoy|start
// d_smm|1|convoy|end
// d_smm|33|convoy|start
// d_smm|33|convoy|end
// d_smm|21|stealflag|flag|1|smarmor|1|2|1|1|400|true|sminf|1|2|300|false
// d_smm|21|stealflag|flag|2
// d_smm|21|stealflag|flag|3
// d_smm|21|stealflag|flag|4
// d_smm|21|stealflag|flag|5
// d_smm|21|stealflag|smarmor|1|2|1|1|400|true
// |1|2|1|1|400|true = 1 aa vehicle group| 2 tracked apc groups| 1 tank group| 1 vehicle per group| placed in 400m radius| do patrol
// d_smm|21|stealflag|sminf|1|2|300|false
// |1|2|300|false = 1 specops group| 2 normal inf groups| placed in 300m radius| do not patrol
// d_smm|8|tankdepot|tank|1
// d_smm|8|tankdepot|tank|2
// d_smm|8|tankdepot|tank|3
// d_smm|8|tankdepot|tank|4
// d_smm|8|tankdepot|tank|5
// d_smm|8|tankdepot|smarmor|1|2|1|1|400|true
// d_smm|8|tankdepot|sminf|1|2|300|true
// d_smm|23|arrest
// d_smm|24|artibase
// d_smm|8|deliver
// d_smm|41|evac|time|15
// |15 = number of minutes to wait before ai attack pilots
// d_smm|49|radiotower
// d_smm|50|radiotower|smarmor|1|2|1|1|400|true|sminf|1|2|300|false
// d_smm|77|prisoners
// d_smm|71|stealchopper
// d_smm|72|stealtank
// d_smm|73|stealplane
// d_smm|66|specops|radius|50
// d_smm|173|eliminateofficer
// d_smm|174|eliminategovmember
// d_smm|81|fuelstation
// d_smm|82|transformer
// d_smm|83|barracks
// d_smm|84|hangar
// d_smm|175|eliminatesniper
// d_smm|512|cargotruck
// d_smm|12|minesland
// d_smm|12|minesnaval
// d_smm|19|artycannon
// d_smm|667|dataterminal
// d_smm|668|device
// d_smm|669|sam
// d_smm|670|cache
// d_smm|671|trucks
// d_smm|701|gleak
// d_smm|801|scud
// d_smm|100|boatraid  (one or more marker: d_smm|100|boatraid|boat|1, |boat|2, ...)
// d_smm|101|downeduav  (optional: d_smm|101|downeduav|radius|250)
// d_smm|102|searescue
// d_smm|103|ewjammer  (optional: d_smm|103|ewjammer|radius|1500)
// d_smm|104|uplink  (optional: d_smm|104|uplink|time|4)
// d_smm|105|blackbox  (optional: d_smm|105|blackbox|radius|150)
// d_smm|106|mortarpit
// d_smm|107|helipadraid  (optional: d_smm|107|helipadraid|time|12)
// d_smm|108|iedworkshop  (optional: d_smm|108|iedworkshop|radius|150)

d_sm_hash = createHashMap;

private _dallsidemissions = [];

private _smtypes = ["convoy", "stealflag", "tankdepot", "arrest", "artibase", "deliver", "evac", "radiotower", "prisoners",
	"stealapc", "stealchopper", "stealtank", "stealplane", "specops", "eliminateofficer", "eliminategovmember", "fuelstation",
	"transformer", "barracks", "hangar", "eliminatesniper", "cargotruck", "minesland", "minesnaval", "dataterminal", "device",
	"sam", "cache", "trucks", "artycannon", "gleak", "farp", "scud",
	"boatraid", "downeduav", "searescue", "ewjammer", "uplink", "blackbox", "mortarpit", "helipadraid", "iedworkshop"] apply {toLowerANSI _x};
private _subtypes = ["start", "end", "flag", "tank", "time", "radius", "boat"] apply {toLowerANSI _x};

private _infhelper_fnc = {
	params ["_fidx", "_marar", "_curpos"];
	["specops", parseNumber (_marar # (_fidx + 1)), "allmen", parseNumber (_marar # (_fidx + 2)), _curpos, parseNumber (_marar # (_fidx + 3)), _marar # (_fidx + 4) == "true"]
};

private _armorhelper_fnc = {
	params ["_fidx", "_marar", "_curpos"];
	["aa", parseNumber (_marar # (_fidx + 1)), "tracked_apc", parseNumber (_marar # (_fidx + 2)), "tank", parseNumber (_marar # (_fidx + 3)), _curpos, parseNumber (_marar # (_fidx + 4)), parseNumber (_marar # (_fidx + 5)), _marar # (_fidx + 6) == "true"]
};

private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf || {d_ws}}}}}}}}}};

private _sm_markers = allMapMarkers select {_x find "d_smm|" == 0};
private _sm_entries = _sm_markers apply {[_x, markerPos _x, markerDir _x]};

// Fallback position arrays for Altis (Coop only) when an older mission.sqm does not contain the new side mission markers (boatraid 75/76 and >= 200)
// Coordinates converted from mission.sqm [x, z, y] -> SQF [x, y, 0]
if (toLowerANSI worldName == "altis" && {!d_tt_ver}) then {
	private _existing_ids = createHashMap;
	{
		private _parts = _x splitString "|";
		if (count _parts > 1) then {
			_existing_ids set [parseNumber (_parts # 1), true];
		};
	} forEach _sm_markers;

	private _altis_fallback_sms = [
		["d_smm|75|boatraid", [21575.699, 12743.69, 0], 265.297],
		["d_smm|76|boatraid", [2928.2649, 18701.279, 0], 265.297],
		["d_smm|201|downeduav", [12515.533, 18173.869, 0], 313.99994],
		["d_smm|202|downeduav", [11497.062, 22239.344, 0], 313.99994],
		["d_smm|210|searescue", [18580.436, 20207.01, 0], 265.297],
		["d_smm|211|searescue", [3686.564, 16510.455, 0], 265.297],
		["d_smm|220|ewjammer", [9357.0898, 13141.848, 0], 313.99994],
		["d_smm|221|ewjammer", [19045.232, 11436.1, 0], 313.99994],
		["d_smm|230|uplink", [10873.92, 9554.2178, 0], 313.99994],
		["d_smm|231|uplink", [7218.8862, 13473.869, 0], 313.99994],
		["d_smm|240|blackbox", [9204.4844, 14377.672, 0], 313.99994],
		["d_smm|241|blackbox", [8654.0986, 22948.172, 0], 313.99994],
		["d_smm|250|mortarpit", [10094.005, 14039.201, 0], 313.99994],
		["d_smm|251|mortarpit", [14430.428, 22760.797, 0], 313.99994],
		["d_smm|260|helipadraid", [16125.943, 20977.715, 0], 313.99994],
		["d_smm|261|helipadraid", [18823.227, 6208.9229, 0], 313.99994],
		["d_smm|270|iedworkshop", [19872.623, 14107.906, 0], 313.99994],
		["d_smm|271|iedworkshop", [5091.7959, 20328.439, 0], 313.99994]
	];

	{
		private _fb_parts = (_x # 0) splitString "|";
		if !((parseNumber (_fb_parts # 1)) in _existing_ids) then {
			_sm_entries pushBack _x;
		};
	} forEach _altis_fallback_sms;
};

#ifdef __DEBUG__
_eee = _sm_markers;
__TRACE_1("","_eee")
#endif

{
	_x params ["_curmar", "_curpos", "_curdir"];
	__TRACE_1("","_curmar")
	private _marar = _curmar splitString "|";
	__TRACE_1("","_marar")
	_marar params ["", "_idx" , "_smtype"];
	_smtype = toLowerANSI _smtype;
	__TRACE_1("","_smtype")
	
	if !(_smtype in _smtypes) then {
		private _msg = format ["Error: Side mission type %1 does not exist!!!!", _smtype];
		diag_log _msg;
		[0, _msg] call d_fnc_sideorsyschat;
		continue;
	};

	// Skip side mission types incompatible with TvT or mod/CDLC variants or missing unit/vehicle classes
	private _skip_sm = call {
		if (d_tt_ver && {_smtype in ["boatraid", "downeduav", "searescue", "ewjammer", "uplink", "blackbox", "mortarpit", "helipadraid", "iedworkshop"]}) exitWith {true};
		if (_smtype == "helipadraid" && {d_spe || {d_ifa3 || {isServer && {
			private _hc = if (d_gmcwg && {!isNil "d_airai_attack_chopper"} && {d_airai_attack_chopper isNotEqualTo []}) then {d_airai_attack_chopper # 0} else {missionNamespace getVariable ["d_sm_chopper", ""]};
			_hc isEqualTo "" || {!isClass (configFile >> "CfgVehicles" >> _hc)} || {_isNonVanilla && {(_hc select [0, 7]) in ["O_Heli_", "B_Heli_", "I_Heli_"]}}
		}}}}) exitWith {true};
		if (_smtype == "downeduav" && {_isNonVanilla}) exitWith {true};
		if (_smtype in ["ewjammer", "uplink"] && {d_spe || {d_ifa3 || {d_vn || {d_unsung}}}}) exitWith {true};
		if (_smtype == "mortarpit" && {d_gmcwg || {isServer && {_isNonVanilla && {
			private _vt = missionNamespace getVariable [format ["d_veh_a_%1", d_enemy_side_short], []];
			private _al = if (count _vt > 8) then {_vt # 8} else {[]};
			(_al findIf {_x isEqualType "" && {_x isNotEqualTo ""} && {isClass (configFile >> "CfgVehicles" >> _x)} && {_x isKindOf "StaticMortar"} && {!((_x select [0, 2]) in ["O_", "B_", "I_"])}}) == -1
		}}}}) exitWith {true};
		if (_smtype == "boatraid" && {d_spe || {d_ifa3 || {d_gmcwg || {d_csla || {d_rhs || {d_jsdf || {isServer && {isNil "d_sm_speedboat" || {d_sm_speedboat isEqualTo ""} || {!isClass (configFile >> "CfgVehicles" >> d_sm_speedboat)} || {_isNonVanilla && {((d_sm_speedboat select [0, 2]) in ["O_", "B_", "I_"])}}}}}}}}}}) exitWith {true};
		if (_smtype == "searescue" && {d_spe || {d_ifa3 || {d_gmcwg || {d_csla || {d_rhs || {d_jsdf || {d_pracs || {isServer && {isNil "d_sm_speedboat" || {d_sm_speedboat isEqualTo ""} || {!isClass (configFile >> "CfgVehicles" >> d_sm_speedboat)} || {isNil "d_sm_pilottype"} || {d_sm_pilottype isEqualTo ""} || {!isClass (configFile >> "CfgVehicles" >> d_sm_pilottype)} || {_isNonVanilla && {((d_sm_speedboat select [0, 2]) in ["O_", "B_", "I_"]) || {((d_sm_pilottype select [0, 2]) in ["O_", "B_", "I_"])}}}}}}}}}}}}) exitWith {true};
		if (_smtype == "blackbox" && {d_ifa3}) exitWith {true};
		false
	};
	if (_skip_sm) then {
		diag_log format ["DOM create_sm_bymarkers: skipping %1 (not supported in current mod/DLC/mode variant)", _smtype];
		continue;
	};
	
	private _subtype = "";
	private _subtypeidx = -1;
	for "_i" from 3 to (count _marar - 1) do {
		private _str = toLowerANSI (_marar # _i);
		if (_str in _subtypes) exitWith {
			_subtype = _str;
			_subtypeidx = _i;
		};
	};
	__TRACE_2("","_subtype","_subtypeidx")
	
	private "_onesmar";
	
	_idx = parseNumber _idx;
	
	if !(_idx in d_sm_hash) then {
		_dallsidemissions pushBack (_idx + 50000);
		private _smposis = if (_smtype == "convoy") then {
			[[], []]
		} else {
			[]
		};

		_onesmar = [_idx, _smtype, _smposis, [], [], "", "", -4.5]; // array idx 2 = sm positions like convoy start/end or flags or tanks, etc; idx 3 = armor positions, idx 4 = inf positions, client only: idx 5 = d_cur_sm_txt, idx 7 = d_current_mission_resolved_text
	} else {
		_onesmar = d_sm_hash get _idx;
	};
	
	if (isServer) then {
		private _fidx = _marar find "smarmor";
		if (_fidx != -1) then {
			if (_marar # (_fidx + 1) == "no") then {
				_onesmar set [3, false];
			} else {
				(_onesmar # 3) pushBack ([_fidx, _marar, _curpos] call _armorhelper_fnc);
			};
		};
		_fidx = _marar find "sminf";
		if (_fidx != -1) then {
			if (_marar # (_fidx + 1) == "no") then {
				_onesmar set [4, false];
			} else {
				(_onesmar # 4) pushBack ([_fidx, _marar, _curpos] call _infhelper_fnc);
			};
		};
	};
	
	call {
		if (_smtype == "convoy") exitWith {
			call {
				if (_subtype == "start") exitWith {
					(_onesmar # 2) set [0, _curpos];
					_onesmar set [7, _curdir];
					if (hasInterface) then {
						_onesmar set [5, "1801"]; // only the number of the STR_DOM_MISSIONSTRING, so 1801 means it will localize "STR_DOM_MISSIONSTRING_1801"
						_onesmar set [6, "753"];
					};
				};
				if (_subtype == "end") exitWith {
					(_onesmar # 2) set [1, _curpos];
				};
			};
		};
		
		if (_smtype == "stealflag") exitWith {
			call {
				if (_subtype == "flag") exitWith {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "775"];
						_onesmar set [6, "776"];
					};
				};
			};
		};
		
		if (_smtype == "tankdepot") exitWith {
			call {
				if (_subtype == "tank") exitWith {
					(_onesmar # 2) pushBack [_curpos, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1810"];
						_onesmar set [6, "767"];
					};
				};
			};
		};
		
		if (_smtype == "arrest") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1800"];
						_onesmar set [6, "792"];
					};
				};
			};
		};
		
		if (_smtype == "artibase") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1448"];
						_onesmar set [6, "810"];
					};
				};
			};
		};
		
		if (_smtype == "deliver") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					(_onesmar # 2) pushBack (markerPos "d_sm_loga");
					(_onesmar # 2) pushBack _curpos;
					_onesmar set [7, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1664"];
						_onesmar set [6, "1665"];
					};
				};
			};
		};
		
		if (_smtype == "evac") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					_onesmar set [7, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1803"];
						_onesmar set [6, "812"];
					};
				};
				if (_subtype == "time") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};
		
		if (_smtype == "radiotower") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1815"];
						_onesmar set [6, "727"];
					};
				};
			};
		};
		
		if (_smtype == "prisoners") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1805"];
						_onesmar set [6, "789"];
					};
				};
			};
		};
		
		if (_smtype == "stealchopper") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1809"];
						_onesmar set [6, "796"];
					};
				};
			};
		};
		
		if (_smtype == "stealapc") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1819"];
						_onesmar set [6, "1551"];
					};
				};
			};
		};
		
		if (_smtype == "stealtank") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1808"];
						_onesmar set [6, "769"];
					};
				};
			};
		};
		
		if (_smtype == "stealplane") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1807"];
						_onesmar set [6, "750"];
					};
				};
			};
		};
		
		if (_smtype == "specops") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1806"];
						_onesmar set [6, "760"];
					};
				};
				if (_subtype == "radius") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)))
					};
				};
			};
		};
		
		if (_smtype == "eliminateofficer") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1813"];
						_onesmar set [6, "729"];
					};
				};
			};
		};
		
		if (_smtype == "eliminategovmember") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1817"];
						_onesmar set [6, "729"];
					};
				};
			};
		};
		
		if (_smtype == "eliminatesniper") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1814"];
						_onesmar set [6, "1545"];
					};
				};
			};
		};
		
		if (_smtype == "fuelstation") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "757"];
						_onesmar set [6, "758"];
					};
				};
			};
		};
		
		if (_smtype == "transformer") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1804"];
						_onesmar set [6, "741"];
					};
				};
			};
		};
		
		if (_smtype == "barracks") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "816"];
						_onesmar set [6, "817"];
					};
				};
			};
		};
		
		if (_smtype == "hangar") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "814"];
						_onesmar set [6, "815"];
					};
				};
			};
		};
		
		if (_smtype == "cargotruck") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "858"];
						_onesmar set [6, "787"];
					};
				};
			};
		};
		
		if (_smtype == "minesland") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1666a"];
						_onesmar set [6, "1667"];
					};
				};
			};
		};
		
		if (_smtype == "minesnaval") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1666"];
						_onesmar set [6, "1667"];
					};
				};
			};
		};
		
		if (_smtype == "artycannon") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1811"];
						_onesmar set [6, "731"];
					};
				};
			};
		};
		
		if (_smtype == "dataterminal") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1841"];
						_onesmar set [6, "1842"];
					};
				};
			};
		};
		
		if (_smtype == "device") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1844"];
						_onesmar set [6, "1845"];
					};
				};
			};
		};
		
		if (_smtype == "sam") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1846"];
						_onesmar set [6, "1847"];
					};
				};
			};
		};
		
		if (_smtype == "cache") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "1849"];
						_onesmar set [6, "1850"];
					};
				};
			};
		};
		
		if (_smtype == "trucks") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "49"];
						_onesmar set [6, "50"];
					};
				};
			};
		};
		
		if (_smtype == "gleak") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2010"];
						_onesmar set [6, "2011"];
					};
				};
			};
		};
		
		if (_smtype == "farp") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2029"];
						_onesmar set [6, "2030"];
					};
				};
			};
		};
		
		if (_smtype == "scud") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
						_onesmar set [7, _curdir];
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2075"];
						_onesmar set [6, "2076"];
					};
				};
			};
		};

		if (_smtype == "boatraid") exitWith {
			call {
				if (_subtype == "boat" || {_subtype isEqualTo ""}) exitWith {
					(_onesmar # 2) pushBack [_curpos, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2118"];
						_onesmar set [6, "2119"];
					};
				};
			};
		};

		if (_smtype == "downeduav") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2120"];
						_onesmar set [6, "2121"];
					};
				};
				if (_subtype == "radius") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};

		if (_smtype == "searescue") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2125"];
						_onesmar set [6, "2126"];
					};
				};
			};
		};

		if (_smtype == "ewjammer") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					_onesmar set [7, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2127"];
						_onesmar set [6, "2128"];
					};
				};
				if (_subtype == "radius") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};

		if (_smtype == "uplink") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					_onesmar set [7, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2133"];
						_onesmar set [6, "2134"];
					};
				};
				if (_subtype == "time") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};

		if (_smtype == "blackbox") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2138"];
						_onesmar set [6, "2139"];
					};
				};
				if (_subtype == "radius") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};

		if (_smtype == "mortarpit") exitWith {
			call {
				if (_subtype isEqualTo "") exitWith {
					if ((_onesmar # 2) isEqualTo []) then {
						(_onesmar # 2) pushBack _curpos;
					};
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2143"];
						_onesmar set [6, "2144"];
					};
				};
			};
		};

		if (_smtype == "helipadraid") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					_onesmar set [7, _curdir];
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2146"];
						_onesmar set [6, "2147"];
					};
				};
				if (_subtype == "time") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};

		if (_smtype == "iedworkshop") exitWith {
			call {
				if ((_onesmar # 2) isEqualTo []) then {
					(_onesmar # 2) pushBack _curpos;
					if (hasInterface && {_onesmar # 5 isEqualTo ""}) then {
						_onesmar set [5, "2150"];
						_onesmar set [6, "2151"];
					};
				};
				if (_subtype == "radius") then {
					if (isServer) then {
						_onesmar pushBack (parseNumber (_marar # (_subtypeidx + 1)));
					};
				};
			};
		};
	};
	
	__TRACE_1("","_onesmar");
	d_sm_hash set [_idx, _onesmar];
} forEach _sm_entries;

if (isServer && {_dallsidemissions isNotEqualTo []}) then {
	d_sm_array append _dallsidemissions;
};