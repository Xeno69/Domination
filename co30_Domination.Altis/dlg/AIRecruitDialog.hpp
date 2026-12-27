class D_AIRecruitDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_AIRecruitDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_fillRecruit;d_airecruit_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_AIRecruitDialog', nil];d_airecruit_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1235);
		class LeftRecruitCard: D_RscCardBG {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.080 * safezoneH + safezoneY";
			w = "0.470 * safezoneW";
			h = "0.780 * safezoneH";
		};
		class LeftRecruitFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.080 * safezoneH + safezoneY";
			w = "0.470 * safezoneW";
			h = "0.780 * safezoneH";
		};
		class RightRecruitCard: D_RscCardBG {
			x = "0.508 * safezoneW + safezoneX";
			y = "0.080 * safezoneH + safezoneY";
			w = "0.470 * safezoneW";
			h = "0.780 * safezoneH";
		};
		class RightRecruitFrame: D_RscFrame {
			x = "0.508 * safezoneW + safezoneX";
			y = "0.080 * safezoneH + safezoneY";
			w = "0.470 * safezoneW";
			h = "0.780 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class UnitsListBoxCaption: D_RscSectionHeader {
			x = "0.036 * safezoneW + safezoneX";
			y = "0.096 * safezoneH + safezoneY";
			w = "0.442 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1237";
		};
		class UnitsListbox: D_RscListBox {
			idc = 1000;
			x = "0.036 * safezoneW + safezoneX";
			y = "0.148 * safezoneH + safezoneY";
			w = "0.442 * safezoneW";
			h = "0.628 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			style = ST_LEFT;
			onMouseButtonDblClick = "call d_fnc_recruitbuttonaction";
		};
		class RecruitButton: D_RscButtonPrimary {
			idc = 1010;
			text = "$STR_DOM_MISSIONSTRING_1238"; 
			action = "call d_fnc_recruitbuttonaction";
			x = "0.142 * safezoneW + safezoneX";
			y = "0.794 * safezoneH + safezoneY";
			w = "0.230 * safezoneW";
			h = "0.048 * safezoneH";
		};
		
		class CurUnitsListBoxCaption: UnitsListBoxCaption {
			idc = 1030;
			x = "0.522 * safezoneW + safezoneX";
			text = "$STR_DOM_MISSIONSTRING_1239";
		};
		class CurUnitsListbox: D_RscListBox {
			idc = 1001;
			x = "0.522 * safezoneW + safezoneX";
			y = "0.148 * safezoneH + safezoneY";
			w = "0.442 * safezoneW";
			h = "0.628 * safezoneH";
			sizeEx = "0.028 * safezoneH";
			style = ST_LEFT;
			onMouseButtonDblClick = "call d_fnc_dismissbuttonaction";
		};
		
		class DismissButton: D_RscButton {
			idc = 1011;
			text = "$STR_DOM_MISSIONSTRING_1240";
			action = "call d_fnc_dismissbuttonaction";
			x = "0.628 * safezoneW + safezoneX";
			y = "0.794 * safezoneH + safezoneY";
			w = "0.230 * safezoneW";
			h = "0.048 * safezoneH";
		};
		
		class DismissAllButton: D_RscButtonDanger {
			idc = 1012;
			text = "$STR_DOM_MISSIONSTRING_1241"; 
			action = "call d_fnc_dismissallbuttonaction";
			x = "0.350 * safezoneW + safezoneX";
			y = "0.884 * safezoneH + safezoneY";
			w = "0.300 * safezoneW";
			h = "0.052 * safezoneH";
		};
	};
};
