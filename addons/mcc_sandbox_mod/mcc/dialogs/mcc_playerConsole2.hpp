// By: Shay_gman
// Version: 1.1 (April 2013)

#define mcc_playerConsole2_IDD 5000

#define MCC_CONSOLE_UAVPIP 9106
#define MCC_CONSOLE_UAVMISSILELEFTTEXT 9107
#define MCC_CONSOLE_UAVPIP_BCKG 9108
#define MCC_CONSOLE_UAV_MISSILE_COUNT 9110
#define MCC_CONSOLE_VISION_TEXT 9111
#define MCC_CONSOLE_TIME_TEXT 9112
#define MCC_CONSOLE_ZOOM_TEXT 9113
#define MCC_CONSOLE_UAV_TARGET 9114
#define MCC_CONSOLE_DIR_TEXT 9115
#define MCC_CONSOLE_COMPASS_N 9116
#define MCC_CONSOLE_COMPASS_E 9117
#define MCC_CONSOLE_COMPASS_S 9118
#define MCC_CONSOLE_COMPASS_W 9119

#define MCC_CONSOLEUAVFLIGHTHIGHT 9121
#define MCC_CONSOLEUAVFLIGHTHIGHTTEXT 9122
#define MCC_CONSOLEUAVTAKECONTROL 9123

#define MCC_MINIMAP 9120
#define MCC_CONSOLE_AC_MAP 5022

//-----------------------------------------------------------------------------
// Main dialog
//-----------------------------------------------------------------------------
class MCCDLG_NAME {
  idd = mcc_playerConsole2_IDD;
  movingEnable = 1;
  onLoad = __EVAL("[] execVM '"+MCCPATH+"mcc\dialogs\mcc_playerConsole2_init.sqf'");

  controlsBackground[] =
  {
  mcc_ConsolePic,
  mcc_ConsoleBackground,
  MCC_ConsoleUAVFeedFrame,
  MCC_ConsoleUAVFeed,
  MCC_ConsoleUAVFeedBckg
  };


  //---------------------------------------------
  objects[] =
  {
  };

  controls[] =
  {
  mcc_consoleF1,
  mcc_consoleF2,
  mcc_consoleF3,
  mcc_consoleF4,
  mcc_consoleF5,
  mcc_consoleF6,
  MCC_ConsoleExitButton,
  MCC_ConsoleUAVCamBtn0,
  MCC_ConsoleUAVCamBtn1,
  MCC_ConsoleUAVCamBtn2,
  MCC_ConsoleUAVFlightHight,
  MCC_ConsoleUAVFlightHightText,
  MCC_ConsoleUAVFeedTargetPic,
  MCC_ConsoleUAVFeedFake,
  MCC_ConsoleUAVMissileCount,
  MCC_ConsoleUAVVisionText,
  MCC_ConsoleUAVTimeText,
  MCC_ConsoleUAVZoomText,
  MCC_ConsoleUAVDirText,
  MCC_ConsoleCompassN,
  MCC_ConsoleCompassE,
  MCC_ConsoleCompassS,
  MCC_ConsoleCompassW,
  MCC_mapConsole,
  MCC_mapContour,
  mcc_consoleFn,
  mcc_consoleCentre,
  mcc_consoleZoomHold,
  mcc_consoleZoomLight,
  MCC_ConsoleACMap,
  MCC_ConsoleUAVPilot,
  MCC_ConsoleUAVGunner
  };

 //========================================= Background========================================
	class mcc_ConsolePic: MCC_RscPicture	{idc = -1;text = __EVAL(MCCPATH +"data\mk_cc_ca.paa");
		x = -0.0446875 * safezoneW + safezoneX;
		y = 0.0939094 * safezoneH + safezoneY;
		w = 1.00406 * safezoneW;
		h = 0.840187 * safezoneH;
	};
	class mcc_ConsoleBackground: MCC_RscText	{idc = -1;text = "";colorBackground[] = { 0, 0, 0, 1};x = 0.204688 * safezoneW + safezoneX;y = 0.2025 * safezoneH + safezoneY;w = 0.590625 * safezoneW;h = 0.595 * safezoneH;};
	class MCC_ConsoleEvacFrame: MCC_RscFrame {
		idc = -1;
		x = 0.217813 * safezoneW + safezoneX;
		y = 0.401978 * safezoneH + safezoneY;
		w = 0.229687 * safezoneW;
		h = 0.0700156 * safezoneH;
	};
//============================================Buttons==========================================
class mcc_consoleF1: MCC_RscButtonConsoleKey	//invisible key over the tablet picture, as in the main commander console
{
	idc = -1;
	x = 0.310937 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	text = "F1";
	onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\console\conoleSwitchMenu.sqf'");
	tooltip = "Main Menu";
};
class mcc_consoleF2: MCC_RscButtonConsoleKey	//invisible key over the tablet picture, as in the main commander console
{
	idc = 9196;
	x = 0.339583 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	text = "F2";
	onButtonClick = "[2] spawn MCC_fnc_consoleFKey";
	tooltip = "UAV Control";
};
class mcc_consoleF3: MCC_RscButtonConsoleKey	//invisible key over the tablet picture, as in the main commander console
{
	idc = 9197;
	x = 0.368229 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	text = "F3";
	onButtonClick = "[3] spawn MCC_fnc_consoleFKey";
	tooltip = "AC-130 Control";
};
class mcc_consoleF4: MCC_RscButtonConsoleKey	//invisible key over the tablet picture, as in the main commander console
{
	idc = -1;
	x = 0.396875 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	text = "F4";
	tooltip = "Forward observer artillery's interface";
	onButtonClick = __EVAL("[0,0,0,[1]] execVM '"+MCCPATH+"mcc\general_scripts\console\conoleOpenMenu.sqf'");
};
class mcc_consoleF5: MCC_RscButtonConsoleKey	//invisible key over the tablet picture, as in the main commander console
{
	idc = -1;
	x = 0.425521 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	text = "F5";
	tooltip = "Open RTS interface";
	onButtonClick ="while {dialog} do {closeDialog 0}; createDialog 'MCC_LOGISTICS_BASE_BUILD'";
};
class mcc_consoleF6: MCC_RscButtonConsoleKey	//invisible key over the tablet picture, as in the main commander console
{
	idc = -1;
	x = 0.454167 * safezoneW + safezoneX;
	y = 0.829871 * safezoneH + safezoneY;
	w = 0.0229167 * safezoneW;
	h = 0.0329871 * safezoneH;
	text = "F6";
	tooltip = "Fleet Management";
	onButtonClick ="while {dialog} do {closeDialog 0}; [0,0,[2,1] select (((missionNamespace getVariable ['MCC_server',objNull]) getVariable [format ['CP_commander%1',playerSide],'']) == getPlayerUID player)] spawn MCC_fnc_LHDspawnMenuInit";
};
class MCC_ConsoleExitButton: MCC_RscButtonConsoleKey
{
		idc = -1;
		text = "";
		x = 0.480312 * safezoneW + safezoneX;
		y = 0.822072 * safezoneH + safezoneY;
		w = 0.0328125 * safezoneW;
		h = 0.0420094 * safezoneH;
		colorBackground[] = {0,0,0,0};
		colorFocused[] = {1,1,1,0.2};
		colorShadow[] = { 0, 0, 0, 0};
		colorBorder[] = { 0, 0, 0, 0 };
		colorBackgroundActive[] = {0,0,0,0};
		colorDisabled[] = {0,0,0,0};
		colorBackgroundDisabled[] = {0,0,0,0};
		tooltip = "Close the console";
		onButtonClick = "closedialog 0;";
};
	//=============================UAV========================================================
	class MCC_ConsoleUAVFeed: MCC_RscPicture
	{
		idc = MCC_CONSOLE_UAVPIP;
		text = "";	//set by the script once the camera exists (asked for before a camera is bound to it, the view stays black)
		x = 0.219271 * safezoneW + safezoneX;
		y = 0.225107 * safezoneH + safezoneY;
		w = 0.561458 * safezoneW;
		h = 0.472816 * safezoneH;
	};
	class MCC_ConsoleUAVFeedBckg: MCC_RscText
	{
		idc = MCC_CONSOLE_UAVPIP_BCKG;
		text = "";
		style = MCCST_CENTER;
		x = 0.219271 * safezoneW + safezoneX;
		y = 0.225107 * safezoneH + safezoneY;
		w = 0.561458 * safezoneW;
		h = 0.472816 * safezoneH;

	};
	class MCC_ConsoleUAVFeedTargetPic: MCC_RscPicture
	{
		idc = MCC_CONSOLE_UAV_TARGET;
		text = __EVAL(MCCPATH +"data\consuleTarget2.paa");
		x = 0.219271 * safezoneW + safezoneX;
		y = 0.225107 * safezoneH + safezoneY;
		w = 0.561458 * safezoneW;
		h = 0.472816 * safezoneH;

	};
	class MCC_ConsoleUAVFeedFrame: MCC_RscFrame
	{
		idc = -1;
		x = 0.219271 * safezoneW + safezoneX;
		y = 0.225107 * safezoneH + safezoneY;
		w = 0.561458 * safezoneW;
		h = 0.472816 * safezoneH;
	};
	class MCC_ConsoleUAVFeedFake: MCC_RscListBox {
		//invisible mouse area over the video feed: no background (the themed list colour covered the feed, 95% dark)
		colorBackground[] = {0,0,0,0};
		colorSelectBackground[] = {0,0,0,0};
		colorSelectBackground2[] = {0,0,0,0};
		idc = -1;
		x = 0.219271 * safezoneW + safezoneX;
		y = 0.225107 * safezoneH + safezoneY;
		w = 0.561458 * safezoneW;
		h = 0.472816 * safezoneH;
		onMouseButtonDown = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\UAVmouseDown.sqf'");
		onMouseZChanged = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\UAVmousez.sqf'");
		onMouseMoving = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\UAVmouseMoving.sqf'");
	};
	//rounded buttons, like the MCC console
	class MCC_ConsoleUAVCamBtn0: MCCBTN_R
	{
		idc = 9170;
		text = "Regular";
		onButtonClick = "[controlNull, 0] execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\general_scripts\console\uav_camView.sqf'); [findDisplay 5000, 9170, 0] call MCC_fnc_consoleModeButtons";
		x = 0.2193 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.0426 * safezoneW;
		h = 0.0329871 * safezoneH;
	};
	class MCC_ConsoleUAVCamBtn1: MCCBTN_R
	{
		idc = 9171;
		text = "N/V";
		onButtonClick = "[controlNull, 1] execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\general_scripts\console\uav_camView.sqf'); [findDisplay 5000, 9170, 1] call MCC_fnc_consoleModeButtons";
		x = 0.2639 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.0426 * safezoneW;
		h = 0.0329871 * safezoneH;
	};
	class MCC_ConsoleUAVCamBtn2: MCCBTN_R
	{
		idc = 9172;
		text = "Thermal";
		onButtonClick = "[controlNull, 2] execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\general_scripts\console\uav_camView.sqf'); [findDisplay 5000, 9170, 2] call MCC_fnc_consoleModeButtons";
		x = 0.3085 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.0426 * safezoneW;
		h = 0.0329871 * safezoneH;
	};

	class MCC_ConsoleUAVFlightHight: MCC_RscSlider
	{
		idc = MCC_CONSOLEUAVFLIGHTHIGHT;
		x = 0.391146 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.15 * safezoneW;
		h = 0.0280063 * safezoneH;
		onSliderPosChanged = __EVAL("[0,_this] execVM '"+MCCPATH+"mcc\general_scripts\console\uavControl.sqf'");
	};
	class MCC_ConsoleUAVFlightHightText: MCC_RscText
	{
		idc = MCC_CONSOLEUAVFLIGHTHIGHTTEXT;

		text = "Flight Hight"; //--- ToDo: Localize;
		x = 0.425521 * safezoneW + safezoneX;
		y = 0.741906 * safezoneH + safezoneY;
		w = 0.0916667 * safezoneW;
		h = 0.0219914 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
	};

	/*
	class MCC_ConsoleUAVTakeControl: MCCBTN_R
	{
		idc = MCC_CONSOLEUAVTAKECONTROL;
		onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\console\consoleTakeControl.sqf'");

		text = "Take Control"; //--- ToDo: Localize;
		x = 0.683333 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.07 * safezoneW;
		h = 0.0329871 * safezoneH;
	};
	*/

	class MCC_ConsoleUAVMissileCount: MCC_RscText
	{
		idc = MCC_CONSOLE_UAV_MISSILE_COUNT;
		x = 0.682708 * safezoneW + safezoneX;
		y = 0.65394 * safezoneH + safezoneY;
		w = 0.0859375 * safezoneW;
		h = 0.0329871 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	};

	class MCC_ConsoleUAVVisionText: MCC_RscText
	{
		idc = MCC_CONSOLE_VISION_TEXT;
		x = 0.230729 * safezoneW + safezoneX;
		y = 0.637963 * safezoneH + safezoneY;
		w = 0.103125 * safezoneW;
		h = 0.0439828 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	};
	class MCC_ConsoleUAVTimeText: MCC_RscStructuredText
	{
		idc =MCC_CONSOLE_TIME_TEXT;
		style = MCCST_MULTI;
		x = 0.690 * safezoneW + safezoneX;
		y = 0.236103 * safezoneH + safezoneY;
		w = 0.12 * safezoneW;
		h = 0.239828 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	};
	class MCC_ConsoleUAVZoomText: MCC_RscText
	{
		idc = MCC_CONSOLE_ZOOM_TEXT;

		x = 0.230729 * safezoneW + safezoneX;
		y = 0.236103 * safezoneH + safezoneY;
		w = 0.0916667 * safezoneW;
		h = 0.0439828 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	};

	class MCC_ConsoleUAVDirText: MCC_RscText
	{
		idc = MCC_CONSOLE_DIR_TEXT;

		x = 0.45 * safezoneW + safezoneX;
		y = 0.236103 * safezoneH + safezoneY;
		w = 0.0916667 * safezoneW;
		h = 0.0439828 * safezoneH;
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	};

	class MCC_ConsoleCompassN: MCC_RscText
	{
		idc = MCC_CONSOLE_COMPASS_N;
		text = "N";

		x = 0.5 * safezoneW + safezoneX;
		y = 0.25 * safezoneH + safezoneY;
		w = 0.05 * safezoneW;
		h = 0.05 * safezoneH;
		colorText[] = {1,0,0,0.7};
		sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	};
	class MCC_ConsoleCompassE: MCC_ConsoleCompassN
	{
		idc = MCC_CONSOLE_COMPASS_E;
		colorText[] = {1,1,1,1};
		text = "E";
	};
	class MCC_ConsoleCompassS: MCC_ConsoleCompassE
	{
		idc = MCC_CONSOLE_COMPASS_S;
		text = "S";
	};
	class MCC_ConsoleCompassW: MCC_ConsoleCompassE
	{
		idc = MCC_CONSOLE_COMPASS_W;
		text = "W";
	};
	class MCC_mapConsole : MCC_RscMapControl {
		idc = MCC_MINIMAP;
		moving = true;
		x = 0.788749 * safezoneW + safezoneX;
		y = 0.212936 * safezoneH + safezoneY;
		w = 0.01 * safezoneW;
		h = 0.01 * safezoneH;
	};
	class MCC_mapContour : MCC_mapConsole
	{
		idc = 9130;
		maxSatelliteAlpha = 0;
		colorOutside[] = {0.718,0.794,0.900,1};
		colorBackground[] = {0.969,0.957,0.949,1};
		onLoad = "(_this select 0) ctrlShow false";
	};
	class mcc_consoleFn: MCC_RscButtonConsoleKey
	{
		idc = -1;
		x = 0.529635 * safezoneW + safezoneX;
		y = 0.829871 * safezoneH + safezoneY;
		w = 0.0229167 * safezoneW;
		h = 0.0329871 * safezoneH;
		tooltip = "Map Layers";
		onButtonClick = "['toggle', 'uav'] call MCC_fnc_consoleMapLayers";
	};
	class mcc_consoleCentre: mcc_consoleFn
	{
		x = 0.558281 * safezoneW + safezoneX;
		tooltip = "Centre map";
		onButtonClick = "['centre', 5000] call MCCMK_fnc_ccMapView";
	};
	class mcc_consoleZoomHold: mcc_consoleFn
	{
		x = 0.586927 * safezoneW + safezoneX;
		tooltip = "Zoom hold - light on: the map keeps your zoom and position, and opens where you left it. Light off: the map follows the evac helicopter you send.";
		onButtonClick = "['toggle', 5000] call MCCMK_fnc_ccMapView";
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

	class MCC_ConsoleACMap: MCCBTN_R
	{
		idc = MCC_CONSOLE_AC_MAP;
		x = 0.6 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.07 * safezoneW;
		h = 0.0329871 * safezoneH;
		text = "Open Map";
		onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\console\conoleMap.sqf'");
	};
	class MCC_ConsoleUAVPilot: MCCBTN_R
	{
		idc = 9188;
		text = "Pilot";
		x = 0.675 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.05 * safezoneW;
		h = 0.0329871 * safezoneH;
		onButtonClick = "['pilot'] execVM ((missionNamespace getVariable ['MCC_path', '\mcc_sandbox_mod\']) + 'mcc\general_scripts\console\consoleTakeControl.sqf')";
	};
	class MCC_ConsoleUAVGunner: MCCBTN_R
	{
		idc = 9189;
		text = "Gunner";
		x = 0.729 * safezoneW + safezoneX;
		y = 0.708919 * safezoneH + safezoneY;
		w = 0.05 * safezoneW;
		h = 0.0329871 * safezoneH;
		onButtonClick = "['gunner'] execVM ((missionNamespace getVariable ['MCC_path', '\mcc_sandbox_mod\']) + 'mcc\general_scripts\console\consoleTakeControl.sqf')";
	};
};
