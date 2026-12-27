class D_ParajumpDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "[_this select 0] call bis_fnc_guiEffectTiles;d_parajump_dialog_open = true";
	onUnLoad = "d_parajump_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1266);
		class MapFrame: D_RscFrame {
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.115 * safezoneH + safezoneY";
			w = "0.96 * safezoneW";
			h = "0.760 * safezoneH";
		};
		class InfoBarCard: D_RscCardBG {
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.880 * safezoneH + safezoneY";
			w = "0.96 * safezoneW";
			h = "0.074 * safezoneH";
		};
		class InfoBarFrame: D_RscFrame {
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.880 * safezoneH + safezoneY";
			w = "0.96 * safezoneW";
			h = "0.074 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class Map: D_RscMapControl {
			idc = -1;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.115 * safezoneH + safezoneY";
			w = "0.96 * safezoneW";
			h = "0.760 * safezoneH";
			showCountourInterval = false;
			onMouseButtonClick = "_pp = (_this select 0) ctrlMapScreenToWorld [_this select 2, _this select 3];if ([_pp, _this select 0] call d_fnc_checkpjumppos) then {d_global_jump_pos = _pp;closeDialog 0;};";
		};
		class ParaMapText: D_RscLabel {
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.074 * safezoneH + safezoneY";
			w = "0.95 * safezoneW";
			h = "0.036 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_1267";
		};
		class ParaMapText2: ParaMapText {
			x = "0.028 * safezoneW + safezoneX";
			y = "0.883 * safezoneH + safezoneY";
			w = "0.44 * safezoneW";
			h = "0.034 * safezoneH";
			colorText[] = __D_TXT_MUTED;
			text = "$STR_DOM_MISSIONSTRING_1269";
		};
		class ParaMapText3: ParaMapText2 {
			y = "0.917 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1271";
		};
		class ParaMapText4: D_RscValue {
			idc = 1000;
			x = "0.48 * safezoneW + safezoneX";
			y = "0.883 * safezoneH + safezoneY";
			w = "0.49 * safezoneW";
			h = "0.034 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			text = "";
		};
	};
};
