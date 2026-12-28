// Client-side Radio Tower atmosphere & stealth generator HoldAction
// Runs 100% locally: night red beacon, sweeping ground searchlight, generator status light & shutdown HoldAction
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

scriptName "spawn_radiotowerfx";

d_mt_rt_lights = [];
d_mt_rt_efid = -1;
d_mt_rt_top = [];
d_mt_rt_base = [];
d_mt_rt_intel_shown = [];

private _actionGen = objNull;
private _actionId = -1;

private _fnc_cleanupLights = {
	if (d_mt_rt_efid != -1) then {
		removeMissionEventHandler ["EachFrame", d_mt_rt_efid];
		d_mt_rt_efid = -1;
	};
	{
		if (!isNull _x) then {deleteVehicle _x};
	} forEach d_mt_rt_lights;
	d_mt_rt_lights = [];
	d_mt_rt_top = [];
	d_mt_rt_base = [];
};

private _fnc_cleanupAction = {
	if (!isNull _actionGen && {_actionId != -1}) then {
		[_actionGen, _actionId] call BIS_fnc_holdActionRemove;
	};
	_actionGen = objNull;
	_actionId = -1;
};

private _fnc_spawnLights = {
	params ["_topASL", "_basePos", "_genObj"];
	call _fnc_cleanupLights;

	d_mt_rt_top = +_topASL;
	d_mt_rt_base = +_basePos;

	// 1. Red pulsing aviation/radio obstruction beacon at tower top
	private _beacon = "#lightpoint" createVehicleLocal [0, 0, 0];
	_beacon setLightColor [1.0, 0.08, 0.05];
	_beacon setLightAmbient [0.18, 0.02, 0.01];
	_beacon setLightIntensity 30;
	_beacon setLightAttenuation [1, 2, 1.5, 0.3, 12, 28];
	_beacon setLightUseFlare true;
	_beacon setLightFlareSize 1.1;
	_beacon setLightFlareMaxDistance 1400;
	_beacon setLightDayLight false;
	_beacon setPosASL _topASL;

	// 2. Warm searchlight emitter flare at tower top
	private _emitter = "#lightpoint" createVehicleLocal [0, 0, 0];
	_emitter setLightColor [1.0, 0.96, 0.85];
	_emitter setLightAmbient [0.08, 0.07, 0.05];
	_emitter setLightIntensity 20;
	_emitter setLightAttenuation [2, 3, 2, 0.4, 10, 22];
	_emitter setLightUseFlare true;
	_emitter setLightFlareSize 1.35;
	_emitter setLightFlareMaxDistance 1200;
	_emitter setLightDayLight false;
	_emitter setPosASL (_topASL vectorAdd [0, 0, -1.2]);

	// 3. Sweeping warm searchlight pool moving around the tower perimeter
	private _search = "#lightpoint" createVehicleLocal [0, 0, 0];
	_search setLightColor [1.0, 0.96, 0.84];
	_search setLightAmbient [0.22, 0.20, 0.16];
	_search setLightIntensity 220;
	_search setLightAttenuation [2, 2.0, 1.0, 0.08, 14, 30];
	_search setLightDayLight false;

	// 4. Subtle green-amber indicator light on the running field generator (helps players spot stealth target)
	private _genLight = objNull;
	if (!isNull _genObj && {alive _genObj}) then {
		_genLight = "#lightpoint" createVehicleLocal [0, 0, 0];
		_genLight setLightColor [0.35, 1.0, 0.48];
		_genLight setLightAmbient [0.08, 0.22, 0.10];
		_genLight setLightIntensity 10;
		_genLight setLightAttenuation [1, 3, 2, 0.5, 4, 12];
		_genLight setLightUseFlare true;
		_genLight setLightFlareSize 0.55;
		_genLight setLightFlareMaxDistance 180;
		_genLight setLightDayLight false;
		_genLight setPosASL ((getPosASL _genObj) vectorAdd [0, 0, 0.95]);
	};

	d_mt_rt_lights = [_beacon, _emitter, _search, _genLight];

	d_mt_rt_efid = addMissionEventHandler ["EachFrame", {
		if (
			d_mt_rt_base isEqualTo []
			|| {missionNamespace getVariable ["d_mt_radio_down", true]
			|| {!(missionNamespace getVariable ["d_mt_tower_power", false])}}
		) exitWith {};

		private _t = diag_tickTime;

		// Pulse red warning beacon smoothly
		private _beacon = d_mt_rt_lights # 0;
		if (!isNull _beacon) then {
			private _pulse = 0.5 + 0.5 * sin (_t * 190);
			_beacon setLightIntensity (6 + (_pulse * 42));
		};

		// Sweep ground searchlight pool in a 22 m circle around the tower
		private _search = d_mt_rt_lights # 2;
		if (!isNull _search) then {
			private _ang = _t * 17;
			private _sx = (d_mt_rt_base # 0) + (22 * sin _ang);
			private _sy = (d_mt_rt_base # 1) + (22 * cos _ang);
			private _sz = (getTerrainHeightASL [_sx, _sy]) + 1.8;
			_search setPosASL [_sx, _sy, _sz];
		};
	}];
};

while {true} do {
	private _radioDown = missionNamespace getVariable ["d_mt_radio_down", true];
	private _powerOn = missionNamespace getVariable ["d_mt_tower_power", false];
	private _defActive = missionNamespace getVariable ["d_mt_tower_defense_active", false];
	private _curGen = missionNamespace getVariable ["d_mt_tower_gen", objNull];
	private _topPos = missionNamespace getVariable ["d_mt_tower_top_pos", []];
	private _basePos = missionNamespace getVariable ["d_mt_tower_pos", []];

	// JIP / approach intel reminder (once per active fortified tower, only if alive & conscious)
	if (
		_defActive
		&& {_powerOn
		&& {!_radioDown
		&& {_basePos isNotEqualTo []
		&& {d_mt_rt_intel_shown isEqualTo [] || {d_mt_rt_intel_shown distance2D _basePos > 5}}
		&& {alive player
		&& {!(player getVariable ["xr_pluncon", false])
		&& {!(player getVariable ["ace_isunconscious", false])
		&& {player distance2D _basePos <= 400}}}}}}}
	) then {
		["defense_active", _basePos] call d_fnc_radiotowerfx_event;
	};

	// Manage generator stealth shutdown HoldAction (JIP-safe)
	if (!_radioDown && {_powerOn && {!isNull _curGen && {alive _curGen}}}) then {
		if (_actionGen != _curGen) then {
			call _fnc_cleanupAction;
			_actionGen = _curGen;
			_actionId = [
				_curGen,
				format ["<t color='#5CE68A'>%1</t>", localize "STR_DOM_MISSIONSTRING_2218"],
				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
				"\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa",
				"alive _target && {missionNamespace getVariable ['d_mt_tower_power', false] && {!(missionNamespace getVariable ['d_mt_radio_down', true]) && {alive _this && {!(_this getVariable ['xr_pluncon', false]) && {!(_this getVariable ['ace_isunconscious', false]) && {_this distance _target < 4}}}}}}",
				"alive _target && {missionNamespace getVariable ['d_mt_tower_power', false] && {!(missionNamespace getVariable ['d_mt_radio_down', true]) && {alive _caller && {!(_caller getVariable ['xr_pluncon', false]) && {!(_caller getVariable ['ace_isunconscious', false]) && {_caller distance _target < 4}}}}}}",
				{},
				{},
				{
					params ["_target", "_caller"];
					[_target, _caller] remoteExecCall ["d_fnc_radiotowergenoff", 2];
				},
				{},
				[],
				4,
				12,
				true,
				false
			] call BIS_fnc_holdActionAdd;
		};
	} else {
		if (_actionId != -1) then {
			call _fnc_cleanupAction;
		};
	};

	// Manage night beacon, searchlight & generator status light
	private _isDark = sunOrMoon < 0.35;
	private _inRange = _topPos isNotEqualTo [] && {_basePos isNotEqualTo [] && {((positionCameraToWorld [0, 0, 0]) distance2D _topPos) < 1650}};
	private _shouldLight = !_radioDown && {_powerOn && {_isDark && {_inRange}}};

	if (_shouldLight) then {
		if (d_mt_rt_efid == -1 || {d_mt_rt_top isNotEqualTo _topPos}) then {
			[_topPos, _basePos, _curGen] call _fnc_spawnLights;
		};
	} else {
		if (d_mt_rt_efid != -1) then {
			call _fnc_cleanupLights;
		};
	};

	sleep 2.0;
};
