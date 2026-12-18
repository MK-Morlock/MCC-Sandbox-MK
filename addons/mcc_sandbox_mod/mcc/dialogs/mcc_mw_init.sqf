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
#define MCC_MWDronesIDC 6040
#define MCC_MWWeatherComboIDC 6017
#define MCC_MCC_MWAreaComboIDC 6018
#define MCC_MWDebugComboIDC 6019
#define MCC_MWPreciseMarkersComboIDC 6020
#define MCC_MWArtilleryIDC 6021

#define CIVILIANFACTIONCOMBO 6022
#define MCC_MWAnimalsIDC 6023
#define MCC_MWBattleGroundIDC 6024
#define MCC_MCC_MWMusicIDC 6024

private _comboBox = controlNull;
private _displayname = "";
private _missionTypeIcons = [];
disableSerialization;

uiNamespace setVariable ["MCC_MWDialog", _this select 0];
[_this select 0] call MCC_fnc_consoleApply3D;	//(MK) Buttons look: the map-layers button's round picture
params ["_mccdialog"];

MCC_mcc_screen = 3;


_missionTypeIcons = missionNamespace getVariable ["MCC_MWMissionTypeIcons",[]];

_comboBox = _mccdialog displayCtrl FACTIONCOMBO;		//fill combobox CFG factions
	lbClear _comboBox;
	{
		_displayname = format ["%1(%2)",_x select 0,_x select 1];
		_comboBox lbAdd _displayname;
	} foreach U_FACTIONS;
	_comboBox lbSetCurSel ((U_FACTIONS findIf {toLower (_x select 2) == toLower (call MCC_fnc_MWEnemyFaction)}) max 0);	//the Mission Generator enemy faction

//------------------------------------------- Civilians -------------------------------------------------------------------------------------------------
_comboBox = _mccdialog displayCtrl CIVILIANFACTIONCOMBO;		//fill combobox CFG factions
	lbClear _comboBox;
	{
		_displayname = format ["%1(%2)",_x select 0,_x select 1];
		_comboBox lbAdd _displayname;
	} foreach U_FACTIONSCIV;
_comboBox lbSetCurSel ((U_FACTIONSCIV findIf {toLower (_x select 2) == toLower (missionNamespace getVariable ["MCC_MWStartCivFaction", "CIV_F"])}) max 0);

{
	_x params ["_idc", "_var"];
	private _c = _mccdialog displayCtrl _idc;
	lbClear _c;
	{_c lbAdd _x} forEach ["Faction only", "Faction + DLC", "Faction + mods", "Faction + DLC + mods", "Whole side"];
	_c lbSetCurSel (((profileNamespace getVariable [_var, 1]) max 0) min 4);
} forEach [[6027, "MCC_MWContentIndex"], [6028, "MCC_MWCivContentIndex"]];
private _sideCtrl = _mccdialog displayCtrl 6041;
lbClear _sideCtrl;
{_sideCtrl lbAdd _x} forEach ["Faction's own", "East", "West", "Independent"];
_sideCtrl lbSetCurSel (((profileNamespace getVariable ["MCC_MWEnemySideIndex", 0]) max 0) min 3);
private _spreadCtrl = _mccdialog displayCtrl 6029;
lbClear _spreadCtrl;
{_spreadCtrl lbSetTooltip [_spreadCtrl lbAdd (_x select 0), _x select 1]} forEach [["Tight", "Most forces start near the zone centre"], ["Normal", "Original MCC: forces lean towards the centre"], ["Wide", "Forces start evenly spread over the whole zone"]];
_spreadCtrl lbSetCurSel (((profileNamespace getVariable ["MCC_MWSpreadIndex", 1]) max 0) min 2);

//------------------------------------------- ZONES --------------------------------------------------------------------------------------------------
["fill"] call MCC_fnc_zoneList;

//==========================       Mission Wizard ===============================================

//Number of players
_comboBox = _mccdialog displayCtrl MCC_MWPlayersIDC;
_comboBox sliderSetRange [1, MCC_MWmaxPlayers];
//A value from the (Settings) Mission Generator module, or one changed in this session, wins over the saved profile value
_comboBox sliderSetPosition (missionNamespace getVariable ["MCC_MWPlayersSession", profileNamespace getVariable ["MCC_MWPlayersIndex",20]]);
_comboBox sliderSetSpeed [1, 1];
_comboBox ctrlSetTooltip format ["%1 players: about %2 / %3 / %4 enemies (Easy / Medium / Hard)", floor (sliderPosition _comboBox), (floor (sliderPosition _comboBox)) * 2, (floor (sliderPosition _comboBox)) * 4, (floor (sliderPosition _comboBox)) * 6];

//Stealth
_comboBox = _mccdialog displayCtrl MCC_MWStealthIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWStealthIndex",2]),true];

//Objective markers
_comboBox = _mccdialog displayCtrl MCC_MWPreciseMarkersComboIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCCMK_MWMarkersIndex", [0, 2] select ((profileNamespace getVariable ["MCC_MWPreciseMarkersIndex", 0]) == 1)]), true];	//(MK) 3 choices now (an older saved "Area" kept)

//General Markers
_comboBox = _mccdialog displayCtrl MCC_MWDebugComboIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWDebugIndex",0]),true];

_comboBox = _mccdialog displayCtrl MCC_MWReinforcementIDC;
lbClear _comboBox;
{
	_displayname = _x;
	_comboBox lbAdd _displayname;
} foreach ["No","Yes - Aerial","Yes - Motorized","Yes - Random"];
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWReinforcementIndex",3]);

//Difficulty
_comboBox = _mccdialog displayCtrl MCC_MWDifficultyIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWDifficultyIndex",0]),true];


//Objective 1
_comboBox = _mccdialog displayCtrl MCC_MWObjective1IDC;
lbClear _comboBox;
{
	_index = _comboBox lbAdd _x;
	_comboBox lbSetPictureRight [_index,(_missionTypeIcons) select _foreachindex]
} foreach MCC_MWMissionType;
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWObjective1Index",0]);

//Objective 2
_comboBox = _mccdialog displayCtrl MCC_MWObjective2IDC;
lbClear _comboBox;
{
	_index = _comboBox lbAdd _x;
	_comboBox lbSetPictureRight [_index,(_missionTypeIcons) select _foreachindex]
} foreach MCC_MWMissionType;
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWObjective2Index",0]);


//Objective 3
_comboBox = _mccdialog displayCtrl MCC_MWObjective3IDC;
lbClear _comboBox;
{
	_index = _comboBox lbAdd _x;
	_comboBox lbSetPictureRight [_index,(_missionTypeIcons) select _foreachindex]
} foreach MCC_MWMissionType;
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWObjective3Index",0]);

//Vehicles
_comboBox = _mccdialog displayCtrl MCC_MWVehiclesIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWVehiclesIndex",2]),true];

//Armor
_comboBox = _mccdialog displayCtrl MCC_MWArmorIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWArmorIndex",2]),true];

//Artillery
_comboBox = _mccdialog displayCtrl MCC_MWArtilleryIDC;
lbClear _comboBox;
{
	_displayname = _x;
	_comboBox lbAdd _displayname;
} foreach ["No","Mortars","Self Propelled Artillery","Random"];
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWArtilleryIndex",3]);

//Music
_comboBox = _mccdialog displayCtrl MCC_MCC_MWMusicIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWMusicIndex",0]),true];

//IED
_comboBox = _mccdialog displayCtrl MCC_MWIEDIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWIEDIndex",2]),true];

//Suicide Bombers
_comboBox = _mccdialog displayCtrl MCC_MWSBIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWSBIndex",2]),true];

//Armed Civilians
_comboBox = _mccdialog displayCtrl MCC_MWArmedCiviliansIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWArmedCiviliansIndex",2]),true];

//CQB
_comboBox = _mccdialog displayCtrl MCC_MWCQBIDC;
lbClear _comboBox;
{
	_displayname = _x;
	_comboBox lbAdd _displayname;
} foreach ["No","Yes Without Civilians","Yes With Civilians","Random"];
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWCQBIndex",3]);

//Roadblocks
_comboBox = _mccdialog displayCtrl MCC_MWRoadBlocksIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWRoadBlockIndex",2]),true];

//AI drones
_comboBox = _mccdialog displayCtrl MCC_MWDronesIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWDronesIndex",1]),true];

//Animals
_comboBox = _mccdialog displayCtrl MCC_MWAnimalsIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWAnimalsIndex",2]),true];

//Weather
_comboBox = _mccdialog displayCtrl MCC_MWWeatherComboIDC;
lbClear _comboBox;
{
	_displayname = _x;
	_comboBox lbAdd _displayname;
} foreach ["Don't change","Random","Sandstorm","Blizzard","Snow"];
_comboBox lbSetCurSel (profileNamespace getVariable ["MCC_MWWeatherIndex",1]);

//Mission Area
_comboBox = _mccdialog displayCtrl MCC_MCC_MWAreaComboIDC;
_comboBox ctrlSetChecked [(profileNamespace getVariable ["MCC_MWAreaIndex",0]),true];

["init", "mw"] call MCC_fnc_consoleMapLayers;
//(MK) the zones shown as in the MCC console (they kept whatever they were), the chosen zone's number at full strength
{str _x setMarkerAlphaLocal 0.4; (format ["LABEL_%1", _x]) setMarkerAlphaLocal 0.3} forEach (missionNamespace getVariable ["MCC_zones_numbers", []]);
(format ["LABEL_%1", missionNamespace getVariable ["mcc_active_zone", 0]]) setMarkerAlphaLocal 1;
//(MK) Shift + right-click on a unit's icon: the 3D view on him, back here after (MCCMK_fnc_mwView3D)
{
	(_mccdialog displayCtrl _x) ctrlAddEventHandler ["MouseButtonDown", {
		params ["_c", "_b", "_cx", "_cy", "_shift"];
		if (_b == 1 && {_shift}) then {[_c, _cx, _cy] spawn MCCMK_fnc_mwView3D};
	}];
} forEach [9000, 9010];
//(MK) 4 times a second while the window is open: Delete Selected greyed out while nothing is selected on the map, and
// the tooltips of the toggle rows (Precise / Fading / Area and the like - the game shows none for that kind of control):
// a box by the pointer while it is over the row, with the row's help text
(_this select 0) spawn {
	disableSerialization;
	private _d = _this;
	private _tips = createHashMapFromArray [
		[6006, "Harder difficulty means more enemies"],
		[6004, "If set to Yes and the change weather is also set to yes will generate a night time mission with alarms triggers"],
		[6020, "Precise: the marker exactly on the objective (it follows it if it moves), its 3D icon always shown<br/>Fading: as Precise, but its 3D icon follows the difficulty's waypoint setting (fades if set)<br/>Area: the marker is placed near the objective, so it must be searched for, its 3D icon follows the difficulty's setting"],
		[6019, "Enable general markers such as artillery markers"],
		[6010, "Will there be vehicles patrolling the area"],
		[6011, "Will there be armored vehicles patrolling the area"],
		[6024, "Play music on start"],
		[6012, "Spawn random IEDs charges and ambushes in the mission area"],
		[6013, "Spawn some random suicide bombers in the mission area"],
		[6014, "Spawn some random hostile civilians in the mission area"],
		[6016, "Generates random roadblock on the way to the mission objectives"],
		[6023, "Spawn animals on the battlefield"],
		[6018, "Will randomly generate the mission in the specific zone area or the entire map (Choose zone option for ArmA2 maps)"],
		[6040, "Enemy UAV operators may launch the drones in their backpacks (needs the AI Drones setting in MCC GAIA)"]
	];
	private _ids = keys _tips;
	private _tip = _d ctrlCreate ["RscStructuredText", -1];
	_tip ctrlSetBackgroundColor [0, 0, 0, 0.9];
	_tip ctrlEnable false;
	_tip ctrlShow false;
	private _shown = -1;
	private _maxW = 0.3 * safezoneW;
	while {!isNull _d} do {
		private _b = _d displayCtrl 9030;
		_b ctrlEnable (((missionNamespace getVariable ["MCC_GroupGenGroupSelected", []]) findIf {!isNull _x}) >= 0 || {((missionNamespace getVariable ["MCCMK_emptySel", []]) findIf {!isNull _x}) >= 0});
		getMousePosition params ["_mx", "_my"];
		private _i = _ids findIf {
			private _c = _d displayCtrl _x;
			if (isNull _c || {!ctrlShown _c}) then {false} else {
				(ctrlPosition _c) params ["_cx", "_cy", "_cw", "_ch"];
				private _g = ctrlParentControlsGroup _c;
				if (!isNull _g) then {(ctrlPosition _g) params ["_gx", "_gy"]; _cx = _cx + _gx; _cy = _cy + _gy};
				_mx >= _cx && {_mx <= _cx + _cw} && {_my >= _cy} && {_my <= _cy + _ch}
			}
		};
		private _over = if (_i < 0) then {-1} else {_ids select _i};
		if (_over != _shown) then {
			_shown = _over;
			if (_over < 0) then {_tip ctrlShow false} else {
				_tip ctrlSetPosition [0, 0, _maxW, 0.5];
				_tip ctrlCommit 0;
				_tip ctrlSetStructuredText parseText format ["<t size='0.72'>%1</t>", _tips get _over];
				private _w = ctrlTextWidth _tip;
				_w = if (_w <= 0) then {_maxW} else {(_w + 0.01) min _maxW};
				private _h = (ctrlTextHeight _tip) + 0.004;
				_tip ctrlSetPosition [(_mx + 0.012) min (safezoneX + safezoneW - _w), (_my + 0.03) min (safezoneY + safezoneH - _h), _w, _h];
				_tip ctrlCommit 0;
				_tip ctrlShow true;
			};
		};
		uiSleep 0.25;
	};
};
