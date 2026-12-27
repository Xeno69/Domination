//#define __DEBUG__
#include "..\x_setup.sqf"
/*
	Author: Thomas Ryan
	Modified by Xeno

	Description:
	Play a fake UAV observational sequence which serves as an establishing shot.

	Parameters:
		_this select 0: OBJECT or ARRAY - Target position/object
		_this select 1: STRING - Text to display
		_this select 2 (Optional): NUMBER - Altitude (in meters)
		_this select 3 (Optional): NUMBER - Radius of the circular movement (in meters)
		_this select 4 (Optional): NUMBER - Viewing angle (in degrees)
		_this select 5 (Optional): NUMBER - Direction of camera movement (0: anti-clockwise, 1: clockwise, default: random)
		_this select 6 (Optional): ARRAY -	Objects/positions/groups to display icons over
							Syntax: [[icon, color, target, size X, size Y, angle, text, shadow]]
		_this select 7 (Optional): NUMBER - Mode (0: normal (default), 1: world scenes)
*/

if !(_this isEqualType []) then {
	_this = [getPosATL player];
};

params [
	["_tgt", objNull, [objNull, []]],
	["_txt", "", [""]],
	["_alt", 500, [0]],
	["_rad", 200, [0]],
	["_ang", random 360, [0]],
	["_dir", round random 1, [0]],
	["_iconsOpt", [], [[], 0]],
	["_mode", 0, [0]]
];
if !(_iconsOpt isEqualType []) then {_iconsOpt = []};
if (_tgt isEqualType objNull && {isNull _tgt}) then {
	_tgt = getPosATL player;
};

d_is_sat_on = true;
BIS_fnc_establishingShot_skip = nil;

if (!isNil "BIS_fnc_establishingShot_fakeUAV" && {!isNull BIS_fnc_establishingShot_fakeUAV}) then {
	camDestroy BIS_fnc_establishingShot_fakeUAV;
};
BIS_fnc_establishingShot_fakeUAV = nil;

private _pos = if (_tgt isEqualType objNull) then {
	getPosATL _tgt
} else {
	[_tgt # 0, _tgt # 1, 0]
};
private _tgtGroundASL = (getTerrainHeightASL _pos) max 0;
private _tgtASL = [_pos # 0, _pos # 1, _tgtGroundASL];
private _orbitASL = _tgtGroundASL + _alt;
private _grid = mapGridPosition _pos;

if (_txt isEqualTo "") then {
	_txt = format ["%1 GRID %2", localize "STR_DOM_MISSIONSTRING_1515", _grid];
};

["BIS_fnc_establishingShot", false] call BIS_fnc_blackOut;

BIS_fnc_establishingShot_icons = _iconsOpt;

// Create fake UAV camera
BIS_fnc_establishingShot_fakeUAV = "Camera" camCreate [10, 10, 10];
BIS_fnc_establishingShot_fakeUAV cameraEffect ["INTERNAL", "BACK"];
cameraEffectEnableHUD true;

d_sat_fov = 0.70;
d_sat_orbit_paused = false;
d_sat_orbit_dir = if (_dir == 0) then {-1} else {1};
d_sat_orbit_ang = _ang;
d_sat_orbit_last = diag_tickTime;
d_sat_orbit_center = _tgtASL;
d_sat_orbit_rad = _rad;
d_sat_orbit_asl = _orbitASL;

private _initCoords = [(_pos # 0) + (sin _ang) * _rad, (_pos # 1) + (cos _ang) * _rad, _orbitASL];
BIS_fnc_establishingShot_fakeUAV setPosASL _initCoords;
BIS_fnc_establishingShot_fakeUAV camSetTarget _tgtASL;
BIS_fnc_establishingShot_fakeUAV camSetFov d_sat_fov;
BIS_fnc_establishingShot_fakeUAV camCommit 0;

// Timeout the preload after 3 seconds
BIS_fnc_establishingShot_fakeUAV camPreload 3;

// Apply post-process effects
private _ppColor = ppEffectCreate ["colorCorrections", 1999];
_ppColor ppEffectEnable true;
_ppColor ppEffectAdjust [1, 1, 0, [1, 1, 1, 0], [0.8, 0.8, 0.8, 0.65], [1, 1, 1, 1.0]];
_ppColor ppEffectCommit 0;

private _ppGrain = ppEffectCreate ["filmGrain", 2012];
_ppGrain ppEffectEnable true;
_ppGrain ppEffectAdjust [0.1, 1, 1, 0, 1];
_ppGrain ppEffectCommit 0;

// Disable stuff after simulation starts
0 spawn {
	scriptName "spawn_stablishingshot";
	waitUntil {time > 0};
	showCinemaBorder false;
	enableEnvironment [false, false];
};

private _SITREP = [];

if (_mode == 1) then {
	optionsMenuOpened = {
		disableSerialization;
		{_x cutText ["", "PLAIN"]} forEach ["BIS_layerStatic", "BIS_layerInterlacing"];
	};
} else {
	// Compile SITREP text
	private _d = date;
	private _month = if (_d # 1 < 10) then {"0" + str (_d # 1)} else {str (_d # 1)};
	private _day = if (_d # 2 < 10) then {"0" + str (_d # 2)} else {str (_d # 2)};
	private _hour = if (_d # 3 < 10) then {"0" + str (_d # 3)} else {str (_d # 3)};
	private _minute = if (_d # 4 < 10) then {"0" + str (_d # 4)} else {str (_d # 4)};

	private _time = format ["%1%2", _hour, _minute];
	private _date = format ["%1/%2/%3", _day, _month, str (_d # 0)];

	_SITREP = [
		[_date + " ", ""],
		[_time, "font = 'PuristaMedium'"],
		["", "<br/>"],
		[toUpper _txt, ""]
	];

	disableSerialization;

	waitUntil {!isNull (findDisplay 46)};

	// Remove stale eventhandlers if they exist
	if (!isNil {uiNamespace getVariable "BIS_fnc_establishingShot_skipEH"}) then {
		(findDisplay 46) displayRemoveEventHandler ["KeyDown", uiNamespace getVariable "BIS_fnc_establishingShot_skipEH"];
		uiNamespace setVariable ["BIS_fnc_establishingShot_skipEH", nil];
	};
	if (!isNil {uiNamespace getVariable "d_sat_mouseZEH"}) then {
		(findDisplay 46) displayRemoveEventHandler ["MouseZChanged", uiNamespace getVariable "d_sat_mouseZEH"];
		uiNamespace setVariable ["d_sat_mouseZEH", nil];
	};

	// Vision modes: 0=OPTICAL, 1=NVG, 2=FLIR WHOT, 3=FLIR BHOT
	d_cur_fake_uav_timode = 0;
	"d_sat_timode" cutRsc ["d_sat_timode", "PLAIN"];
	waitUntil {!isNull (uiNamespace getVariable ["d_sat_timode", displayNull]) || {!d_player_canu}};
	private _satDisp = uiNamespace getVariable ["d_sat_timode", displayNull];
	if (!isNull _satDisp) then {
		(_satDisp displayCtrl 50) ctrlSetText "OPTICAL";
		(_satDisp displayCtrl 51) ctrlSetText "1.0x";
		(_satDisp displayCtrl 52) ctrlSetText _grid;
		(_satDisp displayCtrl 53) ctrlSetText "ACTIVE";
	};

	d_sat_fnc_updateZoom = {
		params ["_zoomIn"];
		if (_zoomIn) then {
			d_sat_fov = (d_sat_fov * 0.85) max 0.07;
		} else {
			d_sat_fov = (d_sat_fov / 0.85) min 0.70;
		};
		disableSerialization;
		private _disp = uiNamespace getVariable ["d_sat_timode", displayNull];
		if (!isNull _disp) then {
			private _zVal = (round ((0.70 / d_sat_fov) * 10)) / 10;
			(_disp displayCtrl 51) ctrlSetText format ["%1x", _zVal];
		};
	};

	private _skipEH = (findDisplay 46) displayAddEventHandler ["KeyDown", {
		private _key = _this # 1;
		call {
			if (_key == 57) exitWith { // SPACE - exit
				(findDisplay 46) displayRemoveEventHandler ["KeyDown", uiNamespace getVariable "BIS_fnc_establishingShot_skipEH"];
				uiNamespace setVariable ["BIS_fnc_establishingShot_skipEH", nil];
				playSound ["click", true];
				BIS_fnc_establishingShot_skip = true;
			};
			if (_key == 0x31) exitWith { // N - cycle Optical / NVG / FLIR WHOT / FLIR BHOT
				d_cur_fake_uav_timode = (d_cur_fake_uav_timode + 1) mod 4;
				playSound ["click", true];
				switch (d_cur_fake_uav_timode) do {
					case 0: {
						camUseNVG false;
						false setCamUseTi 0;
					};
					case 1: {
						false setCamUseTi 0;
						camUseNVG true;
					};
					case 2: {
						camUseNVG false;
						true setCamUseTi 0;
					};
					case 3: {
						camUseNVG false;
						true setCamUseTi 1;
					};
				};
				disableSerialization;
				private _disp = uiNamespace getVariable ["d_sat_timode", displayNull];
				if (!isNull _disp) then {
					private _c50 = _disp displayCtrl 50;
					_c50 ctrlSetText (["OPTICAL", "NVG", "FLIR WHOT", "FLIR BHOT"] select d_cur_fake_uav_timode);
					_c50 ctrlSetTextColor ([[0.36, 0.84, 0.96, 1], [0.32, 0.96, 0.50, 1], [0.96, 0.96, 0.98, 1], [1.0, 0.78, 0.28, 1]] select d_cur_fake_uav_timode);
				};
			};
			if (_key in [0x4E, 0x0D]) exitWith { // Numpad + / +
				[true] call d_sat_fnc_updateZoom;
			};
			if (_key in [0x4A, 0x0C]) exitWith { // Numpad - / -
				[false] call d_sat_fnc_updateZoom;
			};
			if (_key == 0x19) exitWith { // P - toggle orbit pause
				d_sat_orbit_paused = !d_sat_orbit_paused;
				playSound ["click", true];
				disableSerialization;
				private _disp = uiNamespace getVariable ["d_sat_timode", displayNull];
				if (!isNull _disp) then {
					private _c53 = _disp displayCtrl 53;
					if (d_sat_orbit_paused) then {
						_c53 ctrlSetText "PAUSED";
						_c53 ctrlSetTextColor [1.0, 0.76, 0.24, 1];
					} else {
						_c53 ctrlSetText "ACTIVE";
						_c53 ctrlSetTextColor [0.32, 0.96, 0.50, 1];
					};
				};
			};
		};

		(_key != 1);
	}];
	uiNamespace setVariable ["BIS_fnc_establishingShot_skipEH", _skipEH];

	private _mouseZEH = (findDisplay 46) displayAddEventHandler ["MouseZChanged", {
		private _delta = _this # 1;
		if (_delta != 0) then {
			[_delta > 0] call d_sat_fnc_updateZoom;
		};
		true
	}];
	uiNamespace setVariable ["d_sat_mouseZEH", _mouseZEH];

	// Create vignette & tiles
	"BIS_layerEstShot" cutRsc ["RscEstablishingShot", "PLAIN"];

	// Remove effects if video options opened
	optionsMenuOpened = {
		disableSerialization;
		{_x cutText ["", "PLAIN"]} forEach ["BIS_layerEstShot", "BIS_layerStatic", "BIS_layerInterlacing"];
	};

	optionsMenuClosed = {
		disableSerialization;
		"BIS_layerEstShot" cutRsc ["RscEstablishingShot", "PLAIN"];
	};

	waitUntil {!isNull (uiNamespace getVariable ["RscEstablishingShot", displayNull]) || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}}};
};

__TRACE("After waitUntil 1")

// Wait for the camera to load
waitUntil {camPreloaded BIS_fnc_establishingShot_fakeUAV || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}}};
__TRACE("After waitUntil 2")

private _drawEH = -1;
private _orbitEH = -1;
private _sitrepHandle = scriptNull;

if (isNil "BIS_fnc_establishingShot_skip" && {d_player_canu}) then {
	__TRACE("After isnil BIS_fnc_establishingShot_skip")
	BIS_fnc_establishingShot_playing = true;

	// Local-only UAV ambient sounds (no global sideLogic units created over network)
	0 spawn {
		scriptName "BIS_fnc_establishingShot: UAV sound loop";
		private _sound = "UAV_loop";
		if !(isClass (configFile >> "CfgSounds" >> _sound)) exitWith {};
		private _duration = (getNumber (configFile >> "CfgSounds" >> _sound >> "duration")) max 5;
		while {isNil "BIS_fnc_establishingShot_skip" && {d_player_canu && {!isNil "d_is_sat_on"}}} do {
			playSound _sound;
			private _end = time + _duration;
			waitUntil {time >= _end || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu || {isNil "d_is_sat_on"}}}};
		};
	};

	0 spawn {
		scriptName "BIS_fnc_establishingShot: random sounds control";
		while {isNil "BIS_fnc_establishingShot_skip" && {d_player_canu && {!isNil "d_is_sat_on"}}} do {
			private _sound = format ["UAV_0%1", round (1 + random 8)];
			private _duration = 5;
			if (isClass (configFile >> "CfgSounds" >> _sound)) then {
				_duration = (getNumber (configFile >> "CfgSounds" >> _sound >> "duration")) max 2;
				playSound _sound;
			};
			private _end = time + _duration + 5 + random 5;
			waitUntil {time >= _end || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu || {isNil "d_is_sat_on"}}}};
		};
	};

	// Smooth EachFrame circular orbit at constant ASL altitude above target
	d_do_end_rose = false;
	d_cam_rose_target_obj = BIS_fnc_establishingShot_fakeUAV;
	0 spawn d_fnc_cam_rose;
	d_sat_orbit_last = diag_tickTime;

	_orbitEH = addMissionEventHandler ["EachFrame", {
		private _cam = BIS_fnc_establishingShot_fakeUAV;
		if (isNil "_cam" || {isNull _cam}) exitWith {};
		private _now = diag_tickTime;
		private _dt = ((_now - d_sat_orbit_last) min 0.1) max 0;
		d_sat_orbit_last = _now;
		if (!d_sat_orbit_paused) then {
			d_sat_orbit_ang = (((d_sat_orbit_ang + (d_sat_orbit_dir * 2.5 * _dt)) % 360) + 360) % 360;
		};
		private _cx = (d_sat_orbit_center # 0) + (sin d_sat_orbit_ang) * d_sat_orbit_rad;
		private _cy = (d_sat_orbit_center # 1) + (cos d_sat_orbit_ang) * d_sat_orbit_rad;
		_cam setPosASL [_cx, _cy, d_sat_orbit_asl];
		_cam camSetTarget d_sat_orbit_center;
		_cam camSetFov d_sat_fov;
		_cam camCommit 0;
	}];

	sleep 1;
	__TRACE("After sleep 1")
	if (isNil "BIS_fnc_establishingShot_skip" && {d_player_canu}) then {
#ifndef __VN__
		enableEnvironment [false, true];
#else
		enableEnvironment [true, true];
#endif
		2 fadeSound ([1, 0.2] select d_earplugs_fitted);

		// Static fade-in
		"BIS_layerStatic" cutRsc ["RscStatic", "PLAIN"];
		waitUntil {!isNull (uiNamespace getVariable ["RscStatic_display", displayNull]) || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}}};
		waitUntil {isNull (uiNamespace getVariable ["RscStatic_display", displayNull]) || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}}};

		if (isNil "BIS_fnc_establishingShot_skip" && {d_player_canu}) then {
			// Show interlacing
			"BIS_layerInterlacing" cutRsc ["RscInterlacing", "PLAIN"];

			// Show screen
			"BIS_fnc_blackOut" cutText ["", "PLAIN", 10e10];

			// Add interlacing to optionsMenuClosed
			optionsMenuClosed = if (_mode == 0) then {
				{
					"BIS_layerEstShot" cutRsc ["RscEstablishingShot", "PLAIN"];
					"BIS_layerInterlacing" cutRsc ["RscInterlacing", "PLAIN"];
				};
			} else {
				{
					"BIS_layerInterlacing" cutRsc ["RscInterlacing", "PLAIN"];
				};
			};

			// Dynamic high-contrast 3D friendly icons (deduplicated per vehicle, proper 0..1 RGBA, crisp font)
			d_sat_side_col = d_player_side call BIS_fnc_sideColor;
			d_sat_icon_cache = createHashMap;
			_drawEH = addMissionEventHandler ["Draw3D", {
				private _gpl = group player;
				private _gLead = leader _gpl;
				private _drawnVecs = [];
				private _players = if (!isNil "d_allplayers") then {d_allplayers} else {allPlayers};
				{
					if (alive _x && {!(_x isKindOf "VirtualMan_F") && {d_player_side getFriend side (group _x) >= 0.6 && {!(_x getVariable ["xr_pluncon", false]) && {!(_x getVariable ["ace_isunconscious", false])}}}}) then {
						private _vu = vehicle _x;
						private _inVec = _vu != _x;
						if (!_inVec || {!(_vu in _drawnVecs)}) then {
							if (_inVec) then {_drawnVecs pushBack _vu};
							private _tName = typeOf _vu;
							private _ico = d_sat_icon_cache getOrDefault [_tName, ""];
							if (_ico isEqualTo "") then {
								_ico = getText (configFile >> "CfgVehicleIcons" >> getText (configFile >> "CfgVehicles" >> _tName >> "icon"));
								if (_ico isEqualTo "") then {_ico = "\A3\ui_f\data\map\markers\military\dot_CA.paa"};
								d_sat_icon_cache set [_tName, _ico];
							};
							private _col = call {
								if (_x == player) exitWith {[1, 1, 1, 1]};
								if (group _x == _gpl && {_x == _gLead}) exitWith {[1.0, 0.86, 0.34, 1]};
								if (group _x == _gpl) exitWith {[0.44, 0.96, 0.60, 1]};
								[d_sat_side_col # 0, d_sat_side_col # 1, d_sat_side_col # 2, 0.95]
							};
							private _lbl = if (_x == player) then {d_name_pl} else {name _x};
							if (_inVec) then {
								private _plCnt = {alive _x && {isPlayer _x}} count (crew _vu);
								if (_plCnt > 1) then {
									_lbl = format ["%1 (+%2)", _lbl, _plCnt - 1];
								};
							};
							private _dpos = (getPosATLVisual _vu) vectorAdd [0, 0, [2.2, 3.8] select _inVec];
							drawIcon3D [_ico, _col, _dpos, 0.9, 0.9, 0, _lbl, 1, 0.034, "RobotoCondensedBold"];
						};
					};
				} forEach _players;

				// Optional caller-supplied icons
				{
					_x params ["_icon", "_color", "_target", "_sizeX", "_sizeY", "_angle", "_text", "_shadow"];
					private _condition = true;
					private _position = _target;
					if (_target isEqualType objNull) then {
						_condition = alive _target;
						_position = getPosATLVisual _target;
					} else {
						if (_target isEqualType grpNull) then {
							_condition = (units _target) findIf {alive _x} > -1;
							_position = getPosATLVisual (leader _target);
						};
					};
					if (_condition) then {
						drawIcon3D [_icon, _color, _position, _sizeX, _sizeY, _angle, _text, _shadow, 0.034, "RobotoCondensedBold"];
					};
				} forEach BIS_fnc_establishingShot_icons;
			}];

			if (_mode == 0) then {
				// Spawn instructions separately to allow for no delay in skipping
				0 spawn {
					scriptName "BIS_fnc_establishingShot: instructions control";
					disableSerialization;

					if (isNil "BIS_fnc_establishingShot_skip" && {d_player_canu}) then {
						"BIS_layerTitlecard" cutRsc ["RscDynamicText", "PLAIN"];

						private _dispText = uiNamespace getVariable ["BIS_dynamicText", displayNull];
						if (!isNull _dispText) then {
							private _ctrlText = _dispText displayCtrl 9999;

							_ctrlText ctrlSetPosition [
								0 * safeZoneW + safeZoneX,
								0.84 * safeZoneH + safeZoneY,
								safeZoneW,
								0.12
							];

							private _keyColor = format [
								"<t color = '%1'>",
								(["GUI", "BCG_RGB"] call BIS_fnc_displayColorGet) call BIS_fnc_colorRGBtoHTML
							];
							private _skipText = format [
								localize "STR_DOM_MISSIONSTRING_1512",
								"<t size = '0.75' shadow = '1'>",
								_keyColor,
								"</t>",
								"</t>"
							];

							_ctrlText ctrlSetStructuredText parseText _skipText;
							_ctrlText ctrlSetFade 1;
							_ctrlText ctrlCommit 0;

							_ctrlText ctrlSetFade 0;
							_ctrlText ctrlCommit 1;

							waitUntil {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}};

							_ctrlText ctrlSetFade 1;
							_ctrlText ctrlCommit 0;
						};
					};
				};

				sleep 1;

				if (isNil "BIS_fnc_establishingShot_skip" && {d_player_canu}) then {
					_sitrepHandle = [
						_SITREP,
						0.015 * safeZoneW + safeZoneX,
						0.015 * safeZoneH + safeZoneY,
						false,
						"<t align = 'left' size = '1.0' font = 'PuristaLight'>%1</t>"
					] spawn BIS_fnc_typeText2;
					BIS_fnc_establishingShot_SITREP = _sitrepHandle;

					waitUntil {scriptDone _sitrepHandle || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}}};

					private _time = time + 2;
					waitUntil {time >= _time || {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}}};

					if (isNil "BIS_fnc_establishingShot_skip") then {
						BIS_fnc_establishingShot_UAVDone = true;
					};
				};
			};
		};
	};
};

if (_mode == 0) then {
	__TRACE("Before waitUntil 4")
	waitUntil {!isNil "BIS_fnc_establishingShot_skip" || {!d_player_canu}};
	__TRACE("After waitUntil 4")

	// Remove input eventhandlers
	if (!isNil {uiNamespace getVariable "BIS_fnc_establishingShot_skipEH"}) then {
		(findDisplay 46) displayRemoveEventHandler ["KeyDown", uiNamespace getVariable "BIS_fnc_establishingShot_skipEH"];
		uiNamespace setVariable ["BIS_fnc_establishingShot_skipEH", nil];
	};
	if (!isNil {uiNamespace getVariable "d_sat_mouseZEH"}) then {
		(findDisplay 46) displayRemoveEventHandler ["MouseZChanged", uiNamespace getVariable "d_sat_mouseZEH"];
		uiNamespace setVariable ["d_sat_mouseZEH", nil];
	};

	if (!isNull _sitrepHandle && {!scriptDone _sitrepHandle}) then {
		terminate _sitrepHandle;
	};

	// Static fade-out
	2 fadeSound 0;

	"BIS_layerStatic" cutRsc ["RscStatic", "PLAIN"];
	private _stEnd = time + 1.5;
	waitUntil {time > _stEnd || {!isNull (uiNamespace getVariable ["RscStatic_display", displayNull])}};
	_stEnd = time + 2.0;
	waitUntil {time > _stEnd || {isNull (uiNamespace getVariable ["RscStatic_display", displayNull])}};

	// Remove mission eventhandlers
	if (_orbitEH != -1) then {
		removeMissionEventHandler ["EachFrame", _orbitEH];
	};
	if (_drawEH != -1) then {
		removeMissionEventHandler ["Draw3D", _drawEH];
	};

	// Remove HUD
	optionsMenuOpened = nil;
	optionsMenuClosed = nil;

	private _estDisp = uiNamespace getVariable ["RscEstablishingShot", displayNull];
	if (!isNull _estDisp) then {
		(_estDisp displayCtrl 2500) ctrlSetFade 1;
		(_estDisp displayCtrl 2500) ctrlCommit 0;
	};

	{
		_x cutText ["", "PLAIN"];
	} forEach ["BIS_layerEstShot", "BIS_layerStatic", "BIS_layerInterlacing", "BIS_layerTitlecard", "d_sat_timode"];

#ifndef __VN__
	enableEnvironment [false, true];
#else
	enableEnvironment [true, true];
#endif
	"BIS_fnc_blackOut" cutText ["", "BLACK FADED", 10e10];

	sleep 1;

	camUseNVG false;
	false setCamUseTi 0;
	if (!isNil "BIS_fnc_establishingShot_fakeUAV" && {!isNull BIS_fnc_establishingShot_fakeUAV}) then {
		BIS_fnc_establishingShot_fakeUAV cameraEffect ["TERMINATE", "BACK"];
		camDestroy BIS_fnc_establishingShot_fakeUAV;
	};
	BIS_fnc_establishingShot_fakeUAV = nil;

	ppEffectDestroy _ppColor;
	ppEffectDestroy _ppGrain;

	// Clear global variables
	BIS_fnc_establishingShot_icons = nil;
	BIS_fnc_establishingShot_spaceEH = nil;
	BIS_fnc_establishingShot_skip = nil;
	d_sat_fov = nil;
	d_sat_orbit_paused = nil;
	d_sat_orbit_dir = nil;
	d_sat_orbit_ang = nil;
	d_sat_orbit_last = nil;
	d_sat_orbit_center = nil;
	d_sat_orbit_rad = nil;
	d_sat_orbit_asl = nil;
	d_sat_side_col = nil;
	d_sat_icon_cache = nil;
	d_sat_fnc_updateZoom = nil;

	d_do_end_rose = nil;
	["BIS_fnc_establishingShot"] call BIS_fnc_blackIn;

	d_cur_fake_uav_timode = nil;
	BIS_fnc_establishingShot_playing = false;
};
d_is_sat_on = nil;
camUseNVG false;
false setCamUseTi 0;

// Restore exact player sound volume after blackIn finishes its internal fadeSound
0 spawn {
	scriptName "spawn_sat_restoresound";
	sleep 1.1;
	0.3 fadeSound ([1, 0.2] select d_earplugs_fitted);
};

true