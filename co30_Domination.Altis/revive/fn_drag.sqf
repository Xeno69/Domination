// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

#include "\A3\ui_f\hpp\defineDIKCodes.inc"

private _dragee = player getVariable "xr_cursorTarget";

if (player getVariable ["xr_is_dragging", false] || {_dragee getVariable ["xr_dragged", false]}) exitWith {};

if (stance player == "PRONE") exitWith {
	[_dragee] spawn xr_fnc_dragprone;
};

if (isNull _dragee || {!alive player}) exitWith {};

player setVariable ["xr_pisinaction", true];
player setVariable ["xr_is_dragging", true];

private _unit = player;
private _name_dragee = [_dragee] call d_fnc_gethpname;
if (isNil "_name_dragee" || {_name_dragee isEqualTo ""}) then {_name_dragee = name _dragee};

xr_drag_keys_ar = [DIK_C] + (actionKeys "NetworkStats") + (actionKeys "Crouch") + (actionKeys "Stand");
xr_drag_keyDownEHId = (findDisplay 46) displayAddEventHandler ["KeyDown", {call xr_fnc_dragkeydown}];
_dragee setVariable ["xr_dragged", true, true];
player remoteExec ["xr_fnc_draghelper", _dragee];
_unit playMoveNow "acinpknlmstpsraswrfldnon";
sleep 2;

[_dragee, 4] remoteExecCall ["d_fnc_swm"];
_dragee attachto [_unit,[0.1, 1.01, 0]];

sleep 0.02;
_dragee remoteExecCall ["d_fnc_sd180", _dragee];

xr_drag = true;
sleep 0.02;


if (xr_dropAction != -3333) then {player removeAction xr_dropAction;xr_dropAction = -3333};
xr_dropAction = player addAction [format ["<img image='\a3\ui_f\data\IGUI\Cfg\Actions\arrow_down_gs.paa' color='#FFD24D' size='1.0'/> <t color='#FFD24D' font='RobotoCondensedBold' size='1.2'>%2 %1</t>", _name_dragee, localize "STR_DOM_MISSIONSTRING_1733"], {call xr_fnc_drop_body}, [_dragee, 0], 0, false, true];
xr_carryAction = player addAction [format ["<img image='\a3\ui_f\data\IGUI\Cfg\Actions\unloadIncapacitated_ca.paa' color='#00FF00' size='1.0'/> <t color='#00FF00' font='RobotoCondensedBold' size='1.2'>%2 %1</t>", _name_dragee, localize "STR_DOM_MISSIONSTRING_1734"], {_this spawn xr_fnc_carry}, _dragee, 0, false, true];
sleep 1;

private _found_anim = false;

private _animsd = ["acinpknlmstpsraswrfldnon","acinpknlmwlksraswrfldb"];

while {xr_drag} do {
	if (!_found_anim && {animationState player in _animsd}) then {
		_found_anim = true;
	};
	if (!alive _dragee || {!(_dragee getVariable ["xr_pluncon", false])}) exitWith {
		player removeAction xr_dropAction;
		xr_dropAction = -3333;
		if (xr_carryAction != -3333) then {
			player removeAction xr_carryAction;
			xr_carryAction = -3333;
		};
		detach _dragee;
		sleep 0.5;
		if ((alive _dragee && {_dragee getVariable ["xr_pluncon", false]}) || {!alive _dragee}) then {
			[_dragee, 101] remoteExecCall ["xr_fnc_handlenet"];
		} else {
			[_dragee, 102] remoteExecCall ["xr_fnc_handlenet"];
		};
		[_unit, 3] remoteExecCall ["d_fnc_swm"];
		sleep 1;
		xr_drag = false;
	};
	
	if (_found_anim && {!((animationState _unit) in _animsd)}) exitWith {
		player removeAction xr_dropAction;
		xr_dropAction = -3333;
		if (xr_carryAction != -3333) then {
			player removeAction xr_carryAction;
			xr_carryAction = -3333;
		};
		detach _dragee;
		sleep 0.5;
		if ((alive _dragee && {_dragee getVariable ["xr_pluncon", false]}) || {!alive _dragee}) then {
			[_dragee, 101] remoteExecCall ["xr_fnc_handlenet"];
		} else {
			[_dragee, 102] remoteExecCall ["xr_fnc_handlenet"];
		};
		[_unit, 3] remoteExecCall ["d_fnc_swm"];
		sleep 1;
		xr_drag = false;
	};

	if (!alive _unit) exitWith {
		player removeAction xr_dropAction;
		xr_dropAction = -3333;
		if (xr_carryAction != -3333) then {
			player removeAction xr_carryAction;
			xr_carryAction = -3333;
		};
		detach _unit;
		if ((alive _dragee && {_dragee getVariable ["xr_pluncon", false]}) || {!alive _dragee}) then {
			[_dragee, 101] remoteExecCall ["xr_fnc_handlenet"];
		} else {
			[_dragee, 102] remoteExecCall ["xr_fnc_handlenet"];
		};
		[_unit, 3] remoteExecCall ["d_fnc_swm"];
		sleep 1;
		xr_drag = false;
	};
	
	if (isNull _dragee) exitWith {
		player removeAction xr_dropAction;
		xr_dropAction = -3333;
		if (xr_carryAction != -3333) then {
			player removeAction xr_carryAction;
			xr_carryAction = -3333;
		};
		detach _unit;
		[_unit, 3] remoteExecCall ["d_fnc_swm"];
		sleep 1;
		xr_drag = false;
	};
	sleep 0.1;
};

player setVariable ["xr_is_dragging", false];
if !(missionNamespace getVariable ["xr_carry", false]) then {
	player setVariable ["xr_pisinaction", false];
	_dragee setVariable ["xr_dragged", nil, true];
};

(findDisplay 46) displayRemoveEventHandler ["KeyDown", xr_drag_keyDownEHId];

if (xr_carryAction != -3333) then {
	player removeAction xr_carryAction;
	xr_carryAction = -3333;
};