class D_StatusDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['D_StatusDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;(_this select 0) call d_fnc_statusdialoginit;d_showstatus_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_StatusDialog', nil];d_showstatus_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1318);
		class ColLeftCard: D_RscCardBG {
			x = "0.017 * safezoneW + safezoneX";
			y = "0.068 * safezoneH + safezoneY";
			w = "0.288 * safezoneW";
			h = "0.854 * safezoneH";
		};
		class ColLeftFrame: D_RscFrame {
			x = "0.017 * safezoneW + safezoneX";
			y = "0.068 * safezoneH + safezoneY";
			w = "0.288 * safezoneW";
			h = "0.854 * safezoneH";
		};
		class ColMidCard: D_RscCardBG {
			x = "0.318 * safezoneW + safezoneX";
			y = "0.068 * safezoneH + safezoneY";
			w = "0.340 * safezoneW";
			h = "0.854 * safezoneH";
		};
		class ColMidFrame: D_RscFrame {
			x = "0.318 * safezoneW + safezoneX";
			y = "0.068 * safezoneH + safezoneY";
			w = "0.340 * safezoneW";
			h = "0.854 * safezoneH";
		};
		class MidDivider: D_RscDivider {
			x = "0.326 * safezoneW + safezoneX";
			y = "0.654 * safezoneH + safezoneY";
			w = "0.324 * safezoneW";
			h = "0.002 * safezoneH";
		};
		class ColRightCard: D_RscCardBG {
			x = "0.670 * safezoneW + safezoneX";
			y = "0.068 * safezoneH + safezoneY";
			w = "0.310 * safezoneW";
			h = "0.854 * safezoneH";
		};
		class ColRightFrame: D_RscFrame {
			x = "0.670 * safezoneW + safezoneX";
			y = "0.068 * safezoneH + safezoneY";
			w = "0.310 * safezoneW";
			h = "0.854 * safezoneH";
		};
		class RightDivider1: D_RscDivider {
			x = "0.678 * safezoneW + safezoneX";
			y = "0.548 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.002 * safezoneH";
		};
		class RightDivider2: D_RscDivider {
			x = "0.678 * safezoneW + safezoneX";
			y = "0.738 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.002 * safezoneH";
		};
		class MapFrame: D_RscFrame {
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.595 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.325 * safezoneH";
		};
	};
	class controls {
		class TeamStatusButton: D_RscButton {
			idc = 11009;
			style = 0;
			text = "$STR_DOM_MISSIONSTRING_1301";
			action = "closeDialog 0;uiNamespace setVariable ['d_dyxn_gr_disp', findDisplay 46 createDisplay 'd_RscDisplayDynamicGroups'];0 spawn d_fnc_grouplead";
			x = "0.68 * safezoneW + safezoneX";
			y = "0.560 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.036 * safezoneH";
			sizeEx = "0.022 * safezoneH";
		};
		class AdminButton: TeamStatusButton {
			idc = 123123;
			text = "$STR_DOM_MISSIONSTRING_1305";
			action = "closeDialog 0;call d_fnc_admindialog";
			y = "0.604 * safezoneH + safezoneY";
		};
		class SaveDBButton: TeamStatusButton {
			idc = 123124;
			text = "$STR_DOM_MISSIONSTRING_1754";
			action = "closeDialog 0;createDialog 'D_DBSaveDialog'";
			y = "0.648 * safezoneH + safezoneY";
		};
		class DBTop10Button: TeamStatusButton {
			idc = 123125;
			text = "$STR_DOM_MISSIONSTRING_1757";
			action = "closeDialog 0;createDialog 'D_DBTop10Dialog'";
			y = "0.692 * safezoneH + safezoneY";
		};
		__CANCELCLOSEB3(-1);
		// top left title
		class ShowSideButton: RscLinkButtonBase {
			idc = 123126;
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.072 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.036 * safezoneH";
			sizeEx = "0.030 * safezoneH";
			style = ST_LEFT;
			text = "$STR_DOM_MISSIONSTRING_1306"; // Side Mission:
			action = "[0] call d_fnc_showsidemain_d";
			shadow = 0;
		};
		// top right
		class ShowMainButton: RscLinkButtonBase {
			x = "0.68 * safezoneW + safezoneX";
			y = "0.085 * safezoneH + safezoneY";
			w = "0.14 * safezoneW";
			h = "0.035 * safezoneH";
			style = ST_LEFT;
			sizeEx = "0.024 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1307"; // Main Target:
			action = "[1] call d_fnc_showsidemain_d";
			shadow = 0;
		};
		// top left box
		class SideMissionTxt: RscText {
			idc = 11002;
			style = ST_MULTI;
			font = "PuristaMedium";
			sizeEx = "0.022 * safezoneH";
			lineSpacing = 1;
			colorBackground[] = __D_BG_LIST;
			colorText[] = __D_TXT_MAIN;
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.110 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.125 * safezoneH";
			text = "";
			shadow = 0;
		};
		// middle left (upper) title
		class SecondaryCaption: D_RscSectionHeader {
			idc = 11090;
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.237 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.036 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1308"; // Secondary Main Target Mission:
		};
		// middle left (upper) box
		class SecondaryTxt: SideMissionTxt {
			idc = 11007;
			y = "0.275 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.173 * safezoneH";
			sizeEx = "0.022 * safezoneH";
		};
		// middle left (lower) title
		class IntelCaption: SecondaryCaption {
			idc = 11019;
			y = "0.450 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1309";
			sizeEx = "0.026 * safezoneH";
		};
		// middle left (lower) box
		class IntelTxt: SideMissionTxt {
			idc = 11018;
			y = "0.488 * safezoneH + safezoneY";
			h = "0.095 * safezoneH";
			sizeEx = "0.022 * safezoneH";
		};
		class MainTargetNumber: D_RscValue {
			idc = 11006;
			x = "0.83 * safezoneW + safezoneX";
			y = "0.085 * safezoneH + safezoneY";
			w = "0.145 * safezoneW";
			h = "0.035 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			text = "";
		};
		class MainTarget: D_RscValue {
			idc = 11003;
			x = "0.68 * safezoneW + safezoneX";
			y = "0.130 * safezoneH + safezoneY";
			w = "0.295 * safezoneW";
			h = "0.035 * safezoneH";
			sizeEx = "0.025 * safezoneH";
			text = "";
		};
#ifdef __TT__
		class TTNPointsCaption : RscText {
			x = "0.68 * safezoneW + safezoneX";
			y = "0.180 * safezoneH + safezoneY";
			w = "0.295 * safezoneW";
			h = "0.028 * safezoneH";
			sizeEx = "0.021 * safezoneH";
			colorText[] = __GUI_TXT_RGB;
			colorBackground[] = {1, 1, 1, 0};
			text = "$STR_DOM_MISSIONSTRING_1311";
			shadow = 0;
		};
		class TTGamePoints : RscText {
			idc = 11011;
			x = "0.68 * safezoneW + safezoneX";
			y = "0.210 * safezoneH + safezoneY";
			w = "0.295 * safezoneW";
			h = "0.028 * safezoneH";
			sizeEx = "0.021 * safezoneH";
			colorText[] = __GUI_TXT_RGB;
			colorBackground[] = {1, 1, 1, 0};
			text = "";
			shadow = 0;
		};
		class TTKillsCaption : TTNPointsCaption {
			y = "0.245 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1312";
		};
		class TTKillPoints : TTGamePoints {
			idc = 11012;
			y = "0.275 * safezoneH + safezoneY";
			text = "";
		};
#endif
		// bottom left box (map display with no caption)
		class Map: D_RscMapControl {
			idc = 11010;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.595 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.325 * safezoneH";
			showCountourInterval = false;
		};
		class ServerInfoCaption: D_RscLabel {
			x = "0.0203532 * safezoneW + safezoneX";
			y = "0.924 * safezoneH + safezoneY";
			w = "0.12 * safezoneW";
			h = "0.032 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1583a";
		};
		class ServerInfoText: ServerInfoCaption {
			idc = 12016;
			x = "0.14 * safezoneW + safezoneX";
			w = "0.45 * safezoneW";
			colorText[] = __D_TXT_MAIN;
			text = "";
		};
		class HintCaption: RscText {
			idc = -1;
			x = "0.42 * safezoneW + safezoneX";
			y = "0.021 * safezoneH + safezoneY";
			w = "0.52 * safezoneW";
			h = "0.038 * safezoneH";
			font = "PuristaMedium";
			sizeEx = "0.021 * safezoneH";
			shadow = 0;
			style = ST_RIGHT;
			colorText[] = __D_TXT_MUTED;
			colorBackground[] = {0, 0, 0, 0};
			text = "$STR_DOM_MISSIONSTRING_1313";
		};
		class RankCaption: D_RscLabel {
			idc = 12009;
			x = "0.68 * safezoneW + safezoneX";
			y = "0.325 * safezoneH + safezoneY";
			w = "0.29 * safezoneW";
			h = "0.032 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1314";
		};
		class RankPicture: D_RscPicture {
			idc = 12010;
			style = "48 + 0x800";
			x = "0.68 * safezoneW + safezoneX";
			y = "0.362 * safezoneH + safezoneY";
			w = "0.0225 * safezoneH";
			h = "0.030 * safezoneH";
			text = "";
			sizeEx = 256;
			colorText[] = {1, 1, 1, 1};
		};
		class RankString: D_RscValue {
			idc = 11014;
			x = "0.68 * safezoneW + safezoneX + 0.030 * safezoneH";
			y = "0.362 * safezoneH + safezoneY";
			w = "0.25 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.023 * safezoneH";
			text = "";
		};
		class ScoreCaption: RankCaption {
			y = "0.405 * safezoneH + safezoneY";
			w = "0.16 * safezoneW";
			h = "0.030 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1315";
		};
		class ScoreP: D_RscValue {
			idc = 11233;
			x = "0.85 * safezoneW + safezoneX";
			y = "0.405 * safezoneH + safezoneY";
			w = "0.125 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.023 * safezoneH";
			text = "0";
		};
		class CampsCaption: D_RscLabel {
			x = "0.68 * safezoneW + safezoneX";
			y = "0.440 * safezoneH + safezoneY";
			w = "0.16 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1316";
		};
		class CampsNumber: D_RscValue {
			idc = 11278;
			x = "0.85 * safezoneW + safezoneX";
			y = "0.440 * safezoneH + safezoneY";
			w = "0.125 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.023 * safezoneH";
			text = "";
		};
#ifdef __TT__
		class BarracksCaption: D_RscLabel {
			x = "0.68 * safezoneW + safezoneX";
			y = "0.475 * safezoneH + safezoneY";
			w = "0.16 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1959";
		};
		class BarrackNumber: D_RscValue {
			idc = 11279;
			x = "0.85 * safezoneW + safezoneX";
			y = "0.475 * safezoneH + safezoneY";
			w = "0.125 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.023 * safezoneH";
			text = "";
		};
#endif
		class RLivesCaption: D_RscLabel {
			idc = 30000;
			x = "0.68 * safezoneW + safezoneX";
			y = "0.510 * safezoneH + safezoneY";
			w = "0.16 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1317";
		};
		class RLivesNumber: D_RscValue {
			idc = 30001;
			x = "0.85 * safezoneW + safezoneX";
			y = "0.510 * safezoneH + safezoneY";
			w = "0.125 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.023 * safezoneH";
			text = "0";
		};
		class SettingsCaption: D_RscSectionHeader {
			idc = -1;
			x = "0.33 * safezoneW + safezoneX";
			y = "0.072 * safezoneH + safezoneY";
			w = "0.32 * safezoneW";
			h = "0.032 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			style = ST_LEFT;
			text = "$STR_DOM_MISSIONSTRING_1302";
		};
		class ViewDistanceCaption: D_RscLabel {
			idc = 1999;
			x = "0.33 * safezoneW + safezoneX";
			y = "0.103 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.023 * safezoneH";
			sizeEx = "0.020 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_358";
		};
		class VD_Slider: D_RscSlider {
			idc = 1000;
			x = "0.33 * safezoneW + safezoneX";
			y = "0.127 * safezoneH + safezoneY";
			w = "0.25 * safezoneW";
			h = "0.021 * safezoneH";
			onSliderPosChanged = "_this call d_fnc_vdsliderchanged";
		};
		
		class ViewDistanceVecCaption: ViewDistanceCaption {
			idc = 3333;
			y = "0.151 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_358V";
		};
		class VDVec_Slider: VD_Slider {
			idc = 3500;
			y = "0.175 * safezoneH + safezoneY";
			onSliderPosChanged = "_this call d_fnc_vdvecsliderchanged";
		};
		class ViewDistanceAirCaption: ViewDistanceCaption {
			idc = 3334;
			y = "0.199 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_358A";
		};
		class VDAir_Slider: VD_Slider {
			idc = 3501;
			y = "0.223 * safezoneH + safezoneY";
			onSliderPosChanged = "_this call d_fnc_vdairsliderchanged";
		};
		class VDCombiCaption: ViewDistanceCaption {
			idc = 1612;
			y = "0.249 * safezoneH + safezoneY";
			w = "0.21 * safezoneW";
			text = "$STR_DOM_MISSIONSTRING_2095";
		};
		class VDCombiCheckBox: RscCheckBox {
			idc = 1613;
			x = "0.55 * safezoneW + safezoneX";
			y = "0.249 * safezoneH + safezoneY";
			w = "0.01875 * safezoneH";
			h = "0.025 * safezoneH";
		};
#ifndef __TT__
		class AutoVDCaption: ViewDistanceCaption {
			idc = 1609;
			y = "0.277 * safezoneH + safezoneY";
			w = "0.21 * safezoneW";
			text = "$STR_DOM_MISSIONSTRING_1964";
		};
		class AutoVDCheckBox: RscCheckBox {
			idc = 1610;
			x = "0.55 * safezoneW + safezoneX";
			y = "0.277 * safezoneH + safezoneY";
			w = "0.01875 * safezoneH";
			h = "0.025 * safezoneH";
		};
#endif
		class GraslayerCaption: ViewDistanceCaption {
			idc = 1998;
			y = "0.305 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1287";
		};
		class GraslayerCombo: RscUIComboBox {
			idc = 1001;
			x = "0.33 * safezoneW + safezoneX";
			y = "0.329 * safezoneH + safezoneY";
			w = "0.25 * safezoneW";
			h = "0.025 * safezoneH";
			sizeEx = "0.020 * safezoneH";
			onLBSelChanged = "[_this] call d_fnc_glselchanged";
		};
		class PlayermarkerCaption: ViewDistanceCaption {
			idc = 1501;
			y = "0.358 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1289";
		};
		class PlayermarkerCombo: GraslayerCombo {
			idc = 1002;
			y = "0.382 * safezoneH + safezoneY";
			onLBSelChanged = "[_this] call d_fnc_pmselchanged"; 
		};
		class PlayernamesCaption: ViewDistanceCaption {
			idc = 1601;
			y = "0.411 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1291";
		};
		class PlayernamesCombo: PlayermarkerCombo {
			idc = 1602;
			y = "0.435 * safezoneH + safezoneY";
			onLBSelChanged = "[_this] call d_fnc_pnselchanged"; 
		};
		class TeamHudCaption: ViewDistanceCaption {
			idc = 3420;
			y = "0.464 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_2225";
		};
		class TeamHudCombo: PlayermarkerCombo {
			idc = 3421;
			y = "0.488 * safezoneH + safezoneY";
			onLBSelChanged = "[_this] call d_fnc_teamhudselchanged";
		};
		class EarplugsUserCaption: ViewDistanceCaption {
			idc = 3301;
			y = "0.517 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_2012";
		};
		class EarplugsUserCombo: PlayermarkerCombo {
			idc = 3302;
			y = "0.541 * safezoneH + safezoneY";
			onLBSelChanged = "[_this, 0] call d_fnc_userkeyselchanged"; 
		};
		class ThreeDMarkerUserCaption: ViewDistanceCaption {
			idc = 3401;
			y = "0.570 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_2013";
		};
		class ThreeDMarkerUserCombo: EarplugsUserCombo {
			idc = 3402;
			y = "0.594 * safezoneH + safezoneY";
			onLBSelChanged = "[_this, 1] call d_fnc_userkeyselchanged"; 
		};
		class ATCOptOutCaption: ViewDistanceCaption {
			idc = 3422;
			y = "0.624 * safezoneH + safezoneY";
			w = "0.215 * safezoneW";
			text = "$STR_DOM_MISSIONSTRING_2237";
		};
		class ATCOptOutCheckBox: RscCheckBox {
			idc = 3423;
			x = "0.55 * safezoneW + safezoneX";
			y = "0.624 * safezoneH + safezoneY";
			w = "0.01875 * safezoneH";
			h = "0.025 * safezoneH";
		};
		class PointsCaption: D_RscSectionHeader {
			idc = 3403;
			y = "0.659 * safezoneH + safezoneY";
			x = "0.33 * safezoneW + safezoneX";
			w = "0.315 * safezoneW";
			h = "0.024 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1294";
		};
		class PointsCaption2: D_RscLabel {
			idc = 3404;
			x = "0.33 * safezoneW + safezoneX";
			y = "0.684 * safezoneH + safezoneY";
			w = "0.315 * safezoneW";
			h = "0.022 * safezoneH";
			sizeEx = "0.020 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1295";
		};
		class CorporalPic: D_RscPicture {
			idc = 3405;
			style = "48 + 0x800";
			x = "0.33 * safezoneW + safezoneX";
			y = "0.710 * safezoneH + safezoneY";
			w = "0.0185 * safezoneH";
			h = "0.024 * safezoneH";
			text = __EVAL(getText(configfile>>"CfgRanks">>"1">>"texture"));
			sizeEx = 256;
			colorText[] = {1, 1, 1, 1};
		};
		class CorporalString: RscText {
			idc = 3406;
			font = "PuristaMedium";
			shadow = 0;
			x = "0.33 * safezoneW + safezoneX + 0.026 * safezoneH";
			y = "0.710 * safezoneH + safezoneY";
			w = "0.14 * safezoneW";
			h = "0.024 * safezoneH";
			sizeEx = "0.021 * safezoneH";
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
			text = __EVAL(getText(configfile>>"CfgRanks">>"1">>"displayName"));
		};
		class CorporalPoints: CorporalString {
			idc = 2001;
			font = "PuristaSemibold";
			colorText[] = __GUI_TXT_RGB;
			x = "0.49 * safezoneW + safezoneX";
			w = "0.14 * safezoneW";
			text = "";
		};
		class SergeantPic: CorporalPic {
			idc = 3407;
			y = "0.738 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"2">>"texture"));
		};
		class SergeantString: CorporalString {
			idc = 3408;
			y = "0.738 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"2">>"displayName"));
		};
		class SergeantPoints: CorporalPoints {
			idc = 2002;
			y = "0.738 * safezoneH + safezoneY";
			text = "";
		};
		class LieutenantPic: CorporalPic {
			idc = 3409;
			y = "0.766 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"3">>"texture"));
		};
		class LieutenantString: CorporalString {
			idc = 3410;
			y = "0.766 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"3">>"displayName"));
		};
		class LieutenantPoints: CorporalPoints {
			idc = 2003;
			y = "0.766 * safezoneH + safezoneY";
			text = "";
		};
		class CaptainPic: CorporalPic {
			idc = 3411;
			y = "0.794 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"4">>"texture"));
		};
		class CaptainString: CorporalString {
			idc = 3412;
			y = "0.794 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"4">>"displayName"));
		};
		class CaptainPoints: CorporalPoints {
			idc = 2004;
			y = "0.794 * safezoneH + safezoneY";
			text = "";
		};
		class MajorPic: CorporalPic {
			idc = 3413;
			y = "0.822 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"5">>"texture"));
		};
		class MajorString: CorporalString {
			idc = 3414;
			y = "0.822 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"5">>"displayName"));
		};
		class MajorPoints: CorporalPoints {
			idc = 2005;
			y = "0.822 * safezoneH + safezoneY";
			text = "";
		};
		class ColonelPic: CorporalPic {
			idc = 3415;
			y = "0.850 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"6">>"texture"));
		};
		class ColonelString: CorporalString {
			idc = 3416;
			y = "0.850 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"6">>"displayName"));
		};
		class ColonelPoints: CorporalPoints {
			idc = 2006;
			y = "0.850 * safezoneH + safezoneY";
			text = "";
		};
		class GeneralPic: CorporalPic {
			idc = 3417;
			y = "0.878 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"7">>"texture"));
		};
		class GeneralString: CorporalString {
			idc = 3418;
			y = "0.878 * safezoneH + safezoneY";
			text = __EVAL(getText(configfile>>"CfgRanks">>"7">>"displayName"));
		};
		class GeneralPoints: CorporalPoints {
			idc = 2007;
			y = "0.878 * safezoneH + safezoneY";
			text = "";
		};
		class DistTraveled: D_RscSectionHeader {
			idc = 6000;
			x = "0.68 * safezoneW + safezoneX";
			y = "0.748 * safezoneH + safezoneY";
			w = "0.28 * safezoneW";
			h = "0.030 * safezoneH";
			sizeEx = "0.022 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_2045";
		};
		class ByFoot: D_RscLabel {
			idc = 6001;
			x = "0.68 * safezoneW + safezoneX";
			w = "0.15 * safezoneW";
			h = "0.028 * safezoneH";
			sizeEx = "0.021 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_2046";
			y = "0.785 * safezoneH + safezoneY";
		};
		class ByFootVal: D_RscValue {
			idc = 6002;
			text = "";
			x = "0.835 * safezoneW + safezoneX";
			y = "0.785 * safezoneH + safezoneY";
			w = "0.14 * safezoneW";
			h = "0.028 * safezoneH";
			sizeEx = "0.022 * safezoneH";
		};
		class ByLandvehicle: ByFoot {
			idc = 6003;
			text = "$STR_DOM_MISSIONSTRING_2047";
			y = "0.817 * safezoneH + safezoneY";
		};
		class ByLandvehicleVal: ByFootVal {
			idc = 6004;
			y = "0.817 * safezoneH + safezoneY";
		};
		class ByAir: ByFoot {
			idc = 6005;
			text = "$STR_DOM_MISSIONSTRING_2048";
			y = "0.849 * safezoneH + safezoneY";
		};
		class ByAirVal: ByFootVal {
			idc = 6006;
			y = "0.849 * safezoneH + safezoneY";
		};
		class ByShip: ByFoot {
			idc = 6007;
			text = "$STR_DOM_MISSIONSTRING_2049";
			y = "0.881 * safezoneH + safezoneY";
		};
		class ByShipVal: ByFootVal {
			idc = 6008;
			y = "0.881 * safezoneH + safezoneY";
		};
	};
};
