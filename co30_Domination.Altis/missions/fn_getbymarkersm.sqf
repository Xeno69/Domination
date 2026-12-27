// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

params ["_cur_sm_idx"];

if !((_cur_sm_idx - 50000) in (keys d_sm_hash)) exitWith {
	diag_log format ["Side mission idx %1 not found!!!!", _cur_sm_idx];
};

private _sm_ar = d_sm_hash get (_cur_sm_idx - 50000);
__TRACE_1("","_sm_ar")

if !(toLowerANSI (_sm_ar # 1) in ["tankdepot", "boatraid"]) then {
	d_x_sm_pos = _sm_ar # 2;
} else {
	d_x_sm_pos = (_sm_ar # 2) # 0;
};
d_x_sm_type = _sm_ar # 1;
__TRACE_1("","d_x_sm_pos")
__TRACE_1("","d_x_sm_type")

if (hasInterface) then {
	d_cur_sm_txt = localize ("STR_DOM_MISSIONSTRING_" + (_sm_ar # 5));
	d_current_mission_resolved_text = localize ("STR_DOM_MISSIONSTRING_" + (_sm_ar # 6));
	__TRACE_1("","d_cur_sm_txt")
	__TRACE_1("","d_current_mission_resolved_text")
};

if !(isServer) exitWith {};

private _boolorarrayfnc = {
	if (_this isEqualType false) then {
		_this
	} else {
		if (_this isEqualType []) then {
			_this isEqualTo []
		} else {
			false
		};
	};
};

switch (toLowerANSI (_sm_ar # 1)) do {
	case "convoy": {
		[d_x_sm_pos # 0, d_x_sm_pos # 1, _sm_ar # 7] spawn d_fnc_sideconvoy;
	};
	case "stealflag": { // creates armor and inf in common file
		[d_x_sm_pos] spawn d_fnc_sideflag;
	};
	case "tankdepot": { // creates armor and inf in common file
		private _posis = [];
		private _dirs = [];
		{
			_posis pushBack (_x # 0);
			_dirs pushBack (_x # 1);
		} forEach (_sm_ar # 2);
		[_posis, _dirs] spawn d_fnc_sidetanks;
	};
	case "arrest": { // does create armor and inf in common file if param 1 and 2 are set to true
		[objNull, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidearrest;
	};
	case "artibase": { // creates armor and inf in common file
		[d_x_sm_pos # 0] spawn d_fnc_sidearti;
	};
	case "deliver": { // creates armor and inf in common file
		[d_x_sm_pos # 0, d_x_sm_pos # 1, markerDir "d_sm_loga", _sm_ar # 7] spawn d_fnc_sidedeliver;
	};
	case "evac": { // no need to create armor and inf
		private _time = if (count _sm_ar > 8) then {
			_sm_ar # 8
		} else {
			15
		};
		[d_x_sm_pos, time + ((_time * 60) + random 60)] spawn d_fnc_sideevac;
	};
	case "radiotower": { // does NOT create armor and inf in common file
		[d_x_sm_pos # 0, d_illum_tower, _sm_ar # 7, true, false, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "prisoners": { // creates armor and inf in common file
		[d_x_sm_pos] spawn d_fnc_sideprisoners;
	};
	case "stealchopper": { // does NOT create armor and inf in common file
		[objNull, d_x_sm_pos # 0, _sm_ar # 7, d_sm_chopper, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidesteal;
	};
	case "stealtank": { // does NOT create armor and inf in common file
		[objNull, d_x_sm_pos # 0, _sm_ar # 7, d_sm_tank, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidesteal;
	};
	case "stealapc": { // does NOT create armor and inf in common file
		[objNull, d_x_sm_pos # 0, _sm_ar # 7, d_sm_apc, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidesteal;
	};
	case "stealplane": { // does NOT create armor and inf in common file
		[objNull, d_x_sm_pos # 0, _sm_ar # 7, d_sm_plane, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidesteal;
	};
	case "specops": { // no need to create armor and inf
		private _radius = if (count _sm_ar > 8) then {
			_sm_ar # 8
		} else {
			150
		};
		[d_x_sm_pos # 0, _radius] spawn d_fnc_sidespecops;
	};
	case "eliminateofficer": {
		[d_x_sm_pos # 0, _sm_ar # 7, d_soldier_officer, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideelimofficer;
	};
	case "eliminategovmember": {
		[d_x_sm_pos # 0, _sm_ar # 7, d_soldier_officer, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideelimofficer;
	};
	case "eliminatesniper": {
		[d_x_sm_pos # 0, _sm_ar # 7, d_sniper, true, false, false, true] spawn d_fnc_sideelimofficer;
	};
	case "fuelstation": {
		[d_x_sm_pos # 0, d_fuel_station, _sm_ar # 7, true, false, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "transformer": {
		[d_x_sm_pos # 0, d_sm_land_transformer, _sm_ar # 7, true, false, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "barracks": {
		[d_x_sm_pos # 0, d_sm_barracks, _sm_ar # 7, true, false, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "hangar": {
		[d_x_sm_pos # 0, d_sm_hangar, _sm_ar # 7, true, false, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "cargotruck": {
		[d_x_sm_pos # 0, d_sm_cargo, _sm_ar # 7, false, true, true, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "minesland": { // does NOT create armor and inf in common file
		[d_x_sm_pos # 0, "land", (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidemines;
	};
	case "minesnaval": { // does NOT create armor and inf in common file
		[d_x_sm_pos # 0, "naval", (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidemines;
	};
	case "artycannon": {
		[d_x_sm_pos # 0, d_sm_arty, _sm_ar # 7, false, true, true, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "dataterminal": {
		[d_x_sm_pos # 0, _sm_ar # 7, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidetransferdata;
	};
	case "device": {
		[d_x_sm_pos # 0, "Land_Device_assembled_F", _sm_ar # 7, false, false, true, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideobject;
	};
	case "sam": {
		private _samtypes = 
#ifdef __OWN_SIDE_OPFOR__
			["B_SAM_System_03_F", "B_Radar_System_01_F"];
#endif
#ifdef __OWN_SIDE_BLUFOR__
			call {
				if (d_vn) exitWith {
					["vn_sa2", "vn_o_static_rsna75"]
				};
				["O_SAM_System_04_F", "O_Radar_System_02_F"];
			};
#endif
#ifdef __OWN_SIDE_INDEPENDENT__
			["I_E_SAM_System_03_F", "I_E_Radar_System_01_F"];
#endif
		[d_x_sm_pos # 0, random 360, _samtypes, false, false, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc, false, false, true, true] spawn d_fnc_sideobjects;
	};
	case "cache": {
		[d_x_sm_pos # 0, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidecache;
	};
	case "trucks": {
		[d_x_sm_pos # 0, _sm_ar # 7, [d_sm_ammotrucktype, d_sm_fueltrucktype, d_sm_cargotrucktype], false, true, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc, true, true] spawn d_fnc_sideobjects;
	};
	case "gleak": {
		[d_x_sm_pos # 0, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidegleak;
	};
	case "farp": {
		[d_x_sm_pos # 0, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideseizefarp;
	};
	case "scud": {
		[d_x_sm_pos # 0, _sm_ar # 7, [d_sm_scud], false, true, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc, true, true] spawn d_fnc_sideobjects;
	};
	case "boatraid": {
		private _posis = [];
		private _dirs = [];
		{
			_posis pushBack (_x # 0);
			_dirs pushBack (_x # 1);
		} forEach (_sm_ar # 2);
		[_posis, _dirs, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideboatraid;
	};
	case "downeduav": {
		private _radius = if (count _sm_ar > 8) then {_sm_ar # 8} else {200};
		[d_x_sm_pos # 0, _radius, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidedowneduav;
	};
	case "searescue": {
		[d_x_sm_pos # 0, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidesearescue;
	};
	case "ewjammer": {
		private _radius = if (count _sm_ar > 8) then {_sm_ar # 8} else {1200};
		[d_x_sm_pos # 0, _sm_ar # 7, _radius, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideewjammer;
	};
	case "uplink": {
		private _holdmins = if (count _sm_ar > 8) then {_sm_ar # 8} else {4};
		[d_x_sm_pos # 0, _sm_ar # 7, _holdmins, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideuplink;
	};
	case "blackbox": {
		private _radius = if (count _sm_ar > 8) then {_sm_ar # 8} else {120};
		[d_x_sm_pos # 0, _radius, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideblackbox;
	};
	case "mortarpit": {
		[d_x_sm_pos # 0, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidemortarpit;
	};
	case "helipadraid": {
		private _minutes = if (count _sm_ar > 8) then {_sm_ar # 8} else {12};
		[d_x_sm_pos # 0, _sm_ar # 7, _minutes, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sidehelipadraid;
	};
	case "iedworkshop": {
		private _radius = if (count _sm_ar > 8) then {_sm_ar # 8} else {150};
		[d_x_sm_pos # 0, _radius, (_sm_ar # 3) call _boolorarrayfnc, (_sm_ar # 4) call _boolorarrayfnc] spawn d_fnc_sideiedworkshop;
	};
};

if (toLowerANSI (_sm_ar # 1) != "convoy") then {
	if ((_sm_ar # 3) isEqualType [] && {(_sm_ar # 3) isNotEqualTo []}) then {
		(_sm_ar # 3) spawn {
			scriptName "spawn_getbymarkersmarmor";
			__TRACE("Creating armor")
			{
				_x spawn d_fnc_CreateArmor;
				sleep 1.03;
			} forEach _this;
		};
	};
	if ((_sm_ar # 4) isEqualType [] && {(_sm_ar # 4) isNotEqualTo []}) then {
		(_sm_ar # 4) spawn {
			scriptName "spawn_getbymarkersminf";
			__TRACE("Creating inf")
			{
				_x spawn d_fnc_CreateInf;
				sleep 1.03;
			} forEach _this;
		};
	};
};
