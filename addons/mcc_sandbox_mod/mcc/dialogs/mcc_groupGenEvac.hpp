class MCC_evacDialogControls:MCC_RscControlsGroup
{
	idc = 507;
	x = 0.196625 * safezoneW + safezoneX;
	y = 0.104000 * safezoneH + safezoneY;	//(MK) one row taller, upwards: 0.134 before
	w = 0.223438 * safezoneW;
	h = 0.520000 * safezoneH;

	class Controls
	{
		class MCC_evacDialogFrame: MCC_RscText
		{
			colorText[] = {0.11,0.12,0.13,0.96};
			text = "\mcc_sandbox_mod\data\panel_round_ca.paa";
			style = 48;
			idc = -1;
			colorBackground[] = {0,0,0,0};
			
			w = 0.223438* safezoneW;
			h = 0.520000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";	//same text size as the Spawn panel
		};
		
		class MCC_evacTittle: MCC_RscText
		{
			font = "RobotoCondensedBold";
			style = 0;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
			idc = -1;

			text = "New evac"; //--- ToDo: Localize; (MK) the heading of the top half: what to spawn
			x = 0.008000* safezoneW;
			y = 0.008000* safezoneH;
			w = 0.207438* safezoneW;
			h = 0.030000* safezoneH;
			colorText[] = {0.89,0.90,0.91,1};
		};
		
		class MCC_evacFaction: MCC_RscCombo
		{
			idc = 45;
			onLBSelChanged = "if (((_this select 0) lbData (_this select 1)) != '') then {missionNamespace setVariable ['MCCMK_evacFaction', (_this select 0) lbData (_this select 1)]; [] call MCC_fnc_evacFillClass}";

			x = 0.008000* safezoneW;
			y = 0.040000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacSearchClear: MCCBTN_S
		{
			idc = -1;
			text = "Clear";
			tooltip = "Clear the faction search";
			x = 0.158138* safezoneW;
			y = 0.068000* safezoneH;	//(MK) beside the scope list
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			onButtonClick = "((uiNamespace getVariable 'MCC_groupGen_Dialog') displayCtrl 47) ctrlSetText ''; [] call MCC_fnc_evacFillFactions";
		};
		class MCC_evacSearch: MCC_RscText
		{
			idc = 47;
			type = 2;
			tooltip = "Search the faction list";
			x = 0.158138* safezoneW;
			y = 0.040000* safezoneH;	//(MK) beside the faction list it searches
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";
			onKeyUp = "[] call MCC_fnc_evacFillFactions";
		};
		class MCCMK_evacScope: MCC_RscCombo	//(MK) which factions the Type and Class lists draw from - the evac panel's own setting, kept in the profile
		{
			idc = 94903;
			tooltip = "Which factions the lists draw from: the faction, its DLC\nrelatives, mods' additions, the whole side or all sides.\nThe evac panel's own setting - not the bar's.";
			onLBSelChanged = "missionNamespace setVariable ['MCCMK_evacScope', _this select 1]; profileNamespace setVariable ['MCCMK_evacScope', _this select 1]; [] call MCC_fnc_evacFillClass";
			x = 0.008000* safezoneW;
			y = 0.068000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacSeats: MCC_RscText
		{
			style = 0;
			idc = 46;
			text = "";
			x = 0.158138* safezoneW;
			y = 0.162000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.018000* safezoneH;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_evacTypeTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Type"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.094000* safezoneH;
			w = 0.207438* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_evacClassTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Class"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.142000* safezoneH;
			w = 0.207438* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_evacType: MCC_RscCombo
		{
			idc = 40;
			onLBSelChanged = "[_this select 1] call MCC_fnc_evacFillClass";

			x = 0.008000* safezoneW;
			y = 0.112000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacClass: MCC_RscCombo
		{
			idc = 41;

			x = 0.008000* safezoneW;
			y = 0.160000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacSpawn: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\evac\request_heli.sqf'");

			text = "Spawn"; //--- ToDo: Localize;
			x = 0.158138* safezoneW;
			y = 0.490000* safezoneH;	//(MK) bottom right
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Spawn Evac Vehicle on map click - it then appears on the\nCommander Console's Evac tab"; //--- ToDo: Localize;
		};
		class MCC_evacSelected: MCC_RscCombo
		{
			idc = 42;
			onLBSelChanged = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\evac\evac_focus.sqf'");

			x = 0.008000* safezoneW;
			y = 0.268000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacSelectedTitle: MCC_RscText
		{
			font = "RobotoCondensedBold";	//(MK) the heading of the bottom half: the spawned evacs
			colorText[] = {0.89,0.90,0.91,1};
			idc = -1;

			text = "Evac vehicles"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.250000* safezoneH;
			w = 0.207438* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacWp: MCCBTN_S
		{
			idc = -1;
			onButtonClick = "[] execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\general_scripts\evac\add_wp_heli.sqf'); ((uiNamespace getVariable 'MCC_groupGen_Dialog') displayCtrl 507) ctrlShow false";

			text = "Evac 1WP"; //--- ToDo: Localize;
			x = 0.158138* safezoneW;
			y = 0.268000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Add Evac WP"; //--- ToDo: Localize;
		};
		class MCC_evac3Wp: MCCBTN_S
		{
			idc = -1;
			onButtonClick = "[] execVM ((missionNamespace getVariable ['MCC_path','\mcc_sandbox_mod\']) + 'mcc\general_scripts\evac\move_heli.sqf'); ((uiNamespace getVariable 'MCC_groupGen_Dialog') displayCtrl 507) ctrlShow false";

			text = "Evac 3WP"; //--- ToDo: Localize;
			x = 0.158138* safezoneW;
			y = 0.316000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			tooltip = "Add 3 Evac way points"; //--- ToDo: Localize;
		};
		class MCC_evacInsertionTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Insertion"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.298000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_evacInsertion: MCC_RscCombo
		{
			idc = 43;
			onLBSelChanged = "[_this select 0, _this select 1, 'mcc'] call MCC_fnc_evacInsertionChanged";

			x = 0.008000* safezoneW;
			y = 0.316000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		//(MK) the next evac's name (empty: the vehicle's own name) and ground control (MCCMK_fnc_evacGround)
		class MCCMK_evacName: MCC_RscText
		{
			idc = 94891;
			type = 2;
			style = 0;
			text = "";
			tooltip = "Name for the next evac spawned (empty: the vehicle's own name)";
			x = 0.008000* safezoneW;
			y = 0.190000* safezoneH;
			w = 0.133600* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCCMK_evacGroundText: MCC_RscText
		{
			idc = -1;
			style = 0;
			text = "Ground Control";
			x = 0.158138* safezoneW;
			y = 0.190000* safezoneH;
			w = 0.046500* safezoneW;
			h = 0.022000* safezoneH;
			colorText[] = {0.62,0.65,0.68,1};
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.66)";
		};
		class MCCMK_evacGround: MCC_RscCheckbox
		{
			idc = 94892;
			tooltip = "Ground control for the next evac spawned: its orders in the scroll menu (or ACE menu)\nof players out of the vehicle, from anywhere";
			x = 0.204900* safezoneW;
			y = 0.192000* safezoneH;
			w = 0.010500* safezoneW;
			h = 0.018000* safezoneH;
			onCheckedChanged = "profileNamespace setVariable ['MCCMK_evacGroundNext', (_this select 1) == 1]";
		};
		//(MK) the selected evac: renamed to the name in the box beside Rename, and its ground control
		class MCCMK_evacRename: MCCBTN_S
		{
			idc = -1;
			text = "Rename";
			tooltip = "Rename the selected evac to the name in the box beside it";
			x = 0.008000* safezoneW;
			y = 0.394000* safezoneH;
			w = 0.035000* safezoneW;
			h = 0.022000* safezoneH;
			onButtonClick = "['rename', 'mcc'] call MCCMK_fnc_evacGround";
		};
		class MCCMK_evacRenameBox: MCCMK_evacName
		{
			idc = 94896;
			tooltip = "The selected evac's name - change it and press Rename";
			x = 0.045000* safezoneW;
			y = 0.394000* safezoneH;
			w = 0.096600* safezoneW;
		};
		class MCCMK_evacGroundSelText: MCCMK_evacGroundText
		{
			y = 0.394000* safezoneH;
		};
		class MCCMK_evacGroundSel: MCCMK_evacGround
		{
			idc = 94893;
			tooltip = "Ground control for the selected evac (unticked: its ground menu is taken away;\nit carries on with its order)";
			y = 0.396000* safezoneH;
			onCheckedChanged = "['tick', 'mcc', (_this select 1) == 1] call MCCMK_fnc_evacGround";
		};
		//(MK) Lights for the next car or boat spawned, and for the selected evac car or boat (MCCMK_fnc_evacGround)
		class MCCMK_evacLightsNextText: MCCMK_evacGroundText
		{
			text = "Lights";
			x = 0.066800* safezoneW;	//(MK) close against its list
			y = 0.220000* safezoneH;
			w = 0.028000* safezoneW;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCCMK_evacLightsNext: MCC_RscCombo
		{
			idc = 94902;
			tooltip = "Headlights of the next evac car or boat you spawn (not helicopters):\nDefault: left to Arma - the driver decides.\nParked: off once parked for the time in Addon Options, MCCMK General.\nDRL: on in daylight while it drives relaxed, off when parked.";
			onLoad = "['lightsCombo', _this select 0, 'next'] call MCCMK_fnc_evacGround";
			onLBSelChanged = "['lightsNext', _this select 0, _this select 1] call MCCMK_fnc_evacGround";
			x = 0.096838* safezoneW;	//(MK) its right edge in line with the lists above
			y = 0.220000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCCMK_evacLightsText: MCCMK_evacLightsNextText
		{
			y = 0.426000* safezoneH;
		};
		class MCCMK_evacLights: MCCMK_evacLightsNext
		{
			idc = 94899;
			tooltip = "Headlights of the selected evac car or boat (not helicopters):\nDefault: left to Arma - the driver decides.\nParked: off once parked for the time in Addon Options, MCCMK General.\nDRL: on in daylight while it drives relaxed, off when parked.";
			onLoad = "['lightsCombo', _this select 0] call MCCMK_fnc_evacGround";
			onLBSelChanged = "['lightsSet', _this select 0, _this select 1, 'mcc'] call MCCMK_fnc_evacGround";
			y = 0.426000* safezoneH;
		};
		//(MK) the garage on the selected evac itself, where it stands (MCCMK_fnc_evacGround "garageSel")
		class MCCMK_evacGarageSel: MCCBTN_S
		{
			idc = -1;
			text = "Garage";
			tooltip = "Paint and parts for the selected evac vehicle itself, where it stands.\nOnly that vehicle changes.";
			x = 0.008000* safezoneW;
			y = 0.426000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			onButtonClick = "['garageSel'] spawn MCCMK_fnc_evacGround";
		};
		class MCC_evacDelHeli: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("[2] execVM '"+MCCPATH+"mcc\general_scripts\evac\delete_heli.sqf'");

			text = "Del. Evac"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.458000* safezoneH;
			w = 0.066479* safezoneW;
			h = 0.022000* safezoneH;
			color[] = {1,0,0,0.7};
			tooltip = "Delete the evac vehicle"; //--- ToDo: Localize;
		};
				class MCC_evacFuelTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;
			text = "Fuel";
			x = 0.158138* safezoneW;
			y = 0.346000* safezoneH;
			w = 0.019000* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_evacAmmoTitle: MCC_evacFuelTitle
		{
			text = "Ammo";
			x = 0.178000* safezoneW;
			w = 0.037438* safezoneW;
		};
		class MCC_evacFuelValue: MCC_RscText
		{
			idc = 94812;
			text = "";
			x = 0.158138* safezoneW;
			y = 0.364000* safezoneH;
			w = 0.019000* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacAmmoValue: MCC_evacFuelValue
		{
			idc = 94813;
			x = 0.178000* safezoneW;
			w = 0.037438* safezoneW;
		};
class MCC_evacFlightHightTitle: MCC_RscText
		{
			colorText[] = {0.62,0.65,0.68,1};
			idc = -1;

			text = "Flight Height"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.346000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.018000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
		class MCC_evacFlightHight: MCC_RscCombo
		{
			idc = 44;

			x = 0.008000* safezoneW;
			y = 0.364000* safezoneH;
			w = 0.146138* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		//(MK) Hover height, beside Flight Height for the orders that hover - shown, placed and filled by MCCMK_fnc_hoverCombo
		class MCC_evacHoverHeight: MCC_RscCombo
		{
			idc = 94811;
			tooltip = "Hover height - above the ground, or the top of whatever is on\nthe spot";
			x = 0.083992* safezoneW;
			y = 0.364000* safezoneH;
			w = 0.070146* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8)";
		};
		class MCC_evacDelPilot: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("[0] execVM '"+MCCPATH+"mcc\general_scripts\evac\delete_heli.sqf'");

			text = "Del. Driver"; //--- ToDo: Localize;
			x = 0.078479* safezoneW;
			y = 0.458000* safezoneH;
			w = 0.066479* safezoneW;
			h = 0.022000* safezoneH;
			color[] = {1,0,0,0.7};
			tooltip = "Delete the evac driver"; //--- ToDo: Localize;
		};
		class MCC_evacResHeli: MCCBTN_S
		{
			idc = -1;
			onButtonClick = __EVAL("[1] execVM '"+MCCPATH+"mcc\general_scripts\evac\delete_heli.sqf'");

			text = "Res. Crew"; //--- ToDo: Localize;
			x = 0.148959* safezoneW;
			y = 0.458000* safezoneH;
			w = 0.066479* safezoneW;
			h = 0.022000* safezoneH;
			color[] = {0,1,0,0.7};
			tooltip = "Revive the selected evac's crew: every dead driver, co-pilot\nand gunner is replaced"; //--- ToDo: Localize;
		};
		class MCC_evacClose: MCCBTN_S
		{
			idc = -1;
			onButtonClick = "((uiNamespace getVariable 'MCC_groupGen_Dialog') displayCtrl 507) ctrlShow false";

			text = "Close"; //--- ToDo: Localize;
			x = 0.008000* safezoneW;
			y = 0.490000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
		};
		//(MK) the Virtual Garage for the chosen class: paint and parts only (MCCMK_fnc_garageButton); Ctrl + click: its own look again
		class MCC_evacGarage: MCCBTN_S
		{
			idc = 548;
			text = "Garage";
			tooltip = "Paint and parts for the chosen vehicle.\nKept in your profile, used whenever it is spawned here.\nCtrl + click: back to its own look.";
			onMouseButtonClick = "if ((_this select 1) == 0) then {['evac', _this select 5] call MCCMK_fnc_garageButton}";
			x = 0.008000* safezoneW;
			y = 0.220000* safezoneH;
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
		};
		class MCC_evacChute: MCC_RscCombo
		{
			idc = 549;
			tooltip = "Paradrop insertion only - Auto: players' chutes open by\nthemselves. Manual: players open their own chute (AI open\ntheirs on exit).";
			onLoad = "params ['_c']; _c lbAdd 'Chute: Auto'; _c lbAdd 'Chute: Manual'; _c lbSetCurSel ((profileNamespace getVariable ['MCC_mccEvacChute', 0]) min 1)";
			onLBSelChanged = "profileNamespace setVariable ['MCC_mccEvacChute', _this select 1]";
			x = 0.158138* safezoneW;
			y = 0.426000* safezoneH;	//(MK) on the selected evac's Garage row: Garage, Lights, Chute
			w = 0.057300* safezoneW;
			h = 0.022000* safezoneH;
			sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72)";
		};
	};
};