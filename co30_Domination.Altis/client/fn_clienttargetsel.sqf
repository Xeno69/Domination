// by Xeno
#include "..\x_setup.sqf"

if (!hasInterface) exitWith {};

params ["_type"];

if (_type == 0) then {
	[localize "STR_DOM_MISSIONSTRING_1955", "GLOBAL"] call d_fnc_HintChatMsg;
	
	d_cur_sel_tar_obj = objNull;
	
	d_nt_sel_handler = addMissionEventHandler ["MapSingleClick", {call d_fnc_selnthandler}];
	
	"d_ProgressBar3" cutRsc ["d_ProgressBar3", "PLAIN"];
	private _disp = uiNamespace getVariable ["d_ProgressBar3", displayNull];
	if (!isNull _disp) then {
		private _control = _disp displayCtrl 3800;
		_control ctrlSetPositionW 0.472;
		_control ctrlCommit 0;
		_control ctrlSetPositionW 0;
		_control ctrlCommit d_targetselect_time;
		(_disp displayCtrl 3901) ctrlSetText format ["%1s", round d_targetselect_time];
	};
	
	private _endTime = time + d_targetselect_time;
	d_clienttargetsel_scr = _endTime spawn {
		scriptName "spawn clienttargetsel";
		disableSerialization;
		private _endT = _this;
		private _colorStage = 0;
		{
			private _mar = _x getVariable "d_sel_mar";
			if (!isNil "_mar") then {
				private _num = _x getVariable "d_selectionsmt";
				if (!isNil "_num") then {
					_mar setMarkerTextLocal format ["  %1", _num];
				};
			};
		} forEach d_next_sels_ar;
		while {true} do {
			sleep 1;
			private _disp = uiNamespace getVariable ["d_ProgressBar3", displayNull];
			if (!isNull _disp) then {
				private _rem = (ceil (_endT - time)) max 0;
				private _tCtrl = _disp displayCtrl 3901;
				_tCtrl ctrlSetText format ["%1s", _rem];
				if (_rem <= 5 && {_colorStage < 2}) then {
					_colorStage = 2;
					(_disp displayCtrl 3800) ctrlSetBackgroundColor [0.96, 0.30, 0.30, 0.95];
					_tCtrl ctrlSetTextColor [1.0, 0.38, 0.38, 1];
				} else {
					if (_rem <= 10 && {_colorStage < 1}) then {
						_colorStage = 1;
						(_disp displayCtrl 3800) ctrlSetBackgroundColor [0.98, 0.72, 0.22, 0.95];
						_tCtrl ctrlSetTextColor [1.0, 0.78, 0.28, 1];
					};
				};
			};
			if (isNil "d_next_sels_ar") exitWith {};
			{
				private _mar = _x getVariable "d_sel_mar";
				if (!isNil "_mar") then {
					private _num = _x getVariable "d_selectionsmt";
					if (!isNil "_num") then {
						_mar setMarkerTextLocal format ["  %1", _num];
					};
				};
				sleep 0.001;
			} forEach d_next_sels_ar;
		};
	};
} else {
	if (!isNil "d_clienttargetsel_scr") then {
		terminate d_clienttargetsel_scr;
		d_clienttargetsel_scr = nil;
	};
	
	"d_ProgressBar3" cutFadeOut 0.25;
	[localize "STR_DOM_MISSIONSTRING_1956", "GLOBAL"] call d_fnc_HintChatMsg;
	
	if (!isNil "d_nt_sel_handler") then {
		removeMissionEventHandler ["MapSingleClick", d_nt_sel_handler];
		d_nt_sel_handler = nil;
	};
	d_cur_sel_tar_obj = nil;
};