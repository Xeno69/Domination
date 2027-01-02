#define ATC_X (safeZoneX + safeZoneW * 0.0125)
#define ATC_Y (safeZoneY + safeZoneH * 0.020)
#define ATC_W (safeZoneW * 0.975)
#define ATC_H (safeZoneH * 0.960)
#define ATC_HDR_H (safeZoneH * 0.042)
#define ATC_PAD_X (safeZoneW * 0.006)
#define ATC_PAD_Y (safeZoneH * 0.008)
#define ATC_MAP_X (ATC_X + ATC_PAD_X)
#define ATC_MAP_Y (ATC_Y + ATC_HDR_H + (safeZoneH * 0.010))
#define ATC_MAP_W (ATC_W * 0.64)
#define ATC_MAP_H (ATC_H - ATC_HDR_H - (safeZoneH * 0.072))
#define ATC_PAN_X (ATC_MAP_X + ATC_MAP_W + ATC_PAD_X)
#define ATC_PAN_W (ATC_W - ATC_MAP_W - (ATC_PAD_X * 3))
#define ATC_FONT_XS "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.78)"
#define ATC_FONT_S "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.86)"
#define ATC_FONT_M "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.96)"
#define ATC_FONT_L "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1.12)"

class D_ATCRadarMap: RscMapControl {
	colorBackground[] = {0.028, 0.040, 0.058, 1};
	colorOutside[] = {0.018, 0.026, 0.038, 1};
	colorSea[] = {0.022, 0.042, 0.068, 1};
	colorForest[] = {0.045, 0.080, 0.105, 0.52};
	colorForestBorder[] = {0.075, 0.130, 0.175, 0.42};
	colorRocks[] = {0.075, 0.100, 0.135, 0.50};
	colorRocksBorder[] = {0.105, 0.145, 0.195, 0.40};
	colorLevels[] = {0.16, 0.25, 0.35, 0.55};
	colorMainCountlines[] = {0.22, 0.36, 0.50, 0.65};
	colorCountlines[] = {0.12, 0.20, 0.30, 0.42};
	colorMainCountlinesWater[] = {0.10, 0.22, 0.34, 0.48};
	colorCountlinesWater[] = {0.07, 0.15, 0.24, 0.32};
	colorPowerLines[] = {0.20, 0.32, 0.44, 0.42};
	colorRailWay[] = {0.20, 0.32, 0.44, 0.42};
	colorNames[] = {0.62, 0.80, 0.94, 0.80};
	colorInactive[] = {0.10, 0.15, 0.22, 0.45};
	colorText[] = {0.72, 0.88, 1.0, 0.95};
	colorGrid[] = {0.16, 0.26, 0.38, 0.34};
	colorGridMap[] = {0.16, 0.26, 0.38, 0.34};
	colorTracks[] = {0.10, 0.16, 0.24, 0.30};
	colorTracksFill[] = {0.07, 0.11, 0.18, 0.24};
	colorRoads[] = {0.15, 0.23, 0.33, 0.48};
	colorRoadsFill[] = {0.10, 0.17, 0.25, 0.40};
	colorMainRoads[] = {0.22, 0.34, 0.48, 0.62};
	colorMainRoadsFill[] = {0.15, 0.25, 0.36, 0.50};
	colorTracksBorder[] = {0, 0, 0, 0};
	colorRoadsBorder[] = {0, 0, 0, 0};
	colorMainRoadsBorder[] = {0, 0, 0, 0};
	showCountourInterval = 0;
	sizeExLabel = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.44)";
	scaleMin = 0.01;
	scaleMax = 1.0;
	scaleDefault = 0.18;
	ptsPerSquareSea = 5;
	ptsPerSquareTxt = 20;
	ptsPerSquareCLn = 10;
	ptsPerSquareExp = 10;
	ptsPerSquareCost = 10;
	ptsPerSquareFor = 9;
	ptsPerSquareForEdge = 9;
	ptsPerSquareRoad = 6;
	ptsPerSquareObj = 9;
};

class D_ATCButton: D_RscButton {
	sizeEx = ATC_FONT_S;
};

class D_ATCSectionHdr: D_RscSectionHeader {
	sizeEx = ATC_FONT_S;
};

class D_ATCRadarDialog {
	idd = 7800;
	movingEnable = false;
	enableSimulation = true;
	effectTilesAlpha = 0.15;
	onLoad = "[_this select 0] call bis_fnc_guiEffectTiles; _this spawn d_fnc_atcradar_open";
	onUnload = "['UNLOAD'] call d_fnc_atcradar_action";

	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		class MainBG: RscText {
			idc = -1;
			x = ATC_X;
			y = ATC_Y;
			w = ATC_W;
			h = ATC_H;
			colorBackground[] = __D_BG_PANEL;
		};
		class TopBarBG: RscText {
			idc = -1;
			x = ATC_X;
			y = ATC_Y;
			w = ATC_W;
			h = ATC_HDR_H;
			colorBackground[] = __D_BG_HEADER;
		};
		class HeaderAccentLine: D_RscAccentBar {
			x = ATC_X;
			y = ATC_Y + ATC_HDR_H;
			w = ATC_W;
			h = safeZoneH * 0.004;
		};
		class MainBorder: D_RscFrame {
			x = ATC_X;
			y = ATC_Y;
			w = ATC_W;
			h = ATC_H;
		};
		class MapFrame: D_RscFrame {
			x = ATC_MAP_X;
			y = ATC_MAP_Y;
			w = ATC_MAP_W;
			h = ATC_MAP_H;
		};
		class RightPanelBG: D_RscCardBG {
			x = ATC_PAN_X;
			y = ATC_MAP_Y;
			w = ATC_PAN_W;
			h = ATC_H - ATC_HDR_H - (safeZoneH * 0.018);
		};
		class RightPanelFrame: D_RscFrame {
			x = ATC_PAN_X;
			y = ATC_MAP_Y;
			w = ATC_PAN_W;
			h = ATC_H - ATC_HDR_H - (safeZoneH * 0.018);
		};
	};

	class controls {
		// ================= TOP BAR =================
		class TitleTxt: RscText {
			idc = -1;
			x = ATC_X + (safeZoneW * 0.008);
			y = ATC_Y + (safeZoneH * 0.002);
			w = ATC_W * 0.165;
			h = ATC_HDR_H - (safeZoneH * 0.004);
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_L;
			shadow = 1;
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_2181";
		};
		class ZoomStatusTxt: RscText {
			idc = 7807;
			x = ATC_X + ATC_W * 0.180;
			y = ATC_Y + (safeZoneH * 0.006);
			w = ATC_W * 0.155;
			h = ATC_HDR_H - (safeZoneH * 0.012);
			style = ST_CENTER;
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_M;
			shadow = 0;
			colorText[] = {0.72, 0.95, 1.0, 1};
			colorBackground[] = {0.025, 0.060, 0.095, 0.96};
			text = "ZOOM 1.0x";
		};
		class ZoomStatusFrame: RscFrame {
			idc = -1;
			x = ATC_X + ATC_W * 0.180;
			y = ATC_Y + (safeZoneH * 0.006);
			w = ATC_W * 0.155;
			h = ATC_HDR_H - (safeZoneH * 0.012);
			colorText[] = {0.38, 0.78, 1.0, 0.92};
		};
		class OperatorStatusTxt: RscText {
			idc = 7801;
			x = ATC_X + ATC_W * 0.345;
			y = ATC_Y + (safeZoneH * 0.002);
			w = ATC_W * 0.185;
			h = ATC_HDR_H - (safeZoneH * 0.004);
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_M;
			shadow = 0;
			colorText[] = __GUI_TXT_RGB;
			text = "";
		};
		class RunwayStatusTxt: RscText {
			idc = 7802;
			x = ATC_X + ATC_W * 0.535;
			y = ATC_Y + (safeZoneH * 0.006);
			w = ATC_W * 0.175;
			h = ATC_HDR_H - (safeZoneH * 0.012);
			style = ST_CENTER;
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_M;
			shadow = 0;
			colorText[] = {0.34, 0.96, 0.56, 1};
			colorBackground[] = __D_BG_CARD;
			text = "";
		};
		class ClockStatsTxt: RscText {
			idc = 7803;
			x = ATC_X + ATC_W * 0.715;
			y = ATC_Y + (safeZoneH * 0.002);
			w = ATC_W * 0.235;
			h = ATC_HDR_H - (safeZoneH * 0.004);
			style = ST_RIGHT;
			font = "PuristaMedium";
			sizeEx = ATC_FONT_M;
			shadow = 0;
			colorText[] = __D_TXT_MUTED;
			text = "";
		};
		class CloseBtn: RscButton {
			idc = -1;
			style = ST_CENTER;
			font = "PuristaSemibold";
			sizeEx = "0.022 * safezoneH";
			x = ATC_X + ATC_W - (safeZoneH * 0.029);
			y = ATC_Y + (safeZoneH * 0.007);
			w = safeZoneH * 0.024;
			h = safeZoneH * 0.028;
			shadow = 0;
			borderSize = 0;
			colorText[] = {0.96, 0.96, 0.98, 0.95};
			colorBackground[] = {0.42, 0.10, 0.12, 0.88};
			colorFocused[] = {0.56, 0.12, 0.14, 0.95};
			colorBackgroundActive[] = {0.74, 0.16, 0.18, 1};
			text = "X";
			action = "closeDialog 0";
		};

		// ================= RADAR SCOPE =================
		class RadarMap: D_ATCRadarMap {
			idc = 7805;
			x = ATC_MAP_X;
			y = ATC_MAP_Y;
			w = ATC_MAP_W;
			h = ATC_MAP_H;
			onDraw = "_this call d_fnc_atcradar_draw";
			onMouseButtonDown = "_this call d_fnc_atcradar_click";
			onMouseMoving = "d_atc_ui_mousePos = [_this # 1, _this # 2];";
			onMouseExit = "d_atc_ui_mousePos = [];";
		};
		class BraaHudTxt: RscText {
			idc = 7808;
			x = ATC_MAP_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.006);
			w = ATC_MAP_W * 0.50;
			h = safeZoneH * 0.028;
			style = ST_LEFT;
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_XS;
			shadow = 1;
			colorText[] = {0.68, 0.95, 1.0, 0.96};
			colorBackground[] = {0.020, 0.036, 0.058, 0.78};
			text = "";
		};
		class AtisHudTxt: RscText {
			idc = 7809;
			x = ATC_MAP_X + ATC_MAP_W * 0.515;
			y = ATC_MAP_Y + (safeZoneH * 0.006);
			w = ATC_MAP_W * 0.48 - (safeZoneW * 0.005);
			h = safeZoneH * 0.028;
			style = ST_RIGHT;
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_XS;
			shadow = 1;
			colorText[] = {0.82, 0.92, 0.98, 0.95};
			colorBackground[] = {0.020, 0.036, 0.058, 0.78};
			text = "";
		};
		class TargetModeBanner: RscText {
			idc = 7806;
			x = ATC_MAP_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + ATC_MAP_H - (safeZoneH * 0.040);
			w = ATC_MAP_W - (safeZoneW * 0.01);
			h = safeZoneH * 0.035;
			style = ST_CENTER;
			font = "PuristaSemibold";
			sizeEx = ATC_FONT_M;
			colorText[] = {1, 0.92, 0.38, 1};
			colorBackground[] = {0.34, 0.22, 0.04, 0.94};
			text = "$STR_DOM_MISSIONSTRING_2202";
		};

		// ================= BOTTOM RADAR TOOLBAR =================
		class Rng5Btn: D_ATCButton {
			idc = 7850;
			x = ATC_MAP_X;
			y = ATC_MAP_Y + ATC_MAP_H + (safeZoneH * 0.009);
			w = ATC_MAP_W * 0.062;
			h = safeZoneH * 0.038;
			text = "5 km";
			action = "['RANGE', 5000] call d_fnc_atcradar_action";
		};
		class Rng10Btn: Rng5Btn {
			idc = 7851;
			x = ATC_MAP_X + ATC_MAP_W * 0.066;
			text = "10 km";
			action = "['RANGE', 10000] call d_fnc_atcradar_action";
		};
		class Rng20Btn: Rng5Btn {
			idc = 7852;
			x = ATC_MAP_X + ATC_MAP_W * 0.132;
			text = "20 km";
			action = "['RANGE', 20000] call d_fnc_atcradar_action";
		};
		class RngMapBtn: Rng5Btn {
			idc = 7853;
			x = ATC_MAP_X + ATC_MAP_W * 0.198;
			w = ATC_MAP_W * 0.056;
			text = "ALL";
			action = "['RANGE', -1] call d_fnc_atcradar_action";
		};
		class CenterBaseBtn: Rng5Btn {
			idc = 7854;
			x = ATC_MAP_X + ATC_MAP_W * 0.260;
			w = ATC_MAP_W * 0.070;
			text = "BASE";
			action = "['CENTER_BASE'] call d_fnc_atcradar_action";
		};
		class CenterSelBtn: Rng5Btn {
			idc = 7855;
			x = ATC_MAP_X + ATC_MAP_W * 0.334;
			w = ATC_MAP_W * 0.092;
			text = "TRACK";
			action = "['CENTER_SEL'] call d_fnc_atcradar_action";
		};

		class FltHostileModeBtn: D_ATCButton {
			idc = 7860;
			x = ATC_MAP_X + ATC_MAP_W * 0.432;
			y = ATC_MAP_Y + ATC_MAP_H + (safeZoneH * 0.009);
			w = ATC_MAP_W * 0.146;
			h = safeZoneH * 0.038;
			colorText[] = {1, 0.82, 0.36, 1};
			colorBackground[] = {0.22, 0.09, 0.08, 0.94};
			colorFocused[] = {0.30, 0.12, 0.10, 0.96};
			colorBackgroundActive[] = {0.38, 0.15, 0.12, 0.98};
			text = "TGT: AIR+LAND";
			action = "['CYCLE_HOSTILE_MODE'] call d_fnc_atcradar_action";
		};
		class FltGroundCB: RscCheckBox {
			idc = 7861;
			x = ATC_MAP_X + ATC_MAP_W * 0.584;
			y = ATC_MAP_Y + ATC_MAP_H + (safeZoneH * 0.013);
			w = safeZoneH * 0.022;
			h = safeZoneH * 0.028;
			checked = 1;
			onCheckedChanged = "['FILTER', 'GROUND', (_this # 1) == 1] call d_fnc_atcradar_action";
		};
		class FltGroundTxt: D_RscLabel {
			idc = -1;
			x = ATC_MAP_X + ATC_MAP_W * 0.606;
			y = ATC_MAP_Y + ATC_MAP_H + (safeZoneH * 0.010);
			w = ATC_MAP_W * 0.082;
			h = safeZoneH * 0.034;
			sizeEx = ATC_FONT_XS;
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_2197";
		};
		class FltRunwayCB: FltGroundCB {
			idc = 7862;
			x = ATC_MAP_X + ATC_MAP_W * 0.690;
			onCheckedChanged = "['FILTER', 'RUNWAY', (_this # 1) == 1] call d_fnc_atcradar_action";
		};
		class FltRunwayTxt: FltGroundTxt {
			x = ATC_MAP_X + ATC_MAP_W * 0.712;
			w = ATC_MAP_W * 0.076;
			text = "$STR_DOM_MISSIONSTRING_2198";
		};
		class FltThreatCB: FltGroundCB {
			idc = 7864;
			x = ATC_MAP_X + ATC_MAP_W * 0.790;
			onCheckedChanged = "['FILTER', 'THREAT', (_this # 1) == 1] call d_fnc_atcradar_action";
		};
		class FltThreatTxt: FltGroundTxt {
			x = ATC_MAP_X + ATC_MAP_W * 0.812;
			w = ATC_MAP_W * 0.084;
			text = "$STR_DOM_MISSIONSTRING_2251";
		};
		class FltTagsCB: FltGroundCB {
			idc = 7863;
			x = ATC_MAP_X + ATC_MAP_W * 0.898;
			onCheckedChanged = "['FILTER', 'TAGS', (_this # 1) == 1] call d_fnc_atcradar_action";
		};
		class FltTagsTxt: FltGroundTxt {
			x = ATC_MAP_X + ATC_MAP_W * 0.920;
			w = ATC_MAP_W * 0.080;
			text = "$STR_DOM_MISSIONSTRING_2199";
		};

		// ================= RIGHT PANEL: ACTIVE AIRCRAFT =================
		class HdrAircraft: D_ATCSectionHdr {
			idc = -1;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.005);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.026;
			text = "$STR_DOM_MISSIONSTRING_2185";
		};
		class AircraftList: D_RscListBox {
			idc = 7810;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.034);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.172;
			sizeEx = ATC_FONT_S;
			rowHeight = safeZoneH * 0.027;
			onLBSelChanged = "['SELECT_LB', _this # 1] call d_fnc_atcradar_action";
		};

		// ================= RIGHT PANEL: TELEMETRY =================
		class HdrTelemetry: D_ATCSectionHdr {
			idc = -1;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.212);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.026;
			text = "$STR_DOM_MISSIONSTRING_2186";
		};
		class TelemetryTxt: RscStructuredText {
			idc = 7820;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.241);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.184;
			size = ATC_FONT_S;
			colorBackground[] = __D_BG_LIST;
			text = "";
		};

		// ================= RIGHT PANEL: CLEARANCES =================
		class HdrClearance: D_ATCSectionHdr {
			idc = -1;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.431);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.026;
			text = "$STR_DOM_MISSIONSTRING_2187";
		};
		class RunwayCombo: RscUIComboBox {
			idc = 7830;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.460);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.031;
			sizeEx = ATC_FONT_S;
		};
		class BtnTakeoff: D_ATCButton {
			idc = 7831;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.496);
			w = (ATC_PAN_W - (safeZoneW * 0.014)) * 0.5;
			h = safeZoneH * 0.038;
			font = "PuristaSemibold";
			colorBackground[] = {0.07, 0.26, 0.15, 0.94};
			colorBackgroundActive[] = {0.13, 0.46, 0.26, 0.98};
			colorFocused[] = {0.10, 0.34, 0.20, 0.96};
			colorBorder[] = {0.30, 0.92, 0.52, 0.95};
			text = "$STR_DOM_MISSIONSTRING_2189";
			action = "['SEND_ORDER', 'TAKEOFF'] call d_fnc_atcradar_action";
		};
		class BtnLanding: BtnTakeoff {
			idc = 7832;
			x = ATC_PAN_X + (safeZoneW * 0.009) + ((ATC_PAN_W - (safeZoneW * 0.014)) * 0.5);
			colorBackground[] = {0.06, 0.23, 0.33, 0.94};
			colorBackgroundActive[] = {0.12, 0.42, 0.58, 0.98};
			colorFocused[] = {0.09, 0.30, 0.42, 0.96};
			colorBorder[] = {0.35, 0.88, 1.0, 0.95};
			text = "$STR_DOM_MISSIONSTRING_2190";
			action = "['SEND_ORDER', 'LANDING'] call d_fnc_atcradar_action";
		};
		class BtnHold: BtnTakeoff {
			idc = 7833;
			y = ATC_MAP_Y + (safeZoneH * 0.539);
			colorBackground[] = {0.30, 0.21, 0.05, 0.94};
			colorBackgroundActive[] = {0.52, 0.36, 0.09, 0.98};
			colorFocused[] = {0.38, 0.27, 0.07, 0.96};
			colorBorder[] = {1.0, 0.78, 0.24, 0.95};
			text = "$STR_DOM_MISSIONSTRING_2191";
			action = "['SEND_ORDER', 'HOLD'] call d_fnc_atcradar_action";
		};
		class BtnGoAround: BtnTakeoff {
			idc = 7834;
			x = ATC_PAN_X + (safeZoneW * 0.009) + ((ATC_PAN_W - (safeZoneW * 0.014)) * 0.5);
			y = ATC_MAP_Y + (safeZoneH * 0.539);
			colorBackground[] = {0.36, 0.09, 0.10, 0.94};
			colorBackgroundActive[] = {0.62, 0.14, 0.15, 0.98};
			colorFocused[] = {0.46, 0.11, 0.12, 0.96};
			colorBorder[] = {0.88, 0.25, 0.25, 0.95};
			text = "$STR_DOM_MISSIONSTRING_2192";
			action = "['SEND_ORDER', 'GOAROUND'] call d_fnc_atcradar_action";
		};

		// ================= RIGHT PANEL: TARGET & BROADCAST =================
		class HdrTarget: D_ATCSectionHdr {
			idc = -1;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.584);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.026;
			text = "$STR_DOM_MISSIONSTRING_2188";
		};
		class TargetTypeCombo: RunwayCombo {
			idc = 7840;
			y = ATC_MAP_Y + (safeZoneH * 0.613);
		};
		class NoteEdit: D_RscEdit {
			idc = 7841;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.649);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.034;
			sizeEx = ATC_FONT_S;
			maxChars = 80;
			text = "";
		};
		class BtnAssignTarget: D_ATCButton {
			idc = 7842;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.688);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.038;
			font = "PuristaSemibold";
			colorBackground[] = {0.30, 0.21, 0.05, 0.94};
			colorBackgroundActive[] = {0.52, 0.36, 0.09, 0.98};
			colorFocused[] = {0.38, 0.27, 0.07, 0.96};
			colorBorder[] = {1.0, 0.78, 0.24, 0.95};
			text = "$STR_DOM_MISSIONSTRING_2193";
			action = "['TOGGLE_TARGET_MODE'] call d_fnc_atcradar_action";
		};
		class BtnClearOrder: D_ATCButton {
			idc = 7843;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.731);
			w = (ATC_PAN_W - (safeZoneW * 0.014)) * 0.5;
			h = safeZoneH * 0.038;
			text = "$STR_DOM_MISSIONSTRING_2194";
			action = "['SEND_ORDER', 'CLEAR'] call d_fnc_atcradar_action";
		};
		class BtnBroadcast: D_RscButtonPrimary {
			idc = 7844;
			x = ATC_PAN_X + (safeZoneW * 0.009) + ((ATC_PAN_W - (safeZoneW * 0.014)) * 0.5);
			y = ATC_MAP_Y + (safeZoneH * 0.731);
			w = (ATC_PAN_W - (safeZoneW * 0.014)) * 0.5;
			h = safeZoneH * 0.038;
			sizeEx = ATC_FONT_S;
			text = "$STR_DOM_MISSIONSTRING_2195";
			action = "['BROADCAST'] call d_fnc_atcradar_action";
		};

		// ================= RIGHT PANEL: ATC EVENT LOG =================
		class HdrLog: D_ATCSectionHdr {
			idc = -1;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.776);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.026;
			text = "$STR_DOM_MISSIONSTRING_2250";
		};
		class EventLogTxt: RscStructuredText {
			idc = 7870;
			x = ATC_PAN_X + (safeZoneW * 0.005);
			y = ATC_MAP_Y + (safeZoneH * 0.805);
			w = ATC_PAN_W - (safeZoneW * 0.010);
			h = safeZoneH * 0.088;
			size = ATC_FONT_XS;
			colorBackground[] = __D_BG_LIST;
			text = "";
		};
	};
};
