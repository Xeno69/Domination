// by Longtime
//#define __DEBUG__
#include "..\..\x_setup.sqf"

#ifdef __TT__
//do not run this event in TvT (for now)
if (true) exitWith {};
#endif

// units in plain clothes will fight if the player fires within 30m
// units may fight as an independent or join the player's group depending on the call parameters

if !(isServer) exitWith {};

params [
	["_target_radius", ""],
	["_target_center", ""],
	["_join_player", false] // deprecated
];

private _mt_idx = d_current_target_index;
private _event_name = "CIV_RESISTANCE_INDEPENDENT";
private _mt_event_key = format ["d_X_MTEVENT_%1_%2", d_cur_tgt_name, _event_name];

diag_log [format ["start event: %1", _mt_event_key]];

private _buildings = [_target_center, (_target_radius * 0.75)] call d_fnc_getbldgswithpositions;
if (count _buildings < 1) exitWith {};

private _eventDescription = localize "STR_DOM_MISSIONSTRING_CIV_RESISTANCE";
d_mt_event_messages_array pushBack _eventDescription;
publicVariable "d_mt_event_messages_array";

d_kb_logic1 kbTell [d_kb_logic2,d_kb_topic_side,"MTEventCivResistance",d_kbtel_chan];

private _isNonVanilla = d_cup || {d_rhs || {d_vn || {d_gmcwg || {d_unsung || {d_csla || {d_pracs || {d_spe || {d_ifa3 || {d_jsdf}}}}}}}}};
private _guerrilla_uniforms = [
	"U_IG_Guerilla1_1",
	"U_IG_Guerilla2_1",
	"U_IG_Guerilla2_2",
	"U_IG_Guerilla2_3",
	"U_IG_Guerilla3_1",
	"U_IG_Guerilla3_2",
	"U_IG_leader"
] select {isClass (configFile >> "CfgWeapons" >> _x)};

private _newgroups = [];
private _newunits = [];
private _guerrillaBaseSkill = 0.5;

// calculate the sum of all groups of AI
private _targetGroupCount = d_occ_cnt_current + d_ovrw_cnt_current + d_amb_cnt_current + d_grp_cnt_footpatrol;

private _guerrillaGroupCount = round(_targetGroupCount / 3) min 5;
private _guerrillaForce = [];
for "_i" from 0 to _guerrillaGroupCount do {
	_guerrillaForce pushBack "allmen";
};

{
	if (_buildings isEqualTo []) exitWith {};
	private _bldg = selectRandom _buildings;
	_buildings deleteAt (_buildings find _bldg);
	_posArray = _bldg buildingPos -1;
	private _unitlist = [_x, "G"] call d_fnc_getunitlistm;
	private _newgroup = [independent] call d_fnc_creategroup;
	private _unitCount = 4;
	if (count _posArray < _unitCount) then {
		_unitCount = count (_posArray);
	};
	private _spawn_pos = selectRandom _posArray;
	private _units = [_spawn_pos, _unitlist, _newgroup, false, true, _unitCount, true] call d_fnc_makemgroup;
	_newgroup setCombatMode "BLUE";
	private _unitsNotGarrisoned = [_spawn_pos, _units, 10, false, false, false, false, 0, true, true] call d_fnc_Zen_OccupyHouse;
	{		
		_x setSkill _guerrillaBaseSkill;
		_x setSkill ["spotTime", 0.6];
		_x setSkill ["spotDistance", 0.6];
		_x setSkill ["courage", 1];
		_x setSkill ["commanding", 1];
		// guerillas are inactive (captive)
		_x setCaptive true;
		_x forceSpeed 0;
		_x addEventHandler ["handleHeal", {call d_fnc_handleheal}];
		// guerillas dressed in plain clothes and look like civs
		removeGoggles _x;
		removeHeadgear _x;
		if (d_vn) then {
			private _vnHat = selectRandom ["vn_c_conehat_01", "vn_c_conehat_02"];
			if (isClass (configFile >> "CfgWeapons" >> _vnHat)) then {_x addHeadgear _vnHat};
		};
		removeVest _x;
		_x removeWeaponGlobal (handgunWeapon _x);
		_x removeWeaponGlobal (secondaryWeapon _x);
		_x setVariable ["d_primary_weapon", primaryWeapon _x];
		_x setVariable ["d_primary_weapon_magazine", primaryWeaponMagazine _x];
		_x removeWeaponGlobal (primaryWeapon _x);
		if (!_isNonVanilla && {_guerrilla_uniforms isNotEqualTo []}) then {
			removeUniform _x;
			_x addUniform (selectRandom _guerrilla_uniforms);
		};
		private _hmd = hmd _x;
		if (_hmd isNotEqualTo "" && {getText(configFile>>"CfgWeapons">>_hmd>>"simulation") == "NVGoggles"}) then {
			_x unlinkItem _hmd;
		};
		if (_join_player) then {
			_x setVariable ["_join_player", true];
		};
		// guerrillas are triggered by the friendly side fighting nearby
		_x addEventHandler ["FiredNear", {
			params ["_unit", "_firer", "_distance"];
			if (captive _unit && {_distance < 30 && {isPlayer [_firer]}}) then {
				private _grp = group _unit;
				_grp setCombatMode "RED";
				_grp setSpeedMode "FULL";
				_grp setBehaviour "COMBAT";
				// a player shooting near this unit has inspired his entire group to fight!
				{
					if (alive _x) then {
						private _primary_weapon = _x getVariable ["d_primary_weapon", ""];
						private _magArr = _x getVariable ["d_primary_weapon_magazine", []];
						private _primary_weapon_magazine = if (_magArr isEqualType [] && {_magArr isNotEqualTo []}) then {_magArr # 0} else {""};
						if (_primary_weapon isNotEqualTo "") then {
							if (isNull (unitBackpack _x) && {isClass (configFile >> "CfgVehicles" >> "B_HuntingBackpack")}) then {
								_x addBackpack "B_HuntingBackpack";
							};
							if (_primary_weapon_magazine isNotEqualTo "") then {
								for "_m" from 1 to 10 do {
									_x addMagazineGlobal _primary_weapon_magazine;
								};
							};
							_x addWeaponGlobal _primary_weapon;
							_x selectWeapon _primary_weapon;
						};
						_x setCaptive false;
						_x forceSpeed -1;
						if (_x getVariable ["_join_player", false] && {count units group _firer < 10}) then {
							[_x] join (group _firer);
						};
					};
				} forEach (units _grp);
			};
		}];
		_newunits pushBack _x;
	} forEach _units;
	_newgroups pushBack _newgroup;
	if (d_with_dynsim == 0) then {
		[_newgroup, 0] spawn d_fnc_enabledynsim;
	};
} forEach _guerrillaForce;

while {sleep 5; !d_mt_done && {d_current_target_index == _mt_idx}} do {
	if (_newunits findIf {alive _x} == -1) exitWith {};
};

// cleanup
diag_log [format ["cleanup of event: %1", _mt_event_key]];

d_mt_event_messages_array deleteAt (d_mt_event_messages_array find _eventDescription);
publicVariable "d_mt_event_messages_array";

if (d_ai_persistent_corpses == 0) then {
	waitUntil {sleep 5; d_mt_done || {d_current_target_index != _mt_idx}};
};
deleteVehicle (_newunits select {!isNull _x});
