class D_DBTop10Dialog {
	idd = -1;
	movingEnable = 1;
	onLoad = "uiNamespace setVariable ['D_DBTop10Dialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initdbtop10dialog;d_dbtop10_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_DBTop10Dialog', nil];d_dbtop10_dialog_open = false; d_dbtop10_dialog_open = nil";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		__DDIALOG_BG2($STR_DOM_MISSIONSTRING_1756);
		class TableCard: D_RscCardBG {
			x = safezoneX + 0.015; y = safezoneY + (1 / 25) + 0.016;
			w = safeZoneW - 0.03; h = safeZoneH - (1 / 25) - 0.082;
		};
		class TableFrame: D_RscFrame {
			x = safezoneX + 0.015; y = safezoneY + (1 / 25) + 0.016;
			w = safeZoneW - 0.03; h = safeZoneH - (1 / 25) - 0.082;
		};
	};
	class controls {
		__CANCELCLOSEB2(-1);
		
		class Top10LNListbox: D_RscListNBox {
			idc = 100;
			x = safezoneX + 0.015; y = safezoneY + (1 / 25) + 0.016; w = safeZoneW - 0.03; h = safeZoneH - (1 / 25) - 0.082;
			drawSideArrows = 0;
			columns[] = {};
			idcRight = -1;
			idcLeft = -1;
			sizeEx = "(0.017 * safezoneW) min 0.034";
			rowHeight = "(0.022 * safezoneW) min 0.042";
		};
	};
};
