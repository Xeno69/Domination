class D_DomLabel {
	idd=-1;
	movingEnable=0;
	duration=9.1;
	fadeout = 1;
	name="D_DomLabel";
	sizeEx = 256;
	onLoad = "uiNamespace setVariable ['D_DomLabel', _this select 0]";
	class controls {
		class DPicture: D_RscPicture {
			idc = 50;
			x=0.23; y=0.34; w=0.6; h=0.64;
			text="pics\domination.paa";
			sizeEx = 256;
			colorText[] = {1, 1, 1, 1};
		};
	};
};
class d_DomFour {
	idd=-1;
	movingEnable=0;
	duration=9.5;
	fadeout = 1;
	name="d_DomFour";
	sizeEx = 256;
	onLoad = "uiNamespace setVariable ['d_DomFour', _this select 0]";
	class controls {
		class Picture: D_RscPicture {
			idc=50;
			x = "safeZoneX + safeZoneW + 0.2"; y=0.35; w=0.15; h=0.15;
			text="pics\dfour.paa";
			sizeEx = 256;
		};
	};
};
class d_Xlabel {
	idd=-1;
	movingEnable=0;
	fadein = 2;
	fadeout = 2;
	duration=14;
	name="d_Xlabel";
	sizeEx = 256;
	class controls {
		class Picture: D_RscPicture {
			x = "SafeZoneX + SafeZoneW - 0.153";
			y = "SafeZoneY + SafeZoneH - 0.15";
			w = 0.16; h = 0.16;
			text="pics\Xlabel.paa";
			sizeEx = 256;
		};
	};
};
class d_Lightning1 {
	idd = -1;
	movingEnable = 0;
	duration = 0.6;
	fadein = 0.2;
	fadeout = 1.3;
	name = "d_Lightning1";
	class controls {
		class Lightning_BG {
			idc=-1;
			type = 0;
			style = 48;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {1, 1, 1, 1};
			font = DEFAULTFONT;
			sizeEx = 0.023;
			x = 0.6;y = 0.3;w = 0.3;h = 0.3;
			text = "a3\data_f\blesk_b_ca.paa";
		};
	};
};
class d_Eyeflare {
	idd = -1;
	movingEnable = 0;
	duration = 0.4;
	fadein = 0.1;
	fadeout = 1.1;
	name = "d_Eyeflare";
	class controls {
		class Eyeflare_BG {
			idc=-1;
			type = 0;
			style = 48;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {1, 1, 1, 0.8};
			font = DEFAULTFONT;
			sizeEx = 0.023;
			x = 0.74;y = 0.3;w = 0.15;h = 0.15;
			text = "a3\data_f\eyeflare_ca.paa";
		};
	};
};
class d_ArmaLogo {
	idd=-1;
	movingEnable=0;
	duration=9;
	name="d_ArmaLogo";
	fadein = 1;
	fadeout = 1;
	sizeEx = 256;
	class controls {
		class Picture: D_RscPicture {
			idc = 50;
			x=0.3;y=0.07;w=0.4;h=0.38;
			text= "\A3\ui_f\data\Logos\arma3_expansion_ca.paa";
			sizeEx = 48;
		};
	};
};
class d_vec_hud {
	idd = -1;
	movingEnable = 0;
	fadein = 0.2;
	fadeout = 0.25;
	duration = 1e+011;
	name = "d_vec_hud";
	onLoad = "uiNamespace setVariable ['d_vec_hud', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_vec_hud', nil];";
	controlsBackground[] = {};
	class controls {
		class CardBG: D_RscCardBG {
			idc = 64430;
			x = "SafeZoneX + SafeZoneW - 0.295";
			y = "SafeZoneY + SafeZoneH - 0.235";
			w = 0.280;
			h = 0.172;
			colorBackground[] = {0.032, 0.045, 0.062, 0.56};
		};
		class CardAccent: D_RscAccentBar {
			idc = 64431;
			x = "SafeZoneX + SafeZoneW - 0.295";
			y = "SafeZoneY + SafeZoneH - 0.235";
			w = 0.280;
			h = 0.0038;
			colorBackground[] = {0.30, 0.78, 0.96, 0.85};
		};
		class CardFrame: D_RscFrame {
			idc = 64437;
			x = "SafeZoneX + SafeZoneW - 0.295";
			y = "SafeZoneY + SafeZoneH - 0.235";
			w = 0.280;
			h = 0.172;
			colorText[] = {0.30, 0.78, 0.96, 0.34};
		};
		class VehicleIcon: RscPicture {
			idc = 64440;
			style = "48 + 2048";
			x = "SafeZoneX + SafeZoneW - 0.285";
			y = "SafeZoneY + SafeZoneH - 0.224";
			w = 0.042;
			h = 0.028;
			colorText[] = {0.82, 0.93, 1.0, 0.95};
			text = "";
		};
		class vehicle_hud_name: RscText {
			idc = 64432;
			style = ST_LEFT;
			x = "SafeZoneX + SafeZoneW - 0.239";
			y = "SafeZoneY + SafeZoneH - 0.225";
			w = 0.214;
			h = 0.030;
			font = "PuristaBold";
			sizeEx = 0.027;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
			text = "";
			shadow = 1;
		};
		class HeaderSep: RscText {
			idc = 64438;
			x = "SafeZoneX + SafeZoneW - 0.285";
			y = "SafeZoneY + SafeZoneH - 0.192";
			w = 0.260;
			h = 0.0018;
			colorBackground[] = {0.30, 0.78, 0.96, 0.28};
			text = "";
		};
		class vehicle_hud_speed: RscText {
			idc = 64433;
			style = ST_LEFT;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.185";
			w = 0.140;
			h = 0.028;
			font = "PuristaSemibold";
			sizeEx = 0.026;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
			text = "";
			shadow = 1;
		};
		class vehicle_hud_direction: RscText {
			idc = 64436;
			style = ST_RIGHT;
			x = "SafeZoneX + SafeZoneW - 0.143";
			y = "SafeZoneY + SafeZoneH - 0.185";
			w = 0.116;
			h = 0.028;
			font = "PuristaBold";
			sizeEx = 0.026;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.45, 0.85, 1.0, 1};
			text = "";
			shadow = 1;
		};
		class vehicle_hud_fuel: RscText {
			idc = 64434;
			style = ST_LEFT;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.153";
			w = 0.175;
			h = 0.024;
			font = "PuristaMedium";
			sizeEx = 0.024;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MUTED;
			text = "";
			shadow = 1;
		};
		class vehicle_hud_fuel_pct: RscText {
			idc = 64445;
			style = ST_RIGHT;
			x = "SafeZoneX + SafeZoneW - 0.107";
			y = "SafeZoneY + SafeZoneH - 0.153";
			w = 0.080;
			h = 0.024;
			font = "PuristaSemibold";
			sizeEx = 0.024;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.35, 0.88, 0.62, 1};
			text = "";
			shadow = 1;
		};
		class FuelTrack: RscText {
			idc = 64441;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.127";
			w = 0.256;
			h = 0.009;
			colorBackground[] = {0.06, 0.09, 0.13, 0.62};
			text = "";
		};
		class FuelBar: RscText {
			idc = 64442;
			style = 128;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.127";
			w = 0.256;
			h = 0.009;
			colorBackground[] = {0.26, 0.80, 0.56, 0.88};
			text = "";
		};
		class vehicle_hud_damage: RscText {
			idc = 64435;
			style = ST_LEFT;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.111";
			w = 0.175;
			h = 0.024;
			font = "PuristaMedium";
			sizeEx = 0.024;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MUTED;
			text = "";
			shadow = 1;
		};
		class vehicle_hud_dam_status: RscText {
			idc = 64446;
			style = ST_RIGHT;
			x = "SafeZoneX + SafeZoneW - 0.107";
			y = "SafeZoneY + SafeZoneH - 0.111";
			w = 0.080;
			h = 0.024;
			font = "PuristaBold";
			sizeEx = 0.023;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.35, 0.88, 0.62, 1};
			text = "";
			shadow = 1;
		};
		class DamTrack: RscText {
			idc = 64443;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.085";
			w = 0.256;
			h = 0.009;
			colorBackground[] = {0.06, 0.09, 0.13, 0.62};
			text = "";
		};
		class DamBar: RscText {
			idc = 64444;
			style = 128;
			x = "SafeZoneX + SafeZoneW - 0.283";
			y = "SafeZoneY + SafeZoneH - 0.085";
			w = 0;
			h = 0.009;
			colorBackground[] = {0.95, 0.30, 0.25, 0.88};
			text = "";
		};
	};
};
class d_vec_welcome_hud {
	idd = -1;
	movingEnable = 0;
	fadein = 0.25;
	fadeout = 0.35;
	duration = 1e+011;
	name = "d_vec_welcome_hud";
	onLoad = "uiNamespace setVariable ['d_vec_welcome_hud', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_vec_welcome_hud', nil];";
	controlsBackground[] = {};
	class controls {
		class CardBG: D_RscCardBG {
			idc = 64500;
			x = "SafeZoneX + SafeZoneW - 0.365";
			y = "SafeZoneY + 0.125";
			w = 0.350;
			h = 0.155;
			colorBackground[] = {0.032, 0.045, 0.062, 0.56};
		};
		class CardAccent: D_RscAccentBar {
			idc = 64501;
			x = "SafeZoneX + SafeZoneW - 0.365";
			y = "SafeZoneY + 0.125";
			w = 0.350;
			h = 0.004;
			colorBackground[] = {0.30, 0.78, 0.96, 0.85};
		};
		class CardFrame: D_RscFrame {
			idc = 64502;
			x = "SafeZoneX + SafeZoneW - 0.365";
			y = "SafeZoneY + 0.125";
			w = 0.350;
			h = 0.155;
			colorText[] = {0.30, 0.78, 0.96, 0.34};
		};
		class HeaderIcon: RscPicture {
			idc = 64503;
			style = "48 + 2048";
			x = "SafeZoneX + SafeZoneW - 0.353";
			y = "SafeZoneY + 0.137";
			w = 0.046;
			h = 0.030;
			colorText[] = {0.78, 0.94, 1.0, 0.96};
			text = "";
		};
		class HeaderTitle: RscText {
			idc = 64504;
			style = ST_LEFT;
			x = "SafeZoneX + SafeZoneW - 0.301";
			y = "SafeZoneY + 0.137";
			w = 0.274;
			h = 0.030;
			font = "PuristaBold";
			sizeEx = 0.029;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.55, 0.92, 0.48, 1};
			text = "";
			shadow = 1;
		};
		class HeaderSep: RscText {
			idc = 64505;
			x = "SafeZoneX + SafeZoneW - 0.353";
			y = "SafeZoneY + 0.172";
			w = 0.326;
			h = 0.0018;
			colorBackground[] = {0.30, 0.78, 0.96, 0.32};
			text = "";
		};
		class BodyText: d_RscStructuredText {
			idc = 64506;
			x = "SafeZoneX + SafeZoneW - 0.353";
			y = "SafeZoneY + 0.180";
			w = 0.326;
			h = 0.120;
			size = 0.026;
			colorText[] = __D_TXT_MAIN;
			colorBackground[] = {0, 0, 0, 0};
			text = "";
			shadow = 1;
			class Attributes {
				font = "PuristaMedium";
				color = "#dce6f2";
				align = "left";
				shadow = 1;
			};
		};
	};
};
class d_score_hud {
	idd=-1;
	movingEnable = true;
	fadein = 0;
	fadeout = 0;
	duration = 1e+011;
	name="d_score_hud";
	onLoad="uiNamespace setVariable ['d_score_hud', _this select 0]";
	class controls {
		class hud_type {
			type = 0;
			idc = 9999;
			style = 0;
			x = "0.72 * safezoneW + safezoneX";
			y = "SafeZoneY + 0.02";
			w = 0.2;h = 0.032;
			font = DEFAULTFONT;
			sizeEx = 0.032;
			colorText[] = {1,1,1,1};
			colorBackground[]={0,0,0,0};
			text = "";
			shadow = 0;
		};
	};
};
class d_chopper_hud {
	idd=-1;
	movingEnable = true;
	fadein = 0;
	fadeout = 1;
	duration = 1e+011;
	name="d_chopper_hud";
	onLoad="uiNamespace setVariable ['d_chopper_hud', _this select 0]";	
	class controls {
		class Text: d_RscStructuredText {
			idc = 9999;
			style = "1 + 16";
			text = "";
			x = 0.2;
			y = 0.2;
			w = 0.6;
			h = 0.6;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0, 0, 0, 0};
			size = 0.032;
			sizeEx = 0.032;
			shadow = 2;
			class Attributes {
				font = DEFAULTFONT;
				color = "#ffffff";
				align = "center";
				shadow = 2;
			};
		};
	};
};
class d_chopper_lift_hud {
	idd=-1;
	movingEnable = true;
	fadein = 0;
	fadeout = 0;
	duration = 1e+011;
	name="d_chopper_lift_hud";
	onLoad="uiNamespace setVariable ['d_chopper_lift_hud', _this select 0]";
	class controls {
		class hud_background {
			idc = 64437;
			type = 0;
			colorText[] = {1, 1, 1, 1};
			font = DEFAULTFONT;
			colorBackground[] = {0, 0.3, 0, 0.1};
			text = "";
			style = 128;
			sizeEx = 0.015;
			x = 0.3;y = 0.4;w = 0.42;h = 0.4;
		};
		class hud_type {
			type = 0;
			idc = 64438;
			style = 0;
			x = 0.31;y = 0.76;w = 0.42;h = 0.03;
			font = DEFAULTFONT;
			sizeEx = 0.03;
			colorBackground[]={0,0,0,0};
			text = "";
			shadow = 0;
			colorText[] = {1,1,1,1};
		};
		class hud_icon: hud_type {
			idc = 64439;
			style = 48;
			x = 0.62;y = 0.723;w = 0.083;h = 0.07;
		};
		class hud_edge: hud_type {
			idc = 64440;
			x = 0.1;
			y = "SafeZoneY + 0.02";
			w = 0.42;
		};
		class hud_dist: hud_type {
			idc = 64441;
			x = 0.31;y = 0.405;w = 0.27;
			colorText[] = {1,1,1,1};
		};
		class hud_height: hud_type {
			idc = 64442;
			x = 0.6;y = 0.37;w = 0.2;h = 0.1;
			colorText[] = {1,1,1,1};
		};
		class hud_back: hud_type {
			idc = 64443;
			style = 48;
			x = 0.45;y = 0.6;w = 0.1;h = 0.1;
		};
		class hud_forward: hud_type {
			idc = 64444;
			style = 48;
			x = 0.45;y = 0.5;w = 0.1;h = 0.1;
		};
		class hud_left: hud_type {
			idc = 64445;
			style = 48;
			x = 0.4;y = 0.55;w = 0.1;h = 0.1;
		};
		class hud_right: hud_type {
			idc = 64446;
			style = 48;
			x = 0.5;y = 0.55;w = 0.1;h = 0.1;
		};
		class hud_middle: hud_type {
			idc = 64447;
			style = 48;
			x = 0.45;y = 0.55;w = 0.1;h = 0.1;
		};
		class hud_icon2: hud_type {
			idc = 64448;
			style = 48;
			x = 0.458;y = 0.56;w = 0.083;h = 0.07;
		};
	};
};
class d_chopper_lift_hud2 {
	idd=-1;
	movingEnable = true;
	fadein = 0;
	fadeout = 0;
	duration = 1e+011;
	name="d_chopper_lift_hud2";
	onLoad="uiNamespace setVariable ['d_chopper_lift_hud2', _this select 0]";
	class controls {
		class hud_type {
			type = 0;
			idc = 61422;
			style = 0;
			x = 0.1;
			y = "SafeZoneY + 0.02";
			w = 0.42;h = 0.032;
			font = DEFAULTFONT;
			sizeEx = 0.032;
			colorText[] = {1,1,1,1};
			colorBackground[]={0,0,0,0};
			text = "";
			shadow = 0;
		};
	};
};
class d_ProgressBar {
	idd = -1;
	movingEnable = 0;
	objects[] = {};
	duration = 1e+011;
	fadein = 0.2;
	fadeout = 0.25;
	name = "d_ProgressBar";
	onLoad = "uiNamespace setVariable ['d_ProgressBar', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_ProgressBar', nil]; uiNamespace setVariable ['d_pb_disp', nil]; uiNamespace setVariable ['d_pb_wf', nil];";
	controlsBackground[] = {};
	class controls {
		class CardBG: D_RscCardBG {
			idc = 3600;
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5";
			y = "SafeZoneY + 0.068";
			w = 0.46;
			h = 0.066;
			colorBackground[] = {0.032, 0.045, 0.062, 0.64};
		};
		class CardAccent: D_RscAccentBar {
			idc = 3601;
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5";
			y = "SafeZoneY + 0.068";
			w = 0.46;
			h = 0.004;
			colorBackground[] = {0.94, 0.28, 0.22, 0.92};
		};
		class CardFrame: D_RscFrame {
			idc = 3602;
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5";
			y = "SafeZoneY + 0.068";
			w = 0.46;
			h = 0.066;
			colorText[] = {0.55, 0.68, 0.80, 0.28};
		};
		class CampIcon: D_RscPicture {
			idc = 3604;
			style = "48 + 2048";
			text = "\A3\ui_f\data\map\markers\military\flag_CA.paa";
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5 + 0.012";
			y = "SafeZoneY + 0.077";
			w = 0.022;
			h = 0.024;
			colorText[] = {0.94, 0.28, 0.22, 0.95};
		};
		class Progress_Label: RscText {
			idc = 3900;
			style = ST_LEFT;
			font = "PuristaSemibold";
			text = "$STR_DOM_MISSIONSTRING_1272";
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5 + 0.038";
			y = "SafeZoneY + 0.075";
			w = 0.330;
			h = 0.028;
			sizeEx = 0.027;
			shadow = 1;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
		};
		class Progress_Pct: RscText {
			idc = 3901;
			style = ST_RIGHT;
			font = "PuristaBold";
			text = "0%";
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5 + 0.370";
			y = "SafeZoneY + 0.074";
			w = 0.076;
			h = 0.028;
			sizeEx = 0.029;
			shadow = 1;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __GUI_TXT_RGB;
		};
		class ProgressTrack: RscText {
			idc = 3603;
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5 + 0.014";
			y = "SafeZoneY + 0.108";
			w = 0.432;
			h = 0.014;
			colorBackground[] = {0.06, 0.09, 0.13, 0.78};
			text = "";
		};
		class ProgressBar: RscText {
			style = 128;
			idc = 3800;
			x = "SafeZoneX + (SafeZoneW - 0.46) * 0.5 + 0.014";
			y = "SafeZoneY + 0.108";
			w = 0;
			h = 0.014;
			colorBackground[] = {0.94, 0.28, 0.22, 0.95};
			text = "";
		};
	};
};
class d_ProgressBar2 {
	idd = -1;
	movingEnable = 0;
	objects[] = {};
	duration = 180;
	name = "d_ProgressBar2";
	onLoad = "uiNamespace setVariable ['d_ProgressBar2', _this select 0]; ((_this select 0) displayCtrl 3800) progressSetPosition 0";
	controlsBackground[] = {};
	class controls {
		class ProgressBar: RscText {
			style = 128;
			idc = 3800;
			x = 0.3;
			y = "SafeZoneH + SafeZoneY - 0.175";
			w = 0;
			h = 0.04;
			colorBackground[] = {0.543, 0.5742, 0.4102, 0.8};
		};
		class Progress_Label: RscText {
			idc = 3900;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1939";
			x = 0.3;
			w = 0.4;
			y = "SafeZoneH + SafeZoneY - 0.175";
			sizeEx = 0.035;
			colorBackground[] = {1,1,1,0};
			colorText[] = {1, 1, 1, 0.8};
		};
	};
};
class d_ProgressBar3 {
	idd = -1;
	movingEnable = 0;
	objects[] = {};
	duration = 1e+011;
	fadein = 0.2;
	fadeout = 0.25;
	name = "d_ProgressBar3";
	onLoad = "uiNamespace setVariable ['d_ProgressBar3', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_ProgressBar3', nil];";
	controlsBackground[] = {};
	class controls {
		class CardBG: D_RscCardBG {
			idc = 3600;
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5";
			y = "SafeZoneY + 0.064";
			w = 0.50;
			h = 0.066;
			colorBackground[] = {0.032, 0.045, 0.062, 0.84};
		};
		class CardAccent: D_RscAccentBar {
			idc = 3601;
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5";
			y = "SafeZoneY + 0.064";
			w = 0.50;
			h = 0.004;
		};
		class CardFrame: D_RscFrame {
			idc = 3602;
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5";
			y = "SafeZoneY + 0.064";
			w = 0.50;
			h = 0.066;
		};
		class Progress_Label: RscText {
			idc = 3900;
			style = ST_LEFT;
			font = "PuristaSemibold";
			text = "$STR_DOM_MISSIONSTRING_1954";
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5 + 0.014";
			y = "SafeZoneY + 0.072";
			w = 0.402;
			h = 0.028;
			sizeEx = 0.027;
			shadow = 1;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
		};
		class Progress_Time: RscText {
			idc = 3901;
			style = ST_RIGHT;
			font = "PuristaBold";
			text = "";
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5 + 0.418";
			y = "SafeZoneY + 0.071";
			w = 0.068;
			h = 0.028;
			sizeEx = 0.029;
			shadow = 1;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __GUI_TXT_RGB;
		};
		class ProgressTrack: RscText {
			idc = 3603;
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5 + 0.014";
			y = "SafeZoneY + 0.104";
			w = 0.472;
			h = 0.014;
			colorBackground[] = {0.08, 0.11, 0.15, 0.95};
			text = "";
		};
		class ProgressBar: RscText {
			style = 128;
			idc = 3800;
			x = "SafeZoneX + (SafeZoneW - 0.50) * 0.5 + 0.014";
			y = "SafeZoneY + 0.104";
			w = 0;
			h = 0.014;
			colorBackground[] = {0.30, 0.78, 0.96, 0.95};
			text = "";
		};
	};
};

class d_showPlayerNameRsc {
	idd = -1;
	movingEnable = 1;
	duration = 1e+011;
	fadein = 0;
	fadeout = 0.3;
	name = "d_PlayerNameRSC";
	onLoad ="uiNamespace setVariable ['d_showPlayerNameRsc', _this select 0]";
	class controls {
		class DisplayPlayerName: d_RscStructuredText {
			idc = 1000;
			colorBackground[] = {0,0,0,0.0};
			colorText[] = { 0, 0, 0, 0 };
			font =DEFAULTFONT;
			size = 0.03;
			sizeEx = 0.012;
			x = SafeZoneX + (SafeZoneW/2) - 0.2;
			y = SafeZoneY + (SafeZoneH/2) + 0.15;
			w = 0.4;
			h = 0.15*2;
			shadow = 0;
			class Attributes {
				font = DEFAULTFONT;
				color = "#e0d8a6";
				align = "center";
				shadow = 0;
			};
		};
	};
};

class d_rscDynamicText {
	idd = -1;
	movingEnable = 1;
	duration = 1e+011;
	fadein = 0;
	fadeout = 0;
	name = "d_rscDynamicText";
	onload = "uinamespace setvariable ['d_rscDynamicText',_this select 0];";
	class controls {
		class Text: d_RscStructuredText {
			idc = 9999;
			style = "1 + 16";
			text = "";
			x = "safeZoneX";
			y = 0.45;
			w = "safeZoneW";
			h = 10000;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0};
			size = 0.05;
			sizeEx = 0.05;
			class Attributes {
				font = "RobotoCondensed";
				color = "#ffffff";
				align = "center";
				shadow = 0;
				valign = "top";
			};
		};
	};
};

class d_rscCrewText {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadein = 0.15;
	fadeout = 0.25;
	name = "d_rscCrewText";
	onLoad = "uiNamespace setVariable ['d_rscCrewText', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_rscCrewText', nil];";
	controlsBackground[] = {};
	class controls {
		class CardBG: D_RscCardBG {
			idc = 9990;
			x = "SafeZoneX + SafeZoneW - 0.295";
			y = "SafeZoneY + SafeZoneH - 0.420";
			w = 0.280;
			h = 0.170;
			colorBackground[] = {0.032, 0.045, 0.062, 0.56};
		};
		class CardAccent: D_RscAccentBar {
			idc = 9991;
			x = "SafeZoneX + SafeZoneW - 0.295";
			y = "SafeZoneY + SafeZoneH - 0.420";
			w = 0.280;
			h = 0.0038;
			colorBackground[] = {0.30, 0.78, 0.96, 0.85};
		};
		class CardFrame: D_RscFrame {
			idc = 9992;
			x = "SafeZoneX + SafeZoneW - 0.295";
			y = "SafeZoneY + SafeZoneH - 0.420";
			w = 0.280;
			h = 0.170;
			colorText[] = {0.30, 0.78, 0.96, 0.34};
		};
		class VecIcon: RscPicture {
			idc = 9993;
			style = "48 + 2048";
			x = "SafeZoneX + SafeZoneW - 0.285";
			y = "SafeZoneY + SafeZoneH - 0.409";
			w = 0.038;
			h = 0.026;
			colorText[] = {0.82, 0.93, 1.0, 0.95};
			text = "";
		};
		class HeaderTitle: RscText {
			idc = 9994;
			style = ST_LEFT;
			x = "SafeZoneX + SafeZoneW - 0.243";
			y = "SafeZoneY + SafeZoneH - 0.410";
			w = 0.158;
			h = 0.028;
			font = "PuristaBold";
			sizeEx = 0.026;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
			text = "";
			shadow = 1;
		};
		class HeaderCount: RscText {
			idc = 9995;
			style = ST_RIGHT;
			x = "SafeZoneX + SafeZoneW - 0.085";
			y = "SafeZoneY + SafeZoneH - 0.410";
			w = 0.058;
			h = 0.028;
			font = "PuristaBold";
			sizeEx = 0.025;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.45, 0.85, 1.0, 1};
			text = "";
			shadow = 1;
		};
		class HeaderSep: RscText {
			idc = 9996;
			x = "SafeZoneX + SafeZoneW - 0.285";
			y = "SafeZoneY + SafeZoneH - 0.378";
			w = 0.260;
			h = 0.0018;
			colorBackground[] = {0.30, 0.78, 0.96, 0.28};
			text = "";
		};
		class Text: d_RscStructuredText {
			idc = 9999;
			style = 16;
			text = "";
			x = "SafeZoneX + SafeZoneW - 0.285";
			y = "SafeZoneY + SafeZoneH - 0.371";
			w = 0.260;
			h = 0.35;
			colorText[] = __D_TXT_MAIN;
			colorBackground[] = {0, 0, 0, 0};
			size = 0.026;
			sizeEx = 0.026;
			shadow = 1;
			class Attributes {
				font = "PuristaMedium";
				color = "#eef4fa";
				align = "left";
				shadow = 1;
			};
		};
	};
};

class d_fpsresource {
	idd=-1;
	movingEnable=0;
	duration = 1e+011;
	fadein = 0;
	fadeout = 0;
	name="d_fpsresource";
	onLoad = "uiNamespace setVariable ['d_fpsresource', _this select 0]";
	class controls {
		class server_cap: RscText {
			idc=-1;
			style="16+512";
			lineSpacing=0.95;
			text="Server FPS:";
			x = "SafeZoneX + 0.001";
			y = "SafeZoneY + SafeZoneH - 0.021";
			w=0.3;h=0.1;
			colorBackground[]={0,0,0,0};
			colorText[]={1,1,1,0.45};
			size=0.026;
			sizeEx = 0.026;
		};
		class client_cap: server_cap {
			text="Client FPS:";
			x = "SafeZoneX + 0.12";
		};
		class server_out: server_cap {
			idc = 50;
			text="";
			x = "SafeZoneX + 0.07";
		};
		class client_out: client_cap {
			idc = 51;
			text="";
			x = "SafeZoneX + 0.187";
		};
		class csys_time: client_out {
			idc = 52;
			text="";
			x = "SafeZoneX + 0.24";
		};
	};
};

class d_cam_rose {
	idd = -1;
	movingEnable = 0;
	fadein = 0.15;
	fadeout = 0.2;
	duration = 1e+011;
	name = "d_cam_rose";
	onLoad = "uiNamespace setVariable ['d_cam_rose', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_cam_rose', nil];";
	class controls {
		class ROSE_RING: RscPicture {
			idc = 64430;
			style = "48 + 2048";
			x = "SafeZoneX + SafeZoneW - 0.16";
			y = "SafeZoneY + SafeZoneH - 0.34";
			w = 0.12;
			h = 0.12;
			colorText[] = {1, 1, 1, 0.32};
			text = "\A3\ui_f\data\map\markers\military\circle_CA.paa";
			shadow = 0;
		};
		class ROSE_AXIS_N: D_TeamHudLine {
			idc = 64436;
			colorText[] = {1, 1, 1, 0.28};
		};
		class ROSE_AXIS_E: ROSE_AXIS_N { idc = 64437; };
		class ROSE_AXIS_S: ROSE_AXIS_N { idc = 64438; };
		class ROSE_AXIS_W: ROSE_AXIS_N { idc = 64439; };
	};
};

class d_sat_timode {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadein = 0;
	fadeout = 0;
	name = "d_sat_timode";
	onLoad = "uiNamespace setVariable ['d_sat_timode', _this select 0]";
	onUnload = "uiNamespace setVariable ['d_sat_timode', displayNull]";
	class controls {
		class SatCardBG: D_RscCardBG {
			idc = -1;
			x = "SafeZoneX + SafeZoneW - 0.345";
			y = "SafeZoneY + 0.14";
			w = 0.33;
			h = 0.258;
			colorBackground[] = {0.032, 0.045, 0.062, 0.82};
		};
		class SatCardAccent: D_RscAccentBar {
			idc = -1;
			x = "SafeZoneX + SafeZoneW - 0.345";
			y = "SafeZoneY + 0.14";
			w = 0.33;
			h = 0.004;
		};
		class SatCardFrame: D_RscFrame {
			idc = -1;
			x = "SafeZoneX + SafeZoneW - 0.345";
			y = "SafeZoneY + 0.14";
			w = 0.33;
			h = 0.258;
		};
		class SatHeader: RscText {
			idc = -1;
			style = ST_LEFT;
			font = "PuristaBold";
			text = "SAT / UAV RECON";
			x = "SafeZoneX + SafeZoneW - 0.333";
			y = "SafeZoneY + 0.150";
			w = 0.306;
			h = 0.032;
			sizeEx = 0.030;
			colorText[] = __GUI_TXT_RGB;
			shadow = 1;
		};
		class SatDivider1: D_RscDivider {
			idc = -1;
			x = "SafeZoneX + SafeZoneW - 0.333";
			y = "SafeZoneY + 0.184";
			w = 0.306;
			h = 0.002;
		};
		class ti_caption: RscText {
			idc = -1;
			style = ST_LEFT;
			font = "PuristaMedium";
			text = "$STR_DOM_MISSIONSTRING_2020";
			x = "SafeZoneX + SafeZoneW - 0.333";
			y = "SafeZoneY + 0.194";
			w = 0.150;
			h = 0.030;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MUTED;
			sizeEx = 0.028;
			shadow = 1;
		};
		class ti_text: ti_caption {
			idc = 50;
			style = ST_RIGHT;
			font = "PuristaSemibold";
			colorText[] = {0.36, 0.84, 0.96, 1};
			text = "OPTICAL";
			x = "SafeZoneX + SafeZoneW - 0.183";
			w = 0.156;
		};
		class zoom_caption: ti_caption {
			text = "ZOOM:";
			y = "SafeZoneY + 0.226";
		};
		class zoom_text: ti_text {
			idc = 51;
			colorText[] = __D_TXT_MAIN;
			text = "1.0x";
			y = "SafeZoneY + 0.226";
		};
		class grid_caption: ti_caption {
			text = "GRID:";
			y = "SafeZoneY + 0.258";
		};
		class grid_text: ti_text {
			idc = 52;
			colorText[] = __D_TXT_MAIN;
			text = "---";
			y = "SafeZoneY + 0.258";
		};
		class orbit_caption: ti_caption {
			text = "ORBIT:";
			y = "SafeZoneY + 0.290";
		};
		class orbit_text: ti_text {
			idc = 53;
			colorText[] = {0.32, 0.96, 0.50, 1};
			text = "ACTIVE";
			y = "SafeZoneY + 0.290";
		};
		class SatDivider2: D_RscDivider {
			idc = -1;
			x = "SafeZoneX + SafeZoneW - 0.333";
			y = "SafeZoneY + 0.326";
			w = 0.306;
			h = 0.002;
		};
		class SatHint1: RscText {
			idc = 54;
			style = ST_LEFT;
			font = "PuristaMedium";
			text = "[N] Vision  |  [Wheel/+/-] Zoom";
			x = "SafeZoneX + SafeZoneW - 0.333";
			y = "SafeZoneY + 0.334";
			w = 0.306;
			h = 0.026;
			sizeEx = 0.023;
			colorText[] = __D_TXT_MUTED;
			shadow = 1;
		};
		class SatHint2: SatHint1 {
			idc = 55;
			text = "[P] Orbit   |  [SPACE] Exit";
			y = "SafeZoneY + 0.360";
		};
	};
};

class d_RscSupportL {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadeout = 1;
	name = "d_RscSupportL";
	sizeEx = 256;
	onLoad = "uiNamespace setVariable ['d_RscSupportL', _this select 0];call d_fnc_updatesupportrsc";
	class controls {
		class Arty: D_RscPicture {
			idc = 50;
			x = SafeZoneX; y = 0.35; w = 0.05; h = 0.05;
			text = "\A3\ui_f\data\gui\cfg\CommunicationMenu\artillery_ca.paa";
			sizeEx = 256;
		};
		class Drop: Arty {
			idc = 51;
			y = 0.42;
			text = "\A3\ui_f\data\gui\cfg\CommunicationMenu\supplydrop_ca.paa";
		};
		class Air: Arty {
			idc = 52;
			y = 0.49;
			text = "\A3\ui_f\data\gui\cfg\CommunicationMenu\cas_ca.paa";
		};
	};
};

class d_RscPIP {
	idd = -1;
	duration = 1e+011;
	fadein = 0;
	onLoad = "uinamespace setvariable ['d_RscPIP', _this select 0];";
	class controlsBackground {
		class PIP: D_RscPicture {
			IDC = 2300;
			x = "(safezoneX + safezoneW - 6.5 * (((safezoneW / safezoneH) min 1.2) / 32)) + (0.5 * 0.67 * (((safezoneW / safezoneH) min 1.2) / 32))";
			y = "(9 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 20) + (safezoneY + safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))) + (0.5 * 	0.67 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 20))";
			w = "(6 * (((safezoneW / safezoneH) min 1.2) / 32)) - (2 * 	0.5 * 0.67 * (((safezoneW / safezoneH) min 1.2) / 32))";
			h = "((6 * (((safezoneW / safezoneH) min 1.2) / 32))) - (2 * 0.5 * 0.67 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 20))";
		};
	};
};

class d_infobar {
	idd = -1;
	onLoad = "uiNamespace setVariable ['d_infobar', _this select 0]";
	onDestroy = "uiNamespace setVariable ['d_infobar', nil]";
	fadein = 0;
	fadeout = 0;
	duration = 10e10;
	movingEnable = 0;
	controlsBackground[] = {};
	objects[] = {};
	class controls {
		class statusBarText {
			idc = 1102;
			x = "safezoneX + (safezoneW - (1.25 min safezoneW)) / 2";
			y = safezoneY + safezoneH - 0.04;
			w = "1.25 min safezoneW";
			h = 0.04;
			shadow = 1;
			colorBackground[] = { 1, 0.3, 0, 0.0 };
			font = "PuristaSemibold";
			size = 0.03;
			type = 13;
			style = 0;
			text="";
			class Attributes {
				align="center";
				color = "#B0F0FFFF";
			};
		};
	};
};

class d_RscLastChance {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadeout = 1;
	name = "d_RscLastChance";
	sizeEx = 256;
	onLoad = "uiNamespace setVariable ['d_RscLastChance', _this select 0]";
	class controls {
		class LCText: RscText {
			idc = 3900;
			style = 0;
			text = "$STR_DOM_MISSIONSTRING_2019";
			x = SafeZoneX + 0.05;
			y = SafeZoneY + 0.3;
			font = DEFAULTFONT;
			w = 0.3;
			h = 0.1;
			sizeEx = 0.035;
			colorBackground[] = {1, 1, 1, 0};
			colorText[] = {1, 1, 1, 1};
		};
		class Pic: D_RscPicture {
			idc = 50;
			x = SafeZoneX + 0.118; y = SafeZoneY + 0.4; w = 0.11; h = 0.11;
			text = "\A3\Ui_f\data\IGUI\Cfg\HoldActions\progress\progress_0_ca.paa";
			sizeEx = 256;
			colorText[] = {1, 1, 1, 0.8};
		};
	};
};

class d_rscmtexts {
	idd=-1;
	movingEnable=0;
	duration = 5;
	fadein = 2;
	fadeout = 1;
	class controls {
		class server_cap: RscText {
			idc=-1;
			text = "Nothing else matters...";
			x = safezoneX + safezoneW - 0.51;
			y = safezoneY + 0.14;
			w = 0.5;
			h = 0.1;
			sizeEx = 0.05;
			shadow = 0;
			style = ST_RIGHT;
			colorText[] = {1,1,1,0.5};
		};
	};
};

class d_RscBarMHQTake {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadeout = 1;
	name = "d_RscBarMHQTake";
	sizeEx = 256;
	onLoad = "uiNamespace setVariable ['d_RscBarMHQTake', _this select 0]";
	class controls {
		class LCText: RscText {
			idc = 3900;
			style = ST_CENTER;
			text = "";
			x = SafeZoneX + (SafeZoneW / 2) - 0.15;
			y = SafeZoneY + 0.3;
			font = DEFAULTFONT;
			w = 0.3;
			h = 0.1;
			sizeEx = 0.038;
			colorBackground[] = {1, 1, 1, 0};
			colorText[] = {1, 1, 1, 1};
			shadow = 1;
		};
		class Pic: D_RscPicture {
			idc = 50;
			x = SafeZoneX + (SafeZoneW / 2 ) - 0.055;
			y = SafeZoneY + 0.4; w = 0.11; h = 0.11;
			text = "\A3\Ui_f\data\IGUI\Cfg\HoldActions\progress\progress_0_ca.paa";
			sizeEx = 256;
			colorText[] = {1, 1, 1, 0.8};
		};
	};
};

class d_mtbestplayers_rsc {
	idd = -1;
	movingEnable = 0;
	duration = 30;
	fadein = 0.4;
	fadeout = 0.6;
	name = "d_mtbestplayers_rsc";
	onLoad = "uiNamespace setVariable ['d_mtbestplayers_rsc', _this select 0]; call d_fnc_initmtbestplayersrsc;";
	onUnLoad = "uiNamespace setVariable ['d_mtbestplayers_rsc', nil];";
	class controlsBackground {
		class CardBG: D_RscCardBG {
			idc = 100;
			x = "safezoneX + 0.025";
			y = "safeZoneY + (safeZoneH * 0.34)";
			w = 0.44;
			h = "0.48 min (safeZoneH * 0.52)";
			colorBackground[] = {0.032, 0.045, 0.062, 0.64};
		};
		class CardAccent: D_RscAccentBar {
			idc = 101;
			x = "safezoneX + 0.025";
			y = "safeZoneY + (safeZoneH * 0.34)";
			w = 0.44;
			h = 0.004;
			colorBackground[] = {0.98, 0.76, 0.22, 0.90};
		};
		class CardFrame: D_RscFrame {
			idc = 102;
			x = "safezoneX + 0.025";
			y = "safeZoneY + (safeZoneH * 0.34)";
			w = 0.44;
			h = "0.48 min (safeZoneH * 0.52)";
			colorText[] = {0.98, 0.76, 0.22, 0.36};
		};
		class TrophyIcon: RscPicture {
			idc = 103;
			style = "48 + 2048";
			x = "safezoneX + 0.038";
			y = "safeZoneY + (safeZoneH * 0.34) + 0.012";
			w = 0.032;
			h = 0.028;
			colorText[] = {1.0, 0.82, 0.30, 0.98};
			text = "\a3\ui_f\data\gui\cfg\ranks\general_gs.paa";
			shadow = 1;
		};
		class BCaption: RscText {
			idc = 104;
			x = "safezoneX + 0.076";
			y = "safeZoneY + (safeZoneH * 0.34) + 0.011";
			w = 0.255;
			h = 0.032;
			font = "PuristaBold";
			sizeEx = 0.030;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = __D_TXT_MAIN;
			style = ST_LEFT;
			shadow = 1;
			text = "$STR_DOM_MISSIONSTRING_2108";
		};
		class TargetName: RscText {
			idc = 105;
			x = "safezoneX + 0.330";
			y = "safeZoneY + (safeZoneH * 0.34) + 0.012";
			w = 0.122;
			h = 0.030;
			font = "PuristaSemibold";
			sizeEx = 0.026;
			colorBackground[] = {0, 0, 0, 0};
			colorText[] = {0.45, 0.85, 1.0, 0.95};
			style = ST_RIGHT;
			shadow = 1;
			text = "";
		};
		class HeaderSep: RscText {
			idc = 106;
			x = "safezoneX + 0.038";
			y = "safeZoneY + (safeZoneH * 0.34) + 0.047";
			w = 0.414;
			h = 0.0018;
			colorBackground[] = {0.98, 0.76, 0.22, 0.34};
			text = "";
		};
	};
	class controls {
		class mtbestplayerslb: RscListNBox {
			idc = 107;
			x = "safezoneX + 0.035";
			y = "safeZoneY + (safeZoneH * 0.34) + 0.055";
			w = 0.420;
			h = "(0.48 min (safeZoneH * 0.52)) - 0.068";
			drawSideArrows = 0;
			columns[] = {};
			idcRight = -1;
			idcLeft = -1;
			sizeEx = 0.029;
			rowHeight = 0.034;
			font = "PuristaSemibold";
			shadow = 1;
			colorText[] = {0.92, 0.95, 0.98, 1};
			colorBackground[] = {0, 0, 0, 0};
			colorSelect[] = {1, 1, 1, 1};
			colorSelect2[] = {1, 1, 1, 1};
			colorSelectBackground[] = {0, 0, 0, 0};
			colorSelectBackground2[] = {0, 0, 0, 0};
		};
	};
};

class d_team_hud {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadein = 0;
	fadeout = 0;
	name = "d_team_hud";
	onLoad = "uiNamespace setVariable ['d_team_hud', _this select 0]";
	onUnload = "uiNamespace setVariable ['d_team_hud', nil]";
	class controls {};
};

class d_notify_hud {
	idd = -1;
	movingEnable = 0;
	duration = 1e+011;
	fadein = 0;
	fadeout = 0;
	name = "d_notify_hud";
	onLoad = "uiNamespace setVariable ['d_notify_hud', _this select 0];";
	onUnload = "uiNamespace setVariable ['d_notify_hud', nil];";
	class controls {};
};

class d_anniversary20_rsc {
	idd = -1;
	movingEnable = 0;
	duration = 12;
	fadein = 0;
	fadeout = 0;
	name = "d_anniversary20_rsc";
	onLoad = "uiNamespace setVariable ['d_anniversary20_rsc', _this select 0];";
	onUnLoad = "uiNamespace setVariable ['d_anniversary20_rsc', nil];";
	class controlsBackground {
		class BandEdgeTop: RscText {
			idc = 101;
			x = SafeZoneXAbs;
			y = "safeZoneY + (0.358 * safeZoneH)";
			w = SafeZoneWAbs;
			h = "0.018 * safeZoneH";
			colorBackground[] = {0.020, 0.032, 0.052, 0.22};
			text = "";
			shadow = 0;
		};
		class BandMidTop: RscText {
			idc = 102;
			x = SafeZoneXAbs;
			y = "safeZoneY + (0.376 * safeZoneH)";
			w = SafeZoneWAbs;
			h = "0.022 * safeZoneH";
			colorBackground[] = {0.020, 0.032, 0.052, 0.56};
			text = "";
			shadow = 0;
		};
		class BandCore: RscText {
			idc = 103;
			x = SafeZoneXAbs;
			y = "safeZoneY + (0.398 * safeZoneH)";
			w = SafeZoneWAbs;
			h = "0.164 * safeZoneH";
			colorBackground[] = {0.020, 0.032, 0.052, 0.82};
			text = "";
			shadow = 0;
		};
		class BandMidBot: RscText {
			idc = 104;
			x = SafeZoneXAbs;
			y = "safeZoneY + (0.562 * safeZoneH)";
			w = SafeZoneWAbs;
			h = "0.022 * safeZoneH";
			colorBackground[] = {0.020, 0.032, 0.052, 0.56};
			text = "";
			shadow = 0;
		};
		class BandEdgeBot: RscText {
			idc = 105;
			x = SafeZoneXAbs;
			y = "safeZoneY + (0.584 * safeZoneH)";
			w = SafeZoneWAbs;
			h = "0.018 * safeZoneH";
			colorBackground[] = {0.020, 0.032, 0.052, 0.22};
			text = "";
			shadow = 0;
		};
		class TopHairline: RscText {
			idc = 106;
			x = "safeZoneX + (0.15 * safeZoneW)";
			y = "safeZoneY + (0.398 * safeZoneH)";
			w = "0.70 * safeZoneW";
			h = "0.0018 * safeZoneH";
			colorBackground[] = {0.96, 0.76, 0.23, 0.32};
			text = "";
			shadow = 0;
		};
		class BotHairline: RscText {
			idc = 107;
			x = "safeZoneX + (0.15 * safeZoneW)";
			y = "safeZoneY + (0.5602 * safeZoneH)";
			w = "0.70 * safeZoneW";
			h = "0.0018 * safeZoneH";
			colorBackground[] = {0.96, 0.76, 0.23, 0.32};
			text = "";
			shadow = 0;
		};
		class Watermark20: RscText {
			idc = 108;
			style = ST_CENTER;
			font = "PuristaBold";
			x = SafeZoneX;
			y = "safeZoneY + (0.368 * safeZoneH)";
			w = SafeZoneW;
			h = "0.224 * safeZoneH";
			sizeEx = "0.220 * safeZoneH";
			colorText[] = {0.96, 0.76, 0.23, 0.14};
			colorBackground[] = {0, 0, 0, 0};
			text = "20";
			shadow = 0;
		};
	};
	class controls {
		class Title: RscText {
			idc = 110;
			style = ST_CENTER;
			font = "PuristaBold";
			x = SafeZoneX;
			y = "safeZoneY + (0.415 * safeZoneH)";
			w = SafeZoneW;
			h = "0.052 * safeZoneH";
			sizeEx = "0.048 * safeZoneH";
			colorText[] = {0.97, 0.98, 0.99, 1};
			colorBackground[] = {0, 0, 0, 0};
			text = "20 YEARS OF DOMINATION!";
			shadow = 2;
		};
		class GoldRule: RscText {
			idc = 111;
			x = "safeZoneX + (0.38 * safeZoneW)";
			y = "safeZoneY + (0.474 * safeZoneH)";
			w = "0.24 * safeZoneW";
			h = "0.0026 * safeZoneH";
			colorBackground[] = {0.96, 0.76, 0.23, 0.95};
			text = "";
			shadow = 0;
		};
		class Years: RscText {
			idc = 112;
			style = ST_CENTER;
			font = "PuristaBold";
			x = SafeZoneX;
			y = "safeZoneY + (0.484 * safeZoneH)";
			w = SafeZoneW;
			h = "0.036 * safeZoneH";
			sizeEx = "0.033 * safeZoneH";
			colorText[] = {0.96, 0.76, 0.23, 1};
			colorBackground[] = {0, 0, 0, 0};
			text = "2007  -  2027";
			shadow = 2;
		};
		class Meta: RscText {
			idc = 113;
			style = ST_CENTER;
			font = "PuristaMedium";
			x = SafeZoneX;
			y = "safeZoneY + (0.523 * safeZoneH)";
			w = SafeZoneW;
			h = "0.026 * safeZoneH";
			sizeEx = "0.022 * safeZoneH";
			colorText[] = {0.78, 0.84, 0.90, 0.88};
			colorBackground[] = {0, 0, 0, 0};
			text = "BY XENO   |   VERSION 4.80";
			shadow = 1;
		};
	};
};
