class D_AirTaxiDialog {
	idd = -1;
	movingEnable = true;
	onLoad = "uiNamespace setVariable ['D_AirTaxiDialog', _this select 0];[_this select 0] call bis_fnc_guiEffectTiles;(_this select 0) call d_fnc_initairtaxidialog;d_airdtaxi_dialog_open = true";
	onUnLoad = "uiNamespace setVariable ['D_AirTaxiDialog', nil];d_airdtaxi_dialog_open = false";
	effectTilesAlpha = 0.15;
	class controlsBackground {
		COMMON_BACKGROUND_VIGNETTE;
		COMMON_BACKGROUND_TILES;
		__DDIALOG_BGN($STR_DOM_MISSIONSTRING_535);
		class MapFrame: D_RscFrame {
			x = "0.022 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.842 * safezoneH";
		};
		class TaxiCard: D_RscCardBG {
			x = "0.684 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.842 * safezoneH";
		};
		class TaxiFrame: D_RscFrame {
			x = "0.684 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.294 * safezoneW";
			h = "0.842 * safezoneH";
		};
	};
	class controls {
		__CANCELCLOSEB3(-1);
		class CallCasButton: D_RscButtonPrimary {
			idc = 11004;
			style = 2;
			text = "$STR_DOM_MISSIONSTRING_1884";
			action = "d_x_do_call_taxi = true;closeDialog 0";
			x = "0.700 * safezoneW + safezoneX";
			y = "0.880 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.050 * safezoneH";
		};
		class AirTaxiMapText: D_RscLabel {
			idc = 11005;
			x = "0.022 * safezoneW + safezoneX";
			y = "0.072 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.032 * safezoneH";
			sizeEx = "0.024 * safezoneH";
			colorText[] = __D_TXT_MAIN;
			text = "$STR_DOM_MISSIONSTRING_1883";
		};
		class DestinationCaptionText: D_RscSectionHeader {
			x = "0.700 * safezoneW + safezoneX";
			y = "0.128 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1932";
		};
		class DestinationText: D_RscValue {
			idc = 2000;
			x = "0.700 * safezoneW + safezoneX";
			y = "0.184 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.050 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			text = "$STR_DOM_MISSIONSTRING_1251";
		};
		class Map: D_RscMapControl {
			idc = 11111;
			colorBackground[] = {0.9, 0.9, 0.9, 0.9};
			x = "0.022 * safezoneW + safezoneX";
			y = "0.108 * safezoneH + safezoneY";
			w = "0.650 * safezoneW";
			h = "0.842 * safezoneH";
			showCountourInterval = false;
			onMouseButtonClick = "if (ctrlShown ((uiNamespace getVariable 'D_AirTaxiDialog') displayCtrl 11111)) then {_pp = (_this select 0) ctrlMapScreenToWorld [_this select 2, _this select 3];d_x_airtaximarker setMarkerPosLocal _pp;if (d_FLAG_BASE distance2D _pp < 400) then {((uiNamespace getVariable 'D_AirTaxiDialog') displayCtrl 2000) ctrlSetText 'Base'} else {((uiNamespace getVariable 'D_AirTaxiDialog') displayCtrl 2000) ctrlSetText (str _pp)}}";
		};
		class CreateVecCaption: DestinationCaptionText {
			idc = 44450;
			y = "0.420 * safezoneH + safezoneY";
			text = "$STR_DOM_MISSIONSTRING_1933";
		};
		class Vehicles: RscUIComboBox {
			idc = 1000;
			x = "0.700 * safezoneW + safezoneX";
			y = "0.476 * safezoneH + safezoneY";
			w = "0.262 * safezoneW";
			h = "0.042 * safezoneH";
			sizeEx = "0.026 * safezoneH";
			onLBSelChanged = "[_this] call d_fnc_ataxselchanged";
		};
	};
};
