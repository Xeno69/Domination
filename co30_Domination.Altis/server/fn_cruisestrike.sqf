// Cruise missile strikes by AI: occasionally a cruise missile is launched at a random player vehicle near the main target
// Uses BIS_fnc_EXP_camp_guidedProjectile (vanilla Arma 3 campaign function) and the vanilla ammo class "ammo_Missile_Cruise_01"
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};
scriptName "spawn_cruisestrike";

// No cruise missile strikes in the IFA3, VN and SPE versions
if (d_ifa3 || {d_vn || {d_spe}}) exitWith {
	diag_log "DOM cruisestrike: disabled in IFA3/VN/SPE version!";
};

if (isNil "BIS_fnc_EXP_camp_guidedProjectile") exitWith {
	diag_log "DOM cruisestrike: BIS_fnc_EXP_camp_guidedProjectile not found - cruise missile strikes disabled!";
};

// 0 = disabled, 1 = rare (every 20-35 min), 2 = regular (every 10-20 min)
private _interval = switch (d_cruisestrike) do {
	case 1: {1200 + random 900};
	case 2: {600 + random 600};
	default {-1};
};
if (_interval < 0) exitWith {
	diag_log "DOM cruisestrike: disabled by mission parameter!";
};

private _speed = 300; // m/s, low enough to give players a chance to react or shoot it down

// First strike after 2-5 minutes, then every _interval (with jitter)
sleep (120 + random 180);

while {true} do {
	if ({alive _x} count (allPlayers - entities "HeadlessClient_F") < 1) then {
		sleep _interval;
		continue;
	};
	if (d_mt_done || {d_cur_tgt_pos isEqualTo []}) then {
		sleep _interval;
		continue;
	};

	// Collect player vehicles near the main target (no duplicates, only real vehicles)
	private _cands = [];
	{
		private _v = vehicle _x;
		if (alive _v && {_v isKindOf "AllVehicles"} && {!(_v in _cands) && {_v distance2D d_cur_tgt_pos < (d_cur_target_radius + 300)}}) then {
			_cands pushBack _v;
		};
	} forEach (allPlayers - entities "HeadlessClient_F");

	if (_cands isEqualTo []) then {
		sleep _interval;
		continue;
	};

	private _target = selectRandom _cands;

	// Launch position 3.5-5.5 km from the target, prefer water so the straight flight path stays clear
	private _start = [];
	for "_i" from 1 to 12 do {
		private _cand = d_cur_tgt_pos getPos [3500 + random 2000, random 360];
		if (surfaceIsWater _cand) exitWith {
			_start = _cand;
		};
	};
	if (_start isEqualTo []) then {
		_start = d_cur_tgt_pos getPos [4000, random 360];
	};
	_start set [2, 300 + random 250];

	private _eta = round ((_start distance _target) / _speed);

	// Warn the players (d_fnc_smmsg is whitelisted for remote execution)
	["STR_DOM_MISSIONSTRING_2167", d_cur_tgt_name, _eta, true] remoteExecCall ["d_fnc_smmsg", [0, -2] select isDedicated];

	sleep 2;

	// _destroyTarget = false: the missile destroys the vehicle with its own warhead (indirectHit 2000) instead of setDamage on the target
	[_start, "ammo_Missile_Cruise_01", _target, _speed, false] spawn BIS_fnc_EXP_camp_guidedProjectile;

	diag_log ["DOM cruisestrike: missile launched at vehicle", typeOf _target, "from", _start];

	sleep _interval;
};