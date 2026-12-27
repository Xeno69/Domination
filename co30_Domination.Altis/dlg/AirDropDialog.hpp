class D_AirDropDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_AirDropDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;call d_fnc_initairdropdialog;d_airdrop_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_AirDropDialog', nil];d_airdrop_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_1228);
		class MapFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.842 * safezoneH";
		};
		class DropsCard: D_RscCardBG {
			x = "0.684 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.842 * safezoneH";
		};
		class DropsFrame: D_RscFrame {
			x = "0.684 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.842 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class Drop3: D_RscButton {
			idc = 11004;
			style = 0;
			text = "$STR_DOM_MISSIONSTRING_1230";
			action = "d_x_drop_type = (d_X_Drop_Array select 2) select 1;closeDialog 0";
			x = "0.700 * safezoneW + safezoneX";
			y = "0.312 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.048 * safezoneH";
		};
		class Drop2: Drop3 {
			idc = 11003;
			text = "$STR_DOM_MISSIONSTRING_1231";
			action = "d_x_drop_type = (d_X_Drop_Array select 1) select 1;closeDialog 0";
			y = "0.252 * safezoneH + safezoneY";
		};
		class Drop1: Drop3 {
			idc = 11002;
			text = "$STR_DOM_MISSIONSTRING_1232";
			action = "d_x_drop_type = (d_X_Drop_Array select 0) select 1;closeDialog 0";
			y = "0.192 * safezoneH + safezoneY";
		};
		class Drop4: Drop3 {
			idc = 11008;
			text = "$STR_DOM_MISSIONSTRING_1232_AMMOTRUCK";
			action = "d_x_drop_type = (d_x_drop_array_custom_types select 0);closeDialog 0";
			y = "0.372 * safezoneH + safezoneY";
		};
		class Drop5: Drop3 {
			idc = 11020;
			text = "$STR_DOM_MISSIONSTRING_1232_APC";
			action = "d_x_drop_type = (d_x_drop_array_custom_types select 1);closeDialog 0";
			y = "0.432 * safezoneH + safezoneY";
		};
		class Drop6: Drop3 {
			idc = 11021;
			text = "$STR_DOM_MISSIONSTRING_1232_MRAP";
			action = "d_x_drop_type = (d_x_drop_array_custom_types select 2);closeDialog 0";
			y = "0.492 * safezoneH + safezoneY";
		};
		class Drop7: Drop3 {
			idc = 11022;
			text = "$STR_DOM_MISSIONSTRING_1232_TANK";
			action = "d_x_drop_type = (d_x_drop_array_custom_types select 3);closeDialog 0";
			y = "0.552 * safezoneH + safezoneY";
		};
		class Drop8: Drop3 {
			idc = 11023;
			text = "$STR_DOM_MISSIONSTRING_1232_TANK_SPECIAL";
			action = "d_x_drop_type = (d_x_drop_array_custom_types select 4);closeDialog 0";
			y = "0.612 * safezoneH + safezoneY";
		};
		class DropMapText: D_RscLabel {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.072 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.032 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_1234";
		};
		class DropText: D_RscSectionHeader {
			x = "0.700 * safezoneW + safezoneX";
			y = "0.126 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1233";
		};
		class Map: D_RscMapControl {
			idc = 11111;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.022 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.842 * safezoneH";
			showCountourInterval = false;
			onMouseButtonClick = "if (ctrlShown ((uiNamespace getVariable 'D_AirDropDialog') displayCtrl 11111)) then {_pp = (_this select 0) ctrlMapScreenToWorld [_this select 2, _this select 3];'d_drop_zone' setMarkerPosLocal _pp}";
		};
	};
};
