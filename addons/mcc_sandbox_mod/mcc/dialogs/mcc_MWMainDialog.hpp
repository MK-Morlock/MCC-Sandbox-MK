#define MCC_MINIMAP 9000
#define MCCMWDialog_IDD 2989

class MCCDLG_NAME
{
	idd = MCCMWDialog_IDD;
	movingEnable = true;
	onLoad = __EVAL("_this execVM '"+MCCPATH+"mcc\dialogs\mcc_mw_init.sqf'");
	onUnload = "if (isNull (findDisplay 2994)) then {{str _x setMarkerAlphaLocal 0; (format ['LABEL_%1', _x]) setMarkerAlphaLocal 0} forEach (missionNamespace getVariable ['MCC_zones_numbers', []])}";

	//(MK) the frame and the maps in the background layer, as in the MCC console: always drawn behind the controls, so the
	// map can't cover the Map Layers button when it is clicked (a focused control is drawn on top)
	controlsBackground[] =
	{
		MCCMWDialogFrame,
		MCC_mapBackground,
		MCC_map,
		MCC_mapContour
	};


	//---------------------------------------------
	objects[] =
	{
	};

	class MCCMWDialogFrame: MCC_RscText
	{
		idc = -1;
		moving = 1;	//(MK) drag the window by its background
		colorBackground[] = {0.11,0.12,0.13,0.96};

		x = 0.15 * safezoneW + safezoneX;	//(MK) taller and wider: 70% of the screen wide, centred, its bottom above the squad HUD
		y = 0.02 * safezoneH + safezoneY;
		w = 0.70 * safezoneW;
		h = 0.855 * safezoneH;
	};

	class MCC_mapBackground : MCC_RscText
	{
		idc = -1;

		x = 0.155729 * safezoneW + safezoneX;
		y = 0.030996 * safezoneH + safezoneY;
		w = 0.690625 * safezoneW;
		h = 0.491504 * safezoneH;

		colorBackground[] = { 1, 1, 1, 1};
		colorText[] = { 1, 1, 1, 0};
		text = "";
	};

	class MCC_map : MCC_RscMapControl
	{
		idc = MCC_MINIMAP;

		x = 0.155729 * safezoneW + safezoneX;
		y = 0.030996 * safezoneH + safezoneY;
		w = 0.690625 * safezoneW;
		h = 0.491504 * safezoneH;

		text = "";
		onMouseButtonDown = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\mouseDown.sqf'");
		onMouseButtonUp = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\mouseUp.sqf'");
		onMouseButtonDblClick = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\mouseDblClick.sqf'");
		onMouseMoving = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\mouseMoving.sqf'");
	};

	class MCC_mapContour : MCC_map
	{
		idc = 9010;
		maxSatelliteAlpha = 0;
		colorOutside[] = {0.718,0.794,0.900,1};
		colorBackground[] = {0.969,0.957,0.949,1};
	};

	class controls
	{
		class MCCMWDialoghelptext: MCC_RscStructuredText
		{
			idc = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.6)";
			size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";	//(MK) the setting names' size: one line on the zone row

			x = 0.155729 * safezoneW + safezoneX;
			y = 0.5295 * safezoneH + safezoneY;
			w = 0.4446 * safezoneW;	//(MK) ends before the Zone label, the text wraps there
			h = 0.03 * safezoneH;	//(MK) one line of text, centred on the zone row
		};

		class MCCMWDialogClose: MCCBTN_S
		{
			idc = -1;
			text = "Close"; //--- ToDo: Localize;
			action = "MCC_mcc_screen = 2;closeDialog 0;";

			x = 0.158000 * safezoneW + safezoneX;
			y = 0.8455 * safezoneH + safezoneY;	//(MK) the console's Logout size, clear of the window's bottom edge
			w = 0.06875 * safezoneW;
			h = 0.021991 * safezoneH;
		};


		//(MK) Delete Selected: the groups selected on the map (MCCMK_fnc_mwDeleteSelected; greyed out with none - mcc_mw_init.sqf)
		class MCCMK_MWDeleteSelected: MCCBTN_S
		{
			idc = 9030;
			text = "Delete Selected";
			tooltip = "Delete the groups selected on the map (click, Ctrl + click or drag a box) -\nnever players or anything a player is in";
			onButtonClick = "[] spawn MCCMK_fnc_mwDeleteSelected";
			x = 0.229750 * safezoneW + safezoneX;
			y = 0.8455 * safezoneH + safezoneY;
			w = 0.06875 * safezoneW;
			h = 0.021991 * safezoneH;
		};
		//(MK) Delete Missions: a panel of the generated missions to tick (MCCMK_fnc_mwDeleteMissions)
		class MCCMK_MWDeleteMissions: MCCBTN_S
		{
			idc = -1;
			text = "Delete Missions";
			tooltip = "Delete generated missions - only what belongs to the missions (tasks, AI,\nobjects, mines, markers and zones), no message or rewards";
			onButtonClick = "[] spawn MCCMK_fnc_mwDeleteMissions";
			x = 0.701500 * safezoneW + safezoneX;
			y = 0.8455 * safezoneH + safezoneY;
			w = 0.06875 * safezoneW;
			h = 0.021991 * safezoneH;
		};

		//Generate
		class MCC_MWGenerate: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\missionWizard\scripts\missionWizardInit.sqf'");
			text = "Generate Mission"; //--- ToDo: Localize;

			x = 0.77325 * safezoneW + safezoneX;	//(MK) right edge just inside the map's
			y = 0.8455 * safezoneH + safezoneY;
			w = 0.06875 * safezoneW;
			h = 0.021991 * safezoneH;
			tooltip = "Generate a mission "; //--- ToDo: Localize;
		};


		class MCC_mapLayersRound: MCC_RscText
		{
			idc = 9011;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.8338645 * safezoneW + safezoneX;	//(MK) half size
			y = 0.031916 * safezoneH + safezoneY;
			w = 0.0103125 * safezoneW;
			h = 0.0165 * safezoneH;
		};
		class MCC_mapLayersIcon: MCC_RscText
		{
			idc = 9012;
			style = 2096;
			text = "\mcc_sandbox_mod\data\mk_maplayers_ca.paa";
			colorText[] = {0.88,0.89,0.90,1};
			x = 0.8353645 * safezoneW + safezoneX;
			y = 0.034166 * safezoneH + safezoneY;
			w = 0.0073125 * safezoneW;
			h = 0.012 * safezoneH;
		};
		class MCC_mapLayersBtn: MCC_RscButton
		{
			idc = 9013;
			text = "";
			tooltip = "Map Layers";
			colorBackground[] = {0,0,0,0};
			colorBackgroundActive[] = {1,1,1,0.15};
			colorBackgroundDisabled[] = {0,0,0,0};
			colorFocused[] = {0,0,0,0};
			colorBackgroundFocused[] = {0,0,0,0};
			colorBorder[] = {0,0,0,0};
			colorShadow[] = {0,0,0,0};
			offsetPressedX = 0;
			offsetPressedY = 0;
			action = "['toggle', 'mw'] call MCC_fnc_consoleMapLayers";
			x = 0.8338645 * safezoneW + safezoneX;	//(MK) half size
			y = 0.031916 * safezoneH + safezoneY;
			w = 0.0103125 * safezoneW;
			h = 0.0165 * safezoneH;
		};

		class MCCMWZoneTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			text = "Zone";
			style = 1;	//(MK) right-aligned, next to the drop-down
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";

			x = 0.6022915 * safezoneW + safezoneX;	//(MK) beside the drop-down, the buttons' gap between them
			y = 0.5335 * safezoneH + safezoneY;
			w = 0.023 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCCMWZoneCombo: MCC_RscCombo
		{
			idc = 1023;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			onLBSelChanged = __EVAL("[0,0,0] execVM '"+MCCPATH+"mcc\pop_menu\zones.sqf'");

			x = 0.6282915 * safezoneW + safezoneX;	//(MK) 3 digits wide, its arrow lined up with the Enemy support drop-downs' below
			y = 0.5335 * safezoneH + safezoneY;
			w = 0.034 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		//(MK) Delete Zone and Delete Zones, the same as the MCC console's buttons
		class MCCMK_MWDeleteZonesButton: MCCBTN_S
		{
			idc = -1;
			onButtonClick = "['list'] spawn MCC_fnc_deleteZone";
			tooltip = "Delete several zones at once, and optionally everything inside them";
			text = "Delete Zones";
			x = 0.727354 * safezoneW + safezoneX;
			y = 0.5335 * safezoneH + safezoneY;
			w = 0.058000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_MWDeleteZoneButton: MCCBTN_S
		{
			idc = -1;
			onButtonClick = "[] spawn MCC_fnc_deleteZone";
			tooltip = "Delete the zone chosen in the Zone drop-down";
			text = "Delete Zone";
			x = 0.666354 * safezoneW + safezoneX;
			y = 0.5335 * safezoneH + safezoneY;
			w = 0.058000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCCMWZoneUpdateButton: MCCBTN_S
		{
			idc = -1;
			text = "Create Zone";	//(MK) was "Update Zone" - it always makes a new zone, like the console's Create Zone
			tooltip = "Click and drag on the minimap to make a zone";
			onButtonClick = "if (mcc_missionmaker == (name player)) then {MCC_zone_drawing= true;} else {player globalchat 'Access Denied'};";

			x = 0.788354 * safezoneW + safezoneX;	//(MK) right edge on the map's, the console's button width
			y = 0.5335 * safezoneH + safezoneY;	//(MK) the Zone drop-down's row and height
			w = 0.058000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		#include "mcc_MWcontrols.hpp"
		//(MK) the title, in the bottom bar between Close and Generate Mission (it was above the settings)
		class MCC_MWTittle: MCC_RscText
		{
			idc = -1;
			style = 2;

			text = "Mission Generator"; //--- ToDo: Localize;
			x = 0.42 * safezoneW + safezoneX;
			y = 0.8405 * safezoneH + safezoneY;
			w = 0.16 * safezoneW;
			h = 0.0329871 * safezoneH;
			colorText[] = {0.89,0.90,0.91,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
		};

	};
};
