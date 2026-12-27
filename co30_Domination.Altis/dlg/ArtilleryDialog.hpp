class D_ArtilleryDialog2 {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_ArtilleryDialog2', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initArtyDlg2;d_arti_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_ArtilleryDialog2', nil];d_arti_dialog_open = false;d_cur_art_marker_ar = nil";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1242);
		class TargetsFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.390 * safezoneW";
			h = "0.800 * safezoneH";
		};
		class MapFrame: D_RscFrame {
			x = "0.424 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.554 * safezoneW";
			h = "0.540 * safezoneH";
		};
		class InfoCard: D_RscCardBG {
			x = "0.424 * safezoneW + safezoneX";
			y = "0.628 * safezoneH + safezoneY";
			w = "0.554 * safezoneW";
			h = "0.320 * safezoneH";
		};
		class InfoFrame: D_RscFrame {
			x = "0.424 * safezoneW + safezoneX";
			y = "0.628 * safezoneH + safezoneY";
			w = "0.554 * safezoneW";
			h = "0.320 * safezoneH";
		};
	};
	class controls {
		class Targets: D_RscListBox {
			idc = 1000;
			x = "0.022 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.390 * safezoneW";
			h = "0.800 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			onLBSelChanged = "_this call d_fnc_artmselchanged";
		};
		class RefreshTargetsButton: D_RscButton {
			idc = 1010;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1530";
			action = "closeDialog 0;createDialog 'D_ArtilleryDialog2'";
			x = "0.072 * safezoneW + safezoneX";
			y = "0.892 * safezoneH + safezoneY";
			w = "0.290 * safezoneW";
			h = "0.050 * safezoneH";
		};
		class Map: D_RscMapControl {
			idc = 1001;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.424 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.554 * safezoneW";
			h = "0.540 * safezoneH";
			showCountourInterval = false;
		};
		class ArtyFireButton: D_RscButtonDanger {
			idc = 1002;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1244";
			action = "call d_fnc_FireArty; closeDialog 0";
			x = "0.560 * safezoneW + safezoneX";
			y = "0.876 * safezoneH + safezoneY";
			w = "0.280 * safezoneW";
			h = "0.052 * safezoneH";
		};
		class ReqFromTxt: D_RscLabel {
			idc = -1;
			x = "0.448 * safezoneW + safezoneX";
			y = "0.652 * safezoneH + safezoneY";
			w = "0.220 * safezoneW";
			h = "0.052 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1526";
		};
		class ReqFromNameTxt: D_RscValue {
			idc = 2000;
			x = "0.674 * safezoneW + safezoneX";
			y = "0.652 * safezoneH + safezoneY";
			w = "0.286 * safezoneW";
			h = "0.052 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			text = "";
		};
		class ReqTypeTxt: ReqFromTxt {
			y = "0.716 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1527";
		};
		class ReqTypeSelTxt: ReqFromNameTxt {
			idc = 2001;
			y = "0.716 * safezoneH + safezoneY";
			text = "";
		};
		class ReqSalvosTxt: ReqFromTxt {
			y = "0.780 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1528";
		};
		class ReqNumSalvosTxt: ReqFromNameTxt {
			idc = 2002;
			y = "0.780 * safezoneH + safezoneY";
			text = "";
		};
		__CANCELCLOSEB3(-1);
	};
};
