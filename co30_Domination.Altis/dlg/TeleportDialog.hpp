class d_TeleportDialog {
	idd = -1;
	movingEnable = false;
	onLoad="uiNamespace setVariable ['d_TeleportDialog', _this select 0];d_teleport_dialog_open = true;d_teleport_off = false;[_this select 0, 0] call d_fnc_teleportdialoginit";
	onUnLoad="uiNamespace setVariable ['d_TeleportDialog', nil];d_x_loop_end = true;d_teleport_dialog_open = false;d_teleport_off = nil;";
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
			x = "0.7 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "0.6 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "38.6 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "23.8 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			colorBackground[] = __D_BG_PANEL;
		};
		class MainWindowFrame: D_RscFrame {
			x = "0.7 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "0.6 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "38.6 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "23.8 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
		};
		class TitleAccent: D_RscAccentBar {
			x = "1 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "1.9 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "38 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "0.1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
		};
		class Map: D_RscMapControl {
			idc = 900;
			x = "13.1 *(((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW -((safezoneW / safezoneH) min 1.2))/2)";
			y = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "25.9 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "18.0 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			colorGrid[] = {0,0,0,0};
			colorGridMap[] = {0,0,0,0};
		};
		class MapFrame: D_RscFrame {
			x = "13.1 *(((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW -((safezoneW / safezoneH) min 1.2))/2)";
			y = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "25.9 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "18.0 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
		};
		class ListFrame: D_RscFrame {
			x = "1 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "12 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "21.0 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
		};
	};
	class controls {
		class Title: RscText {
			colorBackground[] = __D_BG_HEADER;
			colorText[] = __D_TXT_MAIN;
			font = "PuristaSemibold";
			shadow = 1;
			idc = 100111;
			text = "$STR_DOM_MISSIONSTRING_1254";
			x = "1 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "0.9 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "38 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
		};
		class ListBackground: RscText {
			colorBackground[] = __D_BG_LIST;
			idc = 1001;
			x = "1 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "12 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "21.0 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
		};
		class List: D_RscListBox {
			idc = 1500;
			x = "1 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "12 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "21.0 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			sizeEx = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			onLBSelChanged = "[_this, 0] call d_fnc_update_telerespsel";
		};
		class respawn: D_RscButtonPrimary {
			idc = 100102;
			text = "$STR_DOM_MISSIONSTRING_1250"; 
			action = "[0] call d_fnc_beam_tele";
			x = "27 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "23.1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "12 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			default = true;
		};
		class cancelb: D_RscButtonDanger {
			idc = 100103;
			text = "$STR_DOM_MISSIONSTRING_1229"; 
			action = "CloseDialog 0";
			x = "1 *(((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "23.1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "12 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			default = false;
		};
		
		class LogTxt: RscText {
			idc = 11002;
			style = ST_MULTI;
			font = "PuristaMedium";
			sizeEx = 0.028;
			lineSpacing = 1;
			colorBackground[] = __D_BG_CARD;
			colorText[] = __D_TXT_MAIN;
			x = "13.1 *(((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW -((safezoneW / safezoneH) min 1.2))/2)";
			y = "20.05 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "25.9 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "2.95 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			text = "";
			shadow = 0;
		};
		class Tdestination: RscText {
			idc = 100110;
			font = "PuristaSemibold";
			x = "14 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "23.1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "12.5 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			sizeEx = "0.85 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			text = "";
			colorText[] = {1, 0.88, 0.25, 1};
		};
		class dtext: Tdestination {
			style = ST_RIGHT;
			font = "PuristaMedium";
			x = "SafeZoneX + SafeZoneW - 0.25";
			y = "SafeZoneY + SafeZoneH - 0.05";
			w = 0.24;
			h = 0.04;
			sizeEx = 0.028;
			colorText[] = {0.62, 0.70, 0.78, 0.78};
			text = __DOM_NVER_STR__;
		};
		class Helptext: Tdestination {
			idc = 11003;
			x = "13.4 * (((safezoneW / safezoneH) min 1.2) / 40) + (safezoneX + (safezoneW - ((safezoneW / safezoneH) min 1.2))/2)";
			y = "2.2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			w = "25.3 * (((safezoneW / safezoneH) min 1.2) / 40)";
			h = "1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			sizeEx = "0.85 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
			text = "$STR_DOM_MISSIONSTRING_1990";
			shadow = 1;
			colorText[] = {1,1,1,1};
		};
		class Helptext2: Helptext {
			idc = 11004;
			y = "18.8 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + (safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))/2)";
			text = "$STR_DOM_MISSIONSTRING_1991";
		};
	};
};
