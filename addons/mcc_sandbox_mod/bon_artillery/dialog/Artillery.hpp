//by Bon_Inf*

#define BON_ARTY_DIALOG 999900
#define BON_ARTY_SHELLSLEFT 999901
#define BON_ARTY_XRAY 999902
#define BON_ARTY_YANKEE 999903
#define BON_ARTY_CANNONLIST 999904
#define BON_ARTY_XRAYEDIT 999905
#define BON_ARTY_YANKEEEDIT 999906
#define BON_ARTY_DIRECTION 999907
#define BON_ARTY_DISTANCE 999908
#define BON_ARTY_HEIGHT 999909
#define BON_ARTY_HEIGHTINDEX 999910
#define BON_ARTY_DELAYEDIT 999911
#define BON_ARTY_SUMMARY 999913
#define BON_ARTY_REQUESTBUTTON 999914
#define BON_ARTY_TYPE 999915
#define BON_ARTY_NRSHELLS 999916
#define BON_ARTY_SPREAD 999917
#define BON_ARTY_XCORRECTION 999918
#define BON_ARTY_YCORRECTION 999919
#define BON_ARTY_ADJUSTBUTTON 999920
#define BON_ARTY_MISSIONTYPE 999921

#define MCC_MINIMAP 9120
#define MCC_ConsoleMapRulerButton 9163
#define MCC_ConsoleMapRulerDir 9164
#define MCC_ConsoleMapRulerDis 9165

class MCCDLG_NAME
{
	idd = BON_ARTY_DIALOG;
	movingEnable = true;
	onUnload = "setGroupIconsVisible [false,false]; ['close'] call MCCMK_fnc_artyView";
	onLoad = __EVAL("[] execVM '"+MCCPATH+"bon_artillery\dialog\bon_initartillery.sqf'");

	class controlsBackground
	{
		class mcc_ConsolePic: MCC_RscPicture {
			idc = -1;
			text =  __EVAL(MCCPATH +"data\mk_cc_ca.paa");
			x = -0.0446875 * safezoneW + safezoneX;
			y = 0.0939094 * safezoneH + safezoneY;
			w = 1.00406 * safezoneW;
			h = 0.840187 * safezoneH;
		};

		class mcc_ConsoleBackground: MCC_RscText {
			idc = -1;
			text = "";
			colorBackground[] = { 0, 0, 0, 1};
			x = 0.204688 * safezoneW + safezoneX;
			y = 0.2025 * safezoneH + safezoneY;
			w = 0.590625 * safezoneW;
			h = 0.595 * safezoneH;
		};

		class HW_ArtiListBckgrnd : MCC_RscText {
			idc = -1;
			moving = true;
			colorBackground[] = { 0, 0, 0, 0.6 };
			colorText[] = { 1, 1, 1, 0 };
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.28 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.24 * safezoneH;
			text = "";
		};
	};

	class controls
	{
		//============================================Buttons==========================================
		class mcc_consoleF1: MCC_RscButtonConsoleKey
		{
			idc = 0;
			x = 0.310937 * safezoneW + safezoneX;
			y = 0.829871 * safezoneH + safezoneY;
			w = 0.0229167 * safezoneW;
			h = 0.0329871 * safezoneH;
			onButtonClick = "closedialog 0;createDialog 'MCC_playerConsole';";
			tooltip = "Main Menu";
		};
		class mcc_consoleF2: MCC_RscButtonConsoleKey
		{
			idc = 1;
			x = 0.339583 * safezoneW + safezoneX;
			y = 0.829871 * safezoneH + safezoneY;
			w = 0.0229167 * safezoneW;
			h = 0.0329871 * safezoneH;
			onButtonClick = "closedialog 0;createDialog 'MCC_playerConsole2';";
			tooltip = "UAV Control";
		};
		class mcc_consoleF3: MCC_RscButtonConsoleKey
		{
			idc = 2;
			x = 0.368229 * safezoneW + safezoneX;
			y = 0.829871 * safezoneH + safezoneY;
			w = 0.0229167 * safezoneW;
			h = 0.0329871 * safezoneH;
			onButtonClick = "closedialog 0;createDialog 'MCC_playerConsole3';";
			tooltip = "AC-130 Control";
		};
		class mcc_consoleF4: MCC_RscButtonConsoleKey
		{
			idc = 3;
			x = 0.396875 * safezoneW + safezoneX;
			y = 0.829871 * safezoneH + safezoneY;
			w = 0.0229167 * safezoneW;
			h = 0.0329871 * safezoneH;
			tooltip = "Forward observer artillery's interface";
			onButtonClick = __EVAL("nul=[0,0,0,[1]] execVM '"+MCCPATH+"mcc\general_scripts\console\conoleOpenMenu.sqf'");
		};
		class mcc_consoleF5: MCC_RscButtonConsoleKey
		{
			idc = 4;
			x = 0.425521 * safezoneW + safezoneX;
			y = 0.829871 * safezoneH + safezoneY;
			w = 0.0229167 * safezoneW;
			h = 0.0329871 * safezoneH;
			tooltip = "Open RTS interface";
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
			onButtonClick ="while {dialog} do {closeDialog 0}; [0,0,0] spawn MCC_fnc_LHDspawnMenuInit";
		};
		class MCC_ConsoleExitButton: MCC_RscButton {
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
		class HW_ArtiTextField : MCC_RscText {
			idc = -1;
			style = MCCST_LEFT;
			colorBackground[] = { 1, 1, 1, 0 };
			colorText[] = { 1, 1, 1, 1 };
			x = 0.351042 * safezoneW + safezoneX;
			y = 0.247 * safezoneH + safezoneY;
			w = 0.1375 * safezoneW;
			h = 0.0275 * safezoneH;
			font = "RobotoCondensed";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			text = "";
		};
		class HW_ArtiInstructions : HW_ArtiTextField {
			idc = BON_ARTY_SUMMARY;
			style = MCCST_MULTI;
			colorBackground[] = {0.11,0.12,0.13,1};
			linespacing = 1.00000;
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.525 * safezoneH + safezoneY;
			w = 0.149 * safezoneW;
			h = 0.185 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			text = "Select the artillery to see its fire mission.";
		};
		class HW_ArtiShellsLeft : HW_ArtiTextField
		{
			idc = BON_ARTY_SHELLSLEFT;
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.022 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			text = "Shells left: 0815";
		};
		class MCCMK_ArtiRange : HW_ArtiShellsLeft
		{
			idc = 94848;
			style = MCCST_RIGHT;
			colorText[] = {0.62,0.65,0.68,1};
			text = "";
		};


		class HW_ArtiCannonList : MCC_RscListbox
		{
			idc = BON_ARTY_CANNONLIST;
			style = MCCLB_MULTI;
			default = 1;
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.28 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.24 * safezoneH;
			onLBSelChanged = "_this call arti_dlgUpdate";
			onLBDblClick = "";
			rowHeight = 0.03;
			maxHistoryDelay = 10;
			canDrag = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			xcolumn1 = "0.1f";
			xcolumn2 = "0.25f";
			xcolumn3 = "0.85f";
		};


		class HW_ArtiXcoordunit : MCC_RscText
		{
			idc = BON_ARTY_XRAYEDIT;
			type = MCCCT_EDIT;
			style = MCCST_LEFT;
			colorBackground[] = { 1, 1, 1, 0 };
			colorText[] = { 1, 1, 1, 1 };
			colorSelection[] = { 1, 1, 1, 1 };
			colorBorder[] = { 1, 1, 1, 1 };
			BorderSize = 0.01;
			autocomplete = false;
			x = 0.602188 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.045 * safezoneW;
			h = 0.022 * safezoneH;
			font = "RobotoCondensed";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			text = "";
		};
		class HW_ArtiYcoordunit : HW_ArtiXCoordunit
		{
			idc = BON_ARTY_YANKEEEDIT;
			x = 0.692188 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.045 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiDirection : HW_ArtiXCoordunit
		{
			idc = BON_ARTY_DIRECTION;
			x = 0.602188 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.045 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiDistance : HW_ArtiXCoordunit
		{
			idc = BON_ARTY_DISTANCE;
			x = 0.692188 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.045 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class HW_ArtiXCoordUnitDescr : HW_ArtiXcoordunit
		{
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			type = MCCCT_STATIC;
			x = 0.567188 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.035 * safezoneW;
			h = 0.022 * safezoneH;
			text = "X-ray";
		};
		class HW_ArtiYCoordUnitDescr : HW_ArtiXCoordUnitDescr
		{
			x = 0.654188 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.038 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Yankee";
		};
		class HW_ArtiDirDescr : HW_ArtiXCoordUnitDescr
		{
			x = 0.567188 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.035 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Direction";
			tooltip = "Direction from the observer to the target,\nin degrees";
		};
		class HW_ArtiDistDescr : HW_ArtiXCoordUnitDescr
		{
			x = 0.654188 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.038 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Distance";
			tooltip = "Distance from the observer to the target,\nin metres";
		};

		class HW_ArtiHeightSlider : MCC_RscXSliderH
		{
			idc = BON_ARTY_HEIGHT;
			tooltip = "Height difference between you and the target.\nOnly for a distance from a rangefinder:\nit turns that into the distance along the ground.\nLeave at 0 for distances from the map or Ruler.";
			x = 0.633 * safezoneW + safezoneX;
			y = 0.318 * safezoneH + safezoneY;
			w = 0.125 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiSliderTitle : MCC_RscText
		{
			idc = -1;
			style = MCCST_LEFT;
			linespacing = 1.00000;
			colorBackground[] = { 1, 1, 1, 0 };
			colorText[] = {0.62,0.65,0.68,1};
			x = 0.567188 * safezoneW + safezoneX;
			y = 0.318 * safezoneH + safezoneY;
			w = 0.062 * safezoneW;
			h = 0.022 * safezoneH;
			font = "RobotoCondensed";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			text = "Height difference";
			tooltip = "Height difference between you and the target.\nOnly for a distance from a rangefinder:\nit turns that into the distance along the ground.\nLeave at 0 for distances from the map or Ruler.";
		};
		class HW_ArtiSliderDescr : MCC_RscText
		{
			idc = BON_ARTY_HEIGHTINDEX;
			style = MCCST_RIGHT;
			colorBackground[] = { 1, 1, 1, 0 };
			colorText[] = { 1, 1, 1, 1 };

			x = 0.762 * safezoneW + safezoneX;
			y = 0.318 * safezoneH + safezoneY;
			w = 0.0302 * safezoneW;
			h = 0.022 * safezoneH;
			font = "RobotoCondensed";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			text = "";
		};

		class HW_ArtiType : MCC_RscCombo
		{
			idc = BON_ARTY_TYPE;
			style = MCCST_LEFT;
			colorText[] = { 1, 1, 1, 1 };
			colorSelect[] = { 1, 1, 1, 1 };
			colorSelectBackground[] = { 0, 0, 0, 1 };
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			onLBSelChanged = "_this call arti_dlgUpdate";
			x = 0.415 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.0908 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiNrShells : HW_ArtiType
		{
			idc = BON_ARTY_NRSHELLS;
			x = 0.415 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.0908 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiSpread : HW_ArtiType
		{
			idc = BON_ARTY_SPREAD;
			x = 0.415 * safezoneW + safezoneX;
			y = 0.318 * safezoneH + safezoneY;
			w = 0.0908 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiMission : HW_ArtiType
		{
			idc = BON_ARTY_MISSIONTYPE;
			x = 0.415 * safezoneW + safezoneX;
			y = 0.351 * safezoneH + safezoneY;
			w = 0.0908 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class HW_ArtiTypeTitle : MCC_RscText
		{
			idc = -1;
			style = MCCST_LEFT;
			colorBackground[] = { 1, 1, 1, 0 };
			colorText[] = { 1, 1, 1, 1 };
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			text = "Type";
		};
		class HW_ArtiNrShellsTitle : HW_ArtiTypeTitle
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Shells";
		};
		class HW_ArtiSpreadTitle : HW_ArtiTypeTitle
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.318 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Spread";
		};
		class HW_ArtiMissionTitle : HW_ArtiTypeTitle
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.351 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Fire";
		};



		class HW_ArtiDelayDescr : HW_ArtiTextField
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.384 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Delay (s)";
		};
		class HW_ArtiDelayunit : HW_ArtiXCoordunit
		{
			idc = BON_ARTY_DELAYEDIT;
			x = 0.415 * safezoneW + safezoneX;
			y = 0.384 * safezoneH + safezoneY;
			w = 0.0908 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiConfirmButton: MCCBTN_S
		{
			idc = -1;
			x = 0.4343 * safezoneW + safezoneX;
			y = 0.49 * safezoneH + safezoneY;
			w = 0.0715 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Confirm";
			tooltip = "Set the fire mission for the selected artillery";
			onButtonClick = __EVAL("[] execVM '"+MCCPATH+"bon_artillery\bon_arti_setup.sqf'");
		};
		class HW_ArtiClearButton : HW_ArtiConfirmButton
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.49 * safezoneH + safezoneY;
			w = 0.0715 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Reset";
			onButtonClick = __EVAL("[] execVM '"+MCCPATH+"bon_artillery\bon_arti_clearcannons.sqf'");
		};
		class HW_artiCoordApplyButton: MCCBTN_S
		{
			idc = -1;
			x = 0.743988 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.0482 * safezoneW;
			h = 0.022 * safezoneH;
			text = "My position";
			tooltip = "Fill X-ray and Yankee with\nwhere you are standing";
			onButtonClick = __EVAL("[] execVM '"+MCCPATH+"bon_artillery\dialog\apply_pos.sqf'");
		};

		class HW_RequestButton: MCCBTN_S
		{
			idc = BON_ARTY_REQUESTBUTTON;
			x = 0.4343 * safezoneW + safezoneX;
			y = 0.7698 * safezoneH + safezoneY;
			w = 0.0715 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Execute";
			tooltip = "Fire every artillery that has a fire mission set";
			onButtonClick = __EVAL("player execVM '"+MCCPATH+"bon_artillery\bon_arti_request.sqf'");
		};
		class HW_CancelButton : HW_RequestButton
		{
			idc = -1;
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.7698 * safezoneH + safezoneY;
			w = 0.0715 * safezoneW;
			h = 0.022 * safezoneH;
			text = "Cancel";
			tooltip = "Clear every fire mission without firing";
			onButtonClick = __EVAL("player execVM '"+MCCPATH+"bon_artillery\bon_arti_cancle.sqf'");
		};


		class MCCMK_ArtiRightCorrPic: MCC_RscText
		{
			idc = 94851;
			style = 48;
			text = __EVAL(MCCTEX+"mk_btn_taper_r_n_ca.paa");
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0};
			x = 0.4913 * safezoneW + safezoneX;
			y = 0.45 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class MCCMK_ArtiLeftCorrPic: MCC_RscText
		{
			idc = 94852;
			style = 48;
			text = __EVAL(MCCTEX+"mk_btn_taper_l_n_ca.paa");
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0};
			x = 0.415 * safezoneW + safezoneX;
			y = 0.45 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class MCCMK_ArtiUpCorrPic: MCC_RscText
		{
			idc = 94853;
			style = 48;
			text = __EVAL(MCCTEX+"mk_btn_taper_r_n_ca.paa");
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0};
			x = 0.4913 * safezoneW + safezoneX;
			y = 0.417 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class MCCMK_ArtiDownCorrPic: MCC_RscText
		{
			idc = 94854;
			style = 48;
			text = __EVAL(MCCTEX+"mk_btn_taper_l_n_ca.paa");
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0};
			x = 0.415 * safezoneW + safezoneX;
			y = 0.417 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class HW_ArtiXCorrTitle : HW_ArtiTextField
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.45 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			text = "Corr. left-right";
		};
		class HW_ArtiRightCorrection: MCCMK_RscTaperBtn
		{
			idc = -1;
			onMouseEnter = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94851) ctrlSetText '"+MCCTEX+"mk_btn_taper_r_o_ca.paa'");
			onMouseExit = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94851) ctrlSetText '"+MCCTEX+"mk_btn_taper_r_n_ca.paa'");
			x = 0.4913 * safezoneW + safezoneX;
			y = 0.45 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
			text = "&gt;";
			onButtonClick = __EVAL("'Right' execVM '"+MCCPATH+"bon_artillery\bon_arti_correction.sqf'");
		};
		class HW_ArtiXCorrectionunit : HW_ArtiXCoordunit
		{
			idc = BON_ARTY_XCORRECTION;
			style = MCCST_CENTER;
			x = 0.4315 * safezoneW + safezoneX;
			y = 0.45 * safezoneH + safezoneY;
			w = 0.057800000000000004 * safezoneW;
			h = 0.022 * safezoneH;
			text = "0";
		};
		class HW_ArtiLeftCorrection : HW_ArtiRightCorrection
		{
			x = 0.415 * safezoneW + safezoneX;
			y = 0.45 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
			text = "&lt;";
			onMouseEnter = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94852) ctrlSetText '"+MCCTEX+"mk_btn_taper_l_o_ca.paa'");
			onMouseExit = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94852) ctrlSetText '"+MCCTEX+"mk_btn_taper_l_n_ca.paa'");
			onButtonClick = __EVAL("'Left' execVM '"+MCCPATH+"bon_artillery\bon_arti_correction.sqf'");
		};

		class HW_ArtiYCorrTitle : HW_ArtiTextField
		{
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.417 * safezoneH + safezoneY;
			w = 0.058 * safezoneW;
			h = 0.022 * safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			text = "Corr. distance";
		};
		class HW_ArtiUpCorrection : HW_ArtiRightCorrection
		{
			x = 0.4913 * safezoneW + safezoneX;
			y = 0.417 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
			text = "+";
			onMouseEnter = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94853) ctrlSetText '"+MCCTEX+"mk_btn_taper_r_o_ca.paa'");
			onMouseExit = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94853) ctrlSetText '"+MCCTEX+"mk_btn_taper_r_n_ca.paa'");
			onButtonClick = __EVAL("'Up' execVM '"+MCCPATH+"bon_artillery\bon_arti_correction.sqf'");
		};
		class HW_ArtiYCorrectionunit : HW_ArtiXCoordunit
		{
			idc = BON_ARTY_YCORRECTION;
			style = MCCST_CENTER;
			x = 0.4315 * safezoneW + safezoneX;
			y = 0.417 * safezoneH + safezoneY;
			w = 0.057800000000000004 * safezoneW;
			h = 0.022 * safezoneH;
			text = "0";
		};
		class HW_ArtiDownCorrection : HW_ArtiRightCorrection
		{
			x = 0.415 * safezoneW + safezoneX;
			y = 0.417 * safezoneH + safezoneY;
			w = 0.0145 * safezoneW;
			h = 0.022 * safezoneH;
			text = "-";
			onMouseEnter = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94854) ctrlSetText '"+MCCTEX+"mk_btn_taper_l_o_ca.paa'");
			onMouseExit = __EVAL("((ctrlParent (_this select 0)) displayCtrl 94854) ctrlSetText '"+MCCTEX+"mk_btn_taper_l_n_ca.paa'");
			onButtonClick = __EVAL("'Down' execVM '"+MCCPATH+"bon_artillery\bon_arti_correction.sqf'");
		};

		class MCC_mapBackground : MCC_RscPicture
		{
			idc = -1;
			x = 0.517188 * safezoneW + safezoneX;
			y = 0.351 * safezoneH + safezoneY;
			w = 0.275 * safezoneW;
			h = 0.4408 * safezoneH;
		};

		class MCC_mapConsole : MCC_RscMapControl
		{
			idc = MCC_MINIMAP;
			moving = true;
			colorBackground[] = { 1, 1, 1, 1};
			colorText[] = { 1, 1, 1, 0};
			x = 0.517188 * safezoneW + safezoneX;
			y = 0.351 * safezoneH + safezoneY;
			w = 0.275 * safezoneW;
			h = 0.4408 * safezoneH;
			onMouseButtonDown = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseDown.sqf'");
			onMouseButtonUp = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseUp.sqf'");
			onMouseMoving = __EVAL("[_this] execVM '"+MCCPATH+"mcc\general_scripts\console\mouseMoving.sqf'");
		};

		class MCCMK_ArtiGunsHeader: MCC_RscText
		{
			idc = -1;
			text = "Artillery";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.85)";
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.212 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.03 * safezoneH;
		};
		class MCCMK_ArtiMissionHeader: MCC_RscText
		{
			idc = -1;
			text = "Fire mission";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.85)";
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.212 * safezoneH + safezoneY;
			w = 0.149 * safezoneW;
			h = 0.03 * safezoneH;
		};
		class MCCMK_ArtiTargetHeader: MCC_RscText
		{
			idc = -1;
			text = "Target";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.85)";
			x = 0.517188 * safezoneW + safezoneX;
			y = 0.212 * safezoneH + safezoneY;
			w = 0.275 * safezoneW;
			h = 0.03 * safezoneH;
		};
		class MCCMK_ArtiObserverLabel: MCC_RscText
		{
			idc = -1;
			text = "Observer";
			colorText[] = {0.62,0.65,0.68,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.65)";
			x = 0.517188 * safezoneW + safezoneX;
			y = 0.252 * safezoneH + safezoneY;
			w = 0.05 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class MCCMK_ArtiToTargetLabel: MCC_RscText
		{
			idc = -1;
			text = "To target";
			colorText[] = {0.62,0.65,0.68,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.65)";
			x = 0.517188 * safezoneW + safezoneX;
			y = 0.285 * safezoneH + safezoneY;
			w = 0.05 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class MCC_mapContour : MCC_mapConsole
		{
			idc = 9130;
			maxSatelliteAlpha = 0;
			colorOutside[] = {0.718,0.794,0.900,1};
			colorBackground[] = {0.969,0.957,0.949,1};
		};
		class MCC_ConsoleMapRulerButton: MCCBTN_S
		{
			idc = MCC_ConsoleMapRulerButton;
			text = "Ruler";
			tooltip = "Map ruler - click, then drag on the map from one point to another to measure direction and distance.\nThe line stays, with a red cross on the end: drag the cross to move it.\nClick Ruler again to clear it and draw a new one.";
			x = 0.517188 * safezoneW + safezoneX;
			y = 0.318 * safezoneH + safezoneY;
			w = 0.045 * safezoneW;
			h = 0.022 * safezoneH;
			onButtonClick =  "['button'] call MCCMK_fnc_mapMarks";
		};

		class MCCMK_ArtiMsg: MCC_RscText
		{
			idc = 94846;
			style = MCCST_MULTI;
			lineSpacing = 1;
			font = "RobotoCondensed";
			text = "";
			colorText[] = {0.62,0.65,0.68,1};
			colorBackground[] = {0.11,0.12,0.13,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.68)";
			x = 0.3568 * safezoneW + safezoneX;
			y = 0.714 * safezoneH + safezoneY;
			w = 0.149 * safezoneW;
			h = 0.046 * safezoneH;
		};
		class MCCMK_ArtiViewBack: MCC_RscText
		{
			idc = -1;
			text = "";
			colorBackground[] = {0.11,0.12,0.13,1};
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.53 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.2618 * safezoneH;
		};
		class MCCMK_ArtiViewText: MCC_RscText
		{
			idc = 94842;
			style = MCCST_CENTER;
			font = "RobotoCondensed";
			text = "No view";
			colorText[] = {0.62,0.65,0.68,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.53 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.2618 * safezoneH;
		};
		class MCCMK_ArtiView: MCC_RscPicture
		{
			idc = 94841;
			text = "";
			x = 0.2135 * safezoneW + safezoneX;
			y = 0.53 * safezoneH + safezoneY;
			w = 0.126 * safezoneW;
			h = 0.2618 * safezoneH;
		};
		class MCCMK_ArtiViewOn: MCC_RscCheckbox
		{
			idc = 94843;
			tooltip = "Live view of the selected artillery on / off";
			x = 0.2155 * safezoneW + safezoneX;
			y = 0.7718 * safezoneH + safezoneY;
			w = 0.0105 * safezoneW;
			h = 0.018 * safezoneH;
		};
		class MCCMK_ArtiViewNV: MCCMK_ArtiViewOn
		{
			idc = 94844;
			tooltip = "Night vision on / off";
			x = 0.327 * safezoneW + safezoneX;
		};
		class MCCMK_ArtiProjCam: MCCMK_ArtiViewOn
		{
			idc = 94845;
			tooltip = "Projectile camera on / off: the view follows each shell the selected artillery fires, then stays on the impact\nfor 15 seconds (right-drag to look around, scroll to zoom) before the next shell or going back to the artillery.\nLeft click on the view goes back to the artillery.";
			x = 0.327 * safezoneW + safezoneX;
			y = 0.532 * safezoneH + safezoneY;
		};
		class MCCMK_ArtiChatter: MCCMK_ArtiViewOn
		{
			idc = 94847;
			tooltip = "Radio chatter on / off for the off-map batteries' fire missions (off: no radio voices, same timings)";
			x = 0.2155 * safezoneW + safezoneX;
			y = 0.532 * safezoneH + safezoneY;
		};
		class mcc_consoleFn: MCC_RscButtonConsoleKey
		{
			idc = -1;
			x = 0.529635 * safezoneW + safezoneX;
			y = 0.829871 * safezoneH + safezoneY;
			w = 0.0229167 * safezoneW;
			h = 0.0329871 * safezoneH;
			tooltip = "Map Layers";
			onButtonClick = "['toggle', 'arty'] call MCC_fnc_consoleMapLayers";
		};
		class mcc_consoleCentre: mcc_consoleFn
		{
			x = 0.558281 * safezoneW + safezoneX;
			tooltip = "Centre map";
			onButtonClick = "['centre', 999900] call MCCMK_fnc_ccMapView";
		};
		class mcc_consoleZoomHold: mcc_consoleFn
		{
			x = 0.586927 * safezoneW + safezoneX;
			tooltip = "Zoom hold - light on: the map keeps your zoom and position, and opens where you left it. Light off: the map follows the evac vehicle you send.";
			onButtonClick = "['toggle', 999900] call MCCMK_fnc_ccMapView";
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
	};
};