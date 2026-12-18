class MCCDLG_NAME
{
	idd = groupGen_IDD;
	movingEnable = true;
	onLoad = __EVAL("_this execVM '"+MCCPATH+"mcc\dialogs\mcc_groupGen_init.sqf'");

	controlsBackground[] =
	{
		MCC_consoleTabletFrame,
		mcc_groupGenPic,
		mcc_groupGenPicBottom,
		mcc_groupGenPicLeft,
		mcc_groupGenPicRight,
		MCC_mapBackground,
		MCC_map,
		MCC_mapContour,

		MCC_fram1
	};


	//---------------------------------------------
	objects[] =
	{
	};

	//Thin tablet edge round the whole console (same olive-grey, bevelled style as the MK-SLPDA / MK-CC), 14 px outside
	//the console panels, drawn behind them
	class MCC_consoleTabletFrame: MCC_RscText
	{
		idc = -1;
		moving = 1;	//drag the console by its edge too (as by its background)
		style = 48;
		text = "";
		colorText[] = {1,1,1,1};
		colorBackground[] = {0,0,0,0};
		x = 0.0935283 * safezoneW + safezoneX;
		y = 0.0065287 * safezoneH + safezoneY;
		w = 0.85586 * safezoneW;
		h = 0.843998 * safezoneH;
	};

	class controls
	{
		//========================================= Controls========================================
		//Tittle
		//Layers button: top right of the map, the same distance from the corner as the (?) button on the left
		class MCC_mapLayersRound: MCC_RscText
		{
			idc = 9011;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.912958 * safezoneW + safezoneX;
			y = 0.095 * safezoneH + safezoneY;
			w = 0.020625 * safezoneW;
			h = 0.033 * safezoneH;
		};
		class MCC_mapLayersIcon: MCC_RscText
		{
			idc = 9012;
			style = 2096;
			text = "\mcc_sandbox_mod\data\mk_maplayers_ca.paa";
			colorText[] = {0.88,0.89,0.90,1};
			x = 0.915958 * safezoneW + safezoneX;
			y = 0.0995 * safezoneH + safezoneY;
			w = 0.014625 * safezoneW;
			h = 0.024 * safezoneH;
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
			action = "['toggle'] call MCC_fnc_consoleMapLayers";
			x = 0.912958 * safezoneW + safezoneX;
			y = 0.095 * safezoneH + safezoneY;
			w = 0.020625 * safezoneW;
			h = 0.033 * safezoneH;
		};



		class mcc_groupGen_factionComboBox: MCC_RscCombo
		{
			tooltip = "Faction used for spawning, supports and generated missions";
			idc = MCC_FACTION;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			onLBSelChanged = __EVAL("[2] execVM '"+MCCPATH+"mcc\pop_menu\faction.sqf'");

			x = 0.195 * safezoneW + safezoneX;
			y = 0.0281887 * safezoneH + safezoneY;
			w = 0.114583 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCCMK_spawnScope: MCC_RscCombo
		{
			idc = 3094;
			tooltip = "Which factions the lists draw from: the faction, its DLC\nrelatives, mods' additions, the whole side or all sides";
			onLBSelChanged = "[_this select 1] call MCCMK_fnc_spawnScopeSet";

			x = 0.195 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.114583 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_assetsButton: MCCBTN_S
		{
			idc = -1;
			text = "Assets";
			tooltip = "Choose the units, vehicles and objects MCC uses for tasks and\nsupport, per enemy faction";
			onButtonClick = "createDialog ('MCC_AssetsDialog' + (['', 'Buttons'] select (profileNamespace getVariable ['MCC_consoleButtons', false])))";

			x = 0.753146 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.058937 * safezoneW;
			h = 0.0219914 * safezoneH;
		};


		//(MK) Faction search (beside the faction list, level with it) and side buttons : narrow the faction list
		// (MCCMK_fnc_factionFilter). The side choice is remembered; the search starts empty.
		class MCCMK_factionSearch: MCC_RscText
		{
			idc = 9240;
			type = 2;
			tooltip = "Type to find a faction";
			onKeyUp = "['text', ctrlText (_this select 0), 2994] call MCCMK_fnc_factionFilter";
			x = 0.313583 * safezoneW + safezoneX;
			y = 0.0281887 * safezoneH + safezoneY;	//(MK) level with the faction drop-down (it swapped places with the title)
			w = 0.059 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
		class MCCMK_factionSideBg0: MCC_RscText
		{
			idc = 9241;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.313583 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionSideLabel0: MCC_RscText
		{
			idc = 9251;
			style = 2;
			text = "All";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.88,0.89,0.9,1};
			x = 0.313583 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionSideButton0: MCCBTN_R
		{
			idc = 9261;
			text = "";
			tooltip = "Cycle the faction list: All, West, East, Ind, Civ";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['cycle', '', 2994] call MCCMK_fnc_factionFilter";
			x = 0.313583 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionResetBg: MCC_RscText
		{
			idc = 9311;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.344583 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionResetLabel: MCC_RscText
		{
			idc = 9312;
			style = 2;
			text = "Clear";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.88,0.89,0.9,1};
			x = 0.344583 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionResetButton: MCCBTN_R
		{
			idc = 9313;
			text = "";
			tooltip = "Clear text box";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "((ctrlParent (_this select 0)) displayCtrl 9240) ctrlSetText ''; ['text', '', 2994] call MCCMK_fnc_factionFilter";
			x = 0.344583 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_AllFilterBg: MCC_RscText
		{
			idc = 9201;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.674292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_AllFilterLabel: MCC_RscText
		{
			idc = 9211;
			style = 2;
			text = "All";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.88,0.89,0.90,1};
			x = 0.674292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_AllButton: MCCBTN_R
		{
			idc = 9221;
			text = "";
			tooltip = "Show all - or, if all are shown, none";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'all'] call MCC_fnc_consoleFilter";
			x = 0.674292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_PlayersFilterBg: MCC_RscText
		{
			idc = 9202;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.426292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_PlayersFilterLabel: MCC_RscText
		{
			idc = 9212;
			style = 2;
			text = "Players";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.88,0.89,0.90,1};
			x = 0.426292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_PlayersButton: MCCBTN_R
		{
			idc = 9222;
			text = "";
			tooltip = "Players' groups on / off (whatever their side)";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'players'] call MCC_fnc_consoleFilter";
			x = 0.426292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_WestFilterBg: MCC_RscText
		{
			idc = 9203;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.457292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_WestFilterLabel: MCC_RscText
		{
			idc = 9213;
			style = 2;
			text = "West";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.44,0.63,0.85,1};
			x = 0.457292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_WestButton: MCCBTN_R
		{
			idc = 9223;
			text = "";
			tooltip = "West's AI groups on / off";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'west'] call MCC_fnc_consoleFilter";
			x = 0.457292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_EastFilterBg: MCC_RscText
		{
			idc = 9204;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.488292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_EastFilterLabel: MCC_RscText
		{
			idc = 9214;
			style = 2;
			text = "East";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.82,0.42,0.37,1};
			x = 0.488292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_EastButton: MCCBTN_R
		{
			idc = 9224;
			text = "";
			tooltip = "East's AI groups on / off";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'east'] call MCC_fnc_consoleFilter";
			x = 0.488292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_IndFilterBg: MCC_RscText
		{
			idc = 9205;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.519292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_IndFilterLabel: MCC_RscText
		{
			idc = 9215;
			style = 2;
			text = "Ind";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.56,0.75,0.42,1};
			x = 0.519292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_IndButton: MCCBTN_R
		{
			idc = 9225;
			text = "";
			tooltip = "Independent's AI groups on / off";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'ind'] call MCC_fnc_consoleFilter";
			x = 0.519292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_CivFilterBg: MCC_RscText
		{
			idc = 9206;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.550292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_CivFilterLabel: MCC_RscText
		{
			idc = 9216;
			style = 2;
			text = "Civ";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.66,0.55,0.82,1};
			x = 0.550292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class mcc_groupGen_CivButton: MCCBTN_R
		{
			idc = 9226;
			text = "";
			tooltip = "Civilians on / off (incl. armed civilians and suicide bombers)";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'civ'] call MCC_fnc_consoleFilter";
			x = 0.550292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) Orders: every group's waypoint markers and the lines to them shown or hidden (MCC_fnc_consoleFilter "orders")
		class MCCMK_OrdersFilterBg: MCC_RscText
		{
			idc = 9286;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.581292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_OrdersFilterLabel: MCC_RscText
		{
			idc = 9287;
			style = 2;
			text = "Orders";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.47,0.53,0.88,1};
			x = 0.581292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_OrdersFilterButton: MCCBTN_R
		{
			idc = 9288;
			text = "";
			tooltip = "Waypoint markers and their lines on / off (the orders still\nstand)";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'orders'] call MCC_fnc_consoleFilter";
			x = 0.581292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) IEDs: IED and ambush markers on the map shown or hidden (MCC_fnc_consoleFilter "ieds")
		class MCCMK_IEDFilterBg: MCC_RscText
		{
			idc = 9283;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.612292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_IEDFilterLabel: MCC_RscText
		{
			idc = 9284;
			style = 2;
			text = "IEDs";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.76,0.30,0.36,1};
			x = 0.612292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_IEDFilterButton: MCCBTN_R
		{
			idc = 9285;
			text = "";
			tooltip = "IED and ambush markers on / off";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'ieds'] call MCC_fnc_consoleFilter";
			x = 0.612292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_EmptyFilterBg: MCC_RscText
		{
			idc = 9341;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.643292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_EmptyFilterLabel: MCC_RscText
		{
			idc = 9342;
			style = 2;
			text = "Empty";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.85,0.75,0.35,1};
			x = 0.643292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_EmptyFilterButton: MCCBTN_R
		{
			idc = 9343;
			text = "";
			tooltip = "Empty vehicles, crates and wrecks on / off";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "['toggle', 'empty'] call MCC_fnc_consoleFilter";
			x = 0.643292 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.028000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};



	//---------------------- ZONES --------------------------------
		#include "mcc_groupGenZones.hpp"

	//---------------------------------------- BENCHMARK ----------------------------------------
		class MCC_MissionMakerTittle: MCC_RscText
		{
			idc = 9307;
			text = "Mission Maker:";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			x = 0.254781 * safezoneW + safezoneX;
			y = 0.813500 * safezoneH + safezoneY;
			w = 0.056 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_MissionMakerName: MCC_RscText
		{
			idc = MCCMISSIONMAKERNAME;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			x = 0.312073 * safezoneW + safezoneX;
			y = 0.813500 * safezoneH + safezoneY;
			w = 0.0572917 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_clientFPSTittle: MCC_RscText
		{
			idc = 9308;
			text = "Client FPS:";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			x = 0.380822 * safezoneW + safezoneX;
			y = 0.813500 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_ServerFPSTittle: MCC_RscText
		{
			idc = 9309;
			text = "Server FPS:";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			x = 0.478218 * safezoneW + safezoneX;
			y = 0.813500 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_clientFPS: MCC_RscText
		{
			idc = MCCCLIENTFPS;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			x = 0.432385 * safezoneW + safezoneX;
			y = 0.813500 * safezoneH + safezoneY;
			w = 0.034375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_ServerFPS: MCC_RscText
		{
			idc = MCCSERVERFPS;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			x = 0.529780 * safezoneW + safezoneX;
			y = 0.813500 * safezoneH + safezoneY;
			w = 0.034375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		//---------------------------------------- BUTTONS ------------------------------------------
		class MCC_stopCapture: MCCBTN_S
		{
			idc = MCCSTOPCAPTURE;
			text = "Stop Capturing";
			tooltip = "Once a trigger has been generated, MCC's actions won't be\nexecuted but will be saved to the trigger until this button is\npressed";
			onButtonClick = "ctrlEnable [1014,false];MCC_capture_state=false;";

			x = 0.879020 * safezoneW + safezoneX;	//under Ambient Warzone
			y = 0.060172 * safezoneH + safezoneY;
			w = 0.058937 * safezoneW;
			h = 0.0219914 * safezoneH;
		};


		class MCC_occupyButton: MCCBTN_S
		{
			idc = 9304;
			onButtonClick = "if (str (getmarkerpos str mcc_active_zone) != str [0,0,0]) then {[str mcc_active_zone] spawn GAIA_fnc_occupy} else {systemchat 'Create a zone first'}";
			tooltip = "Occupy the currently selected zone with the selected faction's\nunits";
			text = "Occupy Zone"; //--- ToDo: Localize;

			x = 0.366812 * safezoneW + safezoneX;
			y = 0.605080 * safezoneH + safezoneY;
			w = 0.058000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) Delete Zones: every zone with a tick box, several at once, and everything inside them if wanted (MCC_fnc_deleteZone "list")
		class MCCMK_deleteZonesButton: MCCBTN_S
		{
			idc = 9310;
			onButtonClick = "['list'] spawn MCC_fnc_deleteZone";
			tooltip = "Delete several zones at once, and optionally everything inside them";
			text = "Delete Zones";
			x = 0.427812 * safezoneW + safezoneX;
			y = 0.605080 * safezoneH + safezoneY;
			w = 0.058000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_deleteZoneButton: MCCBTN_S
		{

			idc = 9305;

			onButtonClick = "[] spawn MCC_fnc_deleteZone";
			tooltip = "Delete the zone chosen in the Zone drop-down";
			text = "Delete Zone";

			x = 0.488812 * safezoneW + safezoneX;
			y = 0.605080 * safezoneH + safezoneY;
			w = 0.058000 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_ambientBFBg: MCC_RscText
		{
			idc = 1016;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_wide_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.816083 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.058937 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_ambientBFLabel: MCC_RscText
		{
			idc = 1017;
			style = 2;
			text = "Ambient Warzone";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.88,0.89,0.90,1};
			x = 0.816083 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.058937 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_ambientBFButton: MCCBTN_S
		{
			idc = 1015;
			text = "";
			tooltip = "Ambient Warzone: random ambient battlefield around the player\n- press to switch on / off";
			animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
			animTextureOver = "\mcc_sandbox_mod\data\mk_hover_ca.paa";
			animTexturePressed = "\mcc_sandbox_mod\data\mk_press_ca.paa";
			onButtonClick = "MCC_GAIA_AC = !(missionNamespace getVariable ['MCC_GAIA_AC', false]); publicVariable 'MCC_GAIA_AC'; [ctrlParent (_this select 0)] call MCC_fnc_consoleAmbientLook;";
			x = 0.816083 * safezoneW + safezoneX;
			y = 0.0601715 * safezoneH + safezoneY;
			w = 0.058937 * safezoneW;
			h = 0.0219914 * safezoneH;
		};




		class MCC_ghostMode: MCCBTN_R
		{
			class TextPos {left = 0; top = "((0.026 * safezoneH - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)) / 2) max 0"; right = 0; bottom = 0;};	//(MK) text centred in the 0.026-tall button
			idc = -1;
			text = "Ghost Mode";
			tooltip = "Make the mission maker invisible to enemies";
			onButtonClick = "if (mcc_missionmaker == (name player)) then {if (captive player) then {player setcaptive false;if (MCC_Chat) then {['Mission maker is no longer cheating'] remoteExec ['MCC_fnc_globalHint',0,false];};} else {player setcaptive true; if (MCC_Chat) then {['Mission maker is cheating'] remoteExec ['MCC_fnc_globalHint',0,false];}};} else {player globalchat 'Access Denied'};";
			x = 0.481792 * safezoneW + safezoneX;
			y = 0.0262 * safezoneH + safezoneY;
			w = 0.053 * safezoneW;
			h = 0.026 * safezoneH;
		};

		class MCC_spectator: MCCBTN_R
		{
			class TextPos {left = 0; top = "((0.026 * safezoneH - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)) / 2) max 0"; right = 0; bottom = 0;};	//(MK) text centred in the 0.026-tall button
			idc = -1;
			text = "Spectator";
			tooltip = "Open Spectator Mode";
			onButtonClick = __EVAL("[4] execVM '"+MCCPATH+"mcc\Pop_menu\mission_settings.sqf'");

			x = 0.537792 * safezoneW + safezoneX;
			y = 0.0262 * safezoneH + safezoneY;
			w = 0.053 * safezoneW;
			h = 0.026 * safezoneH;
		};

		class MCC_Teleport: MCCBTN_R
		{
			class TextPos {left = 0; top = "((0.026 * safezoneH - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)) / 2) max 0"; right = 0; bottom = 0;};	//(MK) text centred in the 0.026-tall button
			idc = -1;
			text = "Teleport";
			tooltip = "Teleport the mission maker and any vehicle he is in to a new\nlocation";
			onButtonClick = "if (mcc_missionmaker == (name player)) then {hint 'Click on the map';onMapSingleClick 'vehicle player setPos _pos;onMapSingleClick '''';true;'} else {player globalchat 'Access Denied'};";

			x = 0.593792 * safezoneW + safezoneX;
			y = 0.0262 * safezoneH + safezoneY;
			w = 0.053 * safezoneW;
			h = 0.026 * safezoneH;
		};

		class MCC_MissionWIn: MCCBTN_R
		{
			class TextPos {left = 0; top = "((0.026 * safezoneH - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)) / 2) max 0"; right = 0; bottom = 0;};	//(MK) text centred in the 0.026-tall button
			color2[] = {0.56,0.75,0.42,1};
			colorFocused[] = {0.56,0.75,0.42,1};
			color[] = {0.56,0.75,0.42,1};
			idc = -1;
			onButtonClick = __EVAL("[5] execVM '"+MCCPATH+"mcc\pop_menu\tasks_req.sqf'");
			text = "Mission Won"; //--- ToDo: Localize;
			colorText[] = {0.56,0.75,0.42,1};
			tooltip = "End mission with - Mission Accomplished"; //--- ToDo: Localize;

			x = 0.393792 * safezoneW + safezoneX;
			y = 0.0262 * safezoneH + safezoneY;
			w = 0.085 * safezoneW;
			h = 0.026 * safezoneH;
		};

		class MCC_MissionLost: MCCBTN_R
		{
			class TextPos {left = 0; top = "((0.026 * safezoneH - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)) / 2) max 0"; right = 0; bottom = 0;};	//(MK) text centred in the 0.026-tall button
			color2[] = {0.82,0.42,0.37,1};
			colorFocused[] = {0.82,0.42,0.37,1};
			color[] = {0.82,0.42,0.37,1};
			idc = -1;
			onButtonClick = __EVAL("[6] execVM '"+MCCPATH+"mcc\pop_menu\tasks_req.sqf'");
			text = "Mission Failed"; //--- ToDo: Localize;
			colorText[] = {0.82,0.42,0.37,1};
			tooltip = "End mission with - Mission Failed"; //--- ToDo: Localize;

			x = 0.649792 * safezoneW + safezoneX;
			y = 0.0262 * safezoneH + safezoneY;
			w = 0.085 * safezoneW;
			h = 0.026 * safezoneH;
		};





		//Left
		#include "mcc_groupGenSidebar.hpp"
		#include "mcc_groupGenSpawn.hpp"
		#include "mcc_groupGenCAS.hpp"
		#include "mcc_groupGenArtillery.hpp"
		#include "mcc_groupGenEvac.hpp"
		#include "mcc_groupGenIED.hpp"
		#include "mcc_groupGenConvoy.hpp"
		#include "mcc_groupGenAirdrop.hpp"
		#include "mcc_groupGenParadrop.hpp"
		#include "mcc_groupGenDelete.hpp"

		//Right
		#include "mcc_groupGenWeather.hpp"
		#include "mcc_groupGenTime.hpp"
		#include "mcc_groupGenRespawn.hpp"
		#include "mcc_groupGenDebug.hpp"
		#include "mcc_groupGenMarkers.hpp"
		#include "mcc_groupGenBriefings.hpp"
		#include "mcc_groupGenTasks.hpp"
		#include "mcc_groupGenJukebox.hpp"
		#include "mcc_groupGenTriggers.hpp"
		#include "mcc_groupGenCS.hpp"

		#include "mcc_groupGenUM.hpp"
		//(MK) The factions on the map (MCCMK_fnc_factionBox): a panel built like the Units / Groups box - background, rows, and
		// the same frame on top, in one group. The rows (flag, relation, side, faction - long names wrapped) scroll with the
		// mouse wheel; a thin scroll bar shows only when they go past the bottom. Click a row: its faction becomes the console's.
		//(MK) What the faction panel shows: Factions / Forces / Missions - the same switch as Regular / Night Vision / Thermal,
		// with the same rounded boxes under its three entries (flat or 3D with the console's theme)
		//(MK) On / Off for the whole faction box (MCCMK_fnc_factionBox "power"): green On, white Off - as the video feed's
		class MCCMK_factionPowerBg: MCC_RscText
		{
			idc = 9296;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_half_n_ca.paa";	// the 3D theme swaps it (MCC_fnc_consoleApply3D)
			colorText[] = {1,1,1,1};
			x = 0.255381 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.022800 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionPower: MCC_RscButton
		{
			idc = 9297;
			text = "On";
			style = 2;
			colorText[] = {0.56,0.75,0.42,1};
			colorBackground[] = {0,0,0,0};
			colorBackgroundActive[] = {0,0,0,0};
			colorFocused[] = {0,0,0,0};
			colorBackgroundFocused[] = {0,0,0,0};
			offsetPressedX = 0;
			offsetPressedY = 0;
			onButtonClick = "['power'] call MCCMK_fnc_factionBox";
			x = 0.254781 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.024 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
		class MCCMK_factionTabBg0: MCC_RscText
		{
			idc = -1;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_wide_n_ca.paa";	// the 3D theme swaps it (MCC_fnc_consoleApply3D)
			colorText[] = {1,1,1,1};
			x = 0.281381 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.043606 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionTabBg1: MCC_RscText
		{
			idc = -1;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_wide_n_ca.paa";	// the 3D theme swaps it (MCC_fnc_consoleApply3D)
			colorText[] = {1,1,1,1};
			x = 0.326187 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.043606 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionTabBg2: MCC_RscText
		{
			idc = -1;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_wide_n_ca.paa";	// the 3D theme swaps it (MCC_fnc_consoleApply3D)
			colorText[] = {1,1,1,1};
			x = 0.370992 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.043606 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_factionTabs: MCC_RscToolbox
		{
			colorText[] = {0.88,0.89,0.90,1};
			colorTextSelect[] = {0.56,0.75,0.42,1};
			idc = 9294;
			strings[] = {"Factions","Forces","Missions"};
			rows = 1;
			columns = 3;
			values[] = {0,1,2};
			style = 2;
			colorSelectedBg[] = {0,0,0,0};
			onToolBoxSelChanged = "['tab', _this select 1] call MCCMK_fnc_factionBox";
			x = 0.280781 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.134417 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
		class MCCMK_factionPanel: MCC_RscControlsGroup
		{
			idc = 9293;
			x = 0.254781 * safezoneW + safezoneX;
			y = 0.676567 * safezoneH + safezoneY;
			w = 0.160417 * safezoneW;
			h = 0.133957 * safezoneH;
			class Controls
			{
				class MCCMK_factionPanelBg: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {0.07,0.08,0.09,0.95};
					x = 0;
					y = 0;
					w = 0.160417 * safezoneW;
					h = 0.133957 * safezoneH;
				};
				class MCCMK_factionRows: MCC_RscControlsGroup
				{
					idc = 9292;
					x = 0;
					y = 0.004 * safezoneH;
					w = 0.160417 * safezoneW;
					h = 0.127957 * safezoneH;
					class VScrollbar: VScrollbar
					{
						width = 0.0022 * safezoneW;
						autoScrollEnabled = 0;
					};
					class Controls {};
				};
				//(MK) the Units / Groups box's edge, drawn exactly (measured from it): along the top and bottom a grey line over a
				// darker one - the soft bevel - 1 px of white on the left, 2 px on the right
				class MCCMK_factionEdgeTop1: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {0.486,0.486,0.49,1};
					x = 0;
					y = 0;
					w = 0.160417 * safezoneW;
					h = pixelH;
				};
				class MCCMK_factionEdgeTop2: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {0.314,0.314,0.322,1};
					x = 0;
					y = pixelH;
					w = 0.160417 * safezoneW;
					h = pixelH;
				};
				class MCCMK_factionEdgeBottom1: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {0.486,0.486,0.49,1};
					x = 0;
					y = 0.133957 * safezoneH - 2 * pixelH;
					w = 0.160417 * safezoneW;
					h = pixelH;
				};
				class MCCMK_factionEdgeBottom2: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {0.314,0.314,0.322,1};
					x = 0;
					y = 0.133957 * safezoneH - pixelH;
					w = 0.160417 * safezoneW;
					h = pixelH;
				};
				class MCCMK_factionEdgeLeft: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {1,1,1,1};
					x = 0;
					y = 0;
					w = pixelW;
					h = 0.133957 * safezoneH;
				};
				class MCCMK_factionEdgeRight: MCC_RscText
				{
					idc = -1;
					text = "";
					colorBackground[] = {1,1,1,1};
					x = 0.160417 * safezoneW - 2 * pixelW;
					y = 0;
					w = 2 * pixelW;
					h = 0.133957 * safezoneH;
				};
			};
		};

		//(MK) The unit feed's view distance (MCCMK_fnc_feedDist): a slim slider under the feed, the distance beside it
		class MCCMK_feedDistSlider: MCC_RscXSliderH
		{
			idc = 9298;
			tooltip = "Video feed view distance";
			onLoad = "['load', _this select 0] call MCCMK_fnc_feedDist";
			onSliderPosChanged = "['set', _this select 1] call MCCMK_fnc_feedDist";
			x = 0.713386 * safezoneW + safezoneX;
			y = 0.8240 * safezoneH + safezoneY;	// the feed's full width, about 5 pixels tall
			w = 0.160417 * safezoneW;
			h = 0.0035 * safezoneH;
		};
		class MCCMK_feedDistText: MCC_RscText
		{
			idc = 9299;
			style = 0;	// just after the slider's right end
			text = "";
			colorText[] = {0.62,0.64,0.66,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.5)";
			x = 0.874803 * safezoneW + safezoneX;
			y = 0.8188 * safezoneH + safezoneY;
			w = 0.032000 * safezoneW;
			h = 0.014000 * safezoneH;
		};

		//(MK) The title - drawn last, on top of everything
		class mcc_groupGen_factionTittle: MCC_RscStructuredText
		{
			idc = -1;
			text = "<t align='center' font='RobotoCondensedBold' color='#8FBF6B' size='1.25'>MCC</t><t align='center' font='RobotoCondensed' color='#E3E5E8' size='0.95'> SANDBOX MK</t>";
			x = 0.105 * safezoneW + safezoneX;
			y = 0.0222 * safezoneH + safezoneY;	//(MK) a small gap under it
			w = 0.0802083 * safezoneW;
			h = 0.034 * safezoneH;
			colorBackground[] = {0,0,0,0};
		};
		class MCC_displaySettingsRound: MCC_RscText
		{
			idc = -1;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0};
			x = 0.916421 * safezoneW + safezoneX;
			y = 0.024000 * safezoneH + safezoneY;
			w = 0.013700 * safezoneW;
			h = 0.022000 * safezoneH;
		};
		class MCC_displaySettingsIcon: MCC_RscText
		{
			idc = -1;
			style = 48 + 2048;
			text = "\mcc_sandbox_mod\data\mk_settings_ca.paa";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			x = 0.918421 * safezoneW + safezoneX;
			y = 0.027000 * safezoneH + safezoneY;
			w = 0.009700 * safezoneW;
			h = 0.016000 * safezoneH;
		};
		class MCC_displaySettingsBtn: MCC_RscButtonConsoleKey
		{
			idc = 9171;
			onButtonClick = "private _g = (ctrlParent (_this select 0)) displayCtrl 9170; _g ctrlShow !(ctrlShown _g);";
			x = 0.916421 * safezoneW + safezoneX;
			y = 0.024000 * safezoneH + safezoneY;
			w = 0.013700 * safezoneW;
			h = 0.022000 * safezoneH;
		};
		//(MK) full screen button, left of the cog: one square (window) / two squares (full screen) - MCCMK_fnc_consoleFull
		class MCCMK_fullRound: MCC_displaySettingsRound
		{
			x = 0.899421 * safezoneW + safezoneX;
		};
		class MCCMK_fullIcon: MCC_displaySettingsIcon
		{
			idc = 94905;
			text = "\mcc_sandbox_mod\data\mk_full_ca.paa";
			x = 0.901421 * safezoneW + safezoneX;
		};
		class MCCMK_fullBtn: MCC_displaySettingsBtn
		{
			idc = 94906;
			tooltip = "Full screen";
			onButtonClick = "['toggle'] call MCCMK_fnc_consoleFull";
			x = 0.899421 * safezoneW + safezoneX;
		};
		class MCC_displaySettings: MCC_RscControlsGroup
		{
			idc = 9170;
			x = 0.767960 * safezoneW + safezoneX;
			y = 0.040200 * safezoneH + safezoneY;
			w = 0.170000 * safezoneW;
			h = 0.158000 * safezoneH;
			class Controls
			{
				class MCC_displaySettingsFrame: MCC_RscText
				{
					idc = -1;
					style = 48;
					text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
					colorText[] = {0.09,0.10,0.11,1};
					colorBackground[] = {0,0,0,0};
					x = 0;
					y = 0;
					w = 0.170000 * safezoneW;
					h = 0.158000 * safezoneH;
				};
				class MCC_displaySettingsSolid: MCC_RscText
				{
					idc = -1;
					colorBackground[] = {0.09,0.10,0.11,1};
					x = 0.004 * safezoneW;
					y = 0.006 * safezoneH;
					w = 0.162000 * safezoneW;
					h = 0.146000 * safezoneH;
				};
				class MCC_dsColourLabel: MCC_RscText
				{
					style = 2;
					idc = -1;
					text = "Console colour";
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
					colorText[] = {0.62,0.65,0.68,1};
					x = 0.006 * safezoneW;
					y = 0.004000 * safezoneH;
					w = 0.158000 * safezoneW;
					h = 0.02 * safezoneH;
				};
				class MCC_dsWindowLabel: MCC_RscText
				{
					idc = -1;
					text = "Window transparency";
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
					colorText[] = {0.62,0.65,0.68,1};
					x = 0.006 * safezoneW;
					y = 0.042000 * safezoneH;
					w = 0.06 * safezoneW;
					h = 0.02 * safezoneH;
				};
				class MCC_dsMapLabel: MCC_RscText
				{
					idc = -1;
					text = "Map transparency";
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
					colorText[] = {0.62,0.65,0.68,1};
					x = 0.006 * safezoneW;
					y = 0.068000 * safezoneH;
					w = 0.06 * safezoneW;
					h = 0.02 * safezoneH;
				};
				class MCC_consoleThemeBlack: MCC_RscActivePicture
				{
					idc = 9150;
					text = "\mcc_sandbox_mod\data\mcc_round_swatch_ca.paa";
					shadow = 0;
					tooltip = "Console colour: Black";
					action = "[0] call MCC_fnc_consoleTheme";
					x = 0.022500 * safezoneW;
					y = 0.024000 * safezoneH;
					w = 0.015 * safezoneW;
					h = 0.015 * safezoneH;
				};
				class MCC_consoleThemeSilver: MCC_RscActivePicture
				{
					idc = 9151;
					text = "\mcc_sandbox_mod\data\mcc_round_swatch_ca.paa";
					shadow = 0;
					tooltip = "Console colour: Gunmetal";
					action = "[1] call MCC_fnc_consoleTheme";
					x = 0.044500 * safezoneW;
					y = 0.024000 * safezoneH;
					w = 0.015 * safezoneW;
					h = 0.015 * safezoneH;
				};
				class MCC_consoleThemeGreen: MCC_RscActivePicture
				{
					idc = 9152;
					text = "\mcc_sandbox_mod\data\mcc_round_swatch_ca.paa";
					shadow = 0;
					tooltip = "Console colour: Olive";
					action = "[2] call MCC_fnc_consoleTheme";
					x = 0.066500 * safezoneW;
					y = 0.024000 * safezoneH;
					w = 0.015 * safezoneW;
					h = 0.015 * safezoneH;
				};
				class MCC_consoleThemeBlue: MCC_RscActivePicture
				{
					idc = 9153;
					text = "\mcc_sandbox_mod\data\mcc_round_swatch_ca.paa";
					shadow = 0;
					tooltip = "Console colour: Navy";
					action = "[3] call MCC_fnc_consoleTheme";
					x = 0.088500 * safezoneW;
					y = 0.024000 * safezoneH;
					w = 0.015 * safezoneW;
					h = 0.015 * safezoneH;
				};
				class MCC_consoleThemeOrange: MCC_RscActivePicture
				{
					idc = 9154;
					text = "\mcc_sandbox_mod\data\mcc_round_swatch_ca.paa";
					shadow = 0;
					tooltip = "Console colour: Burgundy";
					action = "[4] call MCC_fnc_consoleTheme";
					x = 0.110500 * safezoneW;
					y = 0.024000 * safezoneH;
					w = 0.015 * safezoneW;
					h = 0.015 * safezoneH;
				};
				class MCC_consoleThemePurple: MCC_RscActivePicture
				{
					idc = 9155;
					text = "\mcc_sandbox_mod\data\mcc_round_swatch_ca.paa";
					shadow = 0;
					tooltip = "Console colour: Teal";
					action = "[5] call MCC_fnc_consoleTheme";
					x = 0.132500 * safezoneW;
					y = 0.024000 * safezoneH;
					w = 0.015 * safezoneW;
					h = 0.015 * safezoneH;
				};
				class MCCMK_consoleTipsBox: MCC_RscCheckbox
				{
					idc = 9172;
					tooltip = "Tooltips on / off";
					onCheckedChanged = "['toggle', _this select 1] call MCCMK_fnc_consoleTips";
					x = 0.152500 * safezoneW;
					y = 0.021700 * safezoneH;
					w = 0.011000 * safezoneW;
					h = 0.019600 * safezoneH;
				};
				class MCCMK_consoleInfoBox: MCC_RscCheckbox
				{
					idc = 9173;
					tooltip = "Mission maker text";
					onCheckedChanged = "['toggle', _this select 1] call MCCMK_fnc_infoToggle";
					x = 0.007500 * safezoneW;
					y = 0.021700 * safezoneH;
					w = 0.011000 * safezoneW;
					h = 0.019600 * safezoneH;
				};
				class MCC_consoleThemeFrame: MCC_RscText
				{
					idc = 9160;	//rounded white ring round the chosen colour (placed by MCC_fnc_consoleTheme)
					style = 48;
					text = "\mcc_sandbox_mod\data\mcc_round_ring_ca.paa";
					colorText[] = {1,1,1,0};
					colorBackground[] = {0,0,0,0};
					x = 0.004000 * safezoneW;
					y = 0.021500 * safezoneH;
					w = 0.019 * safezoneW;
					h = 0.02 * safezoneH;
				};
				class MCC_consoleAlphaSlider: MCC_RscXSliderH
				{
					idc = 9120;
					tooltip = "Window transparency";
					onSliderPosChanged = "[_this select 1] call MCC_fnc_consoleAlpha";
					x = 0.070000 * safezoneW;
					y = 0.046000 * safezoneH;
					w = 0.094000 * safezoneW;
					h = 0.012000 * safezoneH;
				};
				class MCC_consoleMapAlphaSlider: MCC_RscXSliderH
				{
					idc = 9121;
					tooltip = "Map transparency: right = map fully visible, left = map hidden";
					onSliderPosChanged = "[nil, _this select 1] call MCC_fnc_consoleAlpha";
					x = 0.070000 * safezoneW;
					y = 0.079800 * safezoneH;
					w = 0.094000 * safezoneW;
					h = 0.012000 * safezoneH;
				};
				class MCC_dsZonesLabel: MCC_RscText
				{
					idc = -1;
					text = "Map zones";
					tooltip = "How strongly the campaign territory squares are drawn on the\nmap - for everyone (mission maker). Each player can also fade\nthem for himself in Addon Options (MCCMK General).";
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
					colorText[] = {0.62,0.65,0.68,1};
					x = 0.006 * safezoneW;
					y = 0.098000 * safezoneH;
					w = 0.06 * safezoneW;
					h = 0.02 * safezoneH;
				};
				class MCC_consoleZonesSlider: MCC_RscXSliderH
				{
					idc = 9122;
					tooltip = "Campaign map zones: right = full, left = hidden (for everyone)";
					onSliderPosChanged = "[_this select 1] call MCCMK_fnc_zonesOpacity";
					x = 0.070000 * safezoneW;
					y = 0.101800 * safezoneH;
					w = 0.094000 * safezoneW;
					h = 0.012000 * safezoneH;
				};
				class MCC_dsFlatConsole: MCCBTN_S
				{
					idc = 9174;
					text = "Flat";
					tooltip = "Flat buttons";
					onButtonClick = "if (profileNamespace getVariable ['MCC_consoleButtons', false]) then {profileNamespace setVariable ['MCC_consoleButtons', false]; saveProfileNamespace; closeDialog 0; [] spawn {waitUntil {isNull (findDisplay 2994)}; createDialog 'mcc_groupGen'}};";
					x = 0.006 * safezoneW;
					y = 0.128000 * safezoneH;
					w = 0.077000 * safezoneW;
					h = 0.0219914 * safezoneH;
				};
				class MCC_dsButtonsConsole: MCCBTN_S
				{
					idc = 9175;
					text = "Buttons";
					tooltip = "3D buttons";
					onButtonClick = "if !(profileNamespace getVariable ['MCC_consoleButtons', false]) then {profileNamespace setVariable ['MCC_consoleButtons', true]; saveProfileNamespace; closeDialog 0; [] spawn {waitUntil {isNull (findDisplay 2994)}; createDialog 'mcc_groupGenButtons'}};";
					x = 0.087000 * safezoneW;
					y = 0.128000 * safezoneH;
					w = 0.077000 * safezoneW;
					h = 0.0219914 * safezoneH;
				};
			};
		};
		//(MK) the help button: under the map, on the On button's line and its shape, centred under the zone tick at the map's
		// bottom left; its text shows in MCCMK_helpPanel, top left of the map, while the mouse is on it (MCCMK_fnc_consoleHelp)
		class MCC_HelpRound: MCC_RscText
		{
			idc = -1;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_half_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.185631 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.023 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_HelpLabel: MCC_RscText
		{
			idc = -1;
			style = 2;	//(?) centred on the button both ways (structured text is drawn from the top)
			text = "?";
			shadow = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			x = 0.185631 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.023 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_Help: MCC_RscStructuredText
		{
			idc = -1;
			text = "";	//(?) is the label under it; this control only shows the help
			colorBackground[] = {0,0,0,0};	//the rounded button under it is MCC_HelpRound
			onMouseEnter = "[true] spawn MCCMK_fnc_consoleHelp";
			onMouseExit = "[false] spawn MCCMK_fnc_consoleHelp";

			x = 0.185631 * safezoneW + safezoneX;
			y = 0.648576 * safezoneH + safezoneY;
			w = 0.023 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_helpPanel: MCC_RscStructuredText
		{
			idc = 94907;
			text = "";
			colorBackground[] = {0.11,0.12,0.13,0.96};
			onLoad = "(_this select 0) ctrlShow false";
			x = 0.195 * safezoneW + safezoneX;
			y = 0.095 * safezoneH + safezoneY;
			w = 0.268125 * safezoneW;
			h = 0.429 * safezoneH;
		};
		class MCC_UMKick: MCCBTN_S
		{
			idc = MCC_UM_KICK;
			onButtonClick = __EVAL("[15] execVM '"+MCCPATH+"mcc\general_scripts\unitManage\um.sqf'");

			text = "Kick"; //--- ToDo: Localize;
			x = 0.879803 * safezoneW + safezoneX;
			y = 0.704559 * safezoneH + safezoneY;
			w = 0.026750 * safezoneW;
			h = 0.021991 * safezoneH;
			tooltip = "Kick selected player from the server"; //--- ToDo: Localize;
		};
		class MCC_UMBan: MCCBTN_S
		{
			idc = MCC_UM_BAN;
			onButtonClick = __EVAL("[16] execVM '"+MCCPATH+"mcc\general_scripts\unitManage\um.sqf'");

			text = "Ban"; //--- ToDo: Localize;
			x = 0.908553 * safezoneW + safezoneX;
			y = 0.704559 * safezoneH + safezoneY;
			w = 0.026750 * safezoneW;
			h = 0.021991 * safezoneH;
			tooltip = "Ban selected player from the server"; //--- ToDo: Localize;
		};
		class MCC_login: MCCBTN_S
		{
			idc = -1;
			text = "Logout";
			x = 0.879803 * safezoneW + safezoneX;
			y = 0.732550 * safezoneH + safezoneY;
			w = 0.055500 * safezoneW;
			h = 0.021991 * safezoneH;
			tooltip = "Login or logout as the mission maker";
			onButtonClick = "_null = [] spawn MCC_fnc_loginDialog";
		};
		class MCC_saveLoad: MCCBTN_S
		{
			idc = -1;
			text = "Save/Load";
			x = 0.879803 * safezoneW + safezoneX;
			y = 0.760542 * safezoneH + safezoneY;
			w = 0.055500 * safezoneW;
			h = 0.021991 * safezoneH;
			onButtonClick = "if (mcc_missionmaker == (name player)) then {createDialog ('MCC_SaveLoadScreen' + (['', 'Buttons'] select (profileNamespace getVariable ['MCC_consoleButtons', false])));} else {player globalchat 'Access Denied'};";
		};
		class closeGeneratorButton: MCCBTN_S
		{
			idc = -1;

			text = "Close";
			action = "closeDialog 0;";

			x = 0.879803 * safezoneW + safezoneX;
			y = 0.788533 * safezoneH + safezoneY;
			w = 0.055500 * safezoneW;
			h = 0.021991 * safezoneH;
		};
		#include "mcc_groupGenWaypoints.hpp"
		#include "MCC_GroupGenInfo.hpp"
	};

 //========================================= Background========================================
	class mcc_groupGenPic: MCC_RscText
	{
			colorText[] = {0.11,0.12,0.13,0.96};
			style = 48;
		idc = MCC_BACK;
		moving = 1;	//drag the console by its background
		text = "\mcc_sandbox_mod\data\panel_top_ca.paa";
		colorBackground[] = {0,0,0,0};

		//Only the part above the map: the console background is cut round the map (with the bottom, left and right
		//pieces below), so the map transparency slider shows the world through the map, not a black panel
		x = 0.0989583 * safezoneW + safezoneX;
		y = 0.0161887 * safezoneH + safezoneY;
		w = 0.845 * safezoneW;
		h = 0.0769699 * safezoneH;
	};
	class mcc_groupGenPicBottom: mcc_groupGenPic
	{
			colorBackground[] = {0,0,0,0};
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_bottom_ca.paa";
			style = 48;
		idc = 9006;	//(9003 is the Spawn panel group list)
		x = 0.0989583 * safezoneW + safezoneX;
		y = 0.636576 * safezoneH + safezoneY;
		w = 0.845 * safezoneW;
		h = 0.204291 * safezoneH;
	};
	class mcc_groupGenPicLeft: mcc_groupGenPic
	{
			colorBackground[] = {0.11,0.12,0.13,0.96};
			text = "";
			style = 0;
		idc = 9004;
		x = 0.0989583 * safezoneW + safezoneX;
		y = 0.0931586 * safezoneH + safezoneY;
		w = 0.0916667 * safezoneW;
		h = 0.543417 * safezoneH;
	};
	class mcc_groupGenPicRight: mcc_groupGenPic
	{
			colorBackground[] = {0.11,0.12,0.13,0.96};
			text = "";
			style = 0;
		idc = 9005;
		x = 0.937958 * safezoneW + safezoneX;
		y = 0.0931586 * safezoneH + safezoneY;
		w = 0.006000 * safezoneW;
		h = 0.543417 * safezoneH;
	};

//===========================================Map==============================================
	class MCC_mapBackground : MCC_RscText
	{
		idc = MCC_MINIMAPBACK;

		x = 0.190625 * safezoneW + safezoneX;
		y = 0.0931586 * safezoneH + safezoneY;
		w = 0.747333 * safezoneW;
		h = 0.543417 * safezoneH;

		colorBackground[] = {0.17,0.18,0.20,1};
		colorText[] = { 1, 1, 1, 0};
		text = "";
	};

	class MCC_map : MCC_RscMapControl
	{
		idc = MCC_MINIMAP;

		x = 0.190625 * safezoneW + safezoneX;
		y = 0.0931586 * safezoneH + safezoneY;
		w = 0.747333 * safezoneW;
		h = 0.543417 * safezoneH;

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

	class MCC_fram1: MCC_RscText
	{
		idc = -1;
		colorBackground[] = {0,0,0,0};

		x = 0.463333 * safezoneW + safezoneX;
		y = 0.043458 * safezoneH + safezoneY;
		w = 0.189063 * safezoneW;
		h = 0.0439828 * safezoneH;
	};
};

