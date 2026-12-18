//Initialize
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

#define FACTIONCOMBO 1001
#define CIVILIANFACTIONCOMBO 6022
#define MCC_MWAnimalsIDC 6023
#define MCC_MCC_MWMusicIDC 6024

private _playersNumber = 0;
private _difficulty = 0;
private _totalEnemyUnits = 0;
private _isCQB = false;
private _check = [];
private _minObjectivesDistance = 0;
private _maxObjectivesDistance = 0;
private _enemySide = "";
private _enemyfaction = nil;
private _sidePlayer = sideUnknown;
private _factionPlayer = "";
private _obj1 = "";
private _obj2 = "";
private _obj3 = "";
private _wholeMap = [];
private _armor = [];
private _vehicles = [];
private _stealth = [];
private _isIED = [];
private _isAS = false;
private _isRoadblocks = false;
private _isCiv = false;
private _weatherChange = 0;
private _isSB = false;
private _preciseMarkers = false;
private _reinforcement = 0;
private _artillery = 0;
private _civFaction = "";
private _playMusic = 0;
private _animals = false;
private _markers = [];

//MCC_MWAnimalsIndex MCC_MWBattleGroundIndex MCC_MWMusicIndex
if (isnil "MCC_MWisGenerating") then {MCC_MWisGenerating = false};
MCC_mcc_screen = 2;
if (MCC_MWisGenerating) exitWith {systemchat "MCC is already generating a mission. Please try again later."};
MCC_MWisGenerating = true;

//Get params
_playersNumber 		= round ((sliderPosition  MCC_MWPlayersIDC) + 1);
_civFaction			= (U_FACTIONSCIV select (lbCurSel CIVILIANFACTIONCOMBO)) select 2;
private _contentMode = ((profileNamespace getVariable ["MCC_MWContentIndex", 1]) max 0) min 4;
private _civContentMode = ((profileNamespace getVariable ["MCC_MWCivContentIndex", 1]) max 0) min 4;
_playMusic			=  profileNamespace getVariable ["MCC_MWMusicIndex",0];
_difficulty 		= ((profileNamespace getVariable ["MCC_MWDifficultyIndex",0])+1) * 2;		//each player == 3 enemy players multiply by difficulty
_stealth 			= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWStealthIndex",2]);
_isIED 				= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWIEDIndex",2]);
_isSB 				= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWSBIndex",2]);
_isAS 				= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWArmedCiviliansIndex",2]);
_isRoadblocks 		= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWRoadBlockIndex",2]);
missionNamespace setVariable ["MCC_MWDronesNext", (profileNamespace getVariable ["MCC_MWDronesIndex",1]) == 1];
publicVariableServer "MCC_MWDronesNext";
missionNamespace setVariable ["MCC_MWRewardNext", [_playersNumber, profileNamespace getVariable ["MCC_MWDifficultyIndex",0]]];
publicVariableServer "MCC_MWRewardNext";
_armor 				= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWArmorIndex",2]);
_vehicles 			= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWVehiclesIndex",2]);
_animals 			= [false,true,([true,false] call BIS_fnc_selectRandom)] select (profileNamespace getVariable ["MCC_MWAnimalsIndex",2]);
_wholeMap 			= [true,false] select (profileNamespace getVariable ["MCC_MWAreaIndex",0]);
_markers 			= [false,true] select (profileNamespace getVariable ["MCC_MWDebugIndex",0]);
//(MK) Objectives Markers: Precise / Fading / Area (an older saved "Area" kept). Fading: precise, the 3D task icon
// follows the difficulty's waypoint setting - sent to the server for MCC_fnc_MWCreateTask
private _mkIdx = (profileNamespace getVariable ["MCCMK_MWMarkersIndex", [0, 2] select ((profileNamespace getVariable ["MCC_MWPreciseMarkersIndex", 0]) == 1)]);
_preciseMarkers 	= _mkIdx < 2;
MCCMK_MWIconsFade = _mkIdx == 1;
publicVariableServer "MCCMK_MWIconsFade";

_weatherChange		= lbCurSel MCC_MWWeatherComboIDC;
_reinforcement		= (lbCurSel MCC_MWReinforcementIDC);
_artillery			= (lbCurSel MCC_MWArtilleryIDC);

//CQB
switch (lbCurSel MCC_MWCQBIDC) do
	{
		case 0:
		{
			_isCQB 	=  false;
			_isCiv	=  false;
		};

		case 1:
		{
			_isCQB 	=  true;
			_isCiv	=  false;
		};

		case 2:
		{
			_isCQB 	=  true;
			_isCiv	=  true;
		};

		case 3:
		{
			_isCQB 	=  [true,false] call BIS_fnc_selectRandom;
			_isCiv	=  [true,false] call BIS_fnc_selectRandom;
		};
	};

//Objectives
_obj1 				= MCC_MWMissionType select (lbCurSel MCC_MWObjective1IDC);
_obj2 				= MCC_MWMissionType select (lbCurSel MCC_MWObjective2IDC);
_obj3 				= MCC_MWMissionType select (lbCurSel MCC_MWObjective3IDC);

//Player depends parmas
_sidePlayer 		= side player;
_factionPlayer 		= faction player;
//The Mission Generator's own enemy faction (not the console faction, which is the player's side for supports)
private _mwFaction = call MCC_fnc_MWEnemyFaction;
_enemySide			= if (_mwFaction != "") then {["EAST", "WEST", "GUER", "CIV"] select ([_mwFaction] call MCC_fnc_factionSide)} else {mcc_sidename};
_totalEnemyUnits 	= if ((_playersNumber * _difficulty)>10) then {(_playersNumber * _difficulty)} else {20};

_minObjectivesDistance 	= if (_isCQB) then {100} else {200};
_maxObjectivesDistance 	= (_minObjectivesDistance*1.5) + (10*_playersNumber);

//What side and faction are we fighting here,
if (typeName _enemySide == "STRING") then
{
	switch (toLower _enemySide) do
	{
		case "west": {_enemySide =  west};
		case "east": {_enemySide =  east};
		case "guer": {_enemySide =  resistance};
		case "civ": {_enemySide =  civilian};
	};
};

//Rival Side override (Mission Generator): fight the faction as East, West or Independent instead of its own side
private _sideIdx = ((profileNamespace getVariable ["MCC_MWEnemySideIndex", 0]) max 0) min 3;
if (_sideIdx > 0) then {_enemySide = [east, west, resistance] select (_sideIdx - 1)};
if (_enemySide isEqualTo _sidePlayer) exitWith {
	MCC_MWisGenerating = false;
	["MCC: the rival faction is on your own side - choose a Rival Side (East, West or Independent) in the Mission Generator."] spawn MCC_fnc_halt;
};

//What faction are we fighiting?
// (a getText result is never nil, so an empty faction is checked by its text)
_enemyfaction = "";
if (_mwFaction != "") then {_enemyfaction = _mwFaction};
if (_enemyfaction == "" && {(missionNamespace getVariable ["U_GEN_SOLDIER",[]]) isEqualType []} && {count U_GEN_SOLDIER > 0}) then {
	_enemyfaction = getText (configFile >> "CfgVehicles" >> ((U_GEN_SOLDIER select 0) param [1,""]) >> "faction");
};
if (_enemyfaction == "") exitWith
{
	if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log "MCC MW: Faction is empty"};
	MCC_MWisGenerating = false;
	["MCC: Mission Wizard Error: Faction doesn't have any units in it"] spawn MCC_fnc_halt;
};

//Build the faction's unitsArrays and send it to the server.
if (isNil "MCC_MWContentModes") then {MCC_MWContentModes = createHashMap};
MCC_MWContentModes set [toLower _civFaction, _civContentMode];
MCC_MWContentModes set [toLower _enemyfaction, _contentMode];
publicVariableServer "MCC_MWContentModes";
MCC_MWSpreadIndex = ((profileNamespace getVariable ["MCC_MWSpreadIndex", 1]) max 0) min 2;
publicVariableServer "MCC_MWSpreadIndex";
_check = [_enemyfaction, _enemySide, _contentMode] call MCC_fnc_MWCreateUnitsArray;
waituntil {_check};

//Send user custom groups to the server
MCC_customGroupsSaveMW = [];
{
	if (_enemyfaction == (_x select 0)) then
	{
		MCC_customGroupsSaveMW set [count MCC_customGroupsSaveMW, [_x select 3,_x select 4,_x select 2]];
	};
} foreach MCC_customGroupsSave;

publicVariableServer "MCC_customGroupsSaveMW";
//(MK) "Current zone" uses the zone chosen in this window's Zone list (before, the last zone drawn or updated was sent). If no
// zone that exists is chosen, the last drawn one is sent as before. This client's own values are put back after sending
// (not on the host).
private _mkZn = ["number"] call MCC_fnc_zoneList;
private _mkKeep = [mcc_zone_markposition, mcc_zone_marker_X, mcc_zone_marker_Y];
if (_mkZn > 0 && {_mkZn in ([] call MCCMK_fnc_zoneNumbers)}) then {
	private _mkSize = (missionNamespace getVariable ["mcc_zone_size", []]) param [_mkZn, [mcc_zone_marker_X, mcc_zone_marker_Y]];
	mcc_zone_markposition = mcc_zone_pos select _mkZn;
	mcc_zone_marker_X = _mkSize select 0;
	mcc_zone_marker_Y = _mkSize select 1;
};
publicVariableServer "mcc_zone_markposition";
publicVariableServer "mcc_zone_marker_X";
publicVariableServer "mcc_zone_marker_Y";
if (!isServer) then {	//(MK) on the host the server reads these same values later, so they stay set there
	mcc_zone_markposition = _mkKeep select 0;
	mcc_zone_marker_X = _mkKeep select 1;
	mcc_zone_marker_Y = _mkKeep select 2;
};

if (MCC_debug) then {systemchat format ["Total enemy units: %1", _totalEnemyUnits]};
if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC Mission Wizard total enemy Count = %1", _totalEnemyUnits]};

//------------------------------------------------------------- Here we go  Create loading text----------------------------------------------------------------
while {dialog} do {closedialog 0; sleep 0.2};
[] spawn
	{
		private _string = "";
		private _footer = [];
		private _yPos = safezoneY + 0.22 * safezoneH;
		private _giveUp = diag_tickTime + 390;	//(MK) never longer than 6.5 minutes (the builder's watchdog stops at 6)
		while {(missionNamespace getVariable ["MCC_MWisGenerating",false]) && {diag_tickTime < _giveUp}} do
		{
			for [{_x=1},{_x<=10},{_x=_x+1}]  do //Create progress bar
			{
				_footer = [_x,10] call MCC_fnc_countDownLine;
				//add header
				_string = "<t color='#E2EEE0' size='0.85' shadow='0' align='center'>" + "Building A Mission <br/>Please Wait" + "</t><br/>";
				//add _footer
				_string = _string + "<t color='#E2EEE0' size='0.85' shadow='0' align='center'>" + _footer + "</t>";
				sleep 0.1;
				[_string,0,_yPos,0.5,0,0,4] spawn BIS_fnc_dynamicText;
			};
		};
	};


//Build the mission on the server
[
	[_wholeMap, _totalEnemyUnits,  _minObjectivesDistance, _maxObjectivesDistance, _weatherChange, _preciseMarkers, _playMusic,_markers],
	[_enemySide, _enemyfaction, _sidePlayer, _factionPlayer, _civFaction],
	[_obj1, _obj2, _obj3],
	[_isCQB, _isCiv, _armor, _vehicles, _stealth, _isIED, _isAS, _isSB, _isRoadblocks, _animals],
	[_reinforcement, _artillery]
] remoteExec ["MCC_fnc_MWinitMission",2];
