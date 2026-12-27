class D_AIRecruitDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_AIRecruitDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_fillRecruit;d_airecruit_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_AIRecruitDialog', nil];d_airecruit_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BG($STR_DOM_MISSIONSTRING_1235);
		class LeftRecruitCard: D_RscCardBG {
			x = 0.06; y = 0.13;
			w = 0.43; h = 0.65;
		};
		class LeftRecruitFrame: D_RscFrame {
			x = 0.06; y = 0.13;
			w = 0.43; h = 0.65;
		};
		class RightRecruitCard: D_RscCardBG {
			x = 0.495; y = 0.13;
			w = 0.43; h = 0.65;
		};
		class RightRecruitFrame: D_RscFrame {
			x = 0.495; y = 0.13;
			w = 0.43; h = 0.65;
		};
	};
	class controls {
		__CANCELCLOSEB(-1);
		class UnitsListBoxCaption: D_RscSectionHeader {
			x = 0.08; y = 0.148;
			w = 0.40; h = 0.04;
			sizeEx = 0.029;
			text = "$STR_DOM_MISSIONSTRING_1237";
		};
		class UnitsListbox: D_RscListBox {
			idc = 1000;
			x = 0.08; y = 0.2;
			w = 0.4; h = 0.5;
			style = ST_LEFT;
			onMouseButtonDblClick = "call d_fnc_recruitbuttonaction";
		};
		class RecruitButton: D_RscButtonPrimary {
			idc = 1010;
			text = "$STR_DOM_MISSIONSTRING_1238"; 
			action = "call d_fnc_recruitbuttonaction";
			x = 0.17; y = 0.72; w = 0.22;
		};
		
		class CurUnitsListBoxCaption: UnitsListBoxCaption {
			idc = 1030;
			x = 0.50;
			w = 0.40;
			text = "$STR_DOM_MISSIONSTRING_1239";
		};
		class CurUnitsListbox: D_RscListBox {
			idc = 1001;
			x = 0.5; y = 0.2;
			w = 0.4; h = 0.5;
			style = ST_LEFT;
			onMouseButtonDblClick = "call d_fnc_dismissbuttonaction";
		};
		
		class DismissButton: D_RscButton {
			idc = 1011;
			text = "$STR_DOM_MISSIONSTRING_1240";
			action = "call d_fnc_dismissbuttonaction";
			x = 0.59; y = 0.72; w = 0.22;
		};
		
		class DismissAllButton: D_RscButtonDanger {
			idc = 1012;
			text = "$STR_DOM_MISSIONSTRING_1241"; 
			action = "call d_fnc_dismissallbuttonaction";
			x = 0.34; y = 0.81; w = 0.30;
		};
	};
};
