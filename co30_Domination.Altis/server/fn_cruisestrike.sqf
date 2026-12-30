// Cruise missile strikes by AI: occasionally a cruise missile is launched at a random player vehicle near the main target
// Uses BIS_fnc_EXP_camp_guidedProjectile (vanilla Arma 3 campaign function) and the vanilla ammo class "ammo_Missile_Cruise_01"
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};
scriptName "spawn_cruisestrike";

// No cruise missile strikes in the IFA3, VN, Unsung, SPE or side-missions-only versions
if (d_ifa3 || {d_vn || {d_unsung || {d_spe || {d_MissionType == 2}}}}) exitWith {
	diag_log "DOM cruisestrike: disabled in IFA3/VN/Unsung/SPE or side-missions-only mode!";
};

if !(isClass (configFile >> "CfgAmmo" >> "ammo_Missile_Cruise_01")) exitWith {
	diag_log "DOM cruisestrike: ammo_Missile_Cruise_01 not found - cruise missile strikes disabled!";
};

if (isNil "BIS_fnc_EXP_camp_guidedProjectile") exitWith {
	diag_log "DOM cruisestrike: BIS_fnc_EXP_camp_guidedProjectile not found - cruise missile strikes disabled!";
};

if (d_cruisestrike <= 0) exitWith {
	diag_log "DOM cruisestrike: disabled by mission parameter!";
};

// 0 = disabled, 1 = rare (every 20-35 min), 2 = regular (every 10-20 min)
private _get_interval = {
	switch (d_cruisestrike) do {
		case 1: {1200 + random 900};
		case 2: {600 + random 600};
		default {1200};
	}
};

private _fnc_radioTowerAlive = {
	!(missionNamespace getVariable ["d_mt_done", true])
	&& {!(missionNamespace getVariable ["d_mt_radio_down", true])}
	&& {alive (missionNamespace getVariable ["d_mt_tower_obj", objNull])}
};

private _fnc_isMHQ = {
	params ["_veh"];
	if (isNull _veh) exitWith {false};
	private _dvec = _veh getVariable ["d_vec", -1];
	!isNil {_veh getVariable "d_vec_is_mhq"}
	|| {_veh getVariable ["d_vec_type", ""] == "MHQ"}
	|| {_veh getVariable ["d_MHQ_Deployed", false]}
	|| {_dvec >= 0 && {_dvec < 100 || {_dvec > 999 && {_dvec < 1100}}}}
};

private _fnc_isGroundedLandVeh = {
	params ["_veh"];
	!isNull _veh
	&& {alive _veh
	&& {_veh isKindOf "LandVehicle"
	&& {!(_veh isKindOf "Air")
	&& {!(_veh isKindOf "Ship")
	&& {!(_veh isKindOf "StaticWeapon")
	&& {isNull (attachedTo _veh)
	&& {isNull (ropeAttachedTo _veh)
	&& {isNull (isVehicleCargo _veh)
	&& {((getPosATL _veh) # 2) < 5}}}}}}}}}
};

private _fnc_getPlayerAir = {
	private _res = [];
	{
		if (alive _x && {!(_x isKindOf "VirtualMan_F")}) then {
			private _v = objectParent _x;
			if (!isNull _v && {alive _v && {_v isKindOf "Air" && {!(_v isKindOf "ParachuteBase")}}}) then {
				_res pushBackUnique _v;
			};
		};
	} forEach (allPlayers - entities "HeadlessClient_F");
	_res
};

private _fnc_getAliveMHQs = {
	private _res = [];
	{
		private _mv = _x # 0;
		if (!isNull _mv && {alive _mv && {[_mv] call _fnc_isMHQ}}) then {
			_res pushBack _mv;
		};
	} forEach (missionNamespace getVariable ["d_vrespawn2_ar", []]);
	_res
};

private _speed = 300; // m/s, low enough to give players a chance to react or shoot it down
private _mhqSafeRadius = 120; // well outside ammo_Missile_Cruise_01 indirectHit blast radius
private _airSafeRadius = 150; // keep player helicopters/planes well clear of blast and flight path

// First check after 2-5 minutes
sleep (120 + random 180);

while {true} do {
	if ({alive _x && {!(_x isKindOf "VirtualMan_F")}} count (allPlayers - entities "HeadlessClient_F") < 1) then {
		sleep 60;
		continue;
	};

	private _tgt_pos = missionNamespace getVariable ["d_cur_tgt_pos", []];
	private _tgt_rad = missionNamespace getVariable ["d_cur_target_radius", 300];
	if (!(call _fnc_radioTowerAlive) || {_tgt_pos isEqualTo []}) then {
		sleep 60;
		continue;
	};

	private _mhqs = call _fnc_getAliveMHQs;
	private _plAir = call _fnc_getPlayerAir;

	// Collect grounded player land vehicles (no infantry on foot, no air/naval/static, no lifted/ViV cargo, no MHQs, none near MHQs or player aircraft) near the main target
	private _cands = [];
	{
		if (alive _x && {!(_x isKindOf "VirtualMan_F")}) then {
			private _v = vehicle _x;
			if (
				_v != _x
				&& {[_v] call _fnc_isGroundedLandVeh
				&& {!(_v in _cands)
				&& {_v distance2D _tgt_pos < (_tgt_rad + 300)
				&& {!([_v] call _fnc_isMHQ)
				&& {_mhqs findIf {_v distance2D _x < _mhqSafeRadius} == -1
				&& {_plAir findIf {_v distance _x < _airSafeRadius} == -1}}}}}}
			) then {
				_cands pushBack _v;
			};
		};
	} forEach (allPlayers - entities "HeadlessClient_F");

	if (_cands isEqualTo []) then {
		sleep 60;
		continue;
	};

	private _target = selectRandom _cands;

	// Launch position 3.5-5.5 km from the target, prefer water so the straight flight path stays clear
	private _start = [];
	for "_i" from 1 to 12 do {
		private _cand = _tgt_pos getPos [3500 + random 2000, random 360];
		if (surfaceIsWater _cand) exitWith {
			_start = _cand;
		};
	};
	if (_start isEqualTo []) then {
		_start = _tgt_pos getPos [4000, random 360];
	};
	_start set [2, 300 + random 250];

	private _eta = round ((_start distance _target) / _speed);

	// Warn living, conscious ground players at the Main Target (and crew of the targeted land vehicle)
	private _mtPlayers = (allPlayers - entities "HeadlessClient_F") select {
		alive _x
		&& {!(_x isKindOf "VirtualMan_F")
		&& {!(_x getVariable ["xr_pluncon", false])
		&& {!(_x getVariable ["ace_isunconscious", false])
		&& {!((vehicle _x) isKindOf "Air")
		&& {_x distance2D _tgt_pos <= (_tgt_rad + 450) || {objectParent _x == _target}}}}}}
	};
	if (_mtPlayers isNotEqualTo []) then {
		[d_cur_tgt_name, _eta, _target] remoteExecCall ["d_fnc_cruisestrike_warn", _mtPlayers];
	};

	sleep 2;

	// Re-check radio tower, grounded land vehicle type, MHQ & player aircraft safety right before launch
	_mhqs = call _fnc_getAliveMHQs;
	_plAir = call _fnc_getPlayerAir;
	if (
		[_target] call _fnc_isGroundedLandVeh
		&& {call _fnc_radioTowerAlive
		&& {!([_target] call _fnc_isMHQ)
		&& {_mhqs findIf {_target distance2D _x < _mhqSafeRadius} == -1
		&& {_plAir findIf {_target distance _x < _airSafeRadius} == -1}}}}
	) then {
		// _destroyTarget = false: the missile destroys the vehicle with its own warhead (indirectHit 2000) instead of setDamage on the target
		private _missileHandle = [_start, "ammo_Missile_Cruise_01", _target, _speed, false] spawn BIS_fnc_EXP_camp_guidedProjectile;
		diag_log ["DOM cruisestrike: missile launched at land vehicle", typeOf _target, getText (configOf _target >> "displayName"), "crew:", (crew _target) apply {name _x}, "from", _start];

		// In-flight safeguard: abort harmlessly if the missile approaches any player MHQ or player aircraft, or if the target is lifted into the air
		[_missileHandle, _target, _mhqs, _mhqSafeRadius + 10, _fnc_getPlayerAir, _fnc_isGroundedLandVeh] spawn {
			scriptName "spawn_cruisestrike_guard";
			params ["_handle", "_tgt", "_mhqs", "_abortDist", "_fnc_air", "_fnc_isLand"];
			while {!scriptDone _handle} do {
				private _aborted = false;

				// Abort if target vehicle gets lifted (slingload / heli-lift / ViV) mid-flight
				if (alive _tgt && {!([_tgt] call _fnc_isLand)}) then {
					private _nearTgt = _tgt nearObjects ["ammo_Missile_Cruise_01", 6000];
					terminate _handle;
					{deleteVehicle _x} forEach _nearTgt;
					diag_log ["DOM cruisestrike: missile aborted because target became airborne", typeOf _tgt];
					_aborted = true;
				};
				if (_aborted) exitWith {};

				private _protectList = _mhqs + (call _fnc_air);
				{
					if (alive _x) then {
						private _nearMissiles = _x nearObjects ["ammo_Missile_Cruise_01", _abortDist];
						if (_nearMissiles isNotEqualTo []) exitWith {
							terminate _handle;
							{deleteVehicle _x} forEach _nearMissiles;
							diag_log ["DOM cruisestrike: missile aborted near protected MHQ/Air", typeOf _x];
							_aborted = true;
						};
					};
				} forEach _protectList;
				if (_aborted) exitWith {};
				sleep 0.15;
			};
		};
	};

	sleep (call _get_interval);
};
