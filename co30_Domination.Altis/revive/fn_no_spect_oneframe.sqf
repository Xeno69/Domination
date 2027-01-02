// by Xeno
//#include "..\x_macros.sqf"

//__TRACE("start one frame")

// user pressed ESC
private _spectdisp = uiNamespace getVariable "xr_SpectDlg";
if ((isNil "_spectdisp" || {!ctrlShown (_spectdisp displayCtrl 1002)}) && {!xr_stopspect} && {player getVariable "xr_pluncon"}) then {
	//__TRACE("ctrl not shown anymore, black out")
	"xr_revtxt" cutText ["", "BLACK OUT", 1];
	//__TRACE("creating new dialog")
	createDialog "xr_SpectDlg";
	private _disp = uiNamespace getVariable "xr_SpectDlg";
	{(_disp displayCtrl _x) ctrlShow false} forEach [1001, 3000, 900, 11003, 11004];
	if (!xr_x_withresp) then {
		{(_disp displayCtrl _x) ctrlShow false} forEach [1020, 1021, 1005, 1006, 1025, 1026, 1027, 1028];
	} else {
		xr_u_ott = -1;
		if (xr_respawn_available) then {
			((uiNamespace getVariable "xr_SpectDlg") displayCtrl 1006) ctrlSetText xr_x_loc_922;
			((uiNamespace getVariable "xr_SpectDlg") displayCtrl 1006) ctrlSetTextColor [0.32, 0.96, 0.50, 1];
			((uiNamespace getVariable "xr_SpectDlg") displayCtrl 1006) ctrlCommit 0;
		};
	};
	call xr_fnc_nearplayercheckui;
	xr_spectcamtarget = player;
	xr_spectcamtargetstr = getPlayerUID player;
	xr_spectcam camSetPos xr_no_spect_campos;
	xr_spectcam cameraEffect ["Internal", "Back"];
	xr_spectcam camSetTarget xr_spectcamtarget;
	xr_spectcam camCommit 0;
	(_disp displayCtrl 1010) ctrlSetText xr_name_player;
	//__TRACE("ctrl not shown anymore, black in")
	"xr_revtxt" cutText ["","BLACK IN", 1];
};
//__TRACE("end one frame")