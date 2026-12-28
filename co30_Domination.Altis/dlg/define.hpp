#define CT_STATIC			0
#define CT_BUTTON			1
#define CT_EDIT				2
#define CT_SLIDER			3
#define CT_COMBO			4
#define CT_LISTBOX			5
#define CT_TOOLBOX			6
#define CT_CHECKBOXES		7
#define CT_PROGRESS			8
#define CT_HTML				9
#define CT_STATIC_SKEW		10
#define CT_ACTIVETEXT		11
#define CT_TREE				12
#define CT_STRUCTURED_TEXT	13 
#define CT_3DSTATIC			20
#define CT_3DACTIVETEXT		21
#define CT_3DLISTBOX		22
#define CT_3DHTML			23
#define CT_3DSLIDER			24
#define CT_3DEDIT			25
#define CT_OBJECT			80
#define CT_OBJECT_ZOOM		81
#define CT_OBJECT_CONTAINER	82
#define CT_OBJECT_CONT_ANIM	83
#define CT_USER				99
#define ST_HPOS				0x0F
#define ST_LEFT				0
#define ST_RIGHT			1
#define ST_CENTER			2
#define ST_UP				3
#define ST_DOWN				4
#define ST_VCENTER			5
#define ST_TYPE				0xF0
#define ST_SINGLE			0
#define ST_MULTI			16
#define ST_TITLE_BAR		32
#define ST_PICTURE			48
#define ST_FRAME			64
#define ST_BACKGROUND		80
#define ST_GROUP_BOX		96
#define ST_GROUP_BOX2		112
#define ST_HUD_BACKGROUND	128
#define ST_TILE_PICTURE		144
#define ST_WITH_RECT		160
#define ST_LINE				176
#define ST_SHADOW			256
#define ST_NO_RECT			512
#define ST_KEEP_ASPECT_RATIO  0x800
#define ST_TITLE			ST_TITLE_BAR + ST_CENTER
#define FontHTML			"RobotoCondensed"
#define FontM				"RobotoCondensed"
#define Dlg_ROWS			36
#define Dlg_COLS			90
#define Dlg_CONTROLHGT		((100/Dlg_ROWS)/100)
#define Dlg_COLWIDTH		((100/Dlg_COLS)/100)
#define Dlg_TEXTHGT_MOD		0.9
#define Dlg_ROWSPACING_MOD	1.3
#define Dlg_ROWHGT			(Dlg_CONTROLHGT*Dlg_ROWSPACING_MOD)
#define Dlg_TEXTHGT			(Dlg_CONTROLHGT*Dlg_TEXTHGT_MOD)
#define UILEFT				0
#define UICOMBO				4
#define DEFAULTFONT			"RobotoCondensed"

#define __GUI_BCG_RGB {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"}
#define __GUI_TXT_RGB {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 1}
#define __GUI_1_RGB {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.69])","(profilenamespace getvariable ['GUI_BCG_RGB_G',0.75])","(profilenamespace getvariable ['GUI_BCG_RGB_B',0.5])",1}

#define __D_ACCENT_RGB {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.95}
#define __D_ACCENT_HOVER {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.82}
#define __D_ACCENT_PRIMARY {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.62}
#define __D_BG_PANEL {0.055, 0.070, 0.090, 0.92}
#define __D_BG_HEADER {0.085, 0.110, 0.145, 0.97}
#define __D_BG_FOOTER {0.040, 0.055, 0.075, 0.96}
#define __D_BG_CARD {0.032, 0.045, 0.062, 0.88}
#define __D_BG_CTRL {0.095, 0.125, 0.165, 0.95}
#define __D_BG_LIST {0.025, 0.036, 0.050, 0.95}
#define __D_BORDER_RGB {0.28, 0.36, 0.46, 0.55}
#define __D_TXT_MAIN {0.93, 0.95, 0.98, 1}
#define __D_TXT_MUTED {0.66, 0.74, 0.82, 0.94}

#define __DOM_NVER_STR__ "Domination! 4"

import RscText;
import RscFrame;
import RscButton;
import RscListBox;
import RscPicture;
import RscVignette;
import RscShortcutButton;
import RscCombo;
import RscXSliderH;
import RscControlsGroup;
import RscControlsGroupNoScrollbars;
import RscStructuredText;
import RscListNBox;
import RscEdit;
import RscCheckBox;
import RscMapControl;
import RscDisplayDynamicGroups;

class d_RscDisplayDynamicGroups: RscDisplayDynamicGroups {
	onLoad = "[""onLoad"", _this] call d_fnc_rscdisplaydynamicgroups";
	onUnload = "[""onUnload"", _this] call d_fnc_rscdisplaydynamicgroups";
};

class RscBG: RscText {
	idc = -1;
	type = CT_STATIC;
	x = 0;
	y = 0;
	h = 0.037;
	w = 0.3;
	style = 0;
	shadow = 1;
	colorShadow[] = {0,0,0,0.5};
	font = DEFAULTFONT;
	SizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	colorText[] = {1,1,1,1.0};
	colorBackground[] = {0,0,0,0};
	linespacing = 1;
	text = "";
};

class RscNavButton:RscButton {
	w = 0.1; h = 0.04;
	x = 0.90;
};

class D_RscPicture: RscPicture {
	type = CT_STATIC;
	idc = -1;
	style = ST_PICTURE;
	x = 0.1; y = 0.1;
	w = 0.4; h = 0.2;
	sizeEx = Dlg_TEXTHGT;
	colorBackground[] = {0, 0, 0, 0};
	font = FontM;
	text = "";
};
class D_RscMapControl: RscMapControl {
	idc = -1;
	onDraw = "[_this, 2] call d_fnc_mapondraw";
};

class D_RscCardBG: RscText {
	idc = -1;
	text = "";
	colorBackground[] = __D_BG_CARD;
	colorText[] = {0, 0, 0, 0};
	shadow = 0;
};

class D_RscDivider: RscText {
	idc = -1;
	text = "";
	colorBackground[] = __D_BORDER_RGB;
	colorText[] = {0, 0, 0, 0};
	shadow = 0;
};

class D_RscAccentBar: RscText {
	idc = -1;
	text = "";
	colorBackground[] = __D_ACCENT_RGB;
	colorText[] = {0, 0, 0, 0};
	shadow = 0;
};

class D_RscFrame: RscFrame {
	idc = -1;
	text = "";
	colorText[] = __D_BORDER_RGB;
	shadow = 0;
};

class D_RscSectionHeader: RscText {
	idc = -1;
	font = "PuristaSemibold";
	colorBackground[] = {0.095, 0.130, 0.175, 0.90};
	colorText[] = __D_TXT_MAIN;
	shadow = 0;
};

class D_RscLabel: RscText {
	idc = -1;
	font = "PuristaMedium";
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = __D_TXT_MUTED;
	shadow = 0;
};

class D_RscValue: RscText {
	idc = -1;
	font = "PuristaSemibold";
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = __GUI_TXT_RGB;
	shadow = 0;
};

class D_RscButton: RscButton {
	font = "PuristaMedium";
	shadow = 0;
	colorText[] = __D_TXT_MAIN;
	colorDisabled[] = {0.55, 0.60, 0.65, 0.42};
	colorBackground[] = __D_BG_CTRL;
	colorBackgroundDisabled[] = {0.06, 0.08, 0.10, 0.55};
	colorBackgroundActive[] = __D_ACCENT_HOVER;
	colorFocused[] = {0.13, 0.18, 0.24, 0.98};
	colorShadow[] = {0, 0, 0, 0.35};
	colorBorder[] = __D_ACCENT_RGB;
	borderSize = 0.004;
	offsetX = 0;
	offsetY = 0;
	offsetPressedX = 0.001;
	offsetPressedY = 0.001;
	soundEnter[] = {"\A3\ui_f\data\sound\RscButton\soundEnter",0.09,1};
	soundPush[] = {"\A3\ui_f\data\sound\RscButton\soundPush",0.09,1};
	soundClick[] = {"\A3\ui_f\data\sound\RscButton\soundClick",0.09,1};
	soundEscape[] = {"\A3\ui_f\data\sound\RscButton\soundEscape",0.09,1};
};

class D_RscButtonPrimary: D_RscButton {
	font = "PuristaSemibold";
	colorBackground[] = __D_ACCENT_PRIMARY;
	colorBackgroundActive[] = __D_ACCENT_RGB;
	colorFocused[] = __D_ACCENT_HOVER;
	colorBorder[] = {1, 1, 1, 0.75};
};

class D_RscButtonDanger: D_RscButton {
	font = "PuristaSemibold";
	colorBackground[] = {0.36, 0.09, 0.10, 0.94};
	colorBackgroundActive[] = {0.62, 0.14, 0.15, 0.98};
	colorFocused[] = {0.46, 0.11, 0.12, 0.96};
	colorBorder[] = {0.88, 0.25, 0.25, 0.95};
};

class D_RscListBox: RscListBox {
	font = "PuristaMedium";
	shadow = 0;
	colorText[] = __D_TXT_MAIN;
	colorDisabled[] = {0.6, 0.65, 0.7, 0.4};
	colorBackground[] = __D_BG_LIST;
	colorSelect[] = {1, 1, 1, 1};
	colorSelect2[] = {1, 1, 1, 1};
	colorSelectBackground[] = __D_ACCENT_HOVER;
	colorSelectBackground2[] = __D_ACCENT_RGB;
	colorShadow[] = {0, 0, 0, 0.4};
};

class D_RscListNBox: RscListNBox {
	font = "PuristaMedium";
	shadow = 0;
	colorText[] = __D_TXT_MAIN;
	colorDisabled[] = {0.6, 0.65, 0.7, 0.4};
	colorBackground[] = __D_BG_LIST;
	colorSelect[] = {1, 1, 1, 1};
	colorSelect2[] = {1, 1, 1, 1};
	colorSelectBackground[] = __D_ACCENT_HOVER;
	colorSelectBackground2[] = __D_ACCENT_RGB;
};

class D_RscEdit: RscEdit {
	font = "PuristaMedium";
	shadow = 0;
	colorBackground[] = __D_BG_LIST;
	colorText[] = __D_TXT_MAIN;
	colorSelection[] = __D_ACCENT_HOVER;
};

class D_RscSlider: RscXSliderH {
	color[] = {0.72, 0.80, 0.88, 0.85};
	colorActive[] = __D_ACCENT_RGB;
	colorDisabled[] = {0.5, 0.5, 0.5, 0.35};
};

class RscButtonBase: RscShortcutButton {
	idc = -1;
	type = 16;
	style = "0x02 + 0xC0";
	default = 0;
	shadow = 0;
	x = 0;
	y = 0;
	w = 0.3;
	h = 0.039216;
	animTextureNormal = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureDisabled = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureOver = "#(argb,8,8,3)color(1,1,1,0.5)";
	animTextureFocused = "#(argb,8,8,3)color(1,1,1,1)";
	animTexturePressed = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureDefault = "#(argb,8,8,3)color(1,1,1,1)";
	colorBackground[] = {0,0,0,0.8};
	colorBackground2[] = {1,1,1,0.5};
	color[] = {1,1,1,1};
	color2[] = {1,1,1,1};
	colorText[] = {1,1,1,1};
	colorDisabled[] = {1,1,1,0.25};
	period = 1.2;
	periodFocus = 1.2;
	periodOver = 1.2;
	size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	class TextPos {
		left = "0.25 * (((safezoneW / safezoneH) min 1.2) / 40)";
		top = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)) / 2";
		right = 0.005;
		bottom = 0.0;
	};
	class Attributes {
		font = DEFAULTFONT;
		color = "#E5E5E5";
		align = "left";
		shadow = "false";
	};
	class ShortcutPos {
		left = "(6.25 * (((safezoneW / safezoneH) min 1.2) / 40)) - 0.0225 - 0.005";
		top = 0.005;
		w = 0.0225;
		h = 0.03;
	};
};

class RscButtonMenu: RscShortcutButton {
	idc = -1;
	type = 16;
	style = "0x02 + 0xC0";
	default = 0;
	shadow = 0;
	x = 0;
	y = 0;
	w = 0.095589;
	h = 0.039216;
	animTextureNormal = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureDisabled = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureOver = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureFocused = "#(argb,8,8,3)color(1,1,1,1)";
	animTexturePressed = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureDefault = "#(argb,8,8,3)color(1,1,1,1)";
	colorBackground[] = {0,0,0,0.8};
	colorBackgroundFocused[] = {1,1,1,1};
	colorBackground2[] = {0.75,0.75,0.75,1};
	color[] = {1,1,1,1};
	colorFocused[] = {0,0,0,1};
	color2[] = {0,0,0,1};
	colorText[] = {1,1,1,1};
	colorDisabled[] = {1,1,1,0.25};
	period = 1.2;
	periodFocus = 1.2;
	periodOver = 1.2;
	size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	tooltipColorText[] = {1,1,1,1};
	tooltipColorBox[] = {1,1,1,1};
	tooltipColorShade[] = {0,0,0,0.65};
	class TextPos {
		left = "0.25 * (((safezoneW / safezoneH) min 1.2) / 40)";
		top = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)) / 2";
		right = 0.005;
		bottom = 0.0;
	};
	class Attributes {
		font = DEFAULTFONT;
		color = "#E5E5E5";
		align = "left";
		shadow = "false";
	};
	class ShortcutPos {
		left = "(6.25 * (((safezoneW / safezoneH) min 1.2) / 40)) - 0.0225 - 0.005";
		top = 0.005;
		w = 0.0225;
		h = 0.03;
	};
	soundEnter[] = {"\A3\ui_f\data\sound\RscButtonMenu\soundEnter",0.09,1};
	soundPush[] = {"\A3\ui_f\data\sound\RscButtonMenu\soundPush",0.09,1};
	soundClick[] = {"\A3\ui_f\data\sound\RscButtonMenu\soundClick",0.09,1};
	soundEscape[] = {"\A3\ui_f\data\sound\RscButtonMenu\soundEscape",0.09,1};
};

class RscLinkButtonBase {
	idc = -1;
	type = CT_BUTTON;
	style = ST_CENTER;
	default = false;
	font = "PuristaSemibold";
	sizeEx = 0.029;
	colorText[] = __D_TXT_MAIN;
	colorFocused[] = __GUI_TXT_RGB;
	colorDisabled[] = {0.55, 0.60, 0.65, 0.45};
	colorBackground[] = {0.095, 0.130, 0.175, 0.90};
	colorBackgroundDisabled[] = {0.06, 0.08, 0.10, 0.50};
	colorBackgroundActive[] = __D_ACCENT_HOVER;
	offsetX = 0;
	offsetY = 0;
	offsetPressedX = 0.001;
	offsetPressedY = 0.001;
	colorShadow[] = {0, 0, 0, 0.35};
	colorBorder[] = __D_ACCENT_RGB;
	borderSize = 0.004;
	soundEnter[] = {"\A3\ui_f\data\sound\RscButton\soundEnter",0.09,1};
	soundPush[] = {"\A3\ui_f\data\sound\RscButton\soundPush",0.09,1};
	soundClick[] = {"\A3\ui_f\data\sound\RscButton\soundClick",0.09,1};
	soundEscape[] = {"\A3\ui_f\data\sound\RscButton\soundEscape",0.09,1};
	x = 0.06; y = 0.11;
	w = 0.15; h = 0.1;
	text = "";
	action = "";
	shadow = 0;
};

class RscUIComboBox: RscCombo {
	type = UICOMBO;
	idc = -1;
	font = "PuristaMedium";
	sizeEx = 0.025;
	wholeHeight = 0.3;
	shadow = 0;
	colorText[] = __D_TXT_MAIN;
	colorBackground[] = __D_BG_LIST;
	colorSelect[] = {1, 1, 1, 1};
	colorSelectBackground[] = __D_ACCENT_HOVER;
	colorActive[] = __D_ACCENT_RGB;
};
class RscUIComboBox2: RscUIComboBox {
	sizeEx = 0.03;
};

class xr_mouseHandler : RscControlsGroup {
	onMouseButtonDown = "['MouseButtonDown',_this] call xr_fnc_DlgEvents";
	onMouseButtonUp = "['MouseButtonUp',_this] call xr_fnc_DlgEvents";
	onMouseZChanged = "['MouseZChanged',_this] call xr_fnc_DlgEvents";
	idc = -1;
	type = 15;
	style = 0;
	x = SafeZoneX; y = SafeZoneY;
	w = SafeZoneW; h = SafeZoneH;
	colorBackground[] = {0, 0, 0, 0};
};

#define __DDIALOG_BG(loc_str) \
	class BackGroundCaption: RscText { \
		x = 0; y = 0; \
		w = 1; h = 1 / 25; \
		colorBackground[] = __D_BG_HEADER; \
	}; \
	class HeaderAccentLine: D_RscAccentBar { \
		x = 0; y = 1 / 25; \
		w = 1; h = 0.004; \
	}; \
	class MainCaption: RscText { \
		x = 0.018; y = 0.002; \
		w = 0.72; h = 0.036; \
		font = "PuristaSemibold"; \
		sizeEx = 0.036; \
		shadow = 1; \
		colorBackground[] = {0, 0, 0, 0}; \
		colorText[] = __D_TXT_MAIN; \
		text = #loc_str; \
	}; \
	class BackGroundMain: RscText { \
		colorBackground[] = __D_BG_PANEL; \
		x = 0; \
		y = (1 / 25) + 0.004; \
		w = 1; \
		h = 1 - (2 / 25) - 0.004; \
	}; \
	class FooterBar: RscText { \
		x = 0; y = 1 - (1 / 25); \
		w = 1; h = 1 / 25; \
		colorBackground[] = __D_BG_FOOTER; \
	}; \
	class FooterDivider: D_RscDivider { \
		x = 0; y = 1 - (1 / 25); \
		w = 1; h = 0.002; \
	}; \
	class MainBorderFrame: D_RscFrame { \
		x = 0; y = 0; \
		w = 1; h = 1; \
	}; \
	class DomVer: RscText { \
		x = 0.018; y = 1 - 0.036; \
		w = 0.30; h = 0.032; \
		font = "PuristaMedium"; \
		sizeEx = 0.026; \
		shadow = 0; \
		colorBackground[] = {0, 0, 0, 0}; \
		colorText[] = {0.62, 0.70, 0.78, 0.78}; \
		text = __DOM_NVER_STR__; \
	}

#define __DDIALOG_BGN(loc_str) \
	class BackGroundCaption: RscText { \
		x = "0.0124502 * safezoneW + safezoneX"; y = "0.02 * safezoneH + safezoneY"; \
		w = "0.9751 * safezoneW"; h = "0.04 * safezoneH"; \
		colorBackground[] = __D_BG_HEADER; \
	}; \
	class HeaderAccentLine: D_RscAccentBar { \
		x = "0.0124502 * safezoneW + safezoneX"; y = "0.06 * safezoneH + safezoneY"; \
		w = "0.9751 * safezoneW"; h = "0.004 * safezoneH"; \
	}; \
	class MainCaption: RscText { \
		x = "0.024 * safezoneW + safezoneX"; y = "0.021 * safezoneH + safezoneY"; \
		w = "0.45 * safezoneW"; h = "0.038 * safezoneH"; \
		font = "PuristaSemibold"; \
		sizeEx = "0.030 * safezoneH"; \
		shadow = 1; \
		colorBackground[] = {0, 0, 0, 0}; \
		colorText[] = __D_TXT_MAIN; \
		text = #loc_str; \
	}; \
	class BackGroundMain: RscText { \
		colorBackground[] = __D_BG_PANEL; \
		x = "0.0124502 * safezoneW + safezoneX"; \
		y = "0.064 * safezoneH + safezoneY"; \
		w = "0.9751 * safezoneW"; \
		h = "0.896 * safezoneH"; \
	}; \
	class FooterBar: RscText { \
		x = "0.0124502 * safezoneW + safezoneX"; y = "0.960 * safezoneH + safezoneY"; \
		w = "0.9751 * safezoneW"; h = "0.030 * safezoneH"; \
		colorBackground[] = __D_BG_FOOTER; \
	}; \
	class FooterDivider: D_RscDivider { \
		x = "0.0124502 * safezoneW + safezoneX"; y = "0.960 * safezoneH + safezoneY"; \
		w = "0.9751 * safezoneW"; h = "0.002 * safezoneH"; \
	}; \
	class MainBorderFrame: D_RscFrame { \
		x = "0.0124502 * safezoneW + safezoneX"; y = "0.02 * safezoneH + safezoneY"; \
		w = "0.9751 * safezoneW"; h = "0.970 * safezoneH"; \
	}; \
	class DomVer: RscText { \
		x = "0.024 * safezoneW + safezoneX"; y = "0.962 * safezoneH + safezoneY"; \
		w = "0.35 * safezoneW"; h = "0.026 * safezoneH"; \
		font = "PuristaMedium"; \
		sizeEx = "0.021 * safezoneH"; \
		shadow = 0; \
		colorBackground[] = {0, 0, 0, 0}; \
		colorText[] = {0.62, 0.70, 0.78, 0.78}; \
		text = __DOM_NVER_STR__; \
	}
	
#define __DDIALOG_BG2(loc_str) \
	class BackGroundCaption: RscText { \
		x = safezoneX; y = safezoneY; \
		w = safezoneW; h = 1 / 25; \
		colorBackground[] = __D_BG_HEADER; \
	}; \
	class HeaderAccentLine: D_RscAccentBar { \
		x = safezoneX; y = safezoneY + (1 / 25); \
		w = safezoneW; h = 0.004; \
	}; \
	class MainCaption: RscText { \
		x = safezoneX + 0.02; y = safezoneY + 0.002; \
		w = 0.55; h = 0.036; \
		font = "PuristaSemibold"; \
		sizeEx = 0.036; \
		shadow = 1; \
		colorBackground[] = {0, 0, 0, 0}; \
		colorText[] = __D_TXT_MAIN; \
		text = #loc_str; \
	}; \
	class BackGroundMain: RscText { \
		colorBackground[] = __D_BG_PANEL; \
		x = safezoneX; \
		y = safeZoneY + (1 / 25) + 0.004; \
		w = safezoneW; \
		h = safezoneH - (1 / 25) - 0.054; \
	}; \
	class FooterBar: RscText { \
		x = safezoneX; y = safeZoneY + safezoneH - 0.05; \
		w = safezoneW; h = 0.05; \
		colorBackground[] = __D_BG_FOOTER; \
	}; \
	class FooterDivider: D_RscDivider { \
		x = safezoneX; y = safeZoneY + safezoneH - 0.05; \
		w = safezoneW; h = 0.002; \
	}; \
	class DomVer: RscText { \
		x = safezoneX + 0.02; y = safeZoneY + safezoneH - 0.044; \
		w = 0.30; h = 0.036; \
		font = "PuristaMedium"; \
		sizeEx = 0.028; \
		shadow = 0; \
		colorBackground[] = {0, 0, 0, 0}; \
		colorText[] = {0.62, 0.70, 0.78, 0.78}; \
		text = __DOM_NVER_STR__; \
	}
	
#define __CANCELCLOSEB(bidc) \
	class CancelCloseButton: RscButton { \
		idc = bidc; \
		style = ST_CENTER; \
		font = "PuristaSemibold"; \
		sizeEx = 0.028; \
		text = "X"; \
		action = "closeDialog 0"; \
		x = 0.962; y = 0.004; w = 0.034; h = 0.032; \
		shadow = 0; \
		borderSize = 0; \
		colorText[] = {0.96, 0.96, 0.98, 0.95}; \
		colorBackground[] = {0.42, 0.10, 0.12, 0.88}; \
		colorFocused[] = {0.56, 0.12, 0.14, 0.95}; \
		colorBackgroundActive[] = {0.74, 0.16, 0.18, 1}; \
	}
		
#define __CANCELCLOSEB2(bidc) \
	class CancelCloseButton: RscButton { \
		idc = bidc; \
		style = ST_CENTER; \
		font = "PuristaSemibold"; \
		sizeEx = 0.028; \
		text = "X"; \
		action = "closeDialog 0"; \
		x = safezoneX + safezoneW - 0.038; y = safeZoneY + 0.004; w = 0.034; h = 0.032; \
		shadow = 0; \
		borderSize = 0; \
		colorText[] = {0.96, 0.96, 0.98, 0.95}; \
		colorBackground[] = {0.42, 0.10, 0.12, 0.88}; \
		colorFocused[] = {0.56, 0.12, 0.14, 0.95}; \
		colorBackgroundActive[] = {0.74, 0.16, 0.18, 1}; \
	}
		
#define __CANCELCLOSEB3(bidc) \
	class CancelCloseButton: RscButton { \
		idc = bidc; \
		style = ST_CENTER; \
		font = "PuristaSemibold"; \
		sizeEx = "0.022 * safezoneH"; \
		text = "X"; \
		action = "closeDialog 0"; \
		x = "0.98755 * safezoneW + safezoneX - 0.029 * safezoneH"; y = "0.026 * safezoneH + safezoneY"; w = "0.024 * safezoneH"; h = "0.028 * safezoneH"; \
		shadow = 0; \
		borderSize = 0; \
		colorText[] = {0.96, 0.96, 0.98, 0.95}; \
		colorBackground[] = {0.42, 0.10, 0.12, 0.88}; \
		colorFocused[] = {0.56, 0.12, 0.14, 0.95}; \
		colorBackgroundActive[] = {0.74, 0.16, 0.18, 1}; \
	}

#define COMMON_BACKGROUND_VIGNETTE \
	class Vignette: RscVignette { \
		idc = 114998; \
	};

#define BCGTILE(posX,posY) \
	class Tile_##posX##_##posY##: RscText { \
		idc = 1150##posX####posY##; \
		x = (##posX## * 1/6) * safezoneW; \
		y = (##posY## * 1/6) * safezoneH; \
		w = 1/6 * safezoneW; \
		h = 1/6 * safezoneH; \
		colorBackground[] = {0,0,0,0.1}; \
	}
	
#define COMMON_BACKGROUND_TILES\
	class TileGroup: RscControlsGroupNoScrollbars { \
		idc = 115099;\
		x = safezoneX;\
		y = safezoneY;\
		w = safezoneW;\
		h = safezoneH;\
		disableCustomColors = 1;\
		class Controls { \
			class TileFrame: RscFrame { \
				idc = 114999;\
				x = 0;\
				y = 0;\
				w = safezoneW;\
				h = safezoneH;\
				colortext[] = {0,0,0,1};\
			};\
			BCGTILE(0,0);\
			BCGTILE(0,1);\
			BCGTILE(0,2);\
			BCGTILE(0,3);\
			BCGTILE(0,4);\
			BCGTILE(0,5);\
			BCGTILE(1,0);\
			BCGTILE(1,1);\
			BCGTILE(1,2);\
			BCGTILE(1,3);\
			BCGTILE(1,4);\
			BCGTILE(1,5);\
			BCGTILE(2,0);\
			BCGTILE(2,1);\
			BCGTILE(2,2);\
			BCGTILE(2,3);\
			BCGTILE(2,4);\
			BCGTILE(2,5);\
			BCGTILE(3,0);\
			BCGTILE(3,1);\
			BCGTILE(3,2);\
			BCGTILE(3,3);\
			BCGTILE(3,4);\
			BCGTILE(3,5);\
			BCGTILE(4,0);\
			BCGTILE(4,1);\
			BCGTILE(4,2);\
			BCGTILE(4,3);\
			BCGTILE(4,4);\
			BCGTILE(4,5);\
			BCGTILE(5,0);\
			BCGTILE(5,1);\
			BCGTILE(5,2);\
			BCGTILE(5,3);\
			BCGTILE(5,4);\
			BCGTILE(5,5);\
		};\
	}

class d_RscStructuredText: RscStructuredText {
	colorText[] = {0.8784,0.8471,0.651,1};
	class Attributes {
		font = DEFAULTFONT;
		color = "#e0d8a6";
		align = "center";
		shadow = 1;
	};
	text = "";
	size = 0.03921;
	shadow = 2;
};

class D_TeamHudLine: RscText {
	type = CT_STATIC;
	style = 176;
	x = -10; y = -10; w = 0.01; h = 0.01;
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = {1, 1, 1, 0.22};
	shadow = 0;
	text = "";
};

class D_TeamHudPic: D_RscPicture {
	style = 2096;
	x = -10; y = -10; w = 0.026; h = 0.026;
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = {1, 1, 1, 0};
	shadow = 1;
	text = "";
};

class D_TeamHudText: RscText {
	style = ST_CENTER;
	font = "PuristaSemibold";
	x = -10; y = -10; w = 0.032; h = 0.028;
	sizeEx = 0.024;
	shadow = 2;
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = {1, 1, 1, 0.55};
	text = "";
};
