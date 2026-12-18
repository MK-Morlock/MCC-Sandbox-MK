// By: Shay_gman
// Version: 1.1 (May 2012)
#define mcc_playerConsole_IDD 2993
#define MCC_MINIMAP 9120

#define MCC_ConsoleCASAvailableTextBox_IDD 9100
#define MCC_ConsoleEvacFlyHightComboBox_IDD 9101
#define MCC_ConsoleEvacApproachComboBox_IDD 9102
#define MCC_ConsoleEvacTypeText_IDD 9103
#define MCC_ConsoleAirdropAvailableTextBox_IDD 9104

#define MCC_CONSOLEINFOTEXT 9150
#define MCC_CONSOLEINFOLIVEFEED 9151
#define MCC_MAPBACKGROUND 9152
#define MCC_CONSOLEINFOLIVEFEEDNV 9153
#define MCC_CONSOLEINFOLIVEFEEDTM 9154
#define MCC_CONSOLEINFOLIVEFEEDCLOSE 9155
#define MCC_CONSOLEINFOLIVEFEEDNORMAL 9156
#define MCC_CONSOLEINFOUAVCONTROL 9162

#define MCC_CONSOLEWPBCKGR 9157
#define MCC_CONSOLEWPCOMBO 9158
#define MCC_CONSOLEWPFORMATIONCOMBO 9166
#define MCC_CONSOLEWPSPEEDCOMBO 9167
#define MCC_CONSOLEWPBEHAVIORCOMBO 9168

#define MCC_CONSOLEWPADD 	9159
#define MCC_CONSOLEWPREPLACE 9160
#define MCC_CONSOLEWPCLEAR 9161
#define MCC_CONSOLEWPCANCEL 9169
#define MCC_ConsoleMapRulerButton 9163
#define MCC_ConsoleMapRulerDir 9164
#define MCC_ConsoleMapRulerDis 9165

//-----------------------------------------------------------------------------
// Main dialog
//-----------------------------------------------------------------------------
class MCCDLG_NAME {
  idd = mcc_playerConsole_IDD;
  movingEnable = 1;
  onLoad = __EVAL("[] execVM '"+MCCPATH+"mcc\dialogs\mcc_playerConsole_init.sqf'");

  controlsBackground[] =
  {
  mcc_ConsolePic,
  mcc_ConsoleBackground,
  MCC_mapBackground,
  MCC_mapConsole,
  MCC_mapContour,
  MCC_ConsoleInfoText,
  MCC_ConsoleWPBckgr
  };


  //---------------------------------------------
  objects[] =
  {
  };

  controls[] =
  {
  mcc_consoleFn,
  mcc_consoleCentre,
  mcc_consoleZoomHold,
  mcc_consoleZoomLight,
  mcc_consoleF1,
  mcc_consoleF2,
  mcc_consoleF3,
  mcc_consoleF4,
  mcc_consoleF5,
  mcc_consoleF6,
  MCC_ConsoleExitButton,
  MCC_ConsoleMapRulerDirLabel,
  MCC_ConsoleMapRulerDisLabel,
  MCC_ConsoleMapRulerDir,
  MCC_ConsoleMapRulerDis,
  MCC_ConsoleMapRulerButton,
  MCC_ConsoleWPCombo,
  MCC_ConsoleWPformationCombo,
  MCC_ConsoleWPspeedCombo,
  MCC_ConsoleWPbehaviorCombo,
  MCC_ConsoleWPAdd,
  MCC_ConsoleWPReplace,
  MCC_ConsoleWPClear,
  MCC_ConsoleWPCancel,
  MCC_ConsoleWPflyCombo,
  MCC_ConsoleWPchuteCombo,
  MCC_ConsoleWPHaloFormText,
  MCC_ConsoleWPHaloForm,
  MCC_ConsoleWPHaloLeadText,
  MCC_ConsoleWPHaloLead,
  MCC_ConsoleWPChainText,
  MCC_ConsoleWPChain,
  MCC_ConsoleInfoDropNow,
  MCC_ConsoleInfoLiveFeed,
  MCC_ConsoleInfoLiveFeedNormal,
  MCC_ConsoleInfoLiveFeedNV,
  MCC_ConsoleInfoLiveFeedTM,
  MCC_ConsoleInfoLiveFeedClose,
  MCC_ConsoleInfoUAVControl,
  RscControlsGroupCAS,
  RscControlsCASFolderOut,
  RscControlsGroupAirdrop,
  RscControlsADFolderOut,
  RscControlsGroupEvac,
  RscControlsEvacFolderOut,
  MCC_ResourcesControlsGroup,
  MCC_ConsoleResFolderOut,
  MCC_ConsoleHelpRound,
  MCC_ConsoleHelpLabel,
  MCC_ConsoleHelp,
  MCCMK_ccHelpPanel
  };

 //========================================= Background========================================
	class mcc_ConsolePic: MCC_RscPicture	{idc = -1;text = __EVAL(MCCPATH +"data\mk_cc_ca.paa");
		x = -0.0446875 * safezoneW + safezoneX;
		y = 0.0939094 * safezoneH + safezoneY;
		w = 1.00406 * safezoneW;
		h = 0.840187 * safezoneH;
	};
	class mcc_ConsoleBackground: MCC_RscText
	{
			colorText[] = {0.11,0.12,0.13,0.96};
			style = 48;
		idc = -1;
		text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
		colorBackground[] = {0,0,0,0};
		x = 0.204688 * safezoneW + safezoneX;
		y = 0.2025 * safezoneH + safezoneY;
		w = 0.590625 * safezoneW;
		h = 0.595 * safezoneH;
	};

//============================================Buttons==========================================
class mcc_consoleF1: MCC_RscButtonConsoleKey
{
	idc = -1;
	x = 0.310937 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\console\conoleSwitchMenu.sqf'");
	tooltip = "Main Menu";
};
class mcc_consoleF2: MCC_RscButtonConsoleKey
{
	idc = 9196;
	x = 0.339583 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	onButtonClick = "[2] spawn MCC_fnc_consoleFKey";
	tooltip = "UAV Control";
};
class mcc_consoleF3: MCC_RscButtonConsoleKey
{
	idc = 9197;
	x = 0.368229 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	onButtonClick = "[3] spawn MCC_fnc_consoleFKey";
	tooltip = "AC-130 Control";
};
class mcc_consoleF4: MCC_RscButtonConsoleKey
{
	idc = -1;
	x = 0.396875 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	tooltip = "Forward Observer Artillery";
	onButtonClick = __EVAL("[0,0,0,[1]] execVM '"+MCCPATH+"mcc\general_scripts\console\conoleOpenMenu.sqf'");
};
class mcc_consoleF5: MCC_RscButtonConsoleKey
{
	idc = -1;
	x = 0.425521 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	tooltip = "RTS interface";
	onButtonClick ="while {dialog} do {closeDialog 0}; createDialog 'MCC_LOGISTICS_BASE_BUILD'";
};
class mcc_consoleF6: MCC_RscButtonConsoleKey
{
	idc = -1;
	x = 0.454167 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	tooltip = "Fleet Management";
	onButtonClick ="while {dialog} do {closeDialog 0}; [0,0,[2,1] select (((missionNamespace getVariable ['MCC_server',objNull]) getVariable [format ['CP_commander%1',playerSide],'']) == getPlayerUID player)] spawn MCC_fnc_LHDspawnMenuInit";
};
class mcc_consoleFn: MCC_RscButtonConsoleKey
{
	idc = 9133;
	x = 0.529635 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	tooltip = "Map Layers";
	onButtonClick = "['toggle', 'cc'] call MCC_fnc_consoleMapLayers";
};
class mcc_consoleCentre: MCC_RscButtonConsoleKey
{
	idc = -1;
	x = 0.558281 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	tooltip = "Centre map";
	onButtonClick = "['centre'] call MCCMK_fnc_ccMapView";
};
class mcc_consoleZoomHold: MCC_RscButtonConsoleKey
{
	idc = -1;
	x = 0.586927 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	tooltip = "Zoom hold - light on: the map keeps your zoom and position, and opens where you left it. Light off: the map follows the evac vehicle you send.";
	onButtonClick = "['toggle'] call MCCMK_fnc_ccMapView";
};
class mcc_consoleZoomLight: MCC_RscPicture
{
	idc = 9236;
	text = "\mcc_sandbox_mod\data\mk_cc_led_ca.paa";
	x = 0.63177 * safezoneW + safezoneX;
	y = 0.83808 * safezoneH + safezoneY;
	w = 0.0102 * safezoneW;
	h = 0.0187 * safezoneH;
	onLoad = "(_this select 0) ctrlShow (profileNamespace getVariable ['MCCMK_ccZoomHold', true])";
};
 //===========================================Map==============================================
	class MCC_mapBackground : MCC_RscPicture {
		idc = MCC_MAPBACKGROUND;
		x = 0.204688 * safezoneW + safezoneX;
		y = 0.2025 * safezoneH + safezoneY;
		w = 0.590625 * safezoneW;
		h = 0.56 * safezoneH;
		text = "#(argb,512,512,1)r2t(rendertarget12,1.0);";
	};
	class MCC_mapConsole : MCC_RscMapControl {
		idc = MCC_MINIMAP;
		moving = true;
		x = 0.204688 * safezoneW + safezoneX;
		y = 0.2025 * safezoneH + safezoneY;
		w = 0.590625 * safezoneW;
		h = 0.56 * safezoneH;
		onMouseButtonDown = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseDown.sqf'");
		onMouseButtonUp = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseUp.sqf'");
		onMouseButtonDblClick = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseDblClick.sqf'");
		onMouseMoving = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseMoving.sqf'");
	};
	class MCC_mapContour : MCC_mapConsole
	{
		idc = 9130;
		maxSatelliteAlpha = 0;
		colorOutside[] = {0.718,0.794,0.900,1};
		colorBackground[] = {0.969,0.957,0.949,1};
	};

 //========================================= Controls========================================
 	class RscControlsGroupCAS: MCC_RscControlsGroupNoScrollbars
	{
		idc = 2010;
		x = 0.205 * safezoneW + safezoneX;
		y = 0.2435 * safezoneH + safezoneY;
		w = 0 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class MCC_ConsoleCASBkcg: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			style = 48;
				idc = -1;
				text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.257813 * safezoneW;
				h = 0.154 * safezoneH;
			};

			class MCC_ConsoleCASAvailableText: MCC_RscText
			{
				idc = 9330;	//(MK) the selected Air Patrol's time and cost (MCCMK_fnc_apConsoleInfo)

				text = "CAS Available";
				x = 0.00515602 * safezoneW;
				y = 0.011 * safezoneH;
				w = 0.113437 * safezoneW;
				h = 0.033 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			};
			class MCC_ConsoleCASAvailableTextBox: MCC_RscListbox
			{
				idc = MCC_ConsoleCASAvailableTextBox_IDD;
				onLBSelChanged = "['sel'] call MCCMK_fnc_apConsoleInfo";	//(MK) an Air Patrol's time, cost and loadout
				onMouseEnter = "ctrlSetFocus (_this select 0)";	//(MK) prices on hover: Arma shows a list's tooltips only once it has focus
				onMouseMoving = "if (_this select 3) then {ctrlSetFocus (_this select 0)}";

				x = 0.00515602 * safezoneW;
				y = 0.055 * safezoneH;
				w = 0.226875 * safezoneW;
				h = 0.086 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleCASFrame: MCC_RscFrame
			{
				idc = -1;
				x = 0.00515602 * safezoneW;
				y = 0.055 * safezoneH;
				w = 0.226875 * safezoneW;
				h = 0.088 * safezoneH;
			};
			//(MK) An Air Patrol's loadout: Mixed / Air / Ground, cycled by clicking (only what the aircraft can carry)
			class MCCMK_ConsoleAPLoadout: MCCBTN_S
			{
				idc = 9331;
				text = "Mixed";
				onLoad = "(_this select 0) ctrlShow false";
				onButtonClick = "['cycle'] call MCCMK_fnc_apConsoleInfo";
				x = 0.127000 * safezoneW;
				y = 0.016500 * safezoneH;
				w = 0.050000 * safezoneW;
				h = 0.022000 * safezoneH;
			};
			class MCC_ConsoleCallCASButton: MCCBTN_S
			{
				idc = -1;
				onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\console\console_request.sqf'");

				text = "Call CAS";
				x = 0.182000 * safezoneW;
				y = 0.016500 * safezoneH;
				w = 0.050000 * safezoneW;
				h = 0.022000 * safezoneH;
				tooltip = "Call selected CAS - Click and drag on the mini-map to set the\nCAS approach";
			};

			class MCC_ConsoleCASFolderIn: MCC_RscButtonMenu
			{
				idc = 1010;
				x = 0.237813 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
				text = "<<";
			};
		};
	};

	class RscControlsCASFolderOut: MCC_RscControlsGroupNoScrollbars
	{
		idc = 1011;
		x = 0.205 * safezoneW + safezoneX;
		y = 0.2435 * safezoneH + safezoneY;
		w = 0.02 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class MCC_ConsoleCASFolderOut: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
				idc = -1;
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
			};

			class MCC_ConsoleCASFolderOutPic: MCC_RscPicture
			{
				idc = -1;
				text =  __EVAL(MCCPATH +"mcc\interaction\data\cas_ca.paa");
				x = 0 * safezoneW;
				y = 0.06 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.02 * safezoneH;
			};
		};
	};

	class RscControlsGroupAirdrop: MCC_RscControlsGroupNoScrollbars
	{
		idc = 2020;
		x = 0.205 * safezoneW + safezoneX;
		y = 0.4055 * safezoneH + safezoneY;
		w = 0 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class MCC_ConsoleADBkcg: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			style = 48;
				idc = -1;
				text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.257813 * safezoneW;
				h = 0.154 * safezoneH;
			};

			class MCC_ConsoleAirdropAvailableText: MCC_RscText
			{
				idc = -1;

				text = "Airdrop Available";
				x = 0.00515602 * safezoneW;
				y = 0.011 * safezoneH;
				w = 0.113437 * safezoneW;
				h = 0.033 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			};
			class MCC_ConsoleAirdropAvailableTextBox: MCC_RscListbox
			{
				idc = MCC_ConsoleAirdropAvailableTextBox_IDD;
				onMouseEnter = "ctrlSetFocus (_this select 0)";	//(MK) prices on hover: Arma shows a list's tooltips only once it has focus
				onMouseMoving = "if (_this select 3) then {ctrlSetFocus (_this select 0)}";

				x = 0.00515602 * safezoneW;
				y = 0.055 * safezoneH;
				w = 0.226875 * safezoneW;
				h = 0.086 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleAirdropFrame: MCC_RscFrame
			{
				idc = -1;
				x = 0.00515602 * safezoneW;
				y = 0.055 * safezoneH;
				w = 0.226875 * safezoneW;
				h = 0.088 * safezoneH;
			};
			class MCC_ConsoleAirdropCallButton: MCCBTN_S
			{
				idc = -1;
				onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\console_request.sqf'");

				text = "Call Airdrop";
				x = 0.182000 * safezoneW;
				y = 0.016500 * safezoneH;
				w = 0.050000 * safezoneW;
				h = 0.022000 * safezoneH;
				tooltip = "Call selected airdrop - Click and drag on the mini-map to set\nthe airdrop approach";
			};
			//(MK) Smoke: every airdrop marks its landing with green smoke (ticked) or none (unticked) - remembered per player
			class MCC_ConsoleAirdropSmokeText: MCC_RscText
			{
				idc = 9231;
				text = "Smoke";
				style = 1;
				x = 0.138000 * safezoneW;
				y = 0.016500 * safezoneH;
				w = 0.031000 * safezoneW;
				h = 0.022000 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				tooltip = "Ticked: every airdrop (crates, vehicles, Taru pods) is marked\nwith green smoke where it lands";
			};
			class MCC_ConsoleAirdropSmoke: MCC_RscCheckBox
			{
				idc = 9230;
				x = 0.171000 * safezoneW;
				y = 0.020000 * safezoneH;
				w = 0.008500 * safezoneW;
				h = 0.015000 * safezoneH;
				tooltip = "Ticked: every airdrop (crates, vehicles, Taru pods) is marked\nwith green smoke where it lands";
				onCheckedChanged = "profileNamespace setVariable ['MCCMK_dropSmoke', (_this select 1) == 1]; MCCMK_dropSmoke = (_this select 1) == 1; publicVariable 'MCCMK_dropSmoke';";
			};

			class MCC_ConsoleADFolderIn: MCC_RscButtonMenu
			{
				idc = 1020;
				x = 0.237813 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
				text = "<<";
			};
		};
	};

	class RscControlsADFolderOut: MCC_RscControlsGroupNoScrollbars
	{
		idc = 1021;
		x = 0.205 * safezoneW + safezoneX;
		y = 0.4055 * safezoneH + safezoneY;
		w = 0.02 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class MCC_ConsoleADFolderOut: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
				idc = -1;
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
			};

			class MCC_ConsoleADSFolderOutPic: MCC_RscPicture
			{
				idc = -1;
				text =  __EVAL(MCCPATH +"mcc\interaction\data\supplydrop_ca.paa");
				x = 0 * safezoneW;
				y = 0.06 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.02 * safezoneH;
			};
		};
	};

	class RscControlsGroupEvac: MCC_RscControlsGroupNoScrollbars
	{
		idc = 2030;
		x = 0.205 * safezoneW + safezoneX;
		y = 0.5015 * safezoneH + safezoneY;	//(MK) two rows taller, upwards (name, ground control and smoke at the bottom): 0.5675 before
		w = 0 * safezoneW;
		h = 0.220 * safezoneH;
		class controls
		{
			class MCC_ConsoleEvacBkcg: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			style = 48;
				idc = -1;
				text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.257813 * safezoneW;
				h = 0.220 * safezoneH;
			};

			class MCC_ConsoleEvacText: MCC_RscText
			{
				idc = -1;

				text = "Evac Management";
				x = 0.004635 * safezoneW;
				y = 0.008222 * safezoneH;
				w = 0.165 * safezoneW;
				h = 0.033 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			};
			class MCC_ConsoleEvacFuelText: MCC_RscText
			{
				idc = 94814;
				style = 2;
				text = "";
				x = 0.06651 * safezoneW;
				y = 0.008222 * safezoneH;
				w = 0.0907 * safezoneW;
				h = 0.033 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				font = "RobotoCondensed";
			};
			class MCCMK_ConsoleEvacLock: MCC_RscCheckbox
			{
				idc = 94815;
				tooltip = "Ticked: the Evac tab stays open - after Evac 1WP / Evac 3WP and the map click,\nand when the Commander console is opened again";
				x = 0.174800 * safezoneW;
				y = 0.015722 * safezoneH;
				w = 0.010500 * safezoneW;
				h = 0.018000 * safezoneH;
				onCheckedChanged = "profileNamespace setVariable ['MCCMK_ccEvacLock', (_this select 1) == 1]";
			};
			class MCCMK_ConsoleEvacLockText: MCC_RscText
			{
				idc = -1;
				text = "Lock tab";
				x = 0.186000 * safezoneW;
				y = 0.008222 * safezoneH;
				w = 0.050000 * safezoneW;
				h = 0.033 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleEvacTypeText: MCC_RscText
			{
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				idc = -1;

				text = "Evac";
				x = 0.004635 * safezoneW;
				y = 0.052222 * safezoneH;
				w = 0.0567187 * safezoneW;
				h = 0.022 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				font = "RobotoCondensed";
			};
			class MCC_ConsoleEvacType: MCC_RscCombo
			{
				idc = MCC_ConsoleEvacTypeText_IDD;
				onLBSelChanged = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\evac_focus.sqf'");

				x = 0.06651 * safezoneW;
				y = 0.052222 * safezoneH;
				w = 0.103125 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleEvacFlyHightText: MCC_RscText
			{
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				idc = -1;

				text = "Flight Height";
				x = 0.004635 * safezoneW;
				y = 0.118222 * safezoneH;
				w = 0.0567187 * safezoneW;
				h = 0.022 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				font = "RobotoCondensed";
			};
			class MCC_ConsoleEvacFlyHightComboBox: MCC_RscCombo
			{
				idc = MCC_ConsoleEvacFlyHightComboBox_IDD;

				x = 0.06651 * safezoneW;
				y = 0.118222 * safezoneH;
				w = 0.103125 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleEvacApproachText: MCC_RscText
			{
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			colorText[] = {0.62,0.65,0.68,1};
				idc = -1;

				text = "Insertion";
				x = 0.004635 * safezoneW;
				y = 0.085222 * safezoneH;
				w = 0.0567187 * safezoneW;
				h = 0.022 * safezoneH;
				colorBackground[] = {1,1,1,0};
				font = "RobotoCondensed";
			};
			class MCC_ConsoleEvacApproachComboBox: MCC_RscCombo
			{
				idc = MCC_ConsoleEvacApproachComboBox_IDD;
				onLBSelChanged = "[_this select 0, _this select 1, 'cc'] call MCC_fnc_evacInsertionChanged";

				x = 0.06651 * safezoneW;
				y = 0.085222 * safezoneH;
				w = 0.103125 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleEvacChuteCombo: MCC_RscCombo
			{
				idc = 9195;
				tooltip = "Paradrop insertion only - Auto: players' chutes open by\nthemselves. Manual: players open their own chute (AI open\ntheirs on exit).";
				onLoad = "params ['_c']; _c lbAdd 'Chute: Auto'; _c lbAdd 'Chute: Manual'; _c lbSetCurSel ((profileNamespace getVariable ['MCC_ccEvacChute', 0]) min 1)";
				onLBSelChanged = "profileNamespace setVariable ['MCC_ccEvacChute', _this select 1]";
				x = 0.174800 * safezoneW;
				y = 0.085222 * safezoneH;
				w = 0.060000 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleCallEvacButton: MCCBTN_S
			{
				idc = -1;
				onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\evacwp.sqf'");

				text = "Evac 1WP";
				x = 0.174800 * safezoneW;
				y = 0.052222 * safezoneH;
				w = 0.060000 * safezoneW;
				h = 0.022000 * safezoneH;
				tooltip = "Send the selected EVAC - click its destination on the mini-map";
			};
			class MCC_ConsoleCallEvac3WPButton: MCCBTN_S
			{
				idc = -1;
				onButtonClick = __EVAL("nul=[1] execVM '"+MCCPATH+"mcc\general_scripts\console\evacwp.sqf'");

				text = "Evac 3WP";
				x = 0.174800 * safezoneW;
				y = 0.118222 * safezoneH;	//(MK) level with Flight Height
				w = 0.060000 * safezoneW;
				h = 0.022000 * safezoneH;
				tooltip = "Send the selected EVAC - click 3 waypoints on the mini-map";
			};

			//(MK) the selected evac's name (Rename), ground control and the sling load smoke (MCCMK_fnc_evacGround)
			class MCCMK_ConsoleEvacNameText: MCC_RscText
			{
				idc = -1;
				text = "Name";
				x = 0.004635 * safezoneW;
				y = 0.151222 * safezoneH;
				w = 0.0567187 * safezoneW;
				h = 0.022 * safezoneH;
				colorText[] = {0.62,0.65,0.68,1};
				colorBackground[] = {1,1,1,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				font = "RobotoCondensed";
			};
			class MCCMK_ConsoleEvacName: MCC_RscText
			{
				idc = 94894;
				type = 2;
				style = 0;
				text = "";
				tooltip = "The selected evac's name - change it and press Rename";
				x = 0.06651 * safezoneW;
				y = 0.151222 * safezoneH;
				w = 0.103125 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCCMK_ConsoleEvacRename: MCCBTN_S
			{
				idc = -1;
				text = "Rename";
				tooltip = "Rename the selected evac to the name in the box";
				x = 0.174800 * safezoneW;
				y = 0.151222 * safezoneH;
				w = 0.060000 * safezoneW;
				h = 0.022000 * safezoneH;
				onButtonClick = "['rename', 'cc'] call MCCMK_fnc_evacGround";
			};
			class MCCMK_ConsoleEvacGroundText: MCCMK_ConsoleEvacNameText
			{
				text = "Ground Control";
				y = 0.184222 * safezoneH;
			};
			class MCCMK_ConsoleEvacGround: MCC_RscCheckbox
			{
				idc = 94895;
				tooltip = "Ground control for the selected evac: its orders in the scroll menu (or ACE menu) of players out of\nthe vehicle, from anywhere. Unticked: taken away; it carries on with its order.";
				x = 0.06651 * safezoneW;
				y = 0.188222 * safezoneH;
				w = 0.010500 * safezoneW;
				h = 0.018000 * safezoneH;
				onCheckedChanged = "['tick', 'cc', (_this select 1) == 1] call MCCMK_fnc_evacGround";
			};
			class MCCMK_ConsoleEvacSmokeText: MCCMK_ConsoleEvacNameText
			{
				text = "Smoke";
				x = 0.135 * safezoneW;
				y = 0.184222 * safezoneH;
				w = 0.023 * safezoneW;
			};
			class MCCMK_ConsoleEvacLights: MCC_RscCombo
			{
				idc = 94901;
				tooltip = "Headlights of the selected evac car or boat (not helicopters):\nDefault: left to Arma - the driver decides.\nParked: off once parked for the time in Addon Options, MCCMK General.\nDRL: on in daylight while it drives relaxed, off when parked.";
				onLoad = "['lightsCombo', _this select 0] call MCCMK_fnc_evacGround";
				onLBSelChanged = "['lightsSet', _this select 0, _this select 1, 'cc'] call MCCMK_fnc_evacGround";
				x = 0.082 * safezoneW;
				y = 0.184222 * safezoneH;
				w = 0.05 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCCMK_ConsoleEvacSmoke: MCCMK_ConsoleEvacGround
			{
				idc = 94897;
				tooltip = "Sling loads: smoke marks the load when it is set down - on the load once it is down, or at the\ndrop point as the vehicle comes in when a player is aboard. The same setting as the Smoke tick\nin the sling load vehicle list and the scroll / ACE menus.";
				x = 0.1585 * safezoneW;
				onCheckedChanged = "profileNamespace setVariable ['MCCMK_slingSmoke', (_this select 1) == 1]";
			};
			class MCCMK_ConsoleEvacSmokeCol: MCC_RscCombo
			{
				idc = 94898;
				tooltip = "The sling load smoke's colour";
				onLoad = "['smokeCombo', _this select 0] call MCCMK_fnc_evacGround";
				onLBSelChanged = "['smokeSet', _this select 0, _this select 1] call MCCMK_fnc_evacGround";
				x = 0.174800 * safezoneW;
				y = 0.184222 * safezoneH;
				w = 0.060000 * safezoneW;
				h = 0.022 * safezoneH;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			};
			class MCC_ConsoleEvacFolderIn: MCC_RscButtonMenu
			{
				idc = 1030;
				x = 0.237813 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.220 * safezoneH;
				text = "<<";
			};
		};
	};

	class RscControlsEvacFolderOut: MCC_RscControlsGroupNoScrollbars
	{
		idc = 1031;
		x = 0.205 * safezoneW + safezoneX;
		y = 0.5675 * safezoneH + safezoneY;
		w = 0.02 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class MCC_ConsoleEvacFolderOut: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
				idc = -1;
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
			};

			class MCC_ConsoleEvacFolderOutPic: MCC_RscPicture
			{
				idc = -1;
				text =  __EVAL(MCCPATH +"mcc\interaction\data\transport_ca.paa");
				x = 0 * safezoneW;
				y = 0.06 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.02 * safezoneH;
			};
		};
	};

	class MCC_ResourcesControlsGroup: MCC_RscControlsGroupNoScrollbars
	{
		idc = 80;

		x = 0.5375 * safezoneW + safezoneX;
		y = 0.2435 * safezoneH + safezoneY;
		w = 0.257813 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class background: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			style = 48;
				idc = -1;
				text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.257813 * safezoneW;
				h = 0.154 * safezoneH;
			};
			class MCC_ResourcesTitle: MCC_RscText
			{
				idc = -1;
				text = "Resources";
				colorBackground[] = {1,1,1,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
				x = 0.026 * safezoneW;
				y = 0.008222 * safezoneH;
				w = 0.12 * safezoneW;
				h = 0.033 * safezoneH;
			};
			class MCC_Ammo: MCC_RscPicture
			{
				idc = 91;
				tooltip = "Ammo";
				text = __EVAL(MCCPATH +"data\IconAmmo.paa");
				colorText[] = { 0.9, 0, 0, 1 };
				x = 0.041266 * safezoneW;
				y = 0.047 * safezoneH;
				w = 0.0154689 * safezoneW;
				h = 0.033 * safezoneH;
			};
			class MCC_AmmoText: MCC_RscText
			{
				idc = 81;
				style = 2;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				x = 0.026000 * safezoneW;
				y = 0.084 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCCMK_AmmoLabel: MCC_RscText
			{
				idc = -1;
				style = 2;
				colorText[] = {0.62,0.65,0.68,1};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
				text = "Ammo";
				x = 0.026000 * safezoneW;
				y = 0.108 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCC_Repair: MCC_RscPicture
			{
				idc = 92;
				tooltip = "Supplies";
				text = __EVAL(MCCPATH +"data\IconRepair.paa");
				colorText[] = { 0, 0.5, 0.9, 1 };
				x = 0.087266 * safezoneW;
				y = 0.047 * safezoneH;
				w = 0.0154689 * safezoneW;
				h = 0.033 * safezoneH;
			};
			class MCC_RepairText: MCC_RscText
			{
				idc = 82;
				style = 2;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				x = 0.072000 * safezoneW;
				y = 0.084 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCCMK_RepairLabel: MCC_RscText
			{
				idc = -1;
				style = 2;
				colorText[] = {0.62,0.65,0.68,1};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
				text = "Supplies";
				x = 0.072000 * safezoneW;
				y = 0.108 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCC_Fuel: MCC_RscPicture
			{
				idc = 93;
				tooltip = "Fuel";
				text = __EVAL(MCCPATH +"data\IconFuel.paa");
				colorText[] = { 0, 0.9, 0.5, 1 };
				x = 0.133266 * safezoneW;
				y = 0.047 * safezoneH;
				w = 0.0154689 * safezoneW;
				h = 0.033 * safezoneH;
			};
			class MCC_FuelText: MCC_RscText
			{
				idc = 83;
				style = 2;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				x = 0.118000 * safezoneW;
				y = 0.084 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCCMK_FuelLabel: MCC_RscText
			{
				idc = -1;
				style = 2;
				colorText[] = {0.62,0.65,0.68,1};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
				text = "Fuel";
				x = 0.118000 * safezoneW;
				y = 0.108 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCC_FoodPic: MCC_RscPicture
			{
				idc = 94;
				tooltip = "Food";
				text = __EVAL(MCCPATH +"data\IconFood.paa");
				colorText[] = { 0.77, 0.51, 0.08, 1 };
				x = 0.179266 * safezoneW;
				y = 0.047 * safezoneH;
				w = 0.0154689 * safezoneW;
				h = 0.033 * safezoneH;
			};
			class MCC_FoodText: MCC_RscText
			{
				idc = 84;
				style = 2;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				x = 0.164000 * safezoneW;
				y = 0.084 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCCMK_FoodLabel: MCC_RscText
			{
				idc = -1;
				style = 2;
				colorText[] = {0.62,0.65,0.68,1};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
				text = "Food";
				x = 0.164000 * safezoneW;
				y = 0.108 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCC_MedPic: MCC_RscPicture
			{
				idc = 95;
				tooltip = "Meds";
				text = __EVAL(MCCPATH +"data\IconMed.paa");
				colorText[] = { 0, 0.9, 0.9, 1 };
				x = 0.225266 * safezoneW;
				y = 0.047 * safezoneH;
				w = 0.0154689 * safezoneW;
				h = 0.033 * safezoneH;
			};
			class MCC_MedText: MCC_RscText
			{
				idc = 85;
				style = 2;
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				x = 0.210000 * safezoneW;
				y = 0.084 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCCMK_MedLabel: MCC_RscText
			{
				idc = -1;
				style = 2;
				colorText[] = {0.62,0.65,0.68,1};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
				text = "Medical";
				x = 0.210000 * safezoneW;
				y = 0.108 * safezoneH;
				w = 0.046 * safezoneW;
				h = 0.022 * safezoneH;
			};
			class MCC_ConsoleResFolderIn: MCC_RscButtonMenu
			{
				idc = 94822;
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
				text = ">>";
			};
		};
	};

	class MCC_ConsoleWPBckgr: MCC_RscStructuredText
		{
			idc = MCC_CONSOLEWPBCKGR;
			x = 0.1 * safezoneW + safezoneX;
			y = 0.1 * safezoneH + safezoneY;
			w = 0.1 * safezoneW;
			h = 0.1 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.5)";
			colorBackground[] = {0.11,0.12,0.13,0.96};
		};
	class MCC_ConsoleWPCombo: MCC_RscCombo
	{
		idc = MCC_CONSOLEWPCOMBO;
		onLBSelChanged = "[ctrlParent (_this select 0)] call MCC_fnc_consoleWpFormationFill";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.105 * safezoneW;
		h = 0.0280062 * safezoneH;
	};
	class MCC_ConsoleWPformationCombo: MCC_RscCombo
	{
		idc = MCC_CONSOLEWPFORMATIONCOMBO;
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.105 * safezoneW;
		h = 0.0280062 * safezoneH;
	};
	class MCC_ConsoleWPspeedCombo: MCC_RscCombo
	{
		idc = MCC_CONSOLEWPSPEEDCOMBO;
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.105 * safezoneW;
		h = 0.0280062 * safezoneH;
	};
	class MCC_ConsoleWPbehaviorCombo: MCC_RscCombo
	{
		idc = MCC_CONSOLEWPBEHAVIORCOMBO;
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.105 * safezoneW;
		h = 0.0280062 * safezoneH;
	};
	class MCC_ConsoleWPflyCombo: MCC_RscCombo
	{
		idc = 9219;
		onLoad = "(_this select 0) ctrlShow false";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.105 * safezoneW;
		h = 0.0280062 * safezoneH;
	};
	class MCC_ConsoleWPchuteCombo: MCC_RscCombo
	{
		idc = 9232;
		onLoad = "(_this select 0) ctrlShow false";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.105 * safezoneW;
		h = 0.0280062 * safezoneH;
	};
	class MCC_ConsoleWPHaloFormText: MCC_RscText
	{
		idc = 9207;
		style = 1;
		text = "Formation";
		tooltip = "HALO formation: ticked - jump in formation; unticked -\neveryone falls on his own";
		onLoad = "(_this select 0) ctrlShow false";
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		x = 0; y = 0; w = 0; h = 0;
	};
	class MCC_ConsoleWPHaloForm: MCC_RscCheckBox
	{
		idc = 9208;
		tooltip = "HALO formation: ticked - jump in formation; unticked -\neveryone falls on his own";
		onLoad = "(_this select 0) ctrlShow false";
		onCheckedChanged = "profileNamespace setVariable ['MCC_ccHaloForm', (_this select 1) == 1]";
		x = 0; y = 0; w = 0; h = 0;
	};
	class MCC_ConsoleWPHaloLeadText: MCC_RscText
	{
		idc = 9209;
		style = 1;
		text = "Lead first";
		tooltip = "Ticked: the squad leader always jumps first. Unticked: a\nplayer leading the squad takes a random place in the stick";
		onLoad = "(_this select 0) ctrlShow false";
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		x = 0; y = 0; w = 0; h = 0;
	};
	class MCC_ConsoleWPHaloLead: MCC_RscCheckBox
	{
		idc = 9210;
		tooltip = "Ticked: the squad leader always jumps first. Unticked: a\nplayer leading the squad takes a random place in the stick";
		onLoad = "(_this select 0) ctrlShow false";
		onCheckedChanged = "profileNamespace setVariable ['MCC_ccHaloLead', (_this select 1) == 1]";
		x = 0; y = 0; w = 0; h = 0;
	};
	class MCC_ConsoleWPChainText: MCC_RscText
	{
		idc = 9233;
		style = 1;
		text = "Chain";
		tooltip = "Place more Move waypoints with left-clicks. Right-click to\nfinish, or double-click to add a final waypoint. AI squads\nonly - your own squad keeps one waypoint.";
		onLoad = "(_this select 0) ctrlShow false";
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		x = 0; y = 0; w = 0; h = 0;
	};
	class MCC_ConsoleWPChain: MCC_RscCheckBox
	{
		idc = 9234;
		tooltip = "Place more Move waypoints with left-clicks. Right-click to\nfinish, or double-click to add a final waypoint. AI squads\nonly - your own squad keeps one waypoint.";
		onLoad = "(_this select 0) ctrlShow false";
		onCheckedChanged = "profileNamespace setVariable ['MCCMK_ccWpChainOn', (_this select 1) == 1]";
		x = 0; y = 0; w = 0; h = 0;
	};
	class MCC_ConsoleWPAdd: MCCBTN_S {
		idc = MCC_CONSOLEWPADD;
		text = "ADD";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.1 * safezoneW;
		h = 0.1 * safezoneH;
		tooltip = "Add a waypoint to all selected groups";
		onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\manageWP.sqf'");
	};
	class MCC_ConsoleWPReplace: MCCBTN_S {
		idc = MCC_CONSOLEWPREPLACE;
		text = "Replace";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.1 * safezoneW;
		h = 0.1 * safezoneH;
		tooltip = "Remove all waypoints from any selected groups and add a new\nwaypoint";
		onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\console\manageWP.sqf'");
	};
	class MCC_ConsoleWPClear: MCCBTN_S {
		idc = MCC_CONSOLEWPCLEAR;
		text = "Clear";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.1 * safezoneW;
		h = 0.1 * safezoneH;
		tooltip = "Remove all waypoints from any selected groups";
		onButtonClick = __EVAL("[2] execVM '"+MCCPATH+"mcc\general_scripts\console\manageWP.sqf'");
	};
	class MCC_ConsoleWPCancel: MCCBTN_S {
		idc = MCC_CONSOLEWPCANCEL;
		text = "Cancel";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.1 * safezoneW;
		h = 0.1 * safezoneH;
		tooltip = "Close the waypoint panel - the selected unit and its camera\nfeed stay";
		onButtonClick = __EVAL("[3] execVM '"+MCCPATH+"mcc\general_scripts\console\manageWP.sqf'");
	};
	class MCC_ConsoleInfoText: MCC_RscStructuredText
		{
			idc = MCC_CONSOLEINFOTEXT;
			x = 0.1 * safezoneW + safezoneX;
			y = 0.1 * safezoneH + safezoneY;
			w = 0.1 * safezoneW;
			h = 0.1 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.5)";
			colorBackground[] = {0.11,0.12,0.13,0.96};
		};
	class MCC_ConsoleInfoLiveFeed: MCCBTN_S {
		idc = MCC_CONSOLEINFOLIVEFEED;
		text = "Live Feed";
		x = 0.217813 * safezoneW + safezoneX;
		y = 0.668037 * safezoneH + safezoneY;
		w = 0.045 * safezoneW;
		h = 0.0219914 * safezoneH;
		onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\liveFeed.sqf'");
	};

	class MCC_ConsoleInfoUAVControl: MCCBTN_R {
		idc = MCC_CONSOLEINFOUAVCONTROL;
		text = "Take Control";
		x = 0.1 * safezoneW + safezoneX;
		y = 0.1 * safezoneH + safezoneY;
		w = 0.1 * safezoneW;
		h = 0.1 * safezoneH;
		onButtonClick =  __EVAL("[2] execVM '"+MCCPATH+"mcc\general_scripts\console\consoleTakeControl.sqf'");
	};

	class MCC_ConsoleInfoDropNow: MCCBTN_S {
		idc = 9235;
		text = "Drop now";
		onLoad = "(_this select 0) ctrlShow false";
		onButtonClick = "[missionNamespace getVariable ['MCCMK_ccDropGrp', grpNull], player] remoteExec ['MCCMK_fnc_dropNow', 2]; (_this select 0) ctrlShow false";
		x = 0; y = 0; w = 0; h = 0;
	};

	class MCC_ConsoleMakeHQButton: MCCBTN_S {
		idc = -1;
		text = "Make HQ";
		tooltip = "Make one of your F.O.B.s (or a ship) the HQ - click it on the\nmap, then confirm the cost";
		x = 0.35 * safezoneW + safezoneX;
		y = 0.7675 * safezoneH + safezoneY;
		w = 0.045 * safezoneW;
		h = 0.0219914 * safezoneH;
		onButtonClick = "['start', false] call MCCMK_fnc_makeHQPick";
	};
	class MCC_ConsoleMapRulerButton: MCCBTN_S {
		idc = MCC_ConsoleMapRulerButton;
		text = "Ruler";
		tooltip = "Map ruler - click, then drag on the map from one point to another to measure direction and distance.\nThe line stays, with a red cross on the end: drag the cross to move it.\nClick Ruler again to clear it and draw a new one.";
		x = 0.517188 * safezoneW + safezoneX;
		y = 0.7698 * safezoneH + safezoneY;
		w = 0.045 * safezoneW;
		h = 0.022 * safezoneH;
		onButtonClick =  "['button'] call MCCMK_fnc_mapMarks";
	};

	class MCC_ConsoleMapRulerDirLabel: MCC_RscText {
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			colorText[] = {0.62,0.65,0.68,1};
		idc = -1;
		text = "Direction";
		x = 0.567188 * safezoneW + safezoneX;
		y = 0.7698 * safezoneH + safezoneY;
		w = 0.035 * safezoneW;
		h = 0.022 * safezoneH;
	};
	class MCC_ConsoleMapRulerDisLabel: MCC_ConsoleMapRulerDirLabel {
		text = "Distance";
		x = 0.654188 * safezoneW + safezoneX;
		w = 0.038 * safezoneW;
	};
	class MCC_ConsoleMapRulerDir: MCC_RscText {
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			colorText[] = {1,1,1,1};
		idc = MCC_ConsoleMapRulerDir;
		text = "";
		x = 0.602188 * safezoneW + safezoneX;
		y = 0.7698 * safezoneH + safezoneY;
		w = 0.045 * safezoneW;
		h = 0.022 * safezoneH;
	};
	class MCC_ConsoleMapRulerDis: MCC_ConsoleMapRulerDir {
		idc = MCC_ConsoleMapRulerDis;
		x = 0.692188 * safezoneW + safezoneX;
	};
	class MCC_ConsoleInfoLiveFeedNormal: MCCBTN_R {
		idc = MCC_CONSOLEINFOLIVEFEEDNORMAL;
		text = "Video";
		x = 0.37 * safezoneW + safezoneX;
		y = ((0.213012 * safezoneH + safezoneY) + (0.494807 * safezoneH)) - (0.0015 * safezoneH);
		w = 0.06 * safezoneW;
		h = 0.0329871 * safezoneH;	//standard height: text centred
		onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\liveFeed.sqf'");
	};

	class MCC_ConsoleInfoLiveFeedNV: MCCBTN_R {
		idc = MCC_CONSOLEINFOLIVEFEEDNV;
		text = "N/V";
		x = (0.37 * safezoneW + safezoneX) + (0.065 * safezoneW);
		y = ((0.213012 * safezoneH + safezoneY) + (0.494807 * safezoneH)) - (0.0015 * safezoneH);
		w = 0.06 * safezoneW;
		h = 0.0329871 * safezoneH;	//standard height: text centred
		onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\console\liveFeed.sqf'");
	};
	class MCC_ConsoleInfoLiveFeedTM: MCCBTN_R {
		idc = MCC_CONSOLEINFOLIVEFEEDTM;
		text = "T/I";
		x = (0.37 * safezoneW + safezoneX) + (0.13 * safezoneW);
		y = ((0.213012 * safezoneH + safezoneY) + (0.494807 * safezoneH)) - (0.0015 * safezoneH);
		w = 0.06 * safezoneW;
		h = 0.0329871 * safezoneH;	//standard height: text centred
		onButtonClick = __EVAL("[2] execVM '"+MCCPATH+"mcc\general_scripts\console\liveFeed.sqf'");
	};

	class MCC_ConsoleInfoLiveFeedClose: MCCBTN_R {
		idc = MCC_CONSOLEINFOLIVEFEEDCLOSE;
		text = "Close Feed";
		x = (0.37 * safezoneW + safezoneX) + (0.195 * safezoneW);
		y = ((0.213012 * safezoneH + safezoneY) + (0.494807 * safezoneH)) - (0.0015 * safezoneH);
		w = 0.06 * safezoneW;
		h = 0.0329871 * safezoneH;	//standard height: text centred
		onButtonClick = __EVAL("[3] execVM '"+MCCPATH+"mcc\general_scripts\console\liveFeed.sqf'");
	};

	class MCC_ConsoleResFolderOut: MCC_RscControlsGroupNoScrollbars
	{
		idc = 94821;
		x = 0.775313 * safezoneW + safezoneX;
		y = 0.2435 * safezoneH + safezoneY;
		w = 0.02 * safezoneW;
		h = 0.154 * safezoneH;
		class controls
		{
			class MCC_ConsoleResFolderOutBg: MCC_RscText
			{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
				idc = -1;
				colorBackground[] = {0,0,0,0};
				x = 0 * safezoneW;
				y = 0 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.154 * safezoneH;
			};
			class MCC_ConsoleResFolderOutText: MCC_RscText
			{
				idc = -1;
				style = 2;
				text = "<<";
				colorText[] = {0.88,0.89,0.90,1};
				colorBackground[] = {0,0,0,0};
				sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
				x = 0 * safezoneW;
				y = 0.0605 * safezoneH;
				w = 0.02 * safezoneW;
				h = 0.033 * safezoneH;
			};
		};
	};
	class MCC_ConsoleHelpRound: MCC_RscText
	{
		idc = -1;
		style = 48;
		text = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
		colorText[] = {1,1,1,1};
		x = 0.20775 * safezoneW + safezoneX;
		y = 0.7295 * safezoneH + safezoneY;
		w = 0.0145 * safezoneW;
		h = 0.022 * safezoneH;
	};
	class MCC_ConsoleHelpLabel: MCC_RscText
	{
		idc = -1;
		style = 2;	//(?) centred on the button both ways (structured text is drawn from the top)
		text = "?";
		shadow = 0;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
		x = 0.20775 * safezoneW + safezoneX;
		y = 0.7295 * safezoneH + safezoneY;
		w = 0.0145 * safezoneW;
		h = 0.022 * safezoneH;
	};
	class MCC_ConsoleHelp: MCC_RscStructuredText
	{
		idc = -1;
		text = "";	//(?) is the label under it; this control only shows the help
		colorBackground[] = {0,0,0,0};	//the rounded button under it is MCC_ConsoleHelpRound
		onMouseEnter = "[true, 'cc'] spawn MCCMK_fnc_consoleHelp";
		onMouseExit = "[false, 'cc'] spawn MCCMK_fnc_consoleHelp";

		x = 0.20775 * safezoneW + safezoneX;
		y = 0.7295 * safezoneH + safezoneY;
		w = 0.0145 * safezoneW;
		h = 0.022 * safezoneH;
	};
	//(MK) the help text's own panel: beside the support tabs, its top in line with the first tab's (MCCMK_fnc_consoleHelp) -
	// the (?) used to grow upwards from the map's bottom left, too short for its six tips
	class MCCMK_ccHelpPanel: MCC_RscStructuredText
	{
		idc = 94908;
		text = "";
		colorBackground[] = {0.11,0.12,0.13,0.96};
		onLoad = "(_this select 0) ctrlShow false";
		x = 0.229 * safezoneW + safezoneX;
		y = 0.2435 * safezoneH + safezoneY;
		w = 0.2 * safezoneW;
		h = 0.36 * safezoneH;
	};
	//=================================Buttons=============================================
	class MCC_ConsoleExitButton: MCC_RscButtonConsoleKey {
		idc = -1;
		text = "";
		x = 0.480312 * safezoneW + safezoneX;
		y = 0.822072 * safezoneH + safezoneY;
		w = 0.0328125 * safezoneW;
		h = 0.0420094 * safezoneH;
		colorDisabled[] = {0,0,0,0};
		tooltip = "Close the console";
		onButtonClick = "closedialog 0;";
	};
};
