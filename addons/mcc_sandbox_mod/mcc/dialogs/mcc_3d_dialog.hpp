// Made By: Shay_gman
// Version: 1.1 (February 2011)

//-----------------------------------------------------------------------------
// IDD's & IDC's
//-----------------------------------------------------------------------------
#define MCC3D_IDD 8000
#define MCC_FACTION 8008
#define MCC_UNIT_TYPE 8001
#define MCC_UNIT_CLASS 8002
#define MCC_NAMEBOX 8003
#define MCC_INITBOX 8004
#define MCC_PRESETS 8005
#define MCC_SETTING_EMPTY 8006
#define MCC_ZONE_LOC 8007

#define MCC3DOpenCompIDC 8010

//-----------------------------------------------------------------------------
// Main dialog
//-----------------------------------------------------------------------------
class MCCDLG_NAME
{
	idd = MCC3D_IDD;
	movingEnable = false;
	onLoad = __EVAL("_this execVM '"+MCCPATH+"mcc\dialogs\mcc_3d_init.sqf'");
	onKeyDown = "if (missionNamespace getVariable ['MCC_3D_menu', false]) exitWith {false}; if (((_this select 1) == 45) && {!(_this select 3)}) exitWith {closeDialog 0; true}; false";

	controlsBackground[] =
	{
		MCC_Bckgrnd,		//mcc background
		nameBackground,
		initBackground
	};


	//---------------------------------------------
	objects[] =
	{
	};

	class controls
	{
		 //========================================= Controls========================================
		//-------------------------------------------ComboBox----------------------------------------
		class faction : MCC_RscCombo
		{
			idc=MCC_FACTION;
			style=MCCST_LEFT;
			colorText[]={1,1,1,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";

			x = 0.053125 * safezoneW + safezoneX;
			y = 0.049 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0219914 * safezoneH;
			onLBSelChanged = __EVAL("[1] execVM '"+MCCPATH+"mcc\pop_menu\faction.sqf'");
		};
		class factionSearch : MCC_RscText
		{
			idc = 8031;
			type = MCCCT_EDIT;
			style = MCCST_MULTI;
			colorBackground[] = {0,0,0,0};
			colorText[] = {0.88,0.89,0.90,1};
			colorSelection[] = {1,1,1,1};
			colorBorder[] = { 1, 1, 1, 1 };
			BorderSize = 0.01;
			autocomplete = false;
			tooltip = "Type to find a faction";
			onKeyUp = __EVAL("[0] execVM '"+MCCPATH+"mcc\dialogs\mcc_3d_factionSearch.sqf'");
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.082 * safezoneH + safezoneY;
			w = 0.085 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = 0.028;
			text = "";
		};
		class factionSearchReset : MCCBTN_S
		{
			idc = -1;
			text = "Reset";
			tooltip = "Clear the search (show every faction)";
			onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\dialogs\mcc_3d_factionSearch.sqf'");
			x = 0.1406 * safezoneW + safezoneX;
			y = 0.082 * safezoneH + safezoneY;
			w = 0.0328 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class factionSearchTitle : MCC_RscText
		{
			idc = -1;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.082 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Search";
		};
		//(MK) Garage: paint and parts for the vehicle chosen to place (MCCMK_fnc_garageButton / MCCMK_fnc_garage3D); Ctrl + click: its own look again
		class MCC3DGarageButton: MCCBTN_S
		{
			idc = 8037;
			text = "Garage";
			tooltip = "Paint and parts for the chosen vehicle.\nKept in your profile, used whenever it is placed.\nCtrl + click: back to its own look.";
			onMouseButtonClick = "if ((_this select 1) == 0) then {['3d', _this select 5] call MCCMK_fnc_garageButton}";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.313 * safezoneH + safezoneY;
			w = 0.0280 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC3DSpawnButton: MCCBTN_S
		{
			idc = -1;
			text = "Spawn";
			tooltip = "Attach the selected object to the cursor again, ready to place";
			onButtonClick = __EVAL("[] execVM '"+MCCPATH+"mcc\dialogs\mcc_3d_spawnButton.sqf'");
			x = 0.116146 * safezoneW + safezoneX;
			y = 0.676 * safezoneH + safezoneY;
			w = 0.057292 * safezoneW;
			h = 0.0219914 * safezoneH;
		};


		class unit_type : MCC_RscCombo
		{
			idc=MCC_UNIT_TYPE;
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.085 * safezoneW;	//(MK) as wide as the Filter box below; its open list still widens to fit its rows
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			onLBSelChanged=__EVAL("[0] execVM '"+MCCPATH+"mcc\pop_menu\group_change3d.sqf'");
		};

		class unit_Class : MCC_RscCombo
		{
			idc=MCC_UNIT_CLASS;
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.214 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			onLBSelChanged=__EVAL("[1] execVM '"+MCCPATH+"mcc\pop_menu\spawn_group3d.sqf'");
		};

		class setting_Empty : MCC_RscCombo
		{
			idc=MCC_SETTING_EMPTY;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.280 * safezoneH + safezoneY;
			w = 0.0575 * safezoneW;
			h = 0.0219914 * safezoneH;
			onLBSelChanged=__EVAL("[1] execVM '"+MCCPATH+"mcc\pop_menu\spawn_group3d.sqf'");
		};
		//(MK) Start (aircraft): Landed / Flying, beside Garage
		class start3D : MCC_RscCombo
		{
			idc = 8036;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			tooltip = "Start (aircraft with crew). Landed: on the ground where you\nplace it, engine off, held there until the group's first order\n(a waypoint from either console, or a High Command order) -\nthen it starts up and takes off (a plane taxis: face it down\nthe runway). Flying: in the air where you place it (at least\n50 m up), engine running. On water: afloat on the sea where\nyou place it, engine off, held the same way (only an aircraft\nFloatary floats stays up).";
			onLBSelChanged = "MCC_3D_start = [1, 0, 2] select (_this select 1); MCC_3D_landed = ((_this select 1) != 1); if (!isNil 'MCC_3D_panel') then {[] call MCC_3D_panel};";
			x = 0.1138 * safezoneW + safezoneX;
			y = 0.313 * safezoneH + safezoneY;
			w = 0.0596 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class lights3D : MCC_RscCombo
		{
			idc = 8048;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			tooltip = "Headlights of the ground vehicles and boats you place:\nDefault: left to Arma - the driver decides.\nOff when parked: off once parked (engine off, or stopped with\nthe engine running) for the time in Addon Options, MCCMK\nGeneral; the driver decides while it moves.\nDRL: as Off when parked, with the lights on in daylight while it\nmoves in Safe, Aware or Careless (in Stealth or Combat the\ndriver keeps them off). After dark the driver decides.\nPlayer drivers are never affected. A Zeus lights choice in the\nvehicle window takes over.";
			onLBSelChanged = "MCC_3D_lights = ['', 'parked', 'drl'] select (_this select 1);";
			x = 0.1138 * safezoneW + safezoneX;
			y = 0.313 * safezoneH + safezoneY;
			w = 0.0596 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class behaviour3D : MCC_RscCombo
		{
			idc = 8034;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			tooltip = "What placed soldiers, crews and groups do when they spawn";
			onLBSelChanged = "MCC_3D_beh = (_this select 0) lbData (_this select 1); if (!isNil 'MCC_3D_panel') then {[] call MCC_3D_panel};";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class commandable3D : MCC_RscCombo
		{
			idc = 8035;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			tooltip = "Yes: can be commanded from the Commander Console and RTS, and\ncounts towards food and bunks.\nYes - don't count towards food and bunks: commandable the\nsame way, but not counted for food or bunks (only offered when the\nMCCMK General setting 'Commandable groups can skip food and\nbunks' is on).";
			onLBSelChanged = "MCC_3D_cmd = ((_this select 1) >= 1); missionNamespace setVariable ['MCCMK_spawnNoUpkeep', (_this select 1) == 2, true]; if (!isNil 'MCC_3D_panel') then {[] call MCC_3D_panel};";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.379 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class behaviour3DTitle : MCC_RscText
		{
			idc = -1;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Behaviour";
		};
		class commandable3DTitle : MCC_RscText
		{
			idc = -1;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.379 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Commandable";
		};


		class nameBox : MCC_RscText
		{
			idc = MCC_NAMEBOX;
			type = MCCCT_EDIT;
			style = MCCST_MULTI;
			colorBackground[] = {0,0,0,0};
			colorText[] = {0.88,0.89,0.90,1};
			colorSelection[] = {1,1,1,1};
			colorBorder[] = { 1, 1, 1, 1 };
			BorderSize = 0.01;
			autocomplete = true;

			x = 0.053125 * safezoneW + safezoneX;
			y = 0.445 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = 0.028;text = "";
		};

		class initBox : MCC_RscText
		{
			idc = MCC_INITBOX;
			type = MCCCT_EDIT;
			style = MCCST_MULTI;
			colorBackground[] = {0,0,0,0};
			colorText[] = {0.88,0.89,0.90,1};
			colorSelection[] = {1,1,1,1};
			colorBorder[] = { 1, 1, 1, 1 };
			BorderSize = 0.01;
			autocomplete = true;

			x = 0.053125 * safezoneW + safezoneX;
			y = 0.511 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0549786 * safezoneH;
			sizeEx = 0.028;
			text = "";
		};

		class presetsCombo : MCC_RscCombo
		{
			idc=MCC_PRESETS;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.478 * safezoneH + safezoneY;
			w = 0.0916667 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) Scope: which factions the lists draw from (the MCC console bar's choices), the 3D Editor's own, kept in the profile
		class scope3DTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Scope";
		};
		class scope3D : MCC_RscCombo
		{
			idc = 8050;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			tooltip = "Which factions the lists draw from: the faction, its DLC\nrelatives, mods' additions, the whole side or all sides";
			onLBSelChanged = "if !(missionNamespace getVariable ['MCC3D_scopeFill', false]) then {profileNamespace setVariable ['MCCMK_3DScope', _this select 1]; [] execVM (MCC_path + 'mcc\dialogs\mcc_3d_typeFill.sqf')};";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.120313 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) Filter: narrows the Class list to names with a word starting with the text (group_change3d.sqf), kept in the profile
		class filter3DTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.247 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Filter";
		};
		class filter3D : MCC_RscText
		{
			idc = 8049;
			type = MCCCT_EDIT;
			style = MCCST_MULTI;
			colorBackground[] = {0,0,0,0};
			colorText[] = {0.88,0.89,0.90,1};
			colorSelection[] = {1,1,1,1};
			colorBorder[] = { 1, 1, 1, 1 };
			BorderSize = 0.01;
			autocomplete = false;
			tooltip = "Type to narrow the Class list";
			onKeyUp = __EVAL("[2] execVM '"+MCCPATH+"mcc\pop_menu\group_change3d.sqf'");
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.247 * safezoneH + safezoneY;
			w = 0.085 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = 0.028;
			text = "";
		};
		//(MK) Reset for the Class Filter: clears it and fills the Class list again
		class filter3DReset : MCCBTN_S
		{
			idc = -1;
			text = "Reset";
			tooltip = "Clear the filter (show every class)";
			onButtonClick = "((ctrlParent (_this select 0)) displayCtrl 8049) ctrlSetText ''; [2] execVM (MCC_path + 'mcc\pop_menu\group_change3d.sqf');";
			x = 0.1406 * safezoneW + safezoneX;
			y = 0.247 * safezoneH + safezoneY;
			w = 0.0328 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) what the Type list shows - All / Units (soldiers, vehicles, groups) / Props (the rest) - one more each click
		// (mcc_3d_typeFill.sqf sets its text), kept in the profile; above the Filter row's Reset, the same size
		class typeShow3D : MCCBTN_S
		{
			idc = 8056;
			text = "All";
			tooltip = "What the Type list shows - click to change:\nAll - everything\nUnits - soldiers, vehicles and groups\nProps - objects, Ammo, Other and D.O.C";
			onButtonClick = "[true, true] execVM (MCC_path + 'mcc\dialogs\mcc_3d_typeFill.sqf');";
			x = 0.1406 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.0328 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) Type Filter: narrows the Type list to names with a word starting with the text (mcc_3d_typeFill.sqf), kept in the profile
		class typeFilter3DTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.181 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Filter";
		};
		class typeFilter3D : MCC_RscText
		{
			idc = 8055;
			type = MCCCT_EDIT;
			style = MCCST_MULTI;
			colorBackground[] = {0,0,0,0};
			colorText[] = {0.88,0.89,0.90,1};
			colorSelection[] = {1,1,1,1};
			colorBorder[] = { 1, 1, 1, 1 };
			BorderSize = 0.01;
			autocomplete = false;
			tooltip = "Type to narrow the Type list";
			onKeyUp = "[true] execVM (MCC_path + 'mcc\dialogs\mcc_3d_typeFill.sqf');";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.181 * safezoneH + safezoneY;
			w = 0.085 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = 0.028;
			text = "";
		};
		//(MK) Reset for the Type Filter: clears it and fills the Type list again
		class typeFilter3DReset : MCCBTN_S
		{
			idc = -1;
			text = "Reset";
			tooltip = "Clear the filter (show every type)";
			onButtonClick = "((ctrlParent (_this select 0)) displayCtrl 8055) ctrlSetText ''; [true] execVM (MCC_path + 'mcc\dialogs\mcc_3d_typeFill.sqf');";
			x = 0.1406 * safezoneW + safezoneX;
			y = 0.181 * safezoneH + safezoneY;
			w = 0.0328 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		//(MK) "Lights" or "Start" for the list beside it (MCCMK_fnc_spawnStartRefresh), as on the evac panel
		class lightsStart3DTitle : MCC_RscText
		{
			idc = 8051;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.0826 * safezoneW + safezoneX;
			y = 0.313 * safezoneH + safezoneY;
			w = 0.0300 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Lights";
		};
		//(MK) the ticks under Commandable, kept in the profile: Cache (as the Spawn panel's), Spawn on my side (spawn_group3d.sqf)
		class cache3DText : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.412 * safezoneH + safezoneY;
			w = 0.0200 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Cache";
		};
		class cache3D : MCC_RscCheckbox
		{
			idc = 8052;
			tooltip = "Units will spawn and cache automatically";
			onLoad = "(_this select 0) cbSetChecked (profileNamespace getVariable ['MCCMK_3DCache', false])";
			onCheckedChanged = "profileNamespace setVariable ['MCCMK_3DCache', (_this select 1) == 1]";
			x = 0.0736 * safezoneW + safezoneX;
			y = 0.414 * safezoneH + safezoneY;
			w = 0.0105 * safezoneW;
			h = 0.0180 * safezoneH;
		};
		class mySide3DText : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.0900 * safezoneW + safezoneX;
			y = 0.412 * safezoneH + safezoneY;
			w = 0.0536 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Spawn on my side";
		};
		class mySide3D : MCC_RscCheckbox
		{
			idc = 8053;
			tooltip = "Spawn on my side: whatever you place is on your side - a vehicle\nwith your faction's crew, a soldier or group as your faction's\nsoldiers for the same jobs. Off: on the side of the faction it belongs to.\nMainly for vehicles: playing as NATO, choose CSAT and tick it\nto place friendly CSAT vehicles with NATO crews.";
			onLoad = "(_this select 0) cbSetChecked (profileNamespace getVariable ['MCCMK_3DMySide', false])";
			onCheckedChanged = "profileNamespace setVariable ['MCCMK_3DMySide', (_this select 1) == 1]";
			x = 0.1441 * safezoneW + safezoneX;
			y = 0.414 * safezoneH + safezoneY;
			w = 0.0105 * safezoneW;
			h = 0.0180 * safezoneH;
		};
		//-------------------------------------------Titels-----------------------------------------
		class factionTittle : MCC_RscText
		{
			idc = -1;
			style=MCCST_LEFT;
			colorBackground[]={1,1,1,0};
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.049 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Faction";
		};

		class mcc3DTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00729163 * safezoneW + safezoneX;
			y = 0.00519296 * safezoneH + safezoneY;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "MCC 3D Editor";
		};

		class UnitTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Type";
		};

		class UnitTypeTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.214 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Class";
		};
		class EmptyTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.280 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Empty";
		};
		class unitNameTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.445 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Name";
		};

		class initTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.511 * safezoneH + safezoneY;
			w = 0.0401042 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Init";
		};

		class presetsTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.478 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Presets";
		};

		class Zone_LocTitle : MCC_RscText
		{
			idc = -1;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.00156247 * safezoneW + safezoneX;
			y = 0.577 * safezoneH + safezoneY;
			w = 0.0458333 * safezoneW;
			h = 0.0219914 * safezoneH;
			text = "Location";
		};

		//-------------------------------------------Buttons----------------------------------------
		class Zone_Loc : MCC_RscCombo
		{
			idc=MCC_ZONE_LOC;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.577 * safezoneH + safezoneY;
			w = 0.108854 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class addPresetButton: MCCBTN_S
		{
			idc=-1; colorDisabled[]={1,0.4,0.3,0.8};
			x = 0.150521 * safezoneW + safezoneX;
			y = 0.478 * safezoneH + safezoneY;
			w = 0.0286458 * safezoneW;
			h = 0.0219914 * safezoneH;

			text="Add";
			onButtonClick=__EVAL("[2] execVM '"+MCCPATH+"mcc\pop_menu\spawn_group3d.sqf'");
		};

		class MCC3DOpenComp: MCCBTN_S
		{
			idc = MCC3DOpenCompIDC;
			onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\docobject\compositionManager.sqf'");
			tooltip = "Open DOC Generator";

			text = "DOC -->"; //--- ToDo: Localize;
			x = 0.116146 * safezoneW + safezoneX;
			y = 0.610 * safezoneH + safezoneY;
			w = 0.057292 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC3DOpenCargo: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("_this execVM '"+MCCPATH+"mcc\general_scripts\boxGen\mcc_boxGen_init.sqf'");
			tooltip = "Open Cargo Generator";

			text = "Cargo -->"; //--- ToDo: Localize;
			x = 0.1138 * safezoneW + safezoneX;
			y = 0.280 * safezoneH + safezoneY;
			w = 0.0596 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		#include "mcc_boxGen.hpp"
		#include "mcc_3dDOC.hpp"


		//---------------------- new ---------------------

		class MCC_3DCompassMapBackground : MCC_RscText
		{
			idc = -1;

			x = 0.78073 * safezoneW + safezoneX;
			y = 0.719914 * safezoneH + safezoneY;
			w = 0.223438 * safezoneW;
			h = 0.285889 * safezoneH;

			colorBackground[] = { 1, 1, 1, 1};
			colorText[] = { 1, 1, 1, 0};
			text = "";
		};

		class MCC_3DCompassMap: MCC_RscMapControl
		{
			idc = 0;
			onMouseButtonDblClick =  __EVAL("[_this,1] execVM '"+MCCPATH+"mcc\general_scripts\3Deditor\mouseDown.sqf'");

			x = 0.78073 * safezoneW + safezoneX;
			y = 0.719914 * safezoneH + safezoneY;
			w = 0.223438 * safezoneW;
			h = 0.285889 * safezoneH;
		};

		class MCC3DOpenCurator: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("_this execVM '"+MCCPATH+"mcc\general_scripts\3Deditor\openZeus.sqf'");
			tooltip = "Open Zeus";

			text = "Zeus"; //--- ToDo: Localize;
			x = 0.053125 * safezoneW + safezoneX;
			y = 0.940 * safezoneH + safezoneY;
			w = 0.057292 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		class MCC_3DClose: MCCBTN_S
		{
			idc = -1;
			text = "Close";
			action = "closeDialog 0";
			x = 0.116146 * safezoneW + safezoneX;
			y = 0.940 * safezoneH + safezoneY;
			w = 0.057292 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
	};

	//========================================= Background======================================
	class MCC_Bckgrnd : MCC_RscText {idc = -1;
		x = -0.00416669 * safezoneW + safezoneX;
		y = -0.00580276 * safezoneH + safezoneY;
		w = 0.194792 * safezoneW;
		h = 1.01161 * safezoneH;
		text = "";colorBackground[] = {0,0,0,0.7};};
	class nameBackground : MCC_RscText {idc = -1;moving = true;colorBackground[] = { 0, 0, 0, 1 };colorText[] = { 1, 1, 1, 0 };
		x = 0.053125 * safezoneW + safezoneX;
		y = 0.511 * safezoneH + safezoneY;
		w = 0.120313 * safezoneW;
		h = 0.0549786 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		text = "";};
	class initBackground : MCC_RscText {idc = -1;
		x = 0.053125 * safezoneW + safezoneX;
		y = 0.511 * safezoneH + safezoneY;
		w = 0.120313 * safezoneW;
		h = 0.0549786 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		text = "";};
};