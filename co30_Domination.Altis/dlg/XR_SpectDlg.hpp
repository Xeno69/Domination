class xr_SpectDlg {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['XR_SpectDlg', _this select 0];if (!isNil 'xr_mouse_end') then {xr_mouse_end = nil};d_teleport_off = false;[_this select 0, 1] call d_fnc_teleportdialoginit";
	onUnload = "uiNamespace setVariable ['XR_SpectDlg', nil];d_x_loop_end = true;xr_mouse_end = true;d_teleport_off = nil;if (!isNil 'd_resp_map_click_eh') then {removeMissionEventHandler ['MapSingleClick', d_resp_map_click_eh];d_resp_map_click_eh = nil;d_rmapclick_type = nil;};d_respawn_posis = nil;d_resp_lead_idx = nil;";
	class controlsBackground {
		class NearCardBG: D_RscCardBG {
			idc = 9995;
			x = SafeZoneX + SafeZoneW - 0.365;
			y = SafeZoneY + 0.118;
			w = 0.35;
			h = 0.235;
			colorBackground[] = {0.032, 0.045, 0.062, 0.78};
		};
		class NearCardAccent: D_RscAccentBar {
			idc = 9996;
			x = SafeZoneX + SafeZoneW - 0.365;
			y = SafeZoneY + 0.118;
			w = 0.35;
			h = 0.004;
		};
		class NearCardFrame: D_RscFrame {
			idc = 9997;
			x = SafeZoneX + SafeZoneW - 0.365;
			y = SafeZoneY + 0.118;
			w = 0.35;
			h = 0.235;
		};
		class Caption: RscText {
			idc = 9998;
			style = ST_RIGHT;
			font = "PuristaSemibold";
			x = SafeZoneX + SafeZoneW - 0.355;
			y = SafeZoneY + 0.128;
			w = 0.33;
			h = 0.034;
			size = 0.030;
			sizeEx = 0.030;
			shadow = 1;
			colorText[] = __GUI_TXT_RGB;
			colorBackground[] = {0, 0, 0, 0};
			text = "$STR_DOM_MISSIONSTRING_1725";
		};
		class NearDivider: D_RscDivider {
			idc = 9994;
			x = SafeZoneX + SafeZoneW - 0.355;
			y = SafeZoneY + 0.164;
			w = 0.33;
			h = 0.002;
		};
		class Text: d_RscStructuredText {
			idc = 9999;
			style = "1 + 16";
			text = "";
			x = SafeZoneX + SafeZoneW - 0.355;
			y = SafeZoneY + 0.172;
			w = 0.33;
			h = 0.174;
			colorText[] = __D_TXT_MAIN;
			colorBackground[] = {0, 0, 0, 0};
			size = 0.030;
			sizeEx = 0.030;
			shadow = 1;
			class Attributes {
				font = "PuristaMedium";
				color = "#edf2f7";
				align = "right";
				shadow = 1;
			};
		};
		class HelpCardBG: D_RscCardBG {
			idc = 9993;
			x = SafeZoneX + SafeZoneW - 0.54;
			y = SafeZoneY + SafeZoneH - 0.184;
			w = 0.525;
			h = 0.072;
			colorBackground[] = {0.032, 0.045, 0.062, 0.70};
		};
		class HelpCardFrame: D_RscFrame {
			idc = 9992;
			x = SafeZoneX + SafeZoneW - 0.54;
			y = SafeZoneY + SafeZoneH - 0.184;
			w = 0.525;
			h = 0.072;
		};
		class Help: RscText {
			style = ST_RIGHT;
			font = "PuristaMedium";
			x = SafeZoneX + SafeZoneW - 0.53;
			y = SafeZoneY + SafeZoneH - 0.180;
			w = 0.505;
			h = 0.032;
			size = 0.027;
			sizeEx = 0.027;
			shadow = 1;
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_1728";
		};
		class Help2: Help {
			y = SafeZoneY + SafeZoneH - 0.148;
			colorText[] = __D_TXT_MUTED;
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
		class TimerCardBG: D_RscCardBG {
			idc = 1025;
			x = "SafeZoneX + 0.36 * safeZoneW";
			y = "SafeZoneY + SafeZoneH - 0.092";
			w = "0.28 * safeZoneW";
			h = 0.084;
		};
		class TimerCardFrame: D_RscFrame {
			idc = 1026;
			x = "SafeZoneX + 0.36 * safeZoneW";
			y = "SafeZoneY + SafeZoneH - 0.092";
			w = "0.28 * safeZoneW";
			h = 0.084;
		};
		class TimerTextCap: FollowingCaption {
			idc = 1020;
			style = ST_LEFT;
			x = "SafeZoneX + 0.36 * safeZoneW + 0.012";
			y = "SafeZoneY + SafeZoneH - 0.088";
			w = "0.145 * safeZoneW";
			h = 0.028;
			sizeEx = 0.028;
			text = "$STR_DOM_MISSIONSTRING_1011";
		};
		class TimerText: TimerTextCap {
			idc = 1005;
			style = ST_RIGHT;
			font = "PuristaBold";
			colorText[] = __GUI_TXT_RGB;
			x = "SafeZoneX + 0.505 * safeZoneW";
			w = "0.135 * safeZoneW - 0.012";
			sizeEx = 0.031;
			text = "";
		};
		class TimerProgressBG: RscText {
			idc = 1027;
			x = "SafeZoneX + 0.36 * safeZoneW + 0.012";
			y = "SafeZoneY + SafeZoneH - 0.056";
			w = "0.28 * safeZoneW - 0.024";
			h = 0.011;
			colorBackground[] = {0.08, 0.11, 0.15, 0.95};
			text = "";
		};
		class TimerProgress {
			idc = 1028;
			type = CT_PROGRESS;
			style = 0;
			x = "SafeZoneX + 0.36 * safeZoneW + 0.012";
			y = "SafeZoneY + SafeZoneH - 0.056";
			w = "0.28 * safeZoneW - 0.024";
			h = 0.011;
			shadow = 0;
			colorFrame[] = {0, 0, 0, 0};
			colorBar[] = {0.36, 0.84, 0.96, 1};
			texture = "#(argb,8,8,3)color(1,1,1,1)";
		};
		class RespawnTextCap: TimerTextCap {
			idc = 1021;
			style = ST_LEFT;
			x = "SafeZoneX + 0.36 * safeZoneW + 0.012";
			y = "SafeZoneY + SafeZoneH - 0.041";
			w = "0.165 * safeZoneW";
			h = 0.028;
			sizeEx = 0.027;
			text = "$STR_DOM_MISSIONSTRING_1332";
		};
		class RespawnText: RespawnTextCap {
			idc = 1006;
			style = ST_RIGHT;
			font = "PuristaSemibold";
			colorText[] = {0.95, 0.42, 0.42, 1};
			x = "SafeZoneX + 0.525 * safeZoneW";
			w = "0.115 * safeZoneW - 0.012";
			sizeEx = 0.028;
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
		class PlayersGroup: RscControlsGroupNoScrollbars {
			idc = 1001;
			show = 0;
			x = "SafeZoneX + 0.015";
			y = "SafeZoneY + 0.118";
			w = "0.42 min (0.30 * safeZoneW)";
			h = "safeZoneH - 0.236";
			class controls {
				class PlayersCardBG: D_RscCardBG {
					idc = -1;
					x = 0;
					y = 0;
					w = "0.42 min (0.30 * safeZoneW)";
					h = "safeZoneH - 0.236";
					colorBackground[] = {0.032, 0.045, 0.062, 0.86};
				};
				class PlayersHeaderBG: RscText {
					idc = -1;
					x = 0;
					y = 0;
					w = "0.42 min (0.30 * safeZoneW)";
					h = 0.046;
					colorBackground[] = __D_BG_HEADER;
					text = "";
				};
				class PlayersAccent: D_RscAccentBar {
					idc = -1;
					x = 0;
					y = 0;
					w = "0.42 min (0.30 * safeZoneW)";
					h = 0.004;
				};
				class PlayersTitle: RscText {
					idc = 1007;
					font = "PuristaBold";
					x = 0.014;
					y = 0.008;
					w = "(0.42 min (0.30 * safeZoneW)) - 0.11";
					h = 0.034;
					sizeEx = 0.033;
					shadow = 1;
					colorText[] = __GUI_TXT_RGB;
					colorBackground[] = {0, 0, 0, 0};
					text = "$STR_DOM_MISSIONSTRING_1981";
				};
				class PlayersCount: RscText {
					idc = 1008;
					style = ST_RIGHT;
					font = "PuristaSemibold";
					x = "(0.42 min (0.30 * safeZoneW)) - 0.104";
					y = 0.010;
					w = 0.090;
					h = 0.030;
					sizeEx = 0.029;
					shadow = 1;
					colorText[] = __D_TXT_MUTED;
					colorBackground[] = {0, 0, 0, 0};
					text = "";
				};
				class PlayersHeaderDiv: D_RscDivider {
					idc = -1;
					x = 0;
					y = 0.046;
					w = "0.42 min (0.30 * safeZoneW)";
					h = 0.002;
				};
				class PlayersColBG: RscText {
					idc = -1;
					x = 0.008;
					y = 0.054;
					w = "(0.42 min (0.30 * safeZoneW)) - 0.016";
					h = 0.026;
					colorBackground[] = {0.020, 0.030, 0.045, 0.78};
					text = "";
				};
				class PlayersColLeft: RscText {
					idc = -1;
					font = "PuristaMedium";
					x = 0.016;
					y = 0.054;
					w = "(0.42 min (0.30 * safeZoneW)) - 0.13";
					h = 0.026;
					sizeEx = 0.024;
					shadow = 0;
					colorText[] = __D_TXT_MUTED;
					colorBackground[] = {0, 0, 0, 0};
					text = "$STR_DOM_MISSIONSTRING_1981";
				};
				class PlayersColRight: RscText {
					idc = -1;
					style = ST_RIGHT;
					font = "PuristaMedium";
					x = "(0.42 min (0.30 * safeZoneW)) - 0.126";
					y = 0.054;
					w = 0.110;
					h = 0.026;
					sizeEx = 0.024;
					shadow = 0;
					colorText[] = __D_TXT_MUTED;
					colorBackground[] = {0, 0, 0, 0};
					text = "DIST.";
				};
				class LeftPanel: D_RscListBox {
					idc = 1000;
					x = 0.008;
					y = 0.082;
					w = "(0.42 min (0.30 * safeZoneW)) - 0.016";
					h = "safeZoneH - 0.236 - 0.126";
					sizeEx = 0.031;
					rowHeight = 0.036;
					colorBackground[] = {0.018, 0.027, 0.040, 0.74};
					colorSelectBackground[] = __D_ACCENT_PRIMARY;
					colorSelectBackground2[] = __D_ACCENT_HOVER;
					colorTextRight[] = __D_TXT_MUTED;
					colorSelectRight[] = {1, 1, 1, 1};
					colorSelect2Right[] = {1, 1, 1, 1};
					colorPicture[] = {1, 1, 1, 0.92};
					colorPictureSelected[] = {1, 1, 1, 1};
					colorPictureRight[] = {1, 1, 1, 0.85};
					colorPictureRightSelected[] = {1, 1, 1, 1};
					text = "";
					onLBSelChanged = "_this call xr_fnc_targetsslbchange";
				};
				class PlayersFooterDiv: D_RscDivider {
					idc = -1;
					x = 0.008;
					y = "safeZoneH - 0.236 - 0.038";
					w = "(0.42 min (0.30 * safeZoneW)) - 0.016";
					h = 0.002;
				};
				class PlayersLegend: d_RscStructuredText {
					idc = 1009;
					x = 0.010;
					y = "safeZoneH - 0.236 - 0.033";
					w = "(0.42 min (0.30 * safeZoneW)) - 0.020";
					h = 0.028;
					size = 0.024;
					colorText[] = __D_TXT_MUTED;
					colorBackground[] = {0, 0, 0, 0};
					text = "";
					class Attributes {
						font = "PuristaMedium";
						color = "#a8b8c8";
						align = "left";
						shadow = 0;
					};
				};
				class PlayersFrame: D_RscFrame {
					idc = -1;
					x = 0;
					y = 0;
					w = "0.42 min (0.30 * safeZoneW)";
					h = "safeZoneH - 0.236";
				};
			};
		};
		class MapButton: D_RscButton {
			idc = 1002;
			text = "$STR_DOM_MISSIONSTRING_1333"; 
			action = "if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1001)) then {ctrlShow [1001, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1003) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1334');};if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 3000)) then {ctrlShow [3000, false];ctrlShow [900, false];ctrlShow [11003, false];ctrlShow [11004, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1002) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1333');d_x_loop_end = true;} else {ctrlShow [3000, true];ctrlShow [900, true];if (!isNil 'd_cur_map_endpos') then {ctrlShow [11003, true];ctrlShow [11004, true];};((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1002) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1333a'); call xr_fnc_updaterlb}";
			x = "SafeZoneX + SafeZoneW - 0.015 - (0.42 min (0.33 * safezoneW))";
			y = "SafeZoneY + SafeZoneH - 0.074";
			w = "0.42 min (0.33 * safezoneW)";
			h = 0.048;
		};
		class ShowPlayersButton: MapButton {
			idc = 1003;
			text = "$STR_DOM_MISSIONSTRING_1334"; 
			action = "if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 3000)) then {ctrlShow [3000, false];ctrlShow [900, false];ctrlShow [11003, false];ctrlShow [11004, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1002) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1333');d_x_loop_end = true;};if (ctrlShown ((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1001)) then {ctrlShow [1001, false];((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1003) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1334')} else {ctrlShow [1001, true];xr_spect_timer = -1;((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1003) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1334a')}";
			x = "SafeZoneX + 0.015";
			w = "0.22 min (0.16 * safezoneW)";
		};
		class NVGButton: MapButton {
			idc = 1004;
			text = "$STR_DOM_MISSIONSTRING_1335"; 
			action = "if (!xr_camnvgon) then {camUseNVG true; xr_camnvgon = true;((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1004) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1335a')} else {camUseNVG false; xr_camnvgon = false;((uiNamespace getVariable 'XR_SpectDlg') displayCtrl 1004) ctrlSetText (localize 'STR_DOM_MISSIONSTRING_1335')}";
			x = "SafeZoneX + 0.025 + (0.22 min (0.16 * safezoneW))";
			w = "0.22 min (0.16 * safezoneW)";
		};
		
		class RCGroup: RscControlsGroupNoScrollbars {
			idc = 3000;
			x = "SafeZoneX + 0.012";
			y = "SafeZoneY + 0.112";
			w = "safeZoneW - 0.024";
			h = "safeZoneH - 0.224";
			class controls {
				// 4 frame-around background strips leaving the Map cutout (0.26*sw+0.016 .. sw-0.032, 0.056 .. sh-0.390) 100% uncovered
				class RCBgTop: D_RscCardBG {
					x = 0;
					y = 0;
					w = "safeZoneW - 0.024";
					h = 0.056;
					colorBackground[] = __D_BG_PANEL;
				};
				class RCBgLeft: D_RscCardBG {
					x = 0;
					y = 0.056;
					w = "0.26 * safeZoneW + 0.016";
					h = "safeZoneH - 0.446";
					colorBackground[] = __D_BG_PANEL;
				};
				class RCBgRight: D_RscCardBG {
					x = "safeZoneW - 0.032";
					y = 0.056;
					w = 0.008;
					h = "safeZoneH - 0.446";
					colorBackground[] = __D_BG_PANEL;
				};
				class RCBgBottom: D_RscCardBG {
					x = 0;
					y = "safeZoneH - 0.390";
					w = "safeZoneW - 0.024";
					h = 0.166;
					colorBackground[] = __D_BG_PANEL;
				};
				class RCBorderFrame: D_RscFrame {
					x = 0;
					y = 0;
					w = "safeZoneW - 0.024";
					h = "safeZoneH - 0.224";
				};
				class MapFrame: D_RscFrame {
					x = "0.26 * safeZoneW + 0.016";
					y = 0.056;
					w = "0.74 * safeZoneW - 0.048";
					h = "safeZoneH - 0.446";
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
					w = "safeZoneW - 0.024";
					h = 0.044;
					sizeEx = 0.036;
				};
				class TitleAccent: D_RscAccentBar {
					x = 0;
					y = 0.044;
					w = "safeZoneW - 0.024";
					h = 0.004;
				};
				class PPosButton: RscLinkButtonBase {
					idc = 123321;
					x = "safeZoneW - 0.024 - 0.34";
					y = 0.004;
					w = 0.33;
					h = 0.036;
					text = "$STR_DOM_MISSIONSTRING_1532"; 
					action = "call xr_fnc_showppos";
					SizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
				};
				class List: D_RscListBox {
					idc = 1500;
					x = 0.008;
					y = 0.056;
					w = "0.26 * safeZoneW";
					h = "safeZoneH - 0.224 - 0.140";
					sizeEx = "2 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
					onLBSelChanged = "[_this, 1] call d_fnc_update_telerespsel";
				};
				class respawn: D_RscButtonPrimary {
					idc = 100102;
					text = "$STR_DOM_MISSIONSTRING_298"; 
					action = "call xr_fnc_closeSpectControls;0 spawn xr_fnc_buttonclickrespawn";
					x = "safeZoneW - 0.024 - 0.37";
					y = "safeZoneH - 0.224 - 0.076";
					w = 0.36;
					h = 0.068;
					sizeEx = 0.042;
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
					x = "0.26 * safeZoneW + 0.016";
					y = "safeZoneH - 0.224 - 0.158";
					w = "0.74 * safeZoneW - 0.048";
					h = 0.074;
					text = "";
					shadow = 0;
				};
				class Tdestination: RscText {
					idc = 100110;
					font = "PuristaSemibold";
					x = 0.012;
					y = "safeZoneH - 0.224 - 0.064";
					w = "0.52 * safeZoneW";
					h = 0.044;
					sizeEx = 0.034;
					text = "";
					colorText[] = {1, 0.88, 0.25, 1};
				};
			};
		};
		class Map: D_RscMapControl {
			idc = 900;
			show = 0;
			x = "SafeZoneX + 0.26 * safeZoneW + 0.028";
			y = "SafeZoneY + 0.168";
			w = "0.74 * safeZoneW - 0.048";
			h = "safeZoneH - 0.446";
			colorGrid[] = {0,0,0,0};
			colorGridMap[] = {0,0,0,0};
		};
		class Helptext: RscText {
			idc = 11003;
			show = 0;
			font = "PuristaMedium";
			x = "SafeZoneX + 0.26 * safeZoneW + 0.036";
			y = "SafeZoneY + safeZoneH - 0.352";
			w = "0.74 * safeZoneW - 0.064";
			h = 0.036;
			sizeEx = 0.030;
			text = "$STR_DOM_MISSIONSTRING_1990";
			shadow = 1;
			colorText[] = __D_TXT_MAIN;
			colorBackground[] = {0.025, 0.035, 0.048, 0.72};
		};
		class Helptext2: Helptext {
			idc = 11004;
			y = "SafeZoneY + safeZoneH - 0.316";
			text = "$STR_DOM_MISSIONSTRING_1991";
		};
	};
};
