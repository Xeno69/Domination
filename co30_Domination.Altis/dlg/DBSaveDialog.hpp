class D_DBSaveDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['D_DBSaveDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;((_this select 0) displayCtrl 101) ctrlEnable false;call d_fnc_initdbsavedialog;d_dbsave_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_DBSaveDialog', nil];d_dbsave_dialog_open = false; d_dbsave_dialog_open = nil";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BG($STR_DOM_MISSIONSTRING_1746);
		class SaveCard: D_RscCardBG {
			x = 0.05; y = 0.08;
			w = 0.90; h = 0.85;
		};
		class SaveFrame: D_RscFrame {
			x = 0.05; y = 0.08;
			w = 0.90; h = 0.85;
		};
	};
	class controls {
		__CANCELCLOSEB(-1);
		class SaveNameCaption: D_RscSectionHeader {
			x = 0.08; y = 0.11;
			w = 0.84; h = 0.06;
			sizeEx = 0.044;
			text = "$STR_DOM_MISSIONSTRING_1747";
		};
		class EditBox: D_RscEdit {
			idc = 100;
			x = 0.08; y = 0.20;
			w = 0.60; h = 0.09;
			sizeEx = 0.055;
			text = "";
			OnKeyDown = "if (ctrlText ((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 100) != '') then {((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 101) ctrlEnable true} else {((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 101) ctrlEnable false}";
			default = true;
		};
		class SaveButton: D_RscButtonPrimary {
			idc = 101;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1748"; 
			action = "[ctrlText ((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 100), player] remoteExec ['d_fnc_saveprogress2db', 2];closeDialog 0";
			x = 0.71; y = 0.21; w = 0.21; h = 0.07;
		};
		class SavedNamesCaption: D_RscSectionHeader {
			x = 0.08; y = 0.33; w = 0.60; h = 0.05;
			sizeEx = 0.034;
			text = "Saved games in database";
		};
		class SavedNames: D_RscListBox {
			idc = 102;
			x = 0.08; y = 0.40;
			w = 0.60; h = 0.50;
			onLBSelChanged = "_this call d_fnc_dbsave_lbchanged";
		};
	};
};
