#define FACTIONCOMBO 1001
#define MCC_MWPlayersIDC 6001
#define MCC_MWATMinesIDC 6002
#define MCC_MWAPMinesIDC 6003
#define MCC_MWStealthIDC 6004
#define MCC_MWReinforcementIDC 6005
#define MCC_MWDifficultyIDC 6006
#define MCC_MWObjective1IDC 6007
#define MCC_MWObjective2IDC 6008
#define MCC_MWObjective3IDC 6009
#define MCC_MWVehiclesIDC 6010
#define MCC_MWArmorIDC 6011
#define MCC_MWIEDIDC 6012
#define MCC_MWSBIDC 6013
#define MCC_MWArmedCiviliansIDC 6014
#define MCC_MWCQBIDC 6015
#define MCC_MWRoadBlocksIDC 6016
#define MCC_MWWeatherComboIDC 6017
#define MCC_MCC_MWAreaComboIDC 6018
#define MCC_MWDebugComboIDC 6019
#define MCC_MWPreciseMarkersComboIDC 6020
#define MCC_MWArtilleryIDC 6021

#define CIVILIANFACTIONCOMBO 6022
#define MCC_MWAnimalsIDC 6023
#define MCC_MWBattleGroundIDC 6024
#define MCC_MCC_MWMusicIDC 6024
#define MCC_MWContentIDC 6027
#define MCC_MWCivContentIDC 6028
#define MCC_MWSpreadIDC 6029
#define MCC_MWDronesIDC 6040
#define MCC_MWEnemySideIDC 6041

class MCC_MWControls: MCC_RscControlsGroup
{
	idc = -1;
	x = 0.155729 * safezoneW + safezoneX;	//(MK) 4 columns of 7 under the zone row
	y = 0.5665 * safezoneH + safezoneY;
	w = 0.690625 * safezoneW;
	h = 0.274 * safezoneH;

	class Controls
	{
		class MCC_MWControlsFrame: MCC_RscText
		{
			idc = -1;
			text = "";
			colorBackground[] = {0.11,0.12,0.13,0.96};

			w = 0.690625 * safezoneW;
			h = 0.272 * safezoneH;
		};

		//(MK) column headings
		class MCCMK_MWHeadEnemy: MCC_RscText
		{
			idc = -1;
			text = "Enemy";
			colorText[] = {0.89,0.90,0.91,1};
			x = 0.0056250 * safezoneW;
			y = 0.0164913 * safezoneH;
			w = 0.068 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCCMK_MWHeadMission: MCC_RscText
		{
			idc = -1;
			text = "Mission";
			colorText[] = {0.89,0.90,0.91,1};
			x = 0.1781250 * safezoneW;
			y = 0.0164913 * safezoneH;
			w = 0.16 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCCMK_MWHeadSupport: MCC_RscText
		{
			idc = -1;
			text = "Enemy support";
			colorText[] = {0.89,0.90,0.91,1};
			x = 0.3506250 * safezoneW;
			y = 0.0164913 * safezoneH;
			w = 0.16 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCCMK_MWHeadCiv: MCC_RscText
		{
			idc = -1;
			text = "Civilians & world";
			colorText[] = {0.89,0.90,0.91,1};
			x = 0.5231250 * safezoneW;
			y = 0.0164913 * safezoneH;
			w = 0.16 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		//(MK) Rival faction search: type to pick the first faction whose name matches (MCCMK_fnc_mwFactionSearch)
		class MCCMK_MWFactionSearch: MCC_RscText
		{
			idc = 1090;
			type = 2;
			tooltip = "Type to find a rival faction";
			onKeyUp = "[ctrlText (_this select 0), ctrlParent (_this select 0)] call MCCMK_fnc_mwFactionSearch";
			x = 0.0756250 * safezoneW;	//(MK) above Rival Faction, the drop-downs' width
			y = 0.0164913 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Faction
		class MCC_MWContentTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			text = "Rival Content";
			x = 0.0056250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWContentCombo: MCC_RscCombo
		{
			idc = MCC_MWContentIDC;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			onLBSelChanged = "if ((_this select 1) >= 0) then {profileNamespace setVariable ['MCC_MWContentIndex', _this select 1]}";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Rival units: faction, DLC relatives, mods, or the whole side'";
			tooltip = "Rival units: faction, DLC relatives, mods, or the whole side";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";
			x = 0.0756250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_MWCivContentTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			text = "Civilian Content";
			x = 0.5231250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWCivContentCombo: MCC_RscCombo
		{
			idc = MCC_MWCivContentIDC;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			onLBSelChanged = "if ((_this select 1) >= 0) then {profileNamespace setVariable ['MCC_MWCivContentIndex', _this select 1]}";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Civilian units: faction, DLC relatives, mods, or whole side'";
			tooltip = "Civilian units: faction, DLC relatives, mods, or whole side";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";
			x = 0.5931250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_MWSpreadTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			text = "Force Spread";
			x = 0.0056250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWSpreadCombo: MCC_RscCombo
		{
			idc = MCC_MWSpreadIDC;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			tooltip = "Where enemy forces start: Tight = near the centre, Normal =\noriginal MCC, Wide = evenly over the zone";
			onLBSelChanged = "if ((_this select 1) >= 0) then {profileNamespace setVariable ['MCC_MWSpreadIndex', _this select 1]}";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Where enemy forces start: Tight = near the centre, Normal = original MCC, Wide = evenly over the zone'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";
			x = 0.0756250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_MWRivalFactionTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Rival Faction"; //--- ToDo: Localize;
			x = 0.0056250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_factionCombo: MCC_RscCombo
		{
			idc = FACTIONCOMBO;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			onLBSelChanged = "if ((_this select 1) >= 0) then {MCC_MWEnemyFaction = (U_FACTIONS select (_this select 1)) select 2; ['apply', [MCC_MWEnemyFaction]] call MCC_fnc_assetsData}";	//the Mission Generator enemy only (not the console faction)
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Who are we fighting here'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.0756250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		//Civilian
		class MCC_MWCivilianFactionTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Civilians Faction"; //--- ToDo: Localize;
			x = 0.5231250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_CivilianfactionCombo: MCC_RscCombo
		{
			idc = CIVILIANFACTIONCOMBO;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'The civilian faction'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.5931250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};

		//Players
		class MCC_MWPlayersTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "# Players"; //--- ToDo: Localize;
			x = 0.0056250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		/*
		class MCC_MWPlayersCombo: MCC_RscCombo
		{
			idc = MCC_MWPlayersIDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWPlayersIndex',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'More players = more enemies and larger mission area';";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.0802087 * safezoneW;
			y = 0.120953 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
		*/

		class MCC_MWPlayersCombo: MCC_RscSlider
		{
			tooltip = "About 2, 4 or 6 enemies per player (Easy/Medium/Hard): 40\nplayers on Medium is about 160 enemies";
			idc = MCC_MWPlayersIDC;
			onSliderPosChanged = "(_this select 0) ctrlSetTooltip format ['%1 players: about %2 / %3 / %4 enemies (Easy / Medium / Hard)', floor (_this select 1), (floor (_this select 1)) * 2, (floor (_this select 1)) * 4, (floor (_this select 1)) * 6];(profileNamespace setVariable ['MCC_MWPlayersIndex',(_this select 1)]);MCC_MWPlayersSession = _this select 1;((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText format ['Players: %1 (more players = more enemies and a larger mission area)', floor (_this select 1)];";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'More players = more enemies and larger mission area';";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.0756250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Difficulty
		class MCC_MWDifficultyTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Difficulty"; //--- ToDo: Localize;
			x = 0.0056250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWDifficultyCombo: MCC_CheckBoxes
		{
			idc = MCC_MWDifficultyIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWDifficultyIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Harder difficulty means more enemies'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Easy","Medium","Hard"};
			checked_strings[] = {"Easy","Medium","Hard"};

			x = 0.0756250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//CQB
		class MCC_MWCQBTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "CQB"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWCQBCombo: MCC_RscCombo
		{
			idc = MCC_MWCQBIDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWCQBIndex',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Yes means more likely the mission will be set in an urban area with or without enemy units in buildings'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.2481250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Stealth
		class MCC_MWEnemySideTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			text = "Rival Side";
			x = 0.0056250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWEnemySideCombo: MCC_RscCombo
		{
			idc = MCC_MWEnemySideIDC;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			onLBSelChanged = "if ((_this select 1) >= 0) then {profileNamespace setVariable ['MCC_MWEnemySideIndex', _this select 1]}";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Which side the rival faction fights for - use East, West or Independent to fight a faction from your own side'";
			tooltip = "Which side the rival faction fights for - use East, West or\nIndependent to fight a faction from your own side";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";
			x = 0.0756250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCC_MWStealthTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Stealth"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWStealthCombo: MCC_CheckBoxes
		{
			idc = MCC_MWStealthIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWStealthIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'If set to Yes and the change weather is also set to yes will generate a night time mission with alarms triggers'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.2481250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};


		//Precise Markers
		class MCC_MWPreciseMarkersText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Objectives Markers"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWPreciseMarkersCombo: MCC_CheckBoxes
		{
			idc = MCC_MWPreciseMarkersComboIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCCMK_MWMarkersIndex','profile'] spawn MCC_fnc_checkBox;";	//(MK) 3 choices: its own setting (the old one had Area as 1)
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Will the objectives markers spawn directly on the objective or in the vicinity'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Precise","Fading","Area"};
			checked_strings[] = {"Precise","Fading","Area"};

			x = 0.2481250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Debug
		class MCC_MWDebugText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "General Markers"; //--- ToDo: Localize;
			x = 0.5231250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWDebugCombo: MCC_CheckBoxes
		{
			idc = MCC_MWDebugComboIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWDebugIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Enable general markers such as artillery markers'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 2;
			rows = 1;
			strings[] = {"Disabled","Enabled"};
			checked_strings[] = {"Disabled","Enabled"};

			x = 0.5931250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//-------------------------------------------------2 ------------------------------------------------

		//Objective 1
		class MCC_MWObjective1Tittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Objective 1"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWObjective1Combo: MCC_RscCombo
		{
			idc = MCC_MWObjective1IDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWObjective1Index',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Create the 1st objective'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.2481250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};


		//Objective 2
		class MCC_MWObjective2Tittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Objective 2"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWObjective2Combo: MCC_RscCombo
		{
			idc = MCC_MWObjective2IDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWObjective2Index',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Create the 2nd objective (If needed)'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.2481250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};


		//Objective 3
		class MCC_MWObjective3Tittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Objective 3"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWObjective3Combo: MCC_RscCombo
		{
			idc = MCC_MWObjective3IDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWObjective3Index',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Create the 2nd objective (If needed)'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.2481250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Cars
		class MCC_MWVehiclesTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Vehicles"; //--- ToDo: Localize;
			x = 0.3506250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWVehiclesCombo: MCC_CheckBoxes
		{
			idc = MCC_MWVehiclesIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWVehiclesIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Will there be vehicles patrolling the area'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};


			x = 0.4206250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};


		//Armor
		class MCC_MWArmorTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Armor"; //--- ToDo: Localize;
			x = 0.3506250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWArmorCombo: MCC_CheckBoxes
		{
			idc = MCC_MWArmorIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWArmorIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Will there be armored vehicles patrolling the area'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.4206250 * safezoneW;
			y = 0.0824655 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};



		//Reonforcment
		class MCC_MWReinforcementTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Reinforcement"; //--- ToDo: Localize;
			x = 0.0056250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWReinforcementCombo: MCC_RscCombo
		{
			idc = MCC_MWReinforcementIDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWReinforcementIndex',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'After a certain amount of enemy units killed a reinforcement will come'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.0756250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};



		//Artilllery
		class MCC_MWArtilleryTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Artillery"; //--- ToDo: Localize;
			x = 0.3506250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWArtilleryCombo: MCC_RscCombo
		{
			idc = MCC_MWArtilleryIDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWArtilleryIndex',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Will spawn artillery units to support the enemy units in the area'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.4206250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Music
		class MCC_MWMusicText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Intro"; //--- ToDo: Localize;
			x = 0.5231250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWMusicCombo: MCC_CheckBoxes
		{
			idc = MCC_MCC_MWMusicIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWMusicIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Play music on start'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Cinematic","Pop-Up","None"};
			checked_strings[] = {"Cinematic","Pop-Up","None"};

			x = 0.5931250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//--------------------------------------------------- 3---------------------------------------------------------------------------
		//IED
		class MCC_MWIEDTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "IEDs"; //--- ToDo: Localize;
			x = 0.3506250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWIEDCombo: MCC_CheckBoxes
		{
			idc = MCC_MWIEDIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWIEDIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Spawn random IEDs charges and ambushes in the mission area'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.4206250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};


		//Suicide Bomber
		class MCC_MWSBTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Suicide Bombers"; //--- ToDo: Localize;
			x = 0.3506250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWSBCombo: MCC_CheckBoxes
		{
			idc = MCC_MWSBIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWSBIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Spawn some random suicide bombers in the mission area'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.4206250 * safezoneW;
			y = 0.2144139 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Armmed Civilian
		class MCC_MWArmedCiviliansTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Armed Civilians"; //--- ToDo: Localize;
			x = 0.5231250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWArmedCiviliansCombo: MCC_CheckBoxes
		{
			idc = MCC_MWArmedCiviliansIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWArmedCiviliansIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Spawn some random hostile civilians in the mission area'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.5931250 * safezoneW;
			y = 0.1154526 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//RoadBlock
		class MCC_MWRoadBlockTittle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Roadblocks"; //--- ToDo: Localize;
			x = 0.3506250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWRoadBlockCombo: MCC_CheckBoxes
		{
			idc = MCC_MWRoadBlocksIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWRoadBlockIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Generates random roadblock on the way to the mission objectives'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.4206250 * safezoneW;
			y = 0.2474010 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Animals
		class MCC_MWAnimalsText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Animals"; //--- ToDo: Localize;
			x = 0.5231250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};

		class MCC_MWAnimalsCombo: MCC_CheckBoxes
		{
			idc = MCC_MWAnimalsIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWAnimalsIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Spawn animals on the battlefield'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 3;
			rows = 1;
			strings[] = {"Disabled","Enabled","Random"};
			checked_strings[] = {"Disabled","Enabled","Random"};

			x = 0.5931250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Weather
		class MCC_MWWeatherText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Time/Weather"; //--- ToDo: Localize;
			x = 0.5231250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWWeatherCombo: MCC_RscCombo
		{
			idc = MCC_MWWeatherComboIDC;
			onLBSelChanged = "profileNamespace setVariable ['MCC_MWWeatherIndex',_this select 1]";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Will randomly change the weather acording to mission in hand'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			x = 0.5931250 * safezoneW;
			y = 0.1814268 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//Area
		class MCC_MWAreaText: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Area"; //--- ToDo: Localize;
			x = 0.1781250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWAreaCombo: MCC_CheckBoxes
		{
			idc = MCC_MCC_MWAreaComboIDC;
			onCheckBoxesSelChanged = "[_this,3,'MCC_MWAreaIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Will randomly generate the mission in the specific zone area or the entire map (Choose zone option for ArmA2 maps)'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 2;
			rows = 1;
			strings[] = {"Whole map","Current zone"};
			checked_strings[] =  {"Whole map","Current zone"};

			x = 0.2481250 * safezoneW;
			y = 0.0494784 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};

		//(MK) AI Drones - its own controls (they had been put inside the Area switch above, so were never drawn)
		class MCC_MWDronesText: MCC_RscText
		{
			idc = -1;

			text = "AI Drones";
			x = 0.3506250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.06875 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_MWDronesCombo: MCC_CheckBoxes
		{
			idc = MCC_MWDronesIDC;
			onCheckBoxesSelChanged = "[_this,2,'MCC_MWDronesIndex','profile'] spawn MCC_fnc_checkBox;";
			onSetFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText 'Enemy UAV operators may launch the drones in their backpacks (needs the AI Drones setting in MCC GAIA)'";
			onKillFocus = "((uiNamespace getVariable 'MCC_MWDialog') displayCtrl 0) ctrlSetText ''";

			columns = 2;
			rows = 1;
			strings[] = {"Disabled","Enabled"};
			checked_strings[] = {"Disabled","Enabled"};

			x = 0.4206250 * safezoneW;
			y = 0.1484397 * safezoneH;
			w = 0.0859375 * safezoneW;
			h = 0.0219914 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		};
	};
};
