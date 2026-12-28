// by Xeno
//#define __DEBUG__
//#include "..\x_macros.sqf"

if (!hasInterface) exitWith {};

disableSerialization;
private _disp = uiNamespace getVariable ["XR_SpectDlg", displayNull];
if (!isNull _disp) then {
	if (ctrlShown (_disp displayCtrl 3000)) then {
		{ctrlShow [_x, false]} forEach [3000, 900, 11003, 11004];
	};
	if (ctrlShown (_disp displayCtrl 1000)) then {ctrlShow [1000, false]};
};