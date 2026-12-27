class D_UnloadDialog {
	idd = -1;
	movingEnable = 1;
	onLoad="uiNamespace setVariable ['D_UnloadDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;d_unload_dialog_open = true;call d_fnc_fillunload";
	onUnLoad="uiNamespace setVariable ['D_UnloadDialog', nil];d_unload_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1319);
		class UnloadCard: D_RscCardBG {
			x = "0.180 * safezoneW + safezoneX";
			y = "0.100 * safezoneH + safezoneY";
			w = "0.640 * safezoneW";
			h = "0.820 * safezoneH";
		};
		class UnloadFrame: D_RscFrame {
			x = "0.180 * safezoneW + safezoneX";
			y = "0.100 * safezoneH + safezoneY";
			w = "0.640 * safezoneW";
			h = "0.820 * safezoneH";
		};
	};
	class controls {
		class SelectButton: D_RscButtonPrimary {
			idc = -1;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1320"; 
			action = "call d_fnc_unloadsetcargo";
			x = "0.350 * safezoneW + safezoneX";
			y = "0.836 * safezoneH + safezoneY";
			w = "0.300 * safezoneW";
			h = "0.054 * safezoneH";
		};
		__CANCELCLOSEB3(-1);
		class Unloadlistbox: D_RscListBox {
			idc = 101115;
			x = "0.210 * safezoneW + safezoneX";
			y = "0.186 * safezoneH + safezoneY";
			w = "0.580 * safezoneW";
			h = "0.626 * safezoneH";
			sizeEx = "0.030 * safezoneH";
			rowHeight = "0.052 * safezoneH";
			style = ST_LEFT;
		};
		class UnloadCaption: D_RscSectionHeader {
			x = "0.210 * safezoneW + safezoneX";
			y = "0.126 * safezoneH + safezoneY";
			w = "0.580 * safezoneW";
			h = "0.044 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1321";
		};
	};
};
