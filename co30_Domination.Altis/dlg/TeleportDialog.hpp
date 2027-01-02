class d_TeleportDialog {
	idd = -1;
	movingEnable = false;
	onLoad="uiNamespace setVariable ['d_TeleportDialog', _this select 0];d_teleport_dialog_open = true;d_teleport_off = false;[_this select 0, 0] call d_fnc_teleportdialoginit";
	onUnLoad="uiNamespace setVariable ['d_TeleportDialog', nil];d_x_loop_end = true;d_teleport_dialog_open = false;d_teleport_off = nil;if (!isNil 'd_resp_map_click_eh') then {removeMissionEventHandler ['MapSingleClick', d_resp_map_click_eh];d_resp_map_click_eh = nil;d_rmapclick_type = nil;};d_respawn_posis = nil;d_resp_lead_idx = nil;";
	class controlsBackground {
		class bg1: RscBG {
			x = SafeZoneXAbs;
			y = SafeZoneY;
			w = SafeZoneWAbs;
			h = SafeZoneH;
			idc = 100101;
			colorBackground[] = {0.025, 0.035, 0.048, 0.94};
		};
		class MainWindowCard: D_RscCardBG {
			x = "SafeZoneX + 0.015 * safeZoneW";
			y = "SafeZoneY + 0.020 * safeZoneH";
			w = "0.970 * safeZoneW";
			h = "0.934 * safeZoneH";
			colorBackground[] = __D_BG_PANEL;
		};
		class MainWindowFrame: D_RscFrame {
			x = "SafeZoneX + 0.015 * safeZoneW";
			y = "SafeZoneY + 0.020 * safeZoneH";
			w = "0.970 * safeZoneW";
			h = "0.934 * safeZoneH";
		};
		class TitleAccent: D_RscAccentBar {
			x = "SafeZoneX + 0.015 * safeZoneW";
			y = "SafeZoneY + 0.064 * safeZoneH";
			w = "0.970 * safeZoneW";
			h = "0.004 * safeZoneH";
		};
		class MapFrame: D_RscFrame {
			x = "SafeZoneX + 0.290 * safeZoneW";
			y = "SafeZoneY + 0.076 * safeZoneH";
			w = "0.688 * safeZoneW";
			h = "0.704 * safeZoneH";
		};
		class ListFrame: D_RscFrame {
			x = "SafeZoneX + 0.022 * safeZoneW";
			y = "SafeZoneY + 0.076 * safeZoneH";
			w = "0.260 * safeZoneW";
			h = "0.814 * safeZoneH";
		};
	};
	class controls {
		class Map: D_RscMapControl {
			idc = 900;
			x = "SafeZoneX + 0.290 * safeZoneW";
			y = "SafeZoneY + 0.076 * safeZoneH";
			w = "0.688 * safeZoneW";
			h = "0.704 * safeZoneH";
			colorGrid[] = {0,0,0,0};
			colorGridMap[] = {0,0,0,0};
		};
		class Title: RscText {
			colorBackground[] = __D_BG_HEADER;
			colorText[] = __D_TXT_MAIN;
			font = "PuristaSemibold";
			shadow = 1;
			idc = 100111;
			text = "$STR_DOM_MISSIONSTRING_1254";
			x = "SafeZoneX + 0.015 * safeZoneW";
			y = "SafeZoneY + 0.020 * safeZoneH";
			w = "0.970 * safeZoneW";
			h = "0.044 * safeZoneH";
			sizeEx = "0.030 * safeZoneH";
		};
		class ListBackground: RscText {
			colorBackground[] = __D_BG_LIST;
			idc = 1001;
			x = "SafeZoneX + 0.022 * safeZoneW";
			y = "SafeZoneY + 0.076 * safeZoneH";
			w = "0.260 * safeZoneW";
			h = "0.814 * safeZoneH";
		};
		class List: D_RscListBox {
			idc = 1500;
			x = "SafeZoneX + 0.022 * safeZoneW";
			y = "SafeZoneY + 0.076 * safeZoneH";
			w = "0.260 * safeZoneW";
			h = "0.814 * safeZoneH";
			sizeEx = "0.028 * safeZoneH";
			onLBSelChanged = "[_this, 0] call d_fnc_update_telerespsel";
		};
		class respawn: D_RscButtonPrimary {
			idc = 100102;
			text = "$STR_DOM_MISSIONSTRING_1250"; 
			action = "[0] call d_fnc_beam_tele";
			x = "SafeZoneX + 0.778 * safeZoneW";
			y = "SafeZoneY + 0.900 * safeZoneH";
			w = "0.200 * safeZoneW";
			h = "0.044 * safeZoneH";
			default = true;
		};
		class cancelb: D_RscButtonDanger {
			idc = 100103;
			text = "$STR_DOM_MISSIONSTRING_1229"; 
			action = "CloseDialog 0";
			x = "SafeZoneX + 0.022 * safeZoneW";
			y = "SafeZoneY + 0.900 * safeZoneH";
			w = "0.200 * safeZoneW";
			h = "0.044 * safeZoneH";
			default = false;
		};
		class LogTxt: RscText {
			idc = 11002;
			style = ST_MULTI;
			font = "PuristaMedium";
			sizeEx = "0.024 * safeZoneH";
			lineSpacing = 1;
			colorBackground[] = __D_BG_CARD;
			colorText[] = __D_TXT_MAIN;
			x = "SafeZoneX + 0.290 * safeZoneW";
			y = "SafeZoneY + 0.788 * safeZoneH";
			w = "0.688 * safeZoneW";
			h = "0.102 * safeZoneH";
			text = "";
			shadow = 0;
		};
		class Tdestination: RscText {
			idc = 100110;
			style = ST_CENTER;
			font = "PuristaSemibold";
			x = "SafeZoneX + 0.235 * safeZoneW";
			y = "SafeZoneY + 0.900 * safeZoneH";
			w = "0.530 * safeZoneW";
			h = "0.044 * safeZoneH";
			sizeEx = "0.026 * safeZoneH";
			text = "";
			colorText[] = {1, 0.88, 0.25, 1};
		};
		class dtext: Tdestination {
			idc = -1;
			style = ST_RIGHT;
			font = "PuristaMedium";
			x = "SafeZoneX + SafeZoneW - 0.25";
			y = "SafeZoneY + 0.960 * safeZoneH";
			w = 0.235;
			h = 0.032;
			sizeEx = 0.026;
			colorText[] = {0.62, 0.70, 0.78, 0.78};
			text = __DOM_NVER_STR__;
		};
		class Helptext: Tdestination {
			idc = 11003;
			style = ST_LEFT;
			x = "SafeZoneX + 0.296 * safeZoneW";
			y = "SafeZoneY + 0.082 * safeZoneH";
			w = "0.676 * safeZoneW";
			h = "0.032 * safeZoneH";
			sizeEx = "0.024 * safeZoneH";
			text = "$STR_DOM_MISSIONSTRING_1990";
			shadow = 1;
			colorText[] = {1,1,1,1};
		};
		class Helptext2: Helptext {
			idc = 11004;
			y = "SafeZoneY + 0.742 * safeZoneH";
			text = "$STR_DOM_MISSIONSTRING_1991";
		};
	};
};
