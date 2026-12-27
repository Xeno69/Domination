class d_TransferScoreDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['d_TransferScoreDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_inittransferscoredialog;d_transferscore_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['d_TransferScoreDialog', nil];d_transferscore_dialog_open = false;";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1872);
		class LeftCard: D_RscCardBG {
			x = "0.060 * safezoneW + safezoneX";
			y = "0.100 * safezoneH + safezoneY";
			w = "0.310 * safezoneW";
			h = "0.820 * safezoneH";
		};
		class LeftFrame: D_RscFrame {
			x = "0.060 * safezoneW + safezoneX";
			y = "0.100 * safezoneH + safezoneY";
			w = "0.310 * safezoneW";
			h = "0.820 * safezoneH";
		};
		class RightCard: D_RscCardBG {
			x = "0.386 * safezoneW + safezoneX";
			y = "0.100 * safezoneH + safezoneY";
			w = "0.554 * safezoneW";
			h = "0.820 * safezoneH";
		};
		class RightFrame: D_RscFrame {
			x = "0.386 * safezoneW + safezoneX";
			y = "0.100 * safezoneH + safezoneY";
			w = "0.554 * safezoneW";
			h = "0.820 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class SelectPlayerComboCaption: D_RscSectionHeader {
			x = "0.080 * safezoneW + safezoneX";
			y = "0.126 * safezoneH + safezoneY";
			w = "0.270 * safezoneW";
			h = "0.044 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1220";
		};
		class UnitsCombo: RscUIComboBox {
			idc = 1001;
			x = "0.080 * safezoneW + safezoneX";
			y = "0.184 * safezoneH + safezoneY";
			w = "0.270 * safezoneW";
			h = "0.044 * safezoneH";
			sizeEx = "0.026 * safezoneH";
		};
		class ExecTransferButton: D_RscButtonPrimary {
			idc = 1007;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1873"; 
			action = "if (d_transscore > 0) then {0 spawn d_fnc_tranfserscoremsgdialog} else {closeDialog 0}";
			x = "0.660 * safezoneW + safezoneX";
			y = "0.828 * safezoneH + safezoneY";
			w = "0.250 * safezoneW";
			h = "0.054 * safezoneH";
		};
		class AmmountSlider {
			idc = 1008; 
			type = CT_SLIDER; 
			style = 1024; 
			x = "0.470 * safezoneW + safezoneX"; 
			y = "0.440 * safezoneH + safezoneY"; 
			w = "0.380 * safezoneW"; 
			h = "0.036 * safezoneH"; 
			color[] = {0.72, 0.80, 0.88, 0.90}; 
			coloractive[] = __D_ACCENT_RGB;
			onSliderPosChanged = "_this call d_fnc_tsdsliderposchanged";
		};
		class LeftText: D_RscLabel {
			idc = 1020;
			style = ST_RIGHT;
			sizeEx = "0.026 * safezoneH";
			x = "0.400 * safezoneW + safezoneX";
			y = "0.436 * safezoneH + safezoneY";
			w = "0.062 * safezoneW";
			h = "0.040 * safezoneH";
			text = "";
		};
		class RightText: LeftText {
			idc = 1021;
			style = ST_LEFT;
			x = "0.858 * safezoneW + safezoneX";
		};
		class CurrentScoreCaption: D_RscLabel {
			x = "0.430 * safezoneW + safezoneX";
			y = "0.180 * safezoneH + safezoneY";
			w = "0.260 * safezoneW";
			h = "0.054 * safezoneH";
			sizeEx = "0.030 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1874";
		};
		class CurrentScoreText: D_RscValue {
			idc = 1009;
			x = "0.700 * safezoneW + safezoneX";
			y = "0.180 * safezoneH + safezoneY";
			w = "0.210 * safezoneW";
			h = "0.054 * safezoneH";
			sizeEx = "0.030 * safezoneH";
			text = "";
		};
		class NewScoreCaption: CurrentScoreCaption {
			y = "0.256 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1875";
		};
		class NewScoreText: CurrentScoreText {
			idc = 1010;
			y = "0.256 * safezoneH + safezoneY";
			text = "";
		};
		class TransferScoreCaption: CurrentScoreCaption {
			y = "0.540 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1876";
		};
		class TransferScoreText: CurrentScoreText {
			idc = 1011;
			y = "0.540 * safezoneH + safezoneY";
			text = "";
		};
	};
};
