// by Xeno (enhanced cursor-target nametag HUD)
//#define __DEBUG__
#include "..\x_setup.sqf"

d_pnhuddo2_frskip = d_pnhuddo2_frskip + 1;
if (d_pnhuddo2_frskip == 4) exitWith {
	d_pnhuddo2_frskip = 0;
};
disableSerialization;
if (!d_show_pname_hud && {!visibleMap && {isNil "d_is_sat_on"}}) then {
	private _ct = cursorObject;
	if (alive _ct
		&& {_ct getEntityInfo 0}
		&& {!(player getVariable ["xr_pluncon", false])}
		&& {!(player getVariable ["ace_isunconscious", false])}
		&& {_ct != player}
		&& {!(_ct getVariable ["xr_pluncon", false])}
		&& {!(_ct getVariable ["ace_isunconscious", false])}
		&& {isNil "xr_uncon_units" || {!(_ct in xr_uncon_units)}}
		&& {(positionCameraToWorld [0,0,0]) distance _ct <= (d_dist_pname_hud / 2)}
		&& {side (group _ct) getFriend d_player_side >= 0.6}) then {
		d_pnhuddo2_endtime = time + 0.8;
		if (!d_showPlayerNameRSC_shown) then {
			"d_showPlayerNameRsc" cutRsc ["d_showPlayerNameRsc", "PLAIN"];
			d_showPlayerNameRSC_shown = true;
			0 spawn d_fnc_dosshowhuddo2spawn;
		};

		private _isUncon = _ct getVariable ["xr_pluncon", false];
		private _name = [(name _ct) + d_phud_loc883, [getText ((configOf _ct) >> "displayName"), name _ct] select (isPlayer _ct)] select !_isUncon;
		private _icon = getText ((configOf _ct) >> "Icon");
		if (_icon isNotEqualTo "") then {
			_icon = getText (configFile >> "CfgVehicleIcons" >> _icon);
		};
		private _nameCol = call {
			if (_isUncon) exitWith {"#ff5544"};
			if (group _ct == group player && {_ct == leader (group player)}) exitWith {"#ffdc57"};
			if (group _ct == group player) exitWith {"#70f599"};
			if (_ct getUnitTrait "Medic") exitWith {"#6be0ff"};
			"#eaf5ff"
		};
		private _dist = round (player distance _ct);
		private _subLine = if (d_no_ai && {player getUnitTrait "Medic"}) then {
			private _hp = round ((1 - damage _ct) * 100);
			private _hpCol = if (_hp >= 75) then {"#70f599"} else {if (_hp >= 40) then {"#ffd64d"} else {"#ff5544"}};
			format ["<t font='PuristaMedium' shadow='2' color='#c2d6cc' size='0.78'>%1 · %2m · </t><t font='PuristaMedium' shadow='2' color='%3' size='0.78'>HP %4%5</t>", groupId (group _ct), _dist, _hpCol, _hp, "%"]
		} else {
			format ["<t font='PuristaMedium' shadow='2' color='#c2d6cc' size='0.78'>%1 · %2m</t>", groupId (group _ct), _dist]
		};

		private _ctrtxt = format [
			"<img color='#FFFFFF' size='0.95' shadow='2' image='%1'/><t font='PuristaSemibold' shadow='2' color='%2' size='1.12'> %3 </t><img color='#FFFFFF' size='0.9' shadow='2' image='%4'/><br/>%5",
			(_ct call d_fnc_getrankpic) # 0,
			_nameCol,
			_name,
			_icon,
			_subLine
		];
		((uiNamespace getVariable "d_showPlayerNameRsc") displayCtrl 1000) ctrlSetStructuredText parseText _ctrtxt;
	};
} else {
	if (d_show_pname_hud) then {
		["dom_player_hud2"] call d_fnc_eachframeremove;
	};
};
