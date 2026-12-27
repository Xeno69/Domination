class D_ArtilleryDialog2 {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_ArtilleryDialog2', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initArtyDlg2;d_arti_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_ArtilleryDialog2', nil];d_arti_dialog_open = false;d_cur_art_marker_ar = nil";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BG($STR_DOM_MISSIONSTRING_1242);
		class TargetsFrame: D_RscFrame {
			x = 0.008; y = 0.052;
			w = 0.484; h = 0.840;
		};
		class MapFrame: D_RscFrame {
			x = 0.502; y = 0.052;
			w = 0.490; h = 0.494;
		};
		class InfoCard: D_RscCardBG {
			x = 0.502; y = 0.556;
			w = 0.490; h = 0.384;
		};
		class InfoFrame: D_RscFrame {
			x = 0.502; y = 0.556;
			w = 0.490; h = 0.384;
		};
	};
	class controls {
		class Targets: D_RscListBox {
			idc = 1000;
			x = 0.008;
			y = 0.052;
			w = 0.484;
			h = 0.840;
			sizeEx = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			onLBSelChanged = "_this call d_fnc_artmselchanged";
		};
		class RefreshTargetsButton: D_RscButton {
			idc = 1010;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1530";
			action = "closeDialog 0;createDialog 'D_ArtilleryDialog2'";
			x = 0.1; y = 0.902; w = 0.3;
		};
		class Map: D_RscMapControl {
			idc = 1001;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = 0.502; y = 0.052;
			w = 0.490; h = 0.494;
			showCountourInterval = false;
		};
		class ArtyFireButton: D_RscButtonDanger {
			idc = 1002;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1244";
			action = "call d_fnc_FireArty; closeDialog 0";
			x = 0.6; y = 0.85; w = 0.3;
		};
		class ReqFromTxt: D_RscLabel {
			idc = -1;
			x = 0.53; y = 0.56;
			w = 0.22; h = 0.09;
			sizeEx = 0.032;
			text = "$STR_DOM_MISSIONSTRING_1526";
		};
		class ReqFromNameTxt: D_RscValue {
			idc = 2000;
			x = 0.73; y = 0.56;
			w = 0.25; h = 0.09;
			sizeEx = 0.032;
			text = "";
		};
		class ReqTypeTxt: ReqFromTxt {
			y = 0.62;
			text = "$STR_DOM_MISSIONSTRING_1527";
		};
		class ReqTypeSelTxt: ReqFromNameTxt {
			idc = 2001;
			y = 0.62;
			text = "";
		};
		class ReqSalvosTxt: ReqFromTxt {
			y = 0.68;
			text = "$STR_DOM_MISSIONSTRING_1528";
		};
		class ReqNumSalvosTxt: ReqFromNameTxt {
			idc = 2002;
			y = 0.68;
			text = "";
		};
		__CANCELCLOSEB(-1);
	};
};
