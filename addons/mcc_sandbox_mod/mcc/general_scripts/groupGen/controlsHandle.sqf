//Made by Shay_Gman (c) 02.14
#define groupGen_IDD 2994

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

private _control = controlNull;
private _mccdialog = displayNull;
private _comboBox = controlNull;
private _displayname = "";
private _pic = nil;
disableSerialization;

params ["_action", ["_refresh", false]];
//Support menus need a faction that has support: not civilians
if (_action in [4, 5, 7, 16] && {!(call MCC_fnc_supportFactionOK)}) exitWith {};
_mccdialog = (uiNamespace getVariable "MCC_groupGen_Dialog");
["init"] call MCCMK_fnc_panelRemember;
["restore"] spawn MCCMK_fnc_panelRemember;
//Clicking a console button again closes its panel (action -> panel idc)
private _ownPanel = [501,502,503,504,500,505,506,507,508,509,511,512,513,514,515,516,517,518,521] param [_action, -1];
if (!_refresh && {_ownPanel > 0} && {ctrlShown (_mccdialog displayCtrl _ownPanel)}) exitWith {(_mccdialog displayCtrl _ownPanel) ctrlShow false};
MCC_GUI1initDone = false;
//------------------------------------------------------------------------------------ Close all open boxes -------------------------------------------------------------------------------
for "_i" from 500 to 518 step 1 do
{
	(_mccdialog displayCtrl _i) ctrlShow false;
};
(_mccdialog displayCtrl 521) ctrlShow false;

if (_action == 18) exitWith
{
	(_mccdialog displayCtrl 521) ctrlShow true;
	[] call MCCMK_fnc_paradropPanel;
};

//-------------------------------------------------------------------------------------Weather----------------------------------------------------------------------------------------------
if (_action == 0) exitWith
{
	_control = (_mccdialog displayCtrl 501);
	_control ctrlShow true;

	(_mccdialog displayCtrl 10) sliderSetRange [0, 1];
	(_mccdialog displayCtrl 11) sliderSetRange [0, 1];
	(_mccdialog displayCtrl 12) sliderSetRange [0, 1];
	(_mccdialog displayCtrl 13) sliderSetRange [0, 1];
	(_mccdialog displayCtrl 14) sliderSetRange [0, 1];

	(_mccdialog displayCtrl 10) sliderSetPosition fog;
	(_mccdialog displayCtrl 11) sliderSetPosition rain;
	(_mccdialog displayCtrl 12) sliderSetPosition overcast;
	(_mccdialog displayCtrl 13) sliderSetPosition waves;
	(_mccdialog displayCtrl 14) sliderSetPosition windStr;
	["open"] call MCCMK_fnc_weatherPanel;	//(MK) its two drop-downs
};

//-------------------------------------------------------------------------------------Time----------------------------------------------------------------------------------------------
if (_action == 1) exitWith
{
	_control = (_mccdialog displayCtrl 502);
	_control ctrlShow true;

	//--------------------------------------Fill index--------------------------------------------------------------------------
	_comboBox = (_mccdialog displayCtrl 15);		// MONTH
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_comboBox lbAdd _displayname;
	} foreach MCC_months_array;
	_comboBox lbSetCurSel (date select 1)-1;

	_comboBox = (_mccdialog displayCtrl 16);		// Day
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x];
		_comboBox lbAdd _displayname;
	} foreach MCC_days_array;
	_comboBox lbSetCurSel (date select 2)-1;

	_comboBox = (_mccdialog displayCtrl 17);		//  Year
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x];
		_comboBox lbAdd _displayname;
	} foreach [1990,1991,1992,1993,1994,1995,1996,1997,1998,1999,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015,2016,2017,2018,2019,2020,2021,2022,2023,2024,2025,2026,2027,2028,2029,2030];
	_comboBox lbSetCurSel ((date select 0)-1990);

	_comboBox = (_mccdialog displayCtrl 18);		// HOUR
	lbClear _comboBox;
	{
		_displayname = if (_x < 10) then {format ["0%1",_x]} else {format ["%1",_x]};
		_comboBox lbAdd _displayname;
	} foreach MCC_hours_array;
	_comboBox lbSetCurSel (date select 3);

	_comboBox = (_mccdialog displayCtrl 19);		// Minutes
	lbClear _comboBox;
	{
		_displayname = if (_x < 10) then {format ["0%1",_x]} else {format ["%1",_x]};
		_comboBox lbAdd _displayname;
	} foreach MCC_minutes_array;
	_comboBox lbSetCurSel (date select 4);
};

//-------------------------------------------------------------------------------------RESPWAN----------------------------------------------------------------------------------------------
if (_action == 2) exitWith
{
	_control = (_mccdialog displayCtrl 503);
	_control ctrlShow true;

	//--------------------------------------Fill index--------------------------------------------------------------------------
	_comboBox = (_mccdialog displayCtrl 21);		// FOB
	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach ["HQ","F.O.B"];
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 201212);		// Teleport

	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach ["None","Teleport","Paradrop","HALO"];
	[_comboBox, 1] call MCC_fnc_comboRemember;
};

//-------------------------------------------------------------------------------------DEBUG----------------------------------------------------------------------------------------------
if (_action == 3) exitWith
{
	_control = (_mccdialog displayCtrl 504);
	_control ctrlShow true;
};

//-------------------------------------------------------------------------------------CAS----------------------------------------------------------------------------------------------
if (_action == 4) exitWith
{
	_control = (_mccdialog displayCtrl 500);
	_control ctrlShow true;

	//--------------------------------------CAS--------------------------------------------------------------------------

	[] call MCCMK_fnc_casAirList;
};

//-------------------------------------------------------------------------------------Artillery----------------------------------------------------------------------------------------------
if (_action == 5) exitWith
{
	_control = (_mccdialog displayCtrl 505);
	_control ctrlShow true;

	//---------------------------------Artillery----------------------------------------------------------------------------
	_comboBox = (_mccdialog displayCtrl 30);		// Artillery Type
		lbClear _comboBox;
		{
			_displayname = format ["%1",_x select 0];
			_comboBox lbAdd _displayname;
		} foreach MCC_artilleryTypeArray;
		[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 31);		//Artillery Spread
		lbClear _comboBox;
		{
			_displayname = format ["%1",_x select 0];
			_comboBox lbAdd _displayname;
		} foreach MCC_artillerySpreadArray;
		[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 32);		//Artillery Number
	lbClear _comboBox;
	for "_i" from 1 to 50 do
	{
		_displayname = str _i;
		_comboBox lbAdd _displayname;
	};
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 33);		//Artillery Delay
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["0","20 sec","40 sec","1 min","80  sec","100  sec","2 min","140 sec","160 sec","3 min"];
	[_comboBox, 0] call MCC_fnc_comboRemember;
};

//-------------------------------------------------------------------------------------SPAWN----------------------------------------------------------------------------------------------
if (_action == 6) exitWith
{
	_control = (_mccdialog displayCtrl 506);
	_control ctrlShow true;

	MCC_groupGenCurrenGroupArray = []; 		//Reset the current group
	uiNamespace setVariable ["MCCMK_classFilter", ""];	//(MK) the class search starts empty
	(_mccdialog displayCtrl 9270) ctrlSetText "";

	//Units / Groups first, then the type list that belongs to it, so with Groups remembered the group list doesn't
	//offer single units
	_comboBox = _mccdialog displayCtrl MCC_GGUNIT_TYPE;
	MCC_spawnListsBusy = true;
	lbClear _comboBox;
	{
		_displayname =  _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["Units", "Groups"];
	MCC_spawnListsBusy = false;
	_comboBox lbSetCurSel ((missionNamespace getVariable ["MCC_spawnTypeMem", 0]) min 1 max 0);
	MCC_type_index = lbCurSel _comboBox;

	//(MK) Behavior, Commandable and Empty remember their choice in the profile, saved as soon as it's changed 
	// (filling the lists selects entries, which fires the save: nothing is saved until the panel is filled - otherwise
	// the default would overwrite the remembered choice just before it is restored)
	MCCMK_memBusy = true;
	private _fnc_mem = {
		params ["_c", "_key"];
		if ((profileNamespace getVariable [_key, ""]) != "") then {[_c, _key] call MCC_fnc_consoleListMemory};
		if !(_c getVariable ["MCCMK_memEH", false]) then {
			_c setVariable ["MCCMK_memEH", true];
			_c setVariable ["MCCMK_memKey", _key];
			_c ctrlAddEventHandler ["LBSelChanged", {params ["_c"]; if (missionNamespace getVariable ["MCCMK_memBusy", false]) exitWith {}; [_c, _c getVariable ["MCCMK_memKey", ""], true] call MCC_fnc_consoleListMemory}];
		};
	};
	_comboBox = _mccdialog displayCtrl MCC_GGUNIT_BEHAVIOR;
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_index = _comboBox lbAdd _displayname;
	} foreach MCC_spawn_behaviors;
	_comboBox lbSetCurSel MCC_behavior_index;
	[_comboBox, "MCCMK_spawnBehavior"] call _fnc_mem;

	_comboBox = _mccdialog displayCtrl 3078;
	lbClear _comboBox;
	{_comboBox lbAdd _x} forEach (["No", "Yes"] + (["Yes - don't count towards food and bunks"] select {(missionNamespace getVariable ["MCCMK_allowNoUpkeep", false])}));
	_comboBox lbSetCurSel (if (missionNamespace getVariable ["MCC_spawnCommandable", true]) then {[1, 2] select ((missionNamespace getVariable ["MCCMK_allowNoUpkeep", false]) && {missionNamespace getVariable ["MCCMK_spawnNoUpkeep", false]})} else {0});
	[_comboBox, "MCCMK_spawnCommandable"] call _fnc_mem;
	if (!(missionNamespace getVariable ["MCCMK_allowNoUpkeep", false]) && {(profileNamespace getVariable ["MCCMK_spawnCommandable", ""]) == "Yes - don't count towards food and bunks"}) then {_comboBox lbSetCurSel 1};

	_comboBox = _mccdialog displayCtrl MCC_GGUNIT_EMPTY;
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_comboBox lbAdd _displayname;
	} foreach MCC_spawn_empty;
	_comboBox lbSetCurSel MCC_empty_index;
	[_comboBox, "MCCMK_spawnEmpty"] call _fnc_mem;

	//(MK) Start: Flying / Landed (aircraft)
	_comboBox = _mccdialog displayCtrl 3091;
	lbClear _comboBox;
	{_comboBox lbAdd _x} forEach ["Flying", "Landed", "On water"];
	_comboBox lbSetCurSel (missionNamespace getVariable ["MCCMK_spawnStart", [0, 1] select (missionNamespace getVariable ["MCCMK_spawnLanded", false])]);
	[_comboBox, "MCCMK_spawnStart"] call _fnc_mem;
	//(MK) On water only for a class that floats: the Start box follows the chosen Class
	private _clsBox = _mccdialog displayCtrl 3011;
	if !(_clsBox getVariable ["MCCMK_startEH", false]) then {
		_clsBox setVariable ["MCCMK_startEH", true];
		_clsBox ctrlAddEventHandler ["LBSelChanged", {["panel"] spawn MCCMK_fnc_spawnStartRefresh}];
	};
	["panel"] spawn MCCMK_fnc_spawnStartRefresh;
	_comboBox = _mccdialog displayCtrl 3097;
	lbClear _comboBox;
	{_comboBox lbAdd _x} forEach ["Default", "Off when parked", "DRL"];
	_comboBox lbSetCurSel ((["", "parked", "drl"] find (missionNamespace getVariable ["MCCMK_spawnLights", ""])) max 0);
	[_comboBox, "MCCMK_spawnLights"] call _fnc_mem;
	MCCMK_memBusy = false;

	_comboBox =(_mccdialog displayCtrl 0);		//fill zone locations
	lbClear _comboBox;
	{
		_displayname = _x select 0;
		_comboBox lbAdd _displayname;
	} foreach MCC_ZoneLocation;
	_comboBox lbSetCurSel mcc_hc;	//MCC_ZoneLocation_index;

	MCC_spawnListsBusy = false;
	isNil {["open"] call MCC_fnc_spawnLists};	//Branch and Class for the type now shown (unscheduled: not paused half way)
	[] spawn {{uiSleep _x; isNil {["sync"] call MCC_fnc_spawnLists}} forEach [0.15, 0.6]};
	{
		private _c = _mccdialog displayCtrl _x;
		if !(_c getVariable ["MCC_spawnSyncEH", false]) then {
			_c setVariable ["MCC_spawnSyncEH", true];
			_c ctrlAddEventHandler ["SetFocus", {isNil {["sync"] call MCC_fnc_spawnLists}}];
			_c ctrlAddEventHandler ["MouseButtonDown", {isNil {["sync"] call MCC_fnc_spawnLists}}];
		};
	} forEach [3010, 3011];
	private _ct = _mccdialog displayCtrl MCC_GGUNIT_TYPE;
	if !(_ct getVariable ["MCC_spawnTypeEH", false]) then {
		_ct setVariable ["MCC_spawnTypeEH", true];
		_ct ctrlAddEventHandler ["LBSelChanged", {params ["_c", "_i"]; isNil {["type", _i] call MCC_fnc_spawnLists}}];
	};
	if (mcc_delayed_spawn) then {(_mccdialog displayCtrl 3022) cbSetChecked true};
	if (mcc_caching) then {(_mccdialog displayCtrl 3023) cbSetChecked true};
	(_mccdialog displayCtrl 3022) ctrlRemoveAllEventHandlers "CheckedChanged";
	(_mccdialog displayCtrl 3022) ctrlAddEventHandler ["CheckedChanged", {mcc_delayed_spawn = (_this select 1) == 1}];
	(_mccdialog displayCtrl 3023) ctrlRemoveAllEventHandlers "CheckedChanged";
	(_mccdialog displayCtrl 3023) ctrlAddEventHandler ["CheckedChanged", {mcc_caching = (_this select 1) == 1}];
};

//-------------------------------------------------------------------------------------EVAC----------------------------------------------------------------------------------------------
if (_action == 7) exitWith
{
	_control = (_mccdialog displayCtrl 507);
	_control ctrlShow true;

	//--------------------------------------------------------EVAC Settings---------------------------------------------------------
	//(MK) the evac panel's own scope list (the bar's choices), on the one chosen last (profile)
	_comboBox = _mccdialog displayCtrl 94903;
	if ((lbSize _comboBox) == 0) then {
		{_comboBox lbAdd _x} forEach ["Faction only", "Faction + DLC", "Faction + mods", "Faction + DLC + mods", "Whole side", "All sides"];
	};
	_comboBox lbSetCurSel (((profileNamespace getVariable ["MCCMK_evacScope", 2]) max 0) min 5);
	//(MK) EVAC type: filled with the faction's editor categories by MCC_fnc_evacFillClass
	[] call MCC_fnc_evacFillFactions;
	[] call MCC_fnc_evacFillClass;

	_comboBox = (_mccdialog displayCtrl 44);		//fill combobox Fly in Hight
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x  select 0];
		_index = _comboBox lbAdd _displayname;
	} foreach MCC_evacFlyInHight_array;
	uiNamespace setVariable ["MCCMK_ehsQuiet", true];
	//(MK) the Flight Height chosen last, kept in the profile
	_comboBox lbSetCurSel (profileNamespace getVariable ["MCCMK_evacFlyIdx", MCC_evacFlyInHight_index]);
	if !(_comboBox getVariable ["MCCMK_flyMem", false]) then {
		_comboBox setVariable ["MCCMK_flyMem", true];
		_comboBox ctrlAddEventHandler ["LBSelChanged", {
			params ["_c", "_i"];
			if (_i >= 0 && {!(uiNamespace getVariable ["MCCMK_ehsQuiet", false])}) then {MCC_evacFlyInHight_index = _i; profileNamespace setVariable ["MCCMK_evacFlyIdx", _i]};
		}];
	};
	uiNamespace setVariable ["MCCMK_ehsQuiet", false];
	["hook", [_comboBox, "fly", 44]] call MCCMK_fnc_evacHeightSet;
	["show", [_mccdialog, 44]] call MCCMK_fnc_evacHeightSet;

	_evacVehicles = missionNamespace getvariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide],[]];
	[] call MCC_fnc_evacPanelRefresh;
	if !(missionNamespace getVariable ["MCC_evacPanelLoop", false]) then {
		MCC_evacPanelLoop = true;
		[] spawn {
			disableSerialization;
			private _last = [];
			while {!isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]) && {ctrlShown ((uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]) displayCtrl 507)}} do {
				private _sig = (missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []]) apply {[_x, alive _x, alive (driver _x)]};
				if !(_sig isEqualTo _last) then {_last = _sig; [] call MCC_fnc_evacPanelRefresh};
				sleep 1;
			};
			MCC_evacPanelLoop = false;
			if (missionNamespace getVariable ["MCC_evacSpawnPending", false]) then {onMapSingleClick ""; MCC_evacSpawnPending = false};
		};
	};

	//Change evac type by vehicle class
	if (count _evacVehicles > (missionNameSpace getvariable ["MCC_evacVehicles_index",0])-1 && ((missionNameSpace getvariable ["MCC_evacVehicles_index",0]) >= 0)) then {
		private _insetionArray = [];
		private _type = nil;
		_insetionArray = ["Move","RTB"];	//(MK) a car or boat: the plain move order, and RTB
		(_mccdialog displayCtrl 44) ctrlShow (missionNamespace getVariable ["MCCMK_evacCatFlies", true]);	//(MK) shown while the Type chosen flies - Spawn uses it
		_type = _evacVehicles select (missionNameSpace getvariable ["MCC_evacVehicles_index",0]);

		if (isnil "_type") exitWith {};

		//Case we choose aircrft
		if ([_type] call MCCMK_fnc_evacFlies) then
		{
			_insetionArray = ["Infil","Exfil","Move","Precise Move","Land","Land (engine on)","Sling load","Sling load drop","RTB","Fast-Rope","Rope extraction","Paradrop","Smoke Signal","Helocasting(Water)","Water landing (engine on)","Water landing (engine off)"];
			(_mccdialog displayCtrl 44) ctrlShow true;
		};

		_comboBox = (_mccdialog displayCtrl 43);					//Adjust insertion type by evac type
		lbClear _comboBox;
		{
			_displayname = _x;
			_index = _comboBox lbAdd _displayname;
		} foreach ([_insetionArray, _type] call MCCMK_fnc_evacVtolList);	//(MK) a VTOL plane: no hover orders
		[_comboBox] call MCCMK_fnc_evacInfilTips;
		//(MK) back on the insertion chosen last (a refill is not a choice)
		uiNamespace setVariable ["MCCMK_evacInsQuiet", true];
		[_comboBox, "MCC_mccEvacInsertion"] call MCC_fnc_consoleListMemory;
		uiNamespace setVariable ["MCCMK_evacInsQuiet", false];
	};
};

//-------------------------------------------------------------------------------------IED----------------------------------------------------------------------------------------------
if (_action == 8) exitWith
{
	#define MCC_TRAPS_TYPE 2007
	#define MCC_TRAPS_OBJECT 2008
	#define MCC_TRAPS_EXPLOSIN_SIZE 2009
	#define MCC_TRAPS_EXPLOSIN_TYPE 2010
	#define MCC_TRAPS_TARGET_FACTION 2011
	#define MCC_TRAPS_JAMMABLE 2012
	#define MCC_TRAPS_DISARM 2013
	#define MCC_TRAPS_TRIGGER 2014
	#define MCC_TRAPS_PROXIMITY 2015
	#define MCC_TRAPS_AMBUSH 2016

	_control = (_mccdialog displayCtrl 508);
	_control ctrlShow true;

	//--------------------------------------------------------TRAPS Settings---------------------------------------------------------
	_comboBox = _mccdialog displayCtrl MCC_TRAPS_PROXIMITY;		//fill combobox IED Prox
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x];
		_index = _comboBox lbAdd _displayname;
	} foreach MCC_ied_proxArray;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_TARGET_FACTION;		//fill combobox IED Target
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x];
		_index = _comboBox lbAdd _displayname;
	} foreach MCC_ied_targetArray;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_TYPE;		//fill combobox IED Type
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["Small objects", "Medium objects", "Wrecks", "Hidden IED", "Mine Fields", "Ammoboxes", "Cars", "Armed Civilians","Suicide bombers"];
	if !(_comboBox getVariable ["MCC_iedTypeEH", false]) then {
		_comboBox setVariable ["MCC_iedTypeEH", true];
		_comboBox ctrlAddEventHandler ["LBSelChanged", {[0] execVM ((missionNamespace getVariable ["MCC_path", "\mcc_sandbox_mod\"]) + "mcc\fnc\ied\scripts\trap_change.sqf")}];
	};
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_EXPLOSIN_SIZE;		//fill combobox IED Explosion size
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["Small", "Medium", "Large"];
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_EXPLOSIN_TYPE;		//fill combobox IED Explosion type
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["Deadly", "Disabling", "Fake", "No Explosion"];
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_DISARM;		//fill combobox IED Disarm time
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["10 Sec", "20 Sec", "30 Sec", "40 Sec", "50 Sec", "1 Min", "2 Min", "3 Min", "4 Min", "5 Min"];
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_JAMMABLE;		//fill combobox IED Jameable
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["True", "False"];
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_TRIGGER;		//fill combobox IED Trigger Type
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ["Proximity", "Radio - Spotter", "Mission maker only","Mini-Game(Proximity)","Mini-Game(Manual)"];
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRAPS_AMBUSH;		//fill combobox IED Ambush group
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 3];
		_index = _comboBox lbAdd _displayname;
	} foreach GEN_INFANTRY;
	_index = _comboBox lbAdd "Spotter - Civilian";
	_index = _comboBox lbAdd "Spotter - Camouflaged";
	[_comboBox, 0] call MCC_fnc_comboRemember;
};
//-------------------------------------------------------------------------------------CONVOY----------------------------------------------------------------------------------------------
if (_action == 9) exitWith
{
	_control = (_mccdialog displayCtrl 509);
	_control ctrlShow true;

	//------------------------------------------Convoy Generator--------------------------------------------------------
	//(MK) the cars A to Z, "None" last; each row's value is its place in U_GEN_CAR ("None": one past the end, as before),
	// read by make_convoy_WP and the Garage buttons; the remembered choice (MCC_convoyCar<n>Index) is that place
	private _fnConvoyCars = {
		params ["_cb", "_want"];
		lbClear _cb;
		private _rows = [];
		{_rows pushBack [_x, _forEachIndex]} forEach U_GEN_CAR;
		{
			private _i = _cb lbAdd format ["%1", ((_x select 0) select 3) select 0];
			_cb lbSetPicture [_i, ((_x select 0) select 3) select 1];
			_cb lbSetValue [_i, _x select 1];
		} forEach ([_rows, [], {toLower format ["%1", ((_x select 0) select 3) select 0]}] call BIS_fnc_sortBy);
		_cb lbSetValue [_cb lbAdd "None", count U_GEN_CAR];
		private _s = 0;
		for "_r" from 0 to ((lbSize _cb) - 1) do {if ((_cb lbValue _r) == _want) exitWith {_s = _r}};
		_cb lbSetCurSel _s;
	};
	_comboBox = (_mccdialog displayCtrl 50);		//fill combobox Car1
	[_comboBox, MCC_convoyCar1Index] call _fnConvoyCars;

	_comboBox =  (_mccdialog displayCtrl 51);		//fill combobox Car2
	[_comboBox, MCC_convoyCar2Index] call _fnConvoyCars;

	_comboBox =  (_mccdialog displayCtrl 52);		//fill combobox Car3
	[_comboBox, MCC_convoyCar3Index] call _fnConvoyCars;

	_comboBox =  (_mccdialog displayCtrl 53);		//fill combobox Car4
	[_comboBox, MCC_convoyCar4Index] call _fnConvoyCars;

	_comboBox =  (_mccdialog displayCtrl 54);		//fill combobox Car5
	[_comboBox, MCC_convoyCar5Index] call _fnConvoyCars;

	_comboBox =  (_mccdialog displayCtrl 55);;		//fill combobox HVT
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_index = _comboBox lbAdd _displayname;
	} foreach MCC_convoyHVT;
	_comboBox lbSetCurSel MCC_convoyHVTIndex;

	_comboBox =  (_mccdialog displayCtrl 56);;		//fill combobox HVT car
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_index = _comboBox lbAdd _displayname;
	} foreach MCC_convoyHVTcar;
	_comboBox lbSetCurSel MCC_convoyHVTCarIndex;
};

//-------------------------------------------------------------------------------------Markers----------------------------------------------------------------------------------------------
if (_action == 10) exitWith
{
	_control = (_mccdialog displayCtrl 511);
	_control ctrlShow true;

	//------------------------------------------------Markers-------------------------------------------------------
	_comboBox =(_mccdialog displayCtrl 3051);		//fill Markers Colors 1
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_comboBox lbAdd _displayname;
	} foreach MCC_colorsarray;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 3053);		//fill Markers Shape
	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach MCC_shapeMarker;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox =(_mccdialog displayCtrl 3054);		//fill Markers Brush
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_index = _comboBox lbAdd _displayname;
		_pic = (_x select 1);
		if (!isnil "_pic") then {_comboBox lbsetpicture [_index, _x select 1]};
	} foreach MCC_brushesarray;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 3052);		//fill Markers Type
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_index = _comboBox lbAdd _displayname;
		_pic = (_x select 1);
		if (!isnil "_pic") then {_comboBox lbsetpicture [_index, _x select 1]};
	} foreach MCC_markerarray;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = (_mccdialog displayCtrl 3049);		//fill Available Markers
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach (missionNamespace getVariable ["MCC_activeMarkers",[]]);
	[_comboBox, 0] call MCC_fnc_comboRemember;
};

//-------------------------------------------------------------------------------------Briefing----------------------------------------------------------------------------------------------
if (_action == 11) exitWith
{
	_control = (_mccdialog displayCtrl 512);
	_control ctrlShow true;
};

//-------------------------------------------------------------------------------------TASKS------------------------------------------------------------------------------
if (_action == 12) exitWith {
	_control = (_mccdialog displayCtrl 513);
	_control ctrlShow true;

	//---------------------------------------------------Taskss--------------------------------------------------------
	_comboBox = (_mccdialog displayCtrl 3058);		//fill Tasks
	lbClear _comboBox;
	{
		_index = _comboBox lbAdd (_x select 0);
		_comboBox lbsetpicture [_index, [([_x select 1] call BIS_fnc_taskType)] call BIS_fnc_taskTypeIcon];
	} foreach (missionNameSpace getVariable ["MCC_tasks",[]]);
	[_comboBox, 0] call MCC_fnc_comboRemember;

	#define MCC_TASKS_ICON 30581
	_comboBox = (_mccdialog displayCtrl MCC_TASKS_ICON);		//fill Tasks
	lbClear _comboBox;
	{
		_index = _comboBox lbAdd (configName _x );
		_comboBox lbsetpicture [_index, (getText (_x >> "icon"))];
	} foreach ("true" configClasses (configfile >> "CfgTaskTypes"));
	[_comboBox, 0] call MCC_fnc_comboRemember;
};

//-------------------------------------------------------------------------------------JUKEBOX----------------------------------------------------------------------------------------------
if (_action == 13) exitWith {
	_control = (_mccdialog displayCtrl 514);
	_control ctrlShow true;

	//--------------------------------------------------Jukebox---------------------------------------------------------------------------
	#define MCC_JUKEBOX_VOLUME 3059
	#define MCC_JUKEBOX_TRACK 3060
	#define MCC_JUKEBOX_ACTIVATE 3061
	#define MCC_JUKEBOX_CONDITION 3062
	#define MCC_JUKEBOX_ZONE 3063

	private _trackArray = [];
	private _tracksCfg = configNull;
	private _track = configNull;
	private _cfgname = "";
	private _cfgclass = "";
	_trackArray = [];

	_tracksCfg = if (missionNamespace getvariable ["MCC_jukeboxMusic",true]) then {[missionConfigFile >> "CfgMusic",configFile >> "CfgMusic"]} else {[missionConfigFile >> "CfgSounds",ConfigFile >> "CfgSounds",configFile >> "CfgSFX"]};

	{
		for "_i" from 0 to ((count _x) - 1) do {
			_track = _x select _i;
			if (isClass _track) then {
				_cfgname = getText (_track >> "name");
				_cfgclass = configName(_track);
				_trackArray pushBack [_cfgname,_cfgclass,_foreachindex];
			};
		};
	} forEach _tracksCfg;


	//fill combobox music tracks
	_comboBox = _mccdialog displayCtrl MCC_JUKEBOX_TRACK;
	lbClear _comboBox;

	{
		_displayname = format ["%1",_x select 0];
		_comboBox lbAdd _displayname;
		_comboBox lbSetData [_foreachindex,_x select 1];
	} foreach _trackArray;
	_comboBox lbSetCurSel (missionNamespace getVariable ["MCC_musicTracks_index",0]);

	_comboBox = _mccdialog displayCtrl MCC_JUKEBOX_ACTIVATE; //fill combobox Activate by

	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach MCC_musicActivateby_array;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_JUKEBOX_CONDITION; //fill combobox Condition
	lbClear _comboBox;
	{
		_displayname =_x;
		_comboBox lbAdd _displayname;
	} foreach MCC_musicCond_array;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_JUKEBOX_ZONE; //fill combobox zone's numbers
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x];
		_comboBox lbAdd _displayname;
	} foreach (missionNamespace getVariable ["MCC_zones_numbers",[]]);
	_comboBox lbSetCurSel MCC_zone_index;

	sliderSetRange [MCC_JUKEBOX_VOLUME, 0, 1];
	sliderSetPosition [MCC_JUKEBOX_VOLUME, musicVolume];	//right = loud
};

//-------------------------------------------------------------------------------------JUKEBOX----------------------------------------------------------------------------------------------
if (_action == 14) exitWith
{
	_control = (_mccdialog displayCtrl 515);
	_control ctrlShow true;

	//--------------------------------------------------TRIGGERS---------------------------------------------------------------------------
	#define MCC_TRIGGERS_ACTIVATE 3064
	#define MCC_TRIGGERS_CONDITION 3065
	#define MCC_TRIGGERS_SHAPE 3066
	#define MCC_TRIGGERS_LIST 3067
	#define MCC_TRIGGERS_NAME 3068
	#define MCC_TRIGGERS_TIME_MIN 3071
	#define MCC_TRIGGERS_TIME_MAX 3072
	#define MCC_TRIGGERS_STAT_COND 3073
	#define MCC_TRIGGERS_STAT_DEACTIVE 3075

	//--------------------------------------------------Triggers---------------------------------------------------------------------------
	_comboBox = _mccdialog displayCtrl MCC_TRIGGERS_ACTIVATE; //fill combobox Activate by

	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach MCC_musicActivateby_array;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRIGGERS_CONDITION; //fill combobox Condition

	lbClear _comboBox;
	{
		_displayname =_x;
		_comboBox lbAdd _displayname;
	} foreach MCC_musicCond_array;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRIGGERS_SHAPE;		//fill combobox Trigger Shape
	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach MCC_shapeMarker;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	_comboBox = _mccdialog displayCtrl MCC_TRIGGERS_LIST;		//fill combobox Active triggers
	lbClear _comboBox;
	{
		_displayname = _x select 0;
		_comboBox lbAdd _displayname;
	} foreach MCC_triggers;
	[_comboBox, 0] call MCC_fnc_comboRemember;
};

//-------------------------------------------------------------------------------------CLIENT SIDE----------------------------------------------------------------------------------------------
if (_action == 15) exitWith
{
	_control = (_mccdialog displayCtrl 516);
	_control ctrlShow true;

	#define MCCVIEWDISTANCE 1006
	#define MCCGRASSDENSITY 1007

	//----------------------------------------------------------Client Side settings----------------------------------------------------------------------------

	_comboBox = _mccdialog displayCtrl MCCGRASSDENSITY;		//fill combobox Grass
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x select 0];
		_comboBox lbAdd _displayname;
	} foreach MCC_grass_array;
	_comboBox lbSetCurSel (MCC_terrainPref select 0);

	_comboBox = _mccdialog displayCtrl MCCVIEWDISTANCE;		//fill combobox View distance
	lbClear _comboBox;
	{
		_displayname = format ["%1",_x];
		_comboBox lbAdd _displayname;
	} foreach MCC_view_array;
	_comboBox lbSetCurSel (MCC_terrainPref select 1); // set viewdistance index to current vd

	sleep 1;
	MCC_GUI1initDone = true;
};

//-------------------------------------------------------------------------------------AIRDROP----------------------------------------------------------------------------------------------
if (_action == 16) exitWith
{
	_control = (_mccdialog displayCtrl 517);
	_control ctrlShow true;

	#define MCC_AIRDROPTYPE 1031
	#define MCC_airdropArray 1033

	if (isNil "MCCMK_adMem") then {MCCMK_adMem = createHashMap};
	[] call MCCMK_fnc_airdropAirList;

	private _mode = MCCMK_adMem getOrDefault ["mode", 0];
	missionNamespace setVariable ["MCC_airdropIsParachute", _mode];
	(_mccdialog displayCtrl 1037) lbSetCurSel _mode;
	for "_i" from 1033 to 1036 do {(_mccdialog displayCtrl _i) ctrlShow (_mode == 0)};
	//(MK) Taru Pod last chosen: back to it (once the panel's lists are filled)
	if (MCCMK_adMem getOrDefault ["pod", false]) then {
		(_mccdialog displayCtrl 1037) lbSetCurSel 2;
		[] spawn {uiSleep 0.1; [true] call MCCMK_fnc_airdropPodMode};
	} else {[false] call MCCMK_fnc_airdropPodMode};

	_comboBox = _mccdialog displayCtrl MCC_AIRDROPTYPE;		//Airdrop Type
	if !(_comboBox getVariable ["MCC_airdropListEH", false]) then {
		_comboBox setVariable ["MCC_airdropListEH", true];
		_comboBox ctrlAddEventHandler ["LBSelChanged", {
			[_this select 1] call MCCMK_fnc_airdropList;
		}];
	};
	[-1, true] call MCCMK_fnc_airdropList;	//(MK) Type: editor categories, Ammo and (Slingload) Taru Pods, A to Z
	{
		private _c = _mccdialog displayCtrl _x;
		if !(_c getVariable ["MCC_airdropSyncEH", false]) then {
			_c setVariable ["MCC_airdropSyncEH", true];
			_c ctrlAddEventHandler ["SetFocus", {[-2] call MCCMK_fnc_airdropList}];
			_c ctrlAddEventHandler ["MouseButtonDown", {[-2] call MCCMK_fnc_airdropList}];
		};
	} forEach [1032, 1035, 1038];
	if !(_mccdialog getVariable ["MCC_airdropSyncDispEH", false]) then {
		_mccdialog setVariable ["MCC_airdropSyncDispEH", true];
		{
			_mccdialog displayAddEventHandler [_x, {
				private _d = _this select 0;
				if (ctrlShown (_d displayCtrl 517)) then {[] spawn {uiSleep 0.1; isNil {[-2] call MCCMK_fnc_airdropList}}};
			}];
		} forEach ["MouseButtonUp", "KeyUp"];
	};

	_comboBox = _mccdialog displayCtrl MCC_airdropArray;		//Airdrop Current Airdrop
	lbClear _comboBox;
	{
		if (!isnil "_x") then
		{
			_displayname = getText(configFile >> "CfgVehicles" >> _x >> "displayname") ;
			_comboBox lbAdd _displayname;
		};
	} foreach MCC_airDropArray;
	[_comboBox, 0] call MCC_fnc_comboRemember;

	[] call MCCMK_fnc_airdropList;
};

//-------------------------------------------------------------------------------------DELETE----------------------------------------------------------------------------------------------
if (_action == 17) exitWith
{
	_control = (_mccdialog displayCtrl 518);
	_control ctrlShow true;

	#define MCCDELETEBRUSH 1030

	_comboBox = _mccdialog displayCtrl MCCDELETEBRUSH;		//Delete Brush
	lbClear _comboBox;
	{
		_displayname = _x;
		_comboBox lbAdd _displayname;
	} foreach ["Delete All",
			  "Delete All Units",
			  "Delete Man",
			  "Delete Vehicles",
			  "Delete Tanks",
			  "Delete Air",
			  "Delete Ammoboxs",
			  "Delete Markers",
			  "Lights (Off)",
			  "Lights (On)",
			  "Lock Doors (All)",
			  "Unlock Doors(All)",
			  "Lock Doors (Random)",
			  "Atmosphere - Warzone",
			  "Atmosphere - Sandstorm",
			  "Atmosphere - Blizzard",
			  "Atmosphere - Snow",
			  "Atmosphere - Heatwave",
			  "Atmosphere - Clear",
			  "Remove N/V from units",
			  "Add Flashlights to all units",
			  "Delete Bodies"];
	[_comboBox, 0] call MCC_fnc_comboRemember;
};

sleep 1;
MCC_GUI1initDone = true;
