class D_FakeUAVDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_FakeUAVDialog', _this select 0]";
	onUnLoad = "uiNamespace setVariable ['D_FakeUAVDialog', nil]";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1513);
		class MapFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.956 * safezoneW";
			h = "0.842 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class FakeMapText : D_RscLabel {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.072 * safezoneH + safezoneY";
			w = "0.80 * safezoneW";
			h = "0.032 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_1514";
		};
		class Map : D_RscMapControl {
			idc = 11111;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.022 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.956 * safezoneW";
			h = "0.842 * safezoneH";
			showCountourInterval = false;
			onMouseButtonClick = "_this call d_fnc_satellitedo; closeDialog 0;";
		};
	};
};
