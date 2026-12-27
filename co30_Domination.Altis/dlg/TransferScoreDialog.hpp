class d_TransferScoreDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['d_TransferScoreDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_inittransferscoredialog;d_transferscore_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['d_TransferScoreDialog', nil];d_transferscore_dialog_open = false;";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BG($STR_DOM_MISSIONSTRING_1872);
		class LeftCard: D_RscCardBG {
			x = 0.05; y = 0.09;
			w = 0.31; h = 0.80;
		};
		class LeftFrame: D_RscFrame {
			x = 0.05; y = 0.09;
			w = 0.31; h = 0.80;
		};
		class RightCard: D_RscCardBG {
			x = 0.38; y = 0.09;
			w = 0.57; h = 0.80;
		};
		class RightFrame: D_RscFrame {
			x = 0.38; y = 0.09;
			w = 0.57; h = 0.80;
		};
	};
	class controls {
		__CANCELCLOSEB(-1);
		class SelectPlayerComboCaption: D_RscSectionHeader {
			x = 0.08; y = 0.11;
			w = 0.25; h = 0.042;
			sizeEx = 0.032;
			text = "$STR_DOM_MISSIONSTRING_1220";
		};
		class UnitsCombo: RscUIComboBox {
			idc = 1001;
			x = 0.08; y = 0.165;
			w = 0.25; h = 0.04;
			sizeEx = 0.032;
		};
		class ExecTransferButton: D_RscButtonPrimary {
			idc = 1007;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1873"; 
			action = "if (d_transscore > 0) then {0 spawn d_fnc_tranfserscoremsgdialog} else {closeDialog 0}";
			x = 0.68; y = 0.79; w = 0.24;
		};
		class AmmountSlider {
			idc = 1008; 
			type = CT_SLIDER; 
			style = 1024; 
			x = 0.45; 
			y = 0.4; 
			w = 0.38; 
			h = 0.03; 
			color[] = {0.72, 0.80, 0.88, 0.90}; 
			coloractive[] = __D_ACCENT_RGB;
			onSliderPosChanged = "_this call d_fnc_tsdsliderposchanged";
		};
		class LeftText: D_RscLabel {
			idc = 1020;
			style = ST_RIGHT;
			sizeEx = 0.032;
			x = 0.39; y = 0.392; w = 0.055; h = 0.032;
			text = "";
		};
		class RightText: LeftText {
			idc = 1021;
			style = ST_LEFT;
			x = 0.835;
		};
		class CurrentScoreCaption: D_RscLabel {
			x = 0.45;
			y = 0.16;
			w = 0.24;
			h = 0.06;
			sizeEx = 0.038;
			text = "$STR_DOM_MISSIONSTRING_1874";
		};
		class CurrentScoreText: D_RscValue {
			idc = 1009;
			x = 0.70;
			y = 0.16;
			w = 0.22;
			h = 0.06;
			sizeEx = 0.038;
			text = "";
		};
		class NewScoreCaption: CurrentScoreCaption {
			y = 0.23;
			text = "$STR_DOM_MISSIONSTRING_1875";
		};
		class NewScoreText: CurrentScoreText {
			idc = 1010;
			y = 0.23;
			text = "";
		};
		class TransferScoreCaption: CurrentScoreCaption {
			y = 0.50;
			text = "$STR_DOM_MISSIONSTRING_1876";
		};
		class TransferScoreText: CurrentScoreText {
			idc = 1011;
			y = 0.50;
			text = "";
		};
	};
};
