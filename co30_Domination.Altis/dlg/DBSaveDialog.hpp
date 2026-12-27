class D_DBSaveDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['D_DBSaveDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;((_this select 0) displayCtrl 101) ctrlEnable false;call d_fnc_initdbsavedialog;d_dbsave_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_DBSaveDialog', nil];d_dbsave_dialog_open = false; d_dbsave_dialog_open = nil";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1746);
		class SaveCard: D_RscCardBG {
			x = "0.100 * safezoneW + safezoneX";
			y = "0.095 * safezoneH + safezoneY";
			w = "0.800 * safezoneW";
			h = "0.830 * safezoneH";
		};
		class SaveFrame: D_RscFrame {
			x = "0.100 * safezoneW + safezoneX";
			y = "0.095 * safezoneH + safezoneY";
			w = "0.800 * safezoneW";
			h = "0.830 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class SaveNameCaption: D_RscSectionHeader {
			x = "0.125 * safezoneW + safezoneX";
			y = "0.120 * safezoneH + safezoneY";
			w = "0.750 * safezoneW";
			h = "0.048 * safezoneH";
			sizeEx = "0.030 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1747";
		};
		class EditBox: D_RscEdit {
			idc = 100;
			x = "0.125 * safezoneW + safezoneX";
			y = "0.184 * safezoneH + safezoneY";
			w = "0.520 * safezoneW";
			h = "0.064 * safezoneH";
			sizeEx = "0.036 * safezoneH";
			text = "";
			OnKeyDown = "if (ctrlText ((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 100) != '') then {((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 101) ctrlEnable true} else {((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 101) ctrlEnable false}";
			default = true;
		};
		class SaveButton: D_RscButtonPrimary {
			idc = 101;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1748"; 
			action = "[ctrlText ((uiNamespace getVariable 'D_DBSaveDialog') displayCtrl 100), player] remoteExec ['d_fnc_saveprogress2db', 2];closeDialog 0";
			x = "0.665 * safezoneW + safezoneX";
			y = "0.184 * safezoneH + safezoneY";
			w = "0.210 * safezoneW";
			h = "0.064 * safezoneH";
		};
		class SavedNamesCaption: D_RscSectionHeader {
			x = "0.125 * safezoneW + safezoneX";
			y = "0.282 * safezoneH + safezoneY";
			w = "0.750 * safezoneW";
			h = "0.044 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "Saved games in database";
		};
		class SavedNames: D_RscListBox {
			idc = 102;
			x = "0.125 * safezoneW + safezoneX";
			y = "0.338 * safezoneH + safezoneY";
			w = "0.750 * safezoneW";
			h = "0.560 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			onLBSelChanged = "_this call d_fnc_dbsave_lbchanged";
		};
	};
};
