#define VEC_W (safezoneW * 0.66)
#define VEC_H (safezoneH * 0.84)
#define VEC_X (safezoneX + safezoneW * 0.17)
#define VEC_Y (safezoneY + safezoneH * 0.08)
#define VEC_HDR_H (safezoneH * 0.042)
#define VEC_FTR_H (safezoneH * 0.030)

class D_VecDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['D_VecDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initvecdialog;d_vec_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_VecDialog', nil];d_vec_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		class BackGroundCaption: RscText {
			x = VEC_X; y = VEC_Y;
			w = VEC_W; h = VEC_HDR_H;
			colorBackground[] = __D_BG_HEADER;
		};
		class HeaderAccentLine: D_RscAccentBar {
			x = VEC_X; y = VEC_Y + VEC_HDR_H;
			w = VEC_W; h = safezoneH * 0.004;
		};
		class MainCaption: RscText {
			x = VEC_X + (safezoneW * 0.012); y = VEC_Y + (safezoneH * 0.002);
			w = VEC_W * 0.75; h = VEC_HDR_H - (safezoneH * 0.004);
			font = "PuristaSemibold";
			sizeEx = safezoneH * 0.029;
			shadow = 1;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_1322";
		};
		class BackGroundMain: RscText {
			colorBackground[] = __D_BG_PANEL;
			x = VEC_X;
			y = VEC_Y + VEC_HDR_H + (safezoneH * 0.004);
			w = VEC_W;
			h = VEC_H - VEC_HDR_H - VEC_FTR_H - (safezoneH * 0.004);
		};
		class FooterBar: RscText {
			x = VEC_X; y = VEC_Y + VEC_H - VEC_FTR_H;
			w = VEC_W; h = VEC_FTR_H;
			colorBackground[] = __D_BG_FOOTER;
		};
		class FooterDivider: D_RscDivider {
			x = VEC_X; y = VEC_Y + VEC_H - VEC_FTR_H;
			w = VEC_W; h = safezoneH * 0.002;
		};
		class MainBorderFrame: D_RscFrame {
			x = VEC_X; y = VEC_Y;
			w = VEC_W; h = VEC_H;
		};
		class DomVer: RscText {
			x = VEC_X + (safezoneW * 0.012); y = VEC_Y + VEC_H - VEC_FTR_H + (safezoneH * 0.002);
			w = VEC_W * 0.4; h = VEC_FTR_H - (safezoneH * 0.004);
			font = "PuristaMedium";
			sizeEx = safezoneH * 0.020;
			shadow = 0;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.62, 0.70, 0.78, 0.78};
			text = __DOM_NVER_STR__;
		};
		class HeaderCard: D_RscCardBG {
			x = VEC_X + VEC_W * 0.03; y = VEC_Y + (safezoneH * 0.056);
			w = VEC_W * 0.94; h = safezoneH * 0.125;
		};
		class HeaderFrame: D_RscFrame {
			x = VEC_X + VEC_W * 0.03; y = VEC_Y + (safezoneH * 0.056);
			w = VEC_W * 0.94; h = safezoneH * 0.125;
		};
		class LeftCard: D_RscCardBG {
			idc = 44470;
			x = VEC_X + VEC_W * 0.03; y = VEC_Y + (safezoneH * 0.195);
			w = VEC_W * 0.455; h = safezoneH * 0.495;
		};
		class LeftFrame: D_RscFrame {
			idc = 44471;
			x = VEC_X + VEC_W * 0.03; y = VEC_Y + (safezoneH * 0.195);
			w = VEC_W * 0.455; h = safezoneH * 0.495;
		};
		class RightCard: D_RscCardBG {
			idc = 44472;
			x = VEC_X + VEC_W * 0.515; y = VEC_Y + (safezoneH * 0.195);
			w = VEC_W * 0.455; h = safezoneH * 0.495;
		};
		class RightFrame: D_RscFrame {
			idc = 44473;
			x = VEC_X + VEC_W * 0.515; y = VEC_Y + (safezoneH * 0.195);
			w = VEC_W * 0.455; h = safezoneH * 0.495;
		};
	};
	class controls {
		class CancelCloseButton: RscButton {
			idc = -1;
			style = ST_CENTER;
			font = "PuristaSemibold";
			sizeEx = safezoneH * 0.022;
			text = "X";
			action = "closeDialog 0";
			x = VEC_X + VEC_W - (safezoneH * 0.029);
			y = VEC_Y + (safezoneH * 0.007);
			w = safezoneH * 0.024;
			h = safezoneH * 0.028;
			shadow = 0;
			borderSize = 0;
			colorText[] = {0.96, 0.96, 0.98, 0.95};
			colorBackground[] = {0.42, 0.10, 0.12, 0.88};
			colorFocused[] = {0.56, 0.12, 0.14, 0.95};
			colorBackgroundActive[] = {0.74, 0.16, 0.18, 1};
		};
		class VecPicture: D_RscPicture {
			idc = 44444;
			style = "48 + 0x800";
			x = VEC_X + VEC_W * 0.35; y = VEC_Y + (safezoneH * 0.060);
			w = VEC_W * 0.30; h = safezoneH * 0.078;
			text = "";
			sizeEx = 256;
		};
		class VecDialogCaption2: D_RscValue {
			idc = 44445;
			style = ST_CENTER;
			x = VEC_X + VEC_W * 0.05;
			y = VEC_Y + (safezoneH * 0.140);
			w = VEC_W * 0.90;
			h = safezoneH * 0.036;
			sizeEx = safezoneH * 0.028;
			text = "Chopper 1";
		};
		class AmmoBoxCaption: D_RscSectionHeader {
			idc = 44454;
			style = ST_CENTER;
			x = VEC_X + VEC_W * 0.05;
			y = VEC_Y + (safezoneH * 0.208);
			w = VEC_W * 0.415;
			h = safezoneH * 0.034;
			sizeEx = safezoneH * 0.024;
			text = "$STR_DOM_MISSIONSTRING_1323";
		};
		class BoxPicture: D_RscPicture {
			idc = 44446;
			style = "48 + 0x800";
			x = VEC_X + VEC_W * 0.1675; y = VEC_Y + (safezoneH * 0.252);
			w = VEC_W * 0.18; h = safezoneH * 0.130;
			text = "";
			sizeEx = 256;
		};
		class BoxPicture2: D_RscPicture {
			idc = 44447;
			style = "48 + 0x800";
			x = VEC_X + VEC_W * 0.1975; y = VEC_Y + (safezoneH * 0.272);
			w = VEC_W * 0.12; h = safezoneH * 0.090;
			text = "";
			sizeEx = 256;
		};
		class DropAmmoButton: D_RscButton {
			idc = 44448;
			style = ST_CENTER;
			text = "$STR_DOM_MISSIONSTRING_1324";
			action = "[vehicle player, player] call d_fnc_dropammoboxdx";
			x = VEC_X + VEC_W * 0.07;
			y = VEC_Y + (safezoneH * 0.394);
			w = VEC_W * 0.375;
			h = safezoneH * 0.038;
			sizeEx = safezoneH * 0.022;
		};
		class LoadAmmoButton: DropAmmoButton {
			idc = 44452;
			text = "$STR_DOM_MISSIONSTRING_1325";
			action = "0 = [vehicle player, player] spawn d_fnc_loaddroppedx";
			y = VEC_Y + (safezoneH * 0.438);
		};
		class CreateVecCaption: D_RscSectionHeader {
			idc = 44450;
			style = ST_CENTER;
			x = VEC_X + VEC_W * 0.535;
			y = VEC_Y + (safezoneH * 0.208);
			w = VEC_W * 0.415;
			h = safezoneH * 0.034;
			sizeEx = safezoneH * 0.024;
			text = "$STR_DOM_MISSIONSTRING_1326";
		};
		class CreateListbox: D_RscListBox {
			idc = 44449;
			x = VEC_X + VEC_W * 0.535;
			y = VEC_Y + (safezoneH * 0.252);
			w = VEC_W * 0.415;
			h = safezoneH * 0.355;
			sizeEx = safezoneH * 0.024;
			rowHeight = safezoneH * 0.044;
			style = ST_LEFT;
			borderSize = 1;
		};
		class CreateVecButton: D_RscButtonPrimary {
			idc = 44451;
			style = ST_CENTER;
			text = "$STR_DOM_MISSIONSTRING_1326";
			action = "call d_fnc_create_vecx";
			x = VEC_X + VEC_W * 0.575;
			y = VEC_Y + (safezoneH * 0.622);
			w = VEC_W * 0.335;
			h = safezoneH * 0.044;
			sizeEx = safezoneH * 0.024;
		};
		class TeleportButton: DropAmmoButton {
			idc = 44453;
			text = "$STR_DOM_MISSIONSTRING_1250";
			action = "closeDialog 0;call d_fnc_teleportx";
			y = VEC_Y + (safezoneH * 0.482);
		};
#ifndef __TT__
		class SATViewButton: DropAmmoButton {
			idc = 44459;
			text = "$STR_DOM_MISSIONSTRING_1327";
			action = "closeDialog 0;createDialog 'D_FakeUAVDialog'";
			y = VEC_Y + (safezoneH * 0.526);
		};
#endif
		class UAVButton: DropAmmoButton {
			idc = 44460;
			text = "$STR_DOM_MISSIONSTRING_1327a";
			action = "closeDialog 0;call d_fnc_makeuav";
			y = VEC_Y + (safezoneH * 0.570);
		};
		class UAVCASButton: DropAmmoButton {
			idc = 44467;
			text = "$STR_DOM_MISSIONSTRING_1327b";
			action = "closeDialog 0;call d_fnc_makeuav_combat";
			y = VEC_Y + (safezoneH * 0.614);
		};
		class DeployMHQ: D_RscButtonPrimary {
			idc = 44462;
			style = ST_CENTER;
			text = "$STR_DOM_MISSIONSTRING_1328";
			action = "call d_fnc_deploy_mhq";
			x = VEC_X + VEC_W * 0.33;
			y = VEC_Y + (safezoneH * 0.706);
			w = VEC_W * 0.34;
			h = safezoneH * 0.044;
			sizeEx = safezoneH * 0.025;
		};
		class CamoCheckText: D_RscLabel {
			idc = 44466;
			x = VEC_X + VEC_W * 0.30;
			y = VEC_Y + (safezoneH * 0.760);
			w = VEC_W * 0.24;
			h = safezoneH * 0.030;
			style = ST_RIGHT;
			SizeEx = safezoneH * 0.022;
			text = "$STR_DOM_MISSIONSTRING_2044";
		};
		class CamoCheckBox: RscCheckBox {
			idc = 44464;
			x = VEC_X + VEC_W * 0.55;
			y = VEC_Y + (safezoneH * 0.760);
			w = safezoneH * 0.023;
			h = safezoneH * 0.030;
		};
	};
};
