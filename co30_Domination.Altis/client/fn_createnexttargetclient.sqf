// by Xeno
//#define __DEBUG__
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

sleep 1.012;

"d_dummy_marker" setMarkerPosLocal d_cur_tgt_pos;

if (!isNil "d_obj00_task") then {
	d_obj00_task = nil;
	["d_obj00", "Succeeded", false] call d_fnc_taskSetState;
};

if (isNil "d_current_seize") then {d_current_seize = ""};

private _is_fortified = missionNamespace getVariable ["d_mt_is_fortified", false];

if (d_current_seize != d_cur_tgt_name) then {
	private _tname = format ["d_obj%1", d_current_target_index + 2];
	private _tdesc = format [localize "STR_DOM_MISSIONSTRING_202", d_cur_tgt_name];
	if (_is_fortified) then {
		_tdesc = _tdesc + "<br/><br/>" + format [localize "STR_DOM_MISSIONSTRING_2171", d_cur_tgt_name];
	};
	private _hasSmAssigned = !isNil "d_cur_sm_task_id" && {d_cur_sm_task_id isNotEqualTo "" && {(player call BIS_fnc_taskCurrent) == d_cur_sm_task_id}};
	[true, _tname, [_tdesc, format [localize "STR_DOM_MISSIONSTRING_203", d_cur_tgt_name], format [localize "STR_DOM_MISSIONSTRING_203", d_cur_tgt_name]], d_cur_tgt_pos, !_hasSmAssigned, 2, true, "Attack", false] call d_fnc_taskcreate;
	d_current_task = _tname;
	d_current_seize = d_cur_tgt_name;
};

playSound "d_IncomingChallenge2";

private _fnc_showMtHint = {
	params ["_tgtName", "_isFort"];
	if (isStreamFriendlyUIEnabled || {d_force_isstreamfriendlyui == 1}) exitWith {};
	if (_isFort) then {
		private _fwarn = format [localize "STR_DOM_MISSIONSTRING_2171", _tgtName];
		hintSilent parseText format ["<t color='#ff0000' size='1.5' align='center'>%1</t><br/><br/><t color='#ffaa00' size='1.1' align='center'>%2</t>", format [localize "STR_DOM_MISSIONSTRING_204", _tgtName], _fwarn];
		systemChat _fwarn;
	} else {
		hintSilent parseText format ["<t color='#ff0000' size='1.5' align='center'>%1</t>", format [localize "STR_DOM_MISSIONSTRING_204", _tgtName]];
	};
	if (!isNil "d_mt_hint_clear_handle" && {!scriptDone d_mt_hint_clear_handle}) then {
		terminate d_mt_hint_clear_handle;
	};
	d_mt_hint_clear_handle = [[8, 10] select _isFort] spawn {
		scriptName "spawn_mt_hint_clear";
		sleep (_this # 0);
		hintSilent "";
	};
};

if (!d_still_in_intro) then {
	[d_cur_tgt_name, _is_fortified] call _fnc_showMtHint;
} else {
	[d_cur_tgt_name, _is_fortified, _fnc_showMtHint] spawn {
		scriptName "spawn_createnexttargetclient_intro";
		params ["_tgtName", "_isFort", "_fnc_showMtHint"];
		waitUntil {sleep 0.5; !d_still_in_intro};
		sleep 1;
		if (d_cur_tgt_name == _tgtName && {!(missionNamespace getVariable ["d_target_clear", false])}) then {
			[_tgtName, _isFort] call _fnc_showMtHint;
			if (!isStreamFriendlyUIEnabled && {d_force_isstreamfriendlyui != 1}) then {
				[1, format [localize "STR_DOM_MISSIONSTRING_1339", _tgtName]] call d_fnc_sideorsyschat;
				if (!isNil "d_numcamps" && {d_numcamps > 0}) then {
					[1, format [localize "STR_DOM_MISSIONSTRING_1365", d_numcamps]] call d_fnc_sideorsyschat;
				};
			};
		};
	};
};

#ifndef __TT__
call d_fnc_cmakemtgmarker;
#endif

d_meh_markercreated = addMissionEventHandler ["MarkerCreated", {
	__TRACE_1("MarkerCreated EH","_this")
	__TRACE_1("MarkerCreated EH","_thisArgs")
	if (_this # 3 && {!isNull (_this # 2)}) then {
		if ((_this # 0) find "_USER_DEFINED" == 0) then {
			__TRACE("User defined")
			if (markerPos (_this # 0) distance2D (_thisArgs # 0) < _thisArgs # 1) then {
				__TRACE("Distance ok")
				(_this # 0) remoteExecCall ["d_fnc_add_tomadel", 2];
			};
		};
	};
}, [d_cur_tgt_pos, d_mttarget_radius_patrol + 600]];
