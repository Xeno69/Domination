// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!isServer) exitWith {};

scriptName "spawn_deloldmtusermarkers";

params ["_oldPos", "_checkRad", ["_delay", 1200]];

sleep _delay;

private _curMtActive = !(missionNamespace getVariable ["d_target_clear", true]) && {!isNil "d_cur_tgt_pos"} && {d_cur_tgt_pos isNotEqualTo []};
private _curMtRad = (missionNamespace getVariable ["d_mttarget_radius_patrol", 600]) + 600;
private _smPos = markerPos "d_sm_marker";
private _hasSm = _smPos isNotEqualTo [0, 0, 0];

{
	private _mPos = markerPos _x;
	if (_mPos distance2D _oldPos < _checkRad) then {
		private _nearActiveMt = _curMtActive && {_mPos distance2D d_cur_tgt_pos < _curMtRad};
		private _nearActiveSm = _hasSm && {_mPos distance2D _smPos < 600};
		if (!_nearActiveMt && {!_nearActiveSm}) then {
			deleteMarker _x;
			sleep 0.1;
		};
	};
} forEach (allMapMarkers select {_x find "_USER_DEFINED #" == 0});
