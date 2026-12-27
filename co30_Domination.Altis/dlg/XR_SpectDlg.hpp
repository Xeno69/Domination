class xr_SpectDlg {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['XR_SpectDlg', _this select 0];if (!isNil 'xr_mouse_end') then {xr_mouse_end = nil};d_teleport_off = false;[_this select 0, 1] call d_fnc_teleportdialoginit";
	onUnload = "uiNamespace setVariable ['XR_SpectDlg', nil];d_x_loop_end = true;xr_mouse_end = true;d_teleport_off = nil;";
	class controlsBackground {
		class Caption: RscText {
			idc = 9998;
			style = 1;
			font = "PuristaSemibold";
			x = SafeZoneX + SafeZoneW - 0.35;
			y = SafeZoneY + 0.13;
			w = 0.34;
			h = 0.04;
			size = 0.032;
			sizeEx = 0.032;
			shadow = 1;
			colorText[] = __GUI_TXT_RGB;
			colorBackground[] = {0, 0, 0, 0};
			text = "$STR_DOM_MISSIONSTRING_1725";
		};
		class Text: d_RscStructuredText {
			idc = 9999;
			style = "1 + 16";
			text = "";
			x = SafeZoneX + SafeZoneW - 0.35;
			y = SafeZoneY + 0.17;
			w = 0.34;
			h = 0.55;
			colorText[] = __D_TXT_MAIN;
			colorBackground[] = {0, 0, 0, 0};
			size = 0.032;
			sizeEx = 0.032;
			shadow = 1;
			class Attributes {
				font = "PuristaMedium";
				color = "#edf2f7";
				align = "center";
				shadow = 1;
			};
		};
		class Help: RscText {
			style = ST_RIGHT;
			font = "PuristaMedium";
			x = SafeZoneX + SafeZoneW - 0.52;
			y = SafeZoneY + SafeZoneH - 0.175;
			w = 0.50;
			h = 0.035;
			size = 0.028;
			sizeEx = 0.028;
			shadow = 1;
			colorText[] = {0.82, 0.88, 0.94, 0.80};
			text = "$STR_DOM_MISSIONSTRING_1728";
		};
		class Help2: Help {
			y = SafeZoneY + SafeZoneH - 0.14;
			text = "$STR_DOM_MISSIONSTRING_1729";
		};
		class MouseMovement: xr_mouseHandler {
			idc = 1212;
		};
	};
	class controls {
		class BorderTop {
			idc = -1;
			x = SafeZoneXAbs; y = SafeZoneY;
			w = SafeZoneWAbs; h = 0.1;
			type = CT_STATIC;
			style = ST_CENTER;
			font = "PuristaMedium";
			sizeEx = 0.04;
			colorText[] = __D_TXT_MAIN;
			colorBackground[] = __D_BG_HEADER;
			text = "";
		};
		class TopAccentBar: D_RscAccentBar {
			x = SafeZoneXAbs; y = SafeZoneY + 0.098;
			w = SafeZoneWAbs; h = 0.004;
		};
		class BorderBot: BorderTop {
			y = SafeZoneY + SafeZoneH - 0.1;
			colorBackground[] = __D_BG_FOOTER;
		};
		class BotAccentBar: D_RscAccentBar {
			x = SafeZoneXAbs; y = SafeZoneY + SafeZoneH - 0.102;
			w = SafeZoneWAbs; h = 0.003;
		};
		class ForgiveCaption: RscText {
			idc = 123456;
			x = "safeZoneX";
			y = "safeZoneY + 0.12";
			w = "safeZoneW";
			h = 0.042;
			sizeEx = 0.042;
			shadow = 2;
			style = ST_CENTER;
			colorText[] = {1, 0.30, 0.30, 1};
			font = "PuristaBold";
			text = "";
		};
		class ForgiveTimeCap: ForgiveCaption {
			idc = 123457;
			y = "SafeZoneY + 0.16";
			text = "";
		};
		class FollowingCaption: RscText {
			idc = -1;
			font = "PuristaMedium";
			x = "SafeZoneX + 0.02";
			y = "SafeZoneY + 0.028";
			w = 0.14;
			h = 0.04;
			sizeEx = 0.036;
			shadow = 1;
			colorText[] = __D_TXT_MUTED;
			text = "$STR_DOM_MISSIONSTRING_1330";
		};
		class FollowingText: FollowingCaption {
			idc = 1010;
			font = "PuristaSemibold";
			colorText[] = __D_TXT_MAIN;
			x = "SafeZoneX + 0.15";
			w = 0.24;
			text = "";
		};
		class SpectatingCaption: FollowingCaption {
			idc = -1;
			font = "PuristaBold";
			style = ST_CENTER;
			x = "SafeZoneX + (SafeZoneW / 2) - 0.14";
			y = "SafeZoneY + 0.028";
			w = 0.28;
			colorText[] = {1, 0.36, 0.36, 1};
			text = "$STR_DOM_MISSIONSTRING_1331";
		};
		class TimerTextCap: FollowingCaption {
			idc = 1020;
			x = "SafeZoneX + 0.43 * safeZoneW";
			y = "SafeZoneY + SafeZoneH - 0.092";
			w = 0.11;
			h = 0.038;
			sizeEx = 0.029;
			text = "$STR_DOM_MISSIONSTRING_1011";
		};
		class TimerText: TimerTextCap {
			idc = 1005;
			font = "PuristaSemibold";
			colorText[] = __GUI_TXT_RGB;
			x = "SafeZoneX + 0.43 * safeZoneW + 0.10";
			w = 0.12;
			text = "";
		};
		class RespawnTextCap: TimerTextCap {
			idc = 1021;
			x = "SafeZoneX + 0.43 * safeZoneW";
			y = "SafeZoneY + SafeZoneH - 0.052";
			w = 0.19;
			sizeEx = 0.029;
			text = "$STR_DOM_MISSIONSTRING_1332";
		};
		class RespawnText: RespawnTextCap {
			idc = 1006;
			font = "PuristaSemibold";
			colorText[] = __GUI_TXT_RGB;
			x = "SafeZoneX + 0.43 * safeZoneW + 0.18";
			w = 0.10;
			text = "$STR_DOM_MISSIONSTRING_1007";
		};
		class NoRespawnTextCap: RespawnTextCap {
			idc = 1022;
			colorText[] = {1, 0.40, 0.40, 1};
			x = "SafeZoneX + 0.02";
			y = "SafeZoneY + SafeZoneH - 0.175";
			w = 0.40;
			h = 0.07;
			text = "";
		};
		class LeftPanel: D_RscListBox {
			idc = 1000;
			x = "SafeZoneX + (SafeZoneW - (1.0 min (0.96 * safezoneW))) / 2";
			y = "SafeZoneY + (SafeZoneH - ((safeZoneH - 0.21) min 1.0)) / 2";
			w = "1.0 min (0.96 * safezoneW)";
			h = "(safeZoneH - 0.21) min 1.0";
			sizeEx = 0.038;
			text = "";
			onLBSelChanged = "_this call xr_fnc_targetsslbchange";
		};
		class MapButton: D_RscButton {
			idc = 1002;
			text = "$STR_DOM_MISSIONSTRING_1333"; 
			action = "if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1000)) then {ctrlShow [1000, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1003) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1334');};if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 3000)) then {ctrlShow [3000, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1002) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1333');d_x_loop_end = true;} else {ctrlShow [3000, true];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1002) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1333a'); call xr_fnc_updaterlb}";
			x = "SafeZoneX + SafeZoneW - 0.015 - (0.26 min (0.26 * safezoneW))";
			y = "SafeZoneY + SafeZoneH - 0.070";
			w = "0.26 min (0.26 * safezoneW)";
			h = 0.04;
		};
		class ShowPlayersButton: MapButton {
			idc = 1003;
			text = "$STR_DOM_MISSIONSTRING_1334"; 
			action = "if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 3000)) then {ctrlShow [3000, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1002) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1333');d_x_loop_end = true;};if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1000)) then {ctrlShow [1000, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1003) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1334')} else {ctrlShow [1000, true];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1003) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1334a')}";
			x = "SafeZoneX + 0.015";
			w = "0.20 min (0.20 * safezoneW)";
		};
		class NVGButton: MapButton {
			idc = 1004;
			text = "$STR_DOM_MISSIONSTRING_1335"; 
			action = "if (!xr_camnvgon) then {camUseNVG true; xr_camnvgon = true;((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1004) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1335a')} else {camUseNVG false; xr_camnvgon = false;((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1004) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1335')}";
			x = "SafeZoneX + 0.025 + (0.20 min (0.20 * safezoneW))";
			w = "0.20 min (0.20 * safezoneW)";
		};
		
		class RCGroup: RscControlsGroupNoScrollbars {
			idc = 3000;
			x = "SafeZoneX + (SafeZoneW - (1.0 min (0.96 * safezoneW))) / 2";
			y = "SafeZoneY + (SafeZoneH - ((safeZoneH - 0.21) min 1.0)) / 2";
			w = "1.0 min (0.96 * safezoneW)";
			h = "(safeZoneH - 0.21) min 1.0";
			class controls {
				class RCBgPanel: D_RscCardBG {
					x = 0;
					y = 0;
					w = "1.0 min (0.96 * safezoneW)";
					h = "(safeZoneH - 0.21) min 1.0";
					colorBackground[] = __D_BG_PANEL;
				};
				class Map: D_RscMapControl {
					idc = 900;
					x = "0.305 * (1.0 min (0.96 * safezoneW))";
					y = 0.044;
					w = "0.695 * (1.0 min (0.96 * safezoneW))";
					h = "((safeZoneH - 0.21) min 1.0) - 0.20";
					colorGrid[] = {0,0,0,0};
					colorGridMap[] = {0,0,0,0};
				};
				class Title: RscText {
					colorBackground[] = __D_BG_HEADER;
					colorText[] = __D_TXT_MAIN;
					font = "PuristaSemibold";
					shadow = 1;
					idc = 100111;
					text = "$STR_DOM_MISSIONSTRING_299";
					x = 0;
					y = 0;
					w = "1.0 min (0.96 * safezoneW)";
					h = 0.04;
				};
				class TitleAccent: D_RscAccentBar {
					x = 0;
					y = 0.04;
					w = "1.0 min (0.96 * safezoneW)";
					h = 0.004;
				};
				class PPosButton: RscLinkButtonBase {
					idc = 123321;
					x = "(1.0 min (0.96 * safezoneW)) - 0.31";
					y = 0.002;
					w = 0.3;
					h = 0.036;
					text = "$STR_DOM_MISSIONSTRING_1532"; 
					action = "call xr_fnc_showppos";
					SizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
				};
				class List: D_RscListBox {
					idc = 1500;
					x = 0;
					y = 0.044;
					w = "0.30 * (1.0 min (0.96 * safezoneW))";
					h = "((safeZoneH - 0.21) min 1.0) - 0.095";
					sizeEx = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
					onLBSelChanged = "[_this, 1] call d_fnc_update_telerespsel";
				};
				class respawn: D_RscButtonPrimary {
					idc = 100102;
					text = "$STR_DOM_MISSIONSTRING_298"; 
					action = "call xr_fnc_closeSpectControls;0 spawn xr_fnc_buttonclickrespawn";
					x = "(1.0 min (0.96 * safezoneW)) - 0.30";
					y = "((safeZoneH - 0.21) min 1.0) - 0.045";
					w = 0.295;
					h = 0.04;
					default = true;
				};
				class LogTxt: RscText {
					idc = 11002;
					style = ST_MULTI;
					font = "PuristaMedium";
					sizeEx = 0.028;
					lineSpacing = 1;
					colorBackground[] = __D_BG_CARD;
					colorText[] = __D_TXT_MAIN;
					x = "0.305 * (1.0 min (0.96 * safezoneW))";
					y = "((safeZoneH - 0.21) min 1.0) - 0.152";
					w = "0.695 * (1.0 min (0.96 * safezoneW))";
					h = 0.10;
					text = "";
					shadow = 0;
				};
				class Tdestination: RscText {
					idc = 100110;
					font = "PuristaSemibold";
					x = 0.01;
					y = "((safeZoneH - 0.21) min 1.0) - 0.044";
					w = "0.45 * (1.0 min (0.96 * safezoneW))";
					h = 0.036;
					sizeEx = 0.032;
					text = "";
					colorText[] = {1, 0.88, 0.25, 1};
				};
				class Helptext: Tdestination {
					idc = 11003;
					font = "PuristaMedium";
					x = "0.31 * (1.0 min (0.96 * safezoneW))";
					y = "((safeZoneH - 0.21) min 1.0) - 0.225";
					w = "0.68 * (1.0 min (0.96 * safezoneW))";
					text = "$STR_DOM_MISSIONSTRING_1990";
					shadow = 1;
					colorText[] = __D_TXT_MAIN;
				};
				class Helptext2: Helptext {
					idc = 11004;
					y = "((safeZoneH - 0.21) min 1.0) - 0.192";
					text = "$STR_DOM_MISSIONSTRING_1991";
				};
			};
		};
	};
};
