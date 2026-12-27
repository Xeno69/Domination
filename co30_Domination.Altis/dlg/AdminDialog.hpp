class D_AdminDialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "if (serverCommandExecutable '#shutdown' || {isServer}) then {uiNamespace setVariable ['D_AdminDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initadmindialog;d_admin_dialog_open = true} else {[player, d_name_pl, 3] remoteExecCall ['d_fnc_KickPlayerBS', 2];}";
	onUnLoad = "uiNamespace setVariable ['D_AdminDialog', nil];d_admin_dialog_open = false;";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1219);
		class LeftAdminCard: D_RscCardBG {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.340 * safezoneW";
			h = "0.400 * safezoneH";
		};
		class LeftAdminFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.340 * safezoneW";
			h = "0.400 * safezoneH";
		};
		class RightAdminCard: D_RscCardBG {
			x = "0.374 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.604 * safezoneW";
			h = "0.400 * safezoneH";
		};
		class RightAdminFrame: D_RscFrame {
			x = "0.374 * safezoneW + safezoneX";
			y = "0.076 * safezoneH + safezoneY";
			w = "0.604 * safezoneW";
			h = "0.400 * safezoneH";
		};
		class MapFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.488 * safezoneH + safezoneY";
			w = "0.956 * safezoneW";
			h = "0.398 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class Map: D_RscMapControl {
			idc = 11010;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.022 * safezoneW + safezoneX";
			y = "0.488 * safezoneH + safezoneY";
			w = "0.956 * safezoneW";
			h = "0.398 * safezoneH";
			showCountourInterval = false;
		};
		class UnitsComboCaption: D_RscLabel {
			x = "0.040 * safezoneW + safezoneX";
			y = "0.092 * safezoneH + safezoneY";
			w = "0.304 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1220";
		};
		class UnitsCombo: RscUIComboBox {
			idc = 1001;
			x = "0.040 * safezoneW + safezoneX";
			y = "0.142 * safezoneH + safezoneY";
			w = "0.304 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			onLBSelChanged = "[_this] spawn d_fnc_adselchanged";
		};
		class InfoText: D_RscValue {
			idc = 1002;
			x = "0.394 * safezoneW + safezoneX";
			y = "0.092 * safezoneH + safezoneY";
			w = "0.564 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "";
		};
		class NameCaption: UnitsComboCaption {
			x = "0.394 * safezoneW + safezoneX";
			y = "0.140 * safezoneH + safezoneY";
			w = "0.120 * safezoneW";
			h = "0.036 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1221";
		};
		class NameText: D_RscValue {
			idc = 1003;
			x = "0.518 * safezoneW + safezoneX";
			y = "0.140 * safezoneH + safezoneY";
			w = "0.440 * safezoneW";
			h = "0.036 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			colorText[] = __D_TXT_MAIN;
			text = "";
		};
		class UidCaption: NameCaption {
			y = "0.180 * safezoneH + safezoneY";
			text = "UID:";
		};
		class UidText: NameText {
			idc = 1004;
			y = "0.180 * safezoneH + safezoneY";
			text = "";
		};
		class StrNameCaption: NameCaption {
			y = "0.220 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1222";
		};
		class StrNameText: NameText {
			idc = 1005;
			y = "0.220 * safezoneH + safezoneY";
			text = "";
		};
		class TKCaption: NameCaption {
			y = "0.260 * safezoneH + safezoneY";
			text = "TKs:";
		};
		class TKText: NameText {
			idc = 1006;
			y = "0.260 * safezoneH + safezoneY";
			colorText[] = {1, 0.45, 0.45, 1};
			text = "";
		};
		class ScoreCaption: NameCaption {
			y = "0.300 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1223";
		};
		class ScoreText: NameText {
			idc = 1009;
			y = "0.300 * safezoneH + safezoneY";
			colorText[] = __GUI_TXT_RGB;
			text = "";
		};
		class ResetTKsButton: D_RscButton {
			idc = 1007;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1224"; 
			action = "d_a_d_cur_uid remoteExecCall ['d_fnc_AdminDelTKs', 2];((uiNamespace getVariable 'D_AdminDialog') displayCtrl 1006) ctrlSetText '0';((uiNamespace getVariable 'D_AdminDialog') displayCtrl 1007) ctrlEnable false";
			x = "0.394 * safezoneW + safezoneX";
			y = "0.354 * safezoneH + safezoneY";
			w = "0.260 * safezoneW";
			h = "0.048 * safezoneH";
		};
		class AddScoreButton: D_RscButtonPrimary {
			idc = 1014;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_2089"; 
			action = "if (d_a_d_cur_name != d_name_pl) then {[d_a_d_netid, d_a_d_selscore] remoteExecCall ['d_fnc_addplscore', 2]; systemChat format [localize 'STR_DOM_MISSIONSTRING_2088', d_a_d_selscore, d_a_d_cur_unit_name]}";
			x = "0.040 * safezoneW + safezoneX";
			y = "0.312 * safezoneH + safezoneY";
			w = "0.304 * safezoneW";
			h = "0.048 * safezoneH";
		};
		class AddScoreText: D_RscValue {
			idc = 1016;
			x = "0.040 * safezoneW + safezoneX";
			y = "0.372 * safezoneH + safezoneY";
			w = "0.304 * safezoneW";
			h = "0.032 * safezoneH";
			style = ST_CENTER;
			sizeEx = "0.026 * safezoneH";
			text = "1000";
		};
		class AddScoreSlider: D_RscSlider {
			idc = 1015;
			x = "0.040 * safezoneW + safezoneX";
			y = "0.412 * safezoneH + safezoneY";
			w = "0.304 * safezoneW";
			h = "0.042 * safezoneH";
			sliderRange[] = {100, 10000};
			sliderPosition = 1000;
			onSliderPosChanged = "_this call d_fnc_adasposchanged";
		};
		class KickButton: D_RscButtonDanger {
			idc = 1008;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1225"; 
			action = "if (d_a_d_cur_name != d_name_pl) then {serverCommand ('#kick ' + d_a_d_cur_name);d_a_d_p_kicked = true}";
			x = "0.690 * safezoneW + safezoneX";
			y = "0.354 * safezoneH + safezoneY";
			w = "0.260 * safezoneW";
			h = "0.048 * safezoneH";
		};
		class SpectateButton: ResetTKsButton {
			idc = -1;
			text = "$STR_DOM_MISSIONSTRING_1226"; 
			action = "closeDialog 0;call d_fnc_adminspectate";
			y = "0.412 * safezoneH + safezoneY";
		};
		class BanButton: KickButton {
			idc = 1010;
			text = "$STR_DOM_MISSIONSTRING_1227"; 
			action = "if (d_a_d_cur_name != d_name_pl) then {serverCommand ('#exec ban ' + d_a_d_cur_name);d_a_d_p_kicked = true}";
			y = "0.412 * safezoneH + safezoneY";
		};
		class DelMarkerButton: ResetTKsButton {
			idc = -1;
			text = "$STR_DOM_MISSIONSTRING_1517"; 
			action = "call d_fnc_removeallusermarkers";
			x = "0.022 * safezoneW + safezoneX";
			y = "0.898 * safezoneH + safezoneY";
			w = "0.300 * safezoneW";
			h = "0.048 * safezoneH";
		};
#ifndef __TT__
		class EndMaintargetButton: KickButton {
			idc = -1;
			text = "$STR_DOM_MISSIONSTRING_END_MAINTARGET";
			action = "remoteExecCall ['d_fnc_endmaintarget', 2]";
			x = "0.350 * safezoneW + safezoneX";
			y = "0.898 * safezoneH + safezoneY";
			w = "0.300 * safezoneW";
			h = "0.048 * safezoneH";
		};
#endif
		class EndSidemissionButton: KickButton {
			idc = -1;
			text = "$STR_DOM_MISSIONSTRING_1755";
			action = "remoteExecCall ['d_fnc_endsidemission', 2]";
			x = "0.678 * safezoneW + safezoneX";
			y = "0.898 * safezoneH + safezoneY";
			w = "0.300 * safezoneW";
			h = "0.048 * safezoneH";
		};
	};
};
