#define UNIT_TYPE 3010
#define UNIT_CLASS 3011
#define MCC_GGUNIT_TYPE 3012
#define MCC_GGUNIT_BEHAVIOR 3030
#define MCC_GroupGenCurrentGroup_IDD 9003
#define MCC_GGListBoxIDC 3013
#define MCC_GGADDIDC 3014
#define MCC_GGCLEARIDC 3015
#define MCC_GGUNIT_EMPTY 3016
#define MCC_GGUNIT_EMPTYTITLE 3017
#define mcc_groupGen_CurrentgroupNameTittle_IDC 3018
#define mcc_groupGen_CurrentgroupNameText_IDC 3019
#define MCC_GGSAVE_GROUPIDC 3020
#define MCC_GGVREATE_IDC 3021

class MCC_spawnDialogControls:MCC_RscControlsGroup
{
	idc = 506;
	x = 0.196625 * safezoneW + safezoneX;
	y = 0.134000 * safezoneH + safezoneY;
	w = 0.360938 * safezoneW;
	h = 0.398000 * safezoneH;

	class Controls
	{
			
		class MCC_spawnDialogFrame: MCC_RscText
		{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
			idc = -1;
			colorBackground[] = {0,0,0,0};
			
			w = 0.360938* safezoneW;
			h = 0.398000* safezoneH;
		};

		class mcc_groupGen_SpawnTittle: MCC_RscText
		{
			font = "RobotoCondensedBold";
			style = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
			idc = -1;

			text = "Spawn"; //--- ToDo: Localize;
			colorText[] = {0.89,0.90,0.91,1};
			
			x = 0.008000* safezoneW;
			y =0.008000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.030000* safezoneH;
		};
		class mcc_groupGen_typeTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Type"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.046000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class mcc_groupGen_typeComboBox: MCC_RscCombo
		{
			idc = MCC_GGUNIT_TYPE;
			onLBSelChanged = "['type', _this select 1] call MCC_fnc_spawnLists";	//the row the event reports: the list itself could still give the old row

			x = 0.008000* safezoneW;
			y = 0.064000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class mcc_groupGen_BranchTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Branch"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.094000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class mcc_groupGen_branchComboBox: MCC_RscCombo
		{
			idc = UNIT_TYPE;
			onLBSelChanged = "['branch', _this select 1] call MCC_fnc_spawnLists";	//the row the event reports: the list itself could still give the old row

			x = 0.008000* safezoneW;
			y = 0.112000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class mcc_groupGen_classTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Class"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.142000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		//(MK) class search: narrows the Class list to names containing the text (MCCMK_fnc_classSearch)
		class MCCMK_classSearch: MCC_RscText
		{
			idc = 9270;
			type = 2;
			tooltip = "Type to narrow the Class list";
			onKeyUp = "[ctrlText (_this select 0)] call MCCMK_fnc_classSearch";
			x = 0.085620* safezoneW;
			y = 0.138000* safezoneH;
			w = 0.078469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
		class mcc_groupGen_classComboBox: MCC_RscCombo
		{
			idc = UNIT_CLASS;

			x = 0.008000* safezoneW;
			y = 0.160000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class mcc_groupGen_BehaviorTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Behavior"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.190000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class mcc_groupGen_BehaviorComboBox: MCC_RscCombo
		{
			idc = MCC_GGUNIT_BEHAVIOR;

			x = 0.008000* safezoneW;
			y = 0.208000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class mcc_groupGen_EmptyTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = MCC_GGUNIT_EMPTYTITLE;

			text = "Empty"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.238000* safezoneH;
			w = 0.081000* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class mcc_groupGen_EmptyComboBox: MCC_RscCombo
		{
			idc = MCC_GGUNIT_EMPTY;

			x = 0.008000* safezoneW;
			y = 0.256000* safezoneH;
			w = 0.081000* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		//(MK) Start: Flying / Landed - helicopters and fixed-wing only (MCC_fnc_spawnLists shows it)
		class MCCMK_spawnStartTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = 3092;
			text = "Start";
			x = 0.095469* safezoneW;
			y = 0.238000* safezoneH;
			w = 0.081000* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCCMK_spawnStart: MCC_RscCombo
		{
			idc = 3091;
			tooltip = "Flying: crewed aircraft start in the air (as before). Landed:\non the ground, engine off, crew aboard - held there until the\ngroup's first order (a waypoint from either console, or a High\nCommand order), then it starts up and takes off. A plane taxis\nto take off: put it on a runway (the 3D Editor places it\nexactly). On water: afloat on the sea where you click, engine\noff, held the same way (only an aircraft Floatary floats - a\nlarge one, with 'Floating aircraft' on - stays up). Spawn in\nzone always starts flying.";
			onLBSelChanged = "MCCMK_spawnStart = _this select 1; MCCMK_spawnLanded = ((_this select 1) == 1);";
			x = 0.095469* safezoneW;
			y = 0.256000* safezoneH;
			w = 0.081000* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCCMK_spawnLightsTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = 3098;
			text = "Lights";
			x = 0.066800* safezoneW;	//(MK) on the Garage line, as on the evac panel: Garage, Lights, the list
			y = 0.288000* safezoneH;
			w = 0.028000* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCCMK_spawnLights: MCC_RscCombo
		{
			idc = 3097;
			tooltip = "Headlights of the ground vehicles and boats you spawn:\nDefault: left to Arma - the driver decides.\nOff when parked: off once parked (engine off, or stopped with\nthe engine running) for the time in Addon Options, MCCMK\nGeneral; the driver decides while it moves.\nDRL: as Off when parked, with the lights on in daylight while it\nmoves in Safe, Aware or Careless (in Stealth or Combat the\ndriver keeps them off). After dark the driver decides.\nPlayer drivers are never affected. A Zeus lights choice in the\nvehicle window takes over.";
			onLBSelChanged = "MCCMK_spawnLights = ['', 'parked', 'drl'] select (_this select 1);";
			x = 0.096838* safezoneW;
			y = 0.288000* safezoneH;
			w = 0.079631* safezoneW;	//(MK) its arrow in line with the lists above
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class mcc_groupGen_CurrentgroupListBox: MCC_RscListbox
		{
			idc = MCC_GroupGenCurrentGroup_IDD;
			colorBorder[] = {1,1,1,1};

			x = 0.184469* safezoneW;
			y = 0.094000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.130000* safezoneH;
		};
		class mcc_groupGen_CurrentgroupNameTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = mcc_groupGen_CurrentgroupNameTittle_IDC;

			text = "Name"; //--- ToDo: Localize;
			x = 0.184469* safezoneW;
			y = 0.046000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class mcc_groupGen_CurrentgroupNameText: MCC_RscText
		{
			idc = mcc_groupGen_CurrentgroupNameText_IDC;
			type = 2;

			x = 0.184469* safezoneW;
			y = 0.064000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
		class mcc_groupGen_classAddButton: MCCBTN_S
		{
			idc = MCC_GGADDIDC;
			onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\group_change.sqf'");

			text = "Add to List"; //--- ToDo: Localize;
			x = 0.184469* safezoneW;
			y = 0.232000* safezoneH;
			w = 0.082234* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Add the selected unit to the list"; //--- ToDo: Localize;
		};
		class mcc_groupGen_groupListBoxClearButton: MCCBTN_S
		{
			idc = MCC_GGCLEARIDC;
			onButtonClick = __EVAL("[2] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\group_change.sqf'");

			text = "Clear List"; //--- ToDo: Localize;
			x = 0.270703* safezoneW;
			y = 0.232000* safezoneH;
			w = 0.082234* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Remove all units from the list"; //--- ToDo: Localize;
		};
		class mcc_groupGen_groupListSaveButton: MCCBTN_S
		{
			idc = MCC_GGSAVE_GROUPIDC;
			onButtonClick = __EVAL("[4] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\group_change.sqf'");

			text = "Save as Custom"; //--- ToDo: Localize;
			x = 0.184469* safezoneW;
			y = 0.262000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Save the group as a custom group"; //--- ToDo: Localize;
		};
		class mcc_groupGen_groupListBoxCreaterButton: MCCBTN_S
		{
			idc = MCC_GGVREATE_IDC;
			onButtonClick = "MCCMK_emptyShown = ctrlShown ((uiNamespace getVariable 'MCC_groupGen_Dialog') displayCtrl 3016); [0] execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\general_scripts\groupGen\spawn_request.sqf'); ((uiNamespace getVariable 'MCC_groupGen_Dialog') displayCtrl 506) ctrlShow false";	//hides the panel so the map can be clicked

			text = "Spawn"; //--- ToDo: Localize;
			x = 0.295638* safezoneW;
			y = 0.368000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Click on the map to create the group/unit - hold Ctrl to spawn\nseveral\nAlt + click on the map: place it in the 3D editor instead"; //--- ToDo: Localize;
		};
		//(MK) the Virtual Garage for the chosen vehicle class: paint and parts only (MCCMK_fnc_garageButton) - greyed for infantry,
		// groups and ammo (MCC_fnc_spawnLists); Ctrl + click: its own look again
		class MCCMK_spawnGarage: MCCBTN_S
		{
			idc = 3093;
			text = "Garage";
			tooltip = "Paint and parts for the chosen vehicle.\nKept in your profile, used whenever it is spawned here.\nCtrl + click: back to its own look.";
			onMouseButtonClick = "if ((_this select 1) == 0 && {ctrlEnabled (_this select 0)}) then {['spawn', _this select 5] call MCCMK_fnc_garageButton}";
			x = 0.008000* safezoneW;	//(MK) under the Empty list, the Location list under it
			y = 0.288000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
		};
		class mcc_groupGen_groupListBoxAddToZoneButton: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\groupGen\spawn_request.sqf'");

			text = "Spawn in zone"; //--- ToDo: Localize;
			x = 0.234338* safezoneW;
			y = 0.368000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Create the group in the selected zone"; //--- ToDo: Localize;
		};
		class MCC_zoneLocTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Location"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.316000* safezoneH;
			w = 0.081000* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_zoneLoc: MCC_RscCombo
		{
			idc = 0;
			onLBSelChanged = "mcc_hc = (MCC_ZoneLocation select (lbCurSel (_this select 0))) select 1;";

			x = 0.008000* safezoneW;
			y = 0.334000* safezoneH;
			w = 0.081000* safezoneW;	//(MK) as wide as the Empty list
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_spawnCommandableTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Commandable";
			x = 0.184000* safezoneW;
			y = 0.286000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_spawnCommandable: MCC_RscCombo
		{
			idc = 3078;
			tooltip = "Yes: can be commanded from the Commander Console and RTS, and\ncounts towards food and bunks.\nYes - don't count towards food and bunks: commandable the\nsame way, but not counted for food or bunks (only offered when the\nMCCMK General setting 'Commandable groups can skip food and\nbunks' is on).\nIgnored for GAIA behaviours in a zone (GAIA controls them).";
			onLBSelChanged = "MCC_spawnCommandable = ((_this select 1) >= 1); missionNamespace setVariable ['MCCMK_spawnNoUpkeep', (_this select 1) == 2, true];";

			x = 0.184000* safezoneW;
			y = 0.304000* safezoneH;
			w = 0.168469* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		
		class MCC_delayedSpawnText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Delayed"; //--- ToDo: Localize;
			x = 0.077000* safezoneW;	//(MK) the three ticks on the bottom row, centred between Close and Spawn in zone
			y = 0.368000* safezoneH;
			w = 0.027000* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		
		class MCC_delayedCacheText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Cache"; //--- ToDo: Localize;
			x = 0.121000* safezoneW;
			y = 0.368000* safezoneH;
			w = 0.020000* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		
		//(MK) Spawn on my side: what is spawned by a map click is on the player's side, crewed / manned from his faction
		class MCCMK_spawnMySideText: MCC_delayedSpawnText
		{
			text = "Spawn on my side";
			x = 0.158000* safezoneW;
			w = 0.053600* safezoneW;
		};
		class MCCMK_spawnMySide: MCC_RscCheckbox
		{
			idc = 94904;
			tooltip = "By default the faction chosen on the top left bar is spawned. Spawn on my side\nis mainly meant for vehicles: for example, playing as NATO, you can select CSAT\nat the top left and tick Spawn on my side to spawn friendly CSAT vehicles with\nNATO crews.\nTo spawn enemies again, untick Spawn on my side.\n\nSpawn on my side (Create, by a map click): whatever you pick is spawned on your\nside - a vehicle with your faction's crew, a soldier or group as your faction's\nsoldiers for the same jobs. Off: on the side of the faction it belongs to.";
			onLoad = "(_this select 0) cbSetChecked (profileNamespace getVariable ['MCCMK_spawnMySide', false])";
			onCheckedChanged = "profileNamespace setVariable ['MCCMK_spawnMySide', (_this select 1) == 1]";
			x = 0.212100* safezoneW;	//(MK) as close to its text as the other two
			y = 0.370000* safezoneH;
			w = 0.010500* safezoneW;
			h = 0.018000* safezoneH;
		};
		class MCC_delayedSpawn: MCC_RscCheckbox
		{
			idc = 3022;
			tooltip = "Units will not spawn until players are nearby";
			x = 0.104500* safezoneW;	//(MK) the evac panel's tick size, close to its text
			y = 0.370000* safezoneH;
			w = 0.010500* safezoneW;
			h = 0.018000* safezoneH;
		};
		
		class MCC_CacheSpawn: MCC_RscCheckbox
		{
			idc = 3023;
			tooltip = "Units will spawn and cache automatically";
			x = 0.141500* safezoneW;	//(MK) the evac panel's tick size, close to its text
			y = 0.370000* safezoneH;
			w = 0.010500* safezoneW;
			h = 0.018000* safezoneH;
		};

		class mcc_groupGen_spawnCloseButton: MCCBTN_S
		{
			idc = -1;
			onButtonClick = "_mccdialog = (uiNamespace getVariable 'MCC_groupGen_Dialog');(_mccdialog displayCtrl 506) ctrlShow false; mcc_delayed_spawn = if (cbChecked  (_mccdialog displayctrl 3022)) then {true} else {false};mcc_caching = if (cbChecked  (_mccdialog displayctrl 3023)) then {true} else {false};";
			text = "Close"; //--- ToDo: Localize;
			
			x = 0.008000* safezoneW;
			y = 0.368000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
		};
	};
};