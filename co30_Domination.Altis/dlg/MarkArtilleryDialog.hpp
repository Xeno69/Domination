class D_MarkArtilleryDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_MarkArtilleryDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initMarkArtyDlg;d_markarti_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_MarkArtilleryDialog', nil];d_markarti_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1524);
		class MapFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.874 * safezoneH";
		};
		class ArtyPanelCard: D_RscCardBG {
			x = "0.684 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.874 * safezoneH";
		};
		class ArtyPanelFrame: D_RscFrame {
			x = "0.684 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.874 * safezoneH";
		};
	};
	class controls {
		class SalvosText: D_RscSectionHeader {
			idc = 11009;
			x = "0.700 * safezoneW + safezoneX";
			y = "0.400 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1243";
		};
		class FireSeriesCombo: RscUIComboBox {
			idc = 889;
			x = "0.700 * safezoneW + safezoneX";
			y = "0.456 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
		};
		class ArtyTypeCombo: FireSeriesCombo {
			idc = 888;
			y = "0.184 * safezoneH + safezoneY";
			onLBSelChanged = "[_this] call d_fnc_artytypeselchanged2";
		};
		class ETA_text: D_RscValue {
			idc = 900;
			text = "$STR_DOM_MISSIONSTRING_1458";
			x = "0.700 * safezoneW + safezoneX";
			y = "0.560 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.052 * safezoneH";
			sizeEx = "0.028 * safezoneH";
		};
		class ArtyRequestButton: D_RscButtonDanger {
			idc = 890;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1244b";
			action = "call d_fnc_firearty2;closeDialog 0";
			x = "0.700 * safezoneW + safezoneX";
			y = "0.878 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.052 * safezoneH";
		};
		class Ordnance: D_RscSectionHeader {
			x = "0.700 * safezoneW + safezoneX";
			y = "0.128 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1245";
		};
		class Map: D_RscMapControl {
			idc = 11111;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.022 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.874 * safezoneH";
			showCountourInterval = false;
		};
		__CANCELCLOSEB3(-1);
	};
};
