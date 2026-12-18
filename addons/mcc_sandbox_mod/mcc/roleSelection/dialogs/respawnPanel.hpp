class MCCDLG_NAME {
	idd = -1;
	movingEnable = false;
	onLoad = "private _d = _this select 0; if (player getVariable ['cpReady', true]) then {{(_d displayCtrl _x) ctrlShow false} forEach [28,29,32,1006]; if (!isMultiplayer) then {{(_d displayCtrl _x) ctrlShow false} forEach [94833,94835]; (_d displayCtrl 94834) ctrlSetText 'Your squad'}; ['load', _d] call MCCMK_fnc_forcesPanel} else {{(_d displayCtrl _x) ctrlShow false} forEach [94862,94863,94864,94871,94872,94873,94874,94875,94876,94877,94878,94879,94880,94881,94882,94884,94887,94888,94889,94890]}; _this execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\roleSelection\scripts\respawnPanel_init.sqf')";
	onUnLoad = "missionNameSpace setvariable ['CP_respawnPanelOpen',false];";

	//(MK) the black screen and the maps are in the background layer (as the MCC console's map): a map among the controls is
	// drawn over the buttons on it whenever it has the focus - the Map Layers button was hidden until something else was clicked
	controlsBackground[] =
	{
		MCCMK_blackScreen,
		CP_deployPanelMiniMapBckg,
		CP_deployPanelMiniMap,
		MCCMK_cpMapContour
	};


	//---------------------------------------------
	objects[] =
	{
	};

	class MCCMK_blackScreen: CP_RscText
	{
		idc = 94861;
		colorBackground[] = {0,0,0,1};
		x = safezoneX;
		y = safezoneY;
		w = safezoneW;
		h = safezoneH;
	};
	class CP_deployPanelMiniMapBckg: CP_RscText
	{
		colorText[] = {0.11,0.12,0.13,0.96};
		text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
		style = 48;
		idc = 44;
		colorBackground[] = {0,0,0,0};

		x = 0.1648 * safezoneW + safezoneX;
		y = 0.115 * safezoneH + safezoneY;
		w = 0.830156 * safezoneW;
		h = 0.793 * safezoneH;
	};
	class CP_deployPanelMiniMap: CP_RscMapControl
	{
		idc = 4;
		text = "#(argb,8,8,3)color(1,1,1,1)";

		x = 0.17 * safezoneW + safezoneX;
		y = 0.117 * safezoneH + safezoneY;
		w = 0.81 * safezoneW;
		h = 0.79 * safezoneH;
	};
	class MCCMK_cpMapContour: CP_deployPanelMiniMap
	{
		idc = 94887;
		maxSatelliteAlpha = 0;
		colorOutside[] = {0.718,0.794,0.900,1};
		colorBackground[] = {0.969,0.957,0.949,1};
	};
	class controls
	{
		class CP_respawnPanelBckg1: CP_RscText
		{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
			idc = 94831;
			x = 0.005 * safezoneW + safezoneX;
			y = 0.00500001 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 1.001 * safezoneH;
			colorBackground[] = {0,0,0,0};
		};

		class upperCtrlsGroup: MCC_RscControlsGroupNoScrollbars
		{
			idc = 2300;
			x = 0.164844 * safezoneW + safezoneX;
			y = 0.00500001 * safezoneH + safezoneY;
			w = 0.830156 * safezoneW;
			h = 0.11 * safezoneH;
			class controls
			{

				class upperBckg1: CP_RscText
				{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
					idc = 94886;
					x = 0 * safezoneW;
					y = 0 * safezoneH;
					w = 0.830156 * safezoneW;
					h = 0.11 * safezoneH;
					colorBackground[] = {0,0,0,0};
				};
				class CP_missionName: CP_RscText
				{
					idc = 1021;
					font = "RobotoCondensedBold";

					x = 0.00515628 * safezoneW;
					y = 0.055 * safezoneH;
					w = 0.175313 * safezoneW;
					h = 0.033 * safezoneH;
				};

				class commanderTittle: CP_RscPicture
				{
					idc = -1;
					text = "\A3\Ui_f\data\GUI\Cfg\Ranks\colonel_gs.paa";
					tooltip = "Commander";
					x = 0.00515628 * safezoneW;
					y = 0.011 * safezoneH;
					w = 0.04 * safezoneW;
					h = 0.044 * safezoneH;
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
					colorBackground[] = {0,1,1,1};
				};
				class commanderName: CP_RscText
				{
					idc = 919191;
					font = "RobotoCondensedBold";
					x = 0.045 * safezoneW;
					y = 0.011 * safezoneH;
					w = 0.08 * safezoneW;
					h = 0.044 * safezoneH;
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
					colorText[] = {0.89,0.90,0.91,1};
				};
				class commanderButton: MCCBTN_R
				{
					idc = 919192;
					text = "Take";
					action =  "0 spawn MCC_fnc_RSTakeCommander";

					x = 0.13 * safezoneW;
					y = 0.0165 * safezoneH;
					w = 0.075 * safezoneW;
					h = 0.0329871 * safezoneH;
				};
				class CP_exitButton: MCCBTN_R
				{
					action = "endMission 'END1' ";

					idc = 1006;
					text = "Exit Game";
					x = 0.7322 * safezoneW;
					y = 0.0385 * safezoneH;
					w = 0.0928125 * safezoneW;
					h = 0.0329871 * safezoneH;
				};

				class CP_flag: CP_RscPicture
				{
					idc = 20;
					style = 2096;

					x = 0.642156 * safezoneW;	//2:1 like a flag, above the Forces panel
					y = 0.012 * safezoneH;
					w = 0.129 * safezoneH;
					h = 0.086 * safezoneH;
				};
				class CP_side1: CP_RscText
				{
					idc = 21;
					style = 2;
					font = "RobotoCondensedBold";

					x = 0.51625 * safezoneW;
					y = 0.022 * safezoneH;
					w = 0.034375 * safezoneW;
					h = 0.0219914 * safezoneH;
					colorText[] = {0.89,0.90,0.91,1};
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
				};
				class CP_side1Score: CP_RscText
				{
					idc = 22;
					font = "RobotoCondensed";
					style = 2;

					x = 0.51625 * safezoneW;
					y = 0.044 * safezoneH;
					w = 0.034375 * safezoneW;
					h = 0.033 * safezoneH;
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				};
				class CP_side2: CP_RscText
				{
					idc = 23;
					style = 2;
					font = "RobotoCondensedBold";

					x = 0.5575 * safezoneW;
					y = 0.022 * safezoneH;
					w = 0.034375 * safezoneW;
					h = 0.0219914 * safezoneH;
					colorText[] = {0.89,0.90,0.91,1};
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
				};
				class CP_side2Score: CP_RscText
				{
					idc = 24;
					font = "RobotoCondensed";
					style = 2;

					x = 0.5575 * safezoneW;
					y = 0.044 * safezoneH;
					w = 0.034375 * safezoneW;
					h = 0.033 * safezoneH;
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				};
				class CP_side3: CP_RscText
				{
					idc = 25;
					style = 2;
					font = "RobotoCondensedBold";

					x = 0.59875 * safezoneW;
					y = 0.022 * safezoneH;
					w = 0.034375 * safezoneW;
					h = 0.0219914 * safezoneH;
					colorText[] = {0.89,0.90,0.91,1};
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
				};
				class CP_side3Score: CP_RscText
				{
					idc = 26;
					font = "RobotoCondensed";
					style = 2;

					x = 0.59875 * safezoneW;
					y = 0.044 * safezoneH;
					w = 0.034375 * safezoneW;
					h = 0.033 * safezoneH;
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				};

				class MCC_ResourcesControlsGroup: MCC_RscControlsGroupNoScrollbars
				{
					idc = 80;

					x = 0.226875 * safezoneW;
					y = 0.011 * safezoneH;
					w = 0.268125 * safezoneW;
					h = 0.088 * safezoneH;
					class controls
					{
						class MCC_AmmoText: MCC_RscText
						{
							idc = 81;
							tooltip = "Ammo: your side's ammunition stock (used to build and buy in\nRTS mode)";
							style = 2;
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

							x = 0.04125 * safezoneW;
							y = 0.033 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.033 * safezoneH;
						};

						class MCC_RepairText: MCC_RscText
						{
							idc = 82;
							tooltip = "Supplies: your side's repair / building supplies (used to\nbuild and buy in RTS mode)";
							style = 2;
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

							x = 0.0825002 * safezoneW;
							y = 0.033 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.033 * safezoneH;
						};

						class MCC_FuelText: MCC_RscText
						{
							idc = 83;
							tooltip = "Fuel: your side's fuel stock (used to build and buy in RTS mode)";
							style = 2;
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

							x = 0.12375 * safezoneW;
							y = 0.033 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_FoodText: MCC_RscText
						{
							idc = 84;
							tooltip = "Food: your side's food stock (used to build and buy in RTS mode)";
							style = 2;
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

							x = 0.165 * safezoneW;
							y = 0.033 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_MedText: MCC_RscText
						{
							idc = 85;
							tooltip = "Medical: your side's medical supplies (used to build and buy\nin RTS mode)";
							style = 2;
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

							x = 0.20625 * safezoneW;
							y = 0.033 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_ValorText: MCC_RscText
						{
							idc = 86;
							tooltip = "Valor: your own valor points (used to build and buy in RTS mode)";
							style = 2;
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

							x = 0 * safezoneW;
							y = 0.033 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_Ammo: MCC_RscPicture
						{
							idc = 91;
							style = 2096;
							tooltip = "Ammo";
							text =  __EVAL(MCCPATH +"data\IconAmmo.paa");
							colorText[] = {0.9,0,0,1};

							x = 0.0515627 * safezoneW;
							y = 0 * safezoneH;
							w = 0.0154689 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_Repair: MCC_RscPicture
						{
							idc = 92;
							style = 2096;
							tooltip = "Supplies";
							text = __EVAL(MCCPATH +"data\IconRepair.paa");
							colorText[] = {0,0.5,0.9,1};

							x = 0.0928127 * safezoneW;
							y = -1.63913e-008 * safezoneH;
							w = 0.0154689 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_Fuel: MCC_RscPicture
						{
							idc = 93;
							style = 2096;
							tooltip = "Fuel";
							text = __EVAL(MCCPATH +"data\IconFuel.paa");
							colorText[] = { 0, 0.9, 0.5, 1 };

							x = 0.134063 * safezoneW;
							y = -1.63913e-008 * safezoneH;
							w = 0.0154689 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_FoodPic: MCC_RscPicture
						{
							idc = 94;
							style = 2096;
							tooltip = "Food";
							text = __EVAL(MCCPATH +"data\IconFood.paa");
							colorText[] = { 0.77, 0.51, 0.08, 1 };

							x = 0.175313 * safezoneW;
							y = -1.63913e-008 * safezoneH;
							w = 0.0154689 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_MedPic: MCC_RscPicture
						{
							idc = 95;
							style = 2096;
							tooltip = "Meds";
							text = __EVAL(MCCPATH +"data\IconMed.paa");
							colorText[] = { 0, 0.9, 0.9, 1 };

							x = 0.216563 * safezoneW;
							y = -1.63913e-008 * safezoneH;
							w = 0.0154689 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCC_ValorPic: MCC_RscPicture
						{
							idc = 96;
							style = 2096;
							tooltip = "Credits";
							text = __EVAL(MCCPATH +"mcc\rts\data\valorIcon.paa");
							colorText[] = { 0.9, 0.9, 0, 1 };

							x = 0.010313 * safezoneW;
							y = -1.63913e-008 * safezoneH;
							w = 0.0154689 * safezoneW;
							h = 0.033 * safezoneH;
						};
						class MCCMK_ValorLabel: MCC_RscText
						{
							idc = -1;
							style = 2;
							colorText[] = {0.62,0.65,0.68,1};
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
							text = "Valor";
							x = 0 * safezoneW;
							y = 0.06 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.02 * safezoneH;
						};
						class MCCMK_AmmoLabel: MCC_RscText
						{
							idc = -1;
							style = 2;
							colorText[] = {0.62,0.65,0.68,1};
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
							text = "Ammo";
							x = 0.04125 * safezoneW;
							y = 0.06 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.02 * safezoneH;
						};
						class MCCMK_RepairLabel: MCC_RscText
						{
							idc = -1;
							style = 2;
							colorText[] = {0.62,0.65,0.68,1};
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
							text = "Supplies";
							x = 0.0825002 * safezoneW;
							y = 0.06 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.02 * safezoneH;
						};
						class MCCMK_FuelLabel: MCC_RscText
						{
							idc = -1;
							style = 2;
							colorText[] = {0.62,0.65,0.68,1};
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
							text = "Fuel";
							x = 0.12375 * safezoneW;
							y = 0.06 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.02 * safezoneH;
						};
						class MCCMK_FoodLabel: MCC_RscText
						{
							idc = -1;
							style = 2;
							colorText[] = {0.62,0.65,0.68,1};
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
							text = "Food";
							x = 0.165 * safezoneW;
							y = 0.06 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.02 * safezoneH;
						};
						class MCCMK_MedLabel: MCC_RscText
						{
							idc = -1;
							style = 2;
							colorText[] = {0.62,0.65,0.68,1};
							sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
							text = "Medical";
							x = 0.20625 * safezoneW;
							y = 0.06 * safezoneH;
							w = 0.0360937 * safezoneW;
							h = 0.02 * safezoneH;
						};
					};
				};
			};
		};


		//(MK) the squad / commander window: the same map without the satellite picture, and the Map Layers button bottom
		// right of the map (as far from the corner as the MCC console's from its top right) (MCC_fnc_consoleMapLayers, "cp"); the respawn screen hides them
		class MCCMK_cpLayersRound: MCC_RscText
		{
			idc = 94888;
			style = 48;
			text = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
			colorText[] = {1,1,1,1};
			x = 0.7648 * safezoneW + safezoneX;
			y = 0.8532 * safezoneH + safezoneY;
			w = 0.020625 * safezoneW;
			h = 0.033 * safezoneH;
		};
		class MCCMK_cpLayersIcon: MCC_RscText
		{
			idc = 94889;
			style = 2096;
			text = "\mcc_sandbox_mod\data\mk_maplayers_ca.paa";
			colorText[] = {0.88,0.89,0.90,1};
			x = 0.7678 * safezoneW + safezoneX;
			y = 0.8577 * safezoneH + safezoneY;
			w = 0.014625 * safezoneW;
			h = 0.024 * safezoneH;
		};
		class MCCMK_cpLayersBtn: MCC_RscButton
		{
			idc = 94890;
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
			action = "['toggle', 'cp'] call MCC_fnc_consoleMapLayers";
			x = 0.7648 * safezoneW + safezoneX;
			y = 0.8532 * safezoneH + safezoneY;
			w = 0.020625 * safezoneW;
			h = 0.033 * safezoneH;
		};

		//(MK) the squad / commander window: a panel under the map, as wide as it
		class MCCMK_bottomPanel: CP_RscText
		{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
			idc = 94884;
			colorBackground[] = {0,0,0,0};
			x = 0.1595 * safezoneW + safezoneX;
			y = 0.895 * safezoneH + safezoneY;
			w = 0.6355 * safezoneW;
			h = 0.1 * safezoneH;
		};
		class bottomCtrlsGroup: MCC_RscControlsGroupNoScrollbars
		{
			idc = 2301;
			x = 0.164844 * safezoneW + safezoneX;
			y = 0.890 * safezoneH + safezoneY;
			w = 0.830156 * safezoneW;
			h = 0.11 * safezoneH;
			class controls
			{
				class bottomBckg: CP_RscText
				{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
					idc = 94885;
					x = 0 * safezoneW;
					y = 0 * safezoneH;
					w = 0.830156 * safezoneW;
					h = 0.11 * safezoneH;
					colorBackground[] = {0,0,0,0};
				};
				class CP_feedback: CP_RscText
				{
					idc = 9999;
					style = 2;

					x = 0.460000 * safezoneW;
					y = 0 * safezoneH;	//upper part of the bar: the mission timer is under it
					w = 0.324844 * safezoneW;
					h = 0.05 * safezoneH;
					colorText[] = {1,0,0,0.8};
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
				};
				class timeLeft: CP_RscText
				{
					idc = 1919;
					style = 2;	//mission time left, centred on the screen, small like the resource numbers at the top
					font = "RobotoCondensed";
					shadow = 0;

					x = 0.345235 * safezoneW;
					y = 0.077 * safezoneH;
					w = 0.15 * safezoneW;
					h = 0.03 * safezoneH;
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
				};

				class CP_deployPanelButton: MCCBTN_R
				{
					idc = 32;
					text = "Deploy"; //--- ToDo: Localize;

					x = 0.265547 * safezoneW;
					y = 0.011 * safezoneH;
					w = 0.139219 * safezoneW;
					h = 0.066 * safezoneH;
					tooltip = "Press Deploy to get into the action"; //--- ToDo: Localize;
					action = __EVAL("[1] execVM '"+CPPATH+"mcc\roleSelection\scripts\respawnPanel_cmd.sqf'");
				};

				class CP_XPProgress: MCC_RscProgress
				{
					idc = 104;
					style = 2;

					x = 0.460000 * safezoneW;
					y = 0.052 * safezoneH;
					w = 0.324844 * safezoneW;
					h = 0.022 * safezoneH;
					colorText[] = {1,0,0,0.8};
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
					colorFrame[] = {1,1,1,0.8};
					colorBackground[] = {0,0,0,0.3};
				};
				class RscText_1005: CP_RscStructuredText
				{
					idc = 102;
					style = 2;

					x = 0.460000 * safezoneW;
					y = 0.074 * safezoneH;
					w = 0.324844 * safezoneW;
					h = 0.033 * safezoneH;
					colorText[] = {1,0,0,0.8};
					sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
				};
				class CP_XP: CP_RscText
				{
					idc = 103;
					text = "XP";
					x = 0.429063 * safezoneW;
					y = 0.049 * safezoneH;
					w = 0.0257812 * safezoneW;
					h = 0.033 * safezoneH;
				};
			};
		};


		class CP_sglogo: CP_RscPicture
		{
			idc = -1;
			x = 0.0101562 * safezoneW + safezoneX;
			y = 0.016 * safezoneH + safezoneY;
			w = 0.139219 * safezoneW;
			h = 0.099 * safezoneH;
			text = __EVAL(CPPATH+"mcc\roleSelection\data\sgLogo.paa");
			colorText[] = {1,1,1,1.8};
		};


		class CP_squadPanelButton: MCCBTN_R
		{
			idc = 28;
			type = 16;
			text = "Squad"; //--- ToDo: Localize;
			x = 0.0101562 * safezoneW + safezoneX;
			y = 0.126 * safezoneH + safezoneY;
			w = 0.0670311 * safezoneW;
			h = 0.044 * safezoneH;
			action = __EVAL("[0] execVM '"+CPPATH+"mcc\roleSelection\scripts\switchDialog.sqf'");
		};
		class CP_gearPanelButton: MCCBTN_R
		{
			idc = 29;
			type = 16;
			text = "Role"; //--- ToDo: Localize;
			x = 0.0823437 * safezoneW + safezoneX;
			y = 0.126 * safezoneH + safezoneY;
			w = 0.0670311 * safezoneW;
			h = 0.044 * safezoneH;
			action = __EVAL("[1] execVM '"+CPPATH+"mcc\roleSelection\scripts\switchDialog.sqf'");
		};

		class CP_squadList: MCC_RscControlsGroup
		{
			idc = 2302;
			x = 0.0101562 * safezoneW + safezoneX;
			y = 0.17 * safezoneH + safezoneY;
			w = 0.14 * safezoneW;
			h = 1 * safezoneH;
			class controls
			{
				class CP_squadListBckg: CP_RscText
				{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
					idc = 94832;

					x = 0 * safezoneW;
					y = 0 * safezoneH;
					w = 0.14 * safezoneW;
					h = 1 * safezoneH;
					colorBackground[] = {0,0,0,0};
				};
			};

		};

		class MCCMK_SquadsTitle: CP_RscText
		{
			idc = 94834;
			text = "Squads";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9)";
			x = 0.0125 * safezoneW + safezoneX;
			y = 0.132 * safezoneH + safezoneY;
			w = 0.1 * safezoneW;
			h = 0.033 * safezoneH;
		};
		class MCCMK_PlayersTitle: CP_RscText
		{
			idc = 94835;
			text = "Players";
			colorText[] = {0.62,0.65,0.68,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.62)";
			x = 0.0745 * safezoneW + safezoneX;
			y = 0.14 * safezoneH + safezoneY;
			w = 0.035 * safezoneW;
			h = 0.022 * safezoneH;
		};
		class CreateSquad: MCCBTN_R
		{
			idc = 94833;
			text = "Create squad";
			onButtonClick = "_this spawn MCC_fnc_RSSquadCreate";
			x = 0.0410937 * safezoneW + safezoneX;
			y = 0.951 * safezoneH + safezoneY;
			w = 0.08 * safezoneW;
			h = 0.033 * safezoneH;
		};
		class MCCMK_missionBckg: CP_RscText
		{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
			idc = 94862;
			colorBackground[] = {0,0,0,0};
			x = 0.005 * safezoneW + safezoneX;
			y = 0.6 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.395 * safezoneH;
		};
		class MCCMK_missionTitle: CP_RscText
		{
			idc = 94863;
			text = "Tasks";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9)";
			x = 0.0125 * safezoneW + safezoneX;
			y = 0.606 * safezoneH + safezoneY;
			w = 0.1 * safezoneW;
			h = 0.033 * safezoneH;
		};
		class MCCMK_missionTasks: CP_RscListbox
		{
			idc = 94864;
			colorBackground[] = {0,0,0,0};
			colorPicture[] = {1,1,1,1};
			colorPictureSelected[] = {1,1,1,1};
			colorPictureDisabled[] = {1,1,1,0.25};
			colorPictureRight[] = {1,1,1,1};
			colorPictureRightSelected[] = {1,1,1,1};
			colorPictureRightDisabled[] = {1,1,1,0.25};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.0101562 * safezoneW + safezoneX;
			y = 0.64 * safezoneH + safezoneY;
			w = 0.14 * safezoneW;
			h = 0.345 * safezoneH;
		};
		class MCCMK_forcesBckg: CP_RscText
		{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
			idc = 94871;
			colorBackground[] = {0,0,0,0};
			x = 0.8 * safezoneW + safezoneX;
			y = 0.005 * safezoneH + safezoneY;
			w = 0.195 * safezoneW;
			h = 0.99 * safezoneH;
		};
		//(MK) the squad / commander window: the side's flag at the top of the Forces panel (the respawn screen keeps its own, above)
		class MCCMK_forcesFlag: CP_RscPicture
		{
			idc = 94882;
			style = 2096;
			x = 0.8975 * safezoneW + safezoneX - 0.0645 * safezoneH;
			y = 0.015 * safezoneH + safezoneY;
			w = 0.129 * safezoneH;
			h = 0.086 * safezoneH;
		};
		class MCCMK_forcesTitle: CP_RscText
		{
			idc = 94872;
			text = "Forces";
			colorText[] = {0.88,0.89,0.90,1};
			colorBackground[] = {0,0,0,0};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9)";
			x = 0.807 * safezoneW + safezoneX;
			y = 0.106 * safezoneH + safezoneY;
			w = 0.1 * safezoneW;
			h = 0.033 * safezoneH;
		};
		class MCCMK_forcesSummary: CP_RscStructuredText
		{
			idc = 94873;
			tooltip = "Upkeep: the men who need food and a bunk - players and the men of commandable groups that count for upkeep. Each man eats 2 food a day. Bunks come from your RTS HQ (8) and barracks (4 per level). Checked at each day end once the day cycle runs.";
			colorBackground[] = {0,0,0,0};
			x = 0.805 * safezoneW + safezoneX;
			y = 0.139 * safezoneH + safezoneY;
			w = 0.185 * safezoneW;
			h = 0.045 * safezoneH;
		};
		class MCCMK_forcesList: CP_RscListbox
		{
			idc = 94874;
			colorBackground[] = {0,0,0,0};
			colorPicture[] = {1,1,1,1};
			colorPictureSelected[] = {1,1,1,1};
			colorPictureDisabled[] = {1,1,1,0.25};
			colorPictureRight[] = {1,1,1,1};
			colorPictureRightSelected[] = {1,1,1,1};
			colorPictureRightDisabled[] = {1,1,1,0.25};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.805 * safezoneW + safezoneX;
			y = 0.19 * safezoneH + safezoneY;
			w = 0.185 * safezoneW;
			h = 0.655 * safezoneH;
		};
		class MCCMK_forcesInfo: CP_RscStructuredText
		{
			idc = 94875;
			colorBackground[] = {0,0,0,0};
			x = 0.805 * safezoneW + safezoneX;
			y = 0.85 * safezoneH + safezoneY;
			w = 0.185 * safezoneW;
			h = 0.06 * safezoneH;
		};
		class MCCMK_forcesFollow: MCCBTN_S
		{
			idc = 94876;
			text = "Follow";
			tooltip = "Keep the map on the selected group. Clicking the map stops it.";
			action = "['follow'] call MCCMK_fnc_forcesPanel";
			x = 0.807 * safezoneW + safezoneX;
			y = 0.92 * safezoneH + safezoneY;
			w = 0.057 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_forcesUpkeep: MCCBTN_S
		{
			idc = 94877;
			text = "Upkeep on";
			tooltip = "Whether the selected group counts for food and bunks. Click to switch.";
			action = "['upkeep'] call MCCMK_fnc_forcesPanel";
			x = 0.869 * safezoneW + safezoneX;
			y = 0.92 * safezoneH + safezoneY;
			w = 0.057 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_forcesDelete: MCCBTN_S
		{
			idc = 94878;
			text = "Delete";
			tooltip = "Delete the selected group and its vehicles (players and vehicles with a player in them are kept). Click twice.";
			action = "['delete'] call MCCMK_fnc_forcesPanel";
			x = 0.931 * safezoneW + safezoneX;
			y = 0.92 * safezoneH + safezoneY;
			w = 0.057 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_forcesZone: MCC_RscCombo
		{
			idc = 94879;
			tooltip = "GAIA zone";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.807 * safezoneW + safezoneX;
			y = 0.955 * safezoneH + safezoneY;
			w = 0.04 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_forcesBehaviour: MCC_RscCombo
		{
			idc = 94880;
			tooltip = "GAIA behaviour";
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
			x = 0.851 * safezoneW + safezoneX;
			y = 0.955 * safezoneH + safezoneY;
			w = 0.075 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
		class MCCMK_forcesGaia: MCCBTN_S
		{
			idc = 94881;
			text = "To GAIA";
			tooltip = "Give the group to GAIA in the zone and with the behaviour on the left";
			action = "['gaia'] call MCCMK_fnc_forcesPanel";
			x = 0.931 * safezoneW + safezoneX;
			y = 0.955 * safezoneH + safezoneY;
			w = 0.057 * safezoneW;
			h = 0.0219914 * safezoneH;
		};
	};
};
