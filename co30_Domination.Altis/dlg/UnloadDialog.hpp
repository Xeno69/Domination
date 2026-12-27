class D_UnloadDialog {
	idd = -1;
	movingEnable = 1;
	onLoad="uiNamespace setVariable ['D_UnloadDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;d_unload_dialog_open = true;call d_fnc_fillunload";
	onUnLoad="uiNamespace setVariable ['D_UnloadDialog', nil];d_unload_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BG($STR_DOM_MISSIONSTRING_1319);
		class UnloadCard: D_RscCardBG {
			x = 0.25; y = 0.11;
			w = 0.50; h = 0.77;
		};
		class UnloadFrame: D_RscFrame {
			x = 0.25; y = 0.11;
			w = 0.50; h = 0.77;
		};
	};
	class controls {
		class SelectButton: D_RscButtonPrimary {
			idc = -1;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1320"; 
			action = "call d_fnc_unloadsetcargo";
			x = 0.35;
			y = 0.79;
			w = 0.30;
		};
		__CANCELCLOSEB(-1);
		class Unloadlistbox: D_RscListBox {
			idc = 101115;
			x = 0.3;
			y = 0.21;
			w = 0.4;
			h = 0.54;
			sizeEx = 0.037;
			rowHeight = 0.06;
			style = ST_LEFT;
		};
		class UnloadCaption: D_RscSectionHeader {
			x = 0.30;
			y = 0.14;
			w = 0.40;
			h = 0.05;
			sizeEx = 0.031;
			text = "$STR_DOM_MISSIONSTRING_1321";
		};
	};
};
