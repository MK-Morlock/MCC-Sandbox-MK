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
disableSerialization;
private "_vehicle";
private _isArty = configNull;
private "_cannon";
private _displayName = "";
private "_index";
private _realCannons = [];
private _isCommander = false;

//is the player the commander or just using the artillery computer
_isCommander = ((MCC_server getVariable [format ["CP_commander%1",side player],""]) == getPlayerUID player) or ("MCC_itemConsole" in (assignedItems player));

//Clear stuff
player setVariable ["requesting_cannons",[]];
player setVariable ["requesting_cannonsReal",[]];

arty_Type = 0;
arty_NrShells = 1;
arty_Spread = 0;
arty_CurrNrShellsTotal = 0;
arty_xcorrection = 0;
arty_ycorrection = 0;

if (isnil "arti_already_adjusting") then {arti_already_adjusting = false};
_artidialog = findDisplay BON_ARTY_DIALOG;
setGroupIconsVisible [true,false];
[] spawn {uiSleep 0.15; ["init", "arty"] call MCC_fnc_consoleMapLayers};
["init"] call MCCMK_fnc_artyView;

ctrlSetText [BON_ARTY_SHELLSLEFT,"Select artillery to see its shells"];
ctrlSetText [BON_ARTY_XRAY,format["X-ray: %1",round (getPos player select 0)]];
ctrlSetText [BON_ARTY_YANKEE,format["Yankee: %1",round (getPos player select 1)]];

_ctrlListBox = _artidialog displayCtrl BON_ARTY_CANNONLIST;
MCCMK_artyList = [];
lbClear _ctrlListBox;

if (_isCommander) then
{
	//Get real art pieces
	_realCannons = [];
	{
		_vehicle = vehicle _x;
		_isArty= if ((getNumber (configfile >> "CfgVehicles" >> typeof _vehicle >> "artilleryScanner")) == 0) then {false} else {true};
		if (_vehicle != _x && _isArty && alive _vehicle && _x == gunner _vehicle && side _x == side player && (isplayer _x || (!isplayer _x && group _x getvariable ["MCC_canbecontrolled",false]))) then
		{
			_realCannons set [count _realCannons, _x];
		};
	} foreach allUnits;

	//Load cannons
	{
		_cannon = _x;
		_displayName = getText (configfile >> "CfgVehicles" >> typeof (vehicle _cannon) >> "displayName");
		_index = _ctrlListBox lbAdd format["%1 (%2)", _displayName, name _cannon];
		MCCMK_artyList set [_index, _cannon];
		_ctrlListBox lbsetData [_index, typeof (vehicle _cannon)];
		_ctrlListBox lbSetValue [_index, 101 + _index];
	} forEach _realCannons;
	{
		_x params ["_bName", "_bType", "_bLeft"];
		_index = _ctrlListBox lbAdd format ["Battery %1 - %2 (%3)", _forEachIndex + 1, _bName, _bLeft];
		MCCMK_artyList set [_index, objNull];
		_ctrlListBox lbsetData [_index, "vr"];
		_ctrlListBox lbSetValue [_index, _forEachIndex + 1];
	} forEach (["list", side player] call MCCMK_fnc_artyBattery);
	if ((lbSize _ctrlListBox) == 0) then {
		ctrlSetText [BON_ARTY_SUMMARY, "No artillery yet.\n\nAdd a battery in the MCC console's Artillery, or put a gunner from a commandable group in an artillery vehicle."];
	};
	//(MK) the gun (or battery) chosen last time, selected again - with its Type (bon_arti_func_dlgUpdate)
	MCCMK_artyRange = [];
	(missionNamespace getVariable ["MCCMK_artyRemember", []]) params [["_rData", ""], ["_rVal", -1], ["_rVeh", objNull]];
	private _rIdx = -1;
	for "_r" from 0 to ((lbSize _ctrlListBox) - 1) do {
		if (_rIdx < 0 && {if (_rData == "vr") then {(_ctrlListBox lbData _r) == "vr" && {(_ctrlListBox lbValue _r) == _rVal}} else {!isNull _rVeh && {(vehicle (MCCMK_artyList param [_r, objNull])) isEqualTo _rVeh}}}) then {_rIdx = _r};
	};
	if (_rIdx >= 0) then {_ctrlListBox lbSetCurSel _rIdx};
	[_ctrlListBox] spawn {
		disableSerialization;
		params ["_lb"];
		while {sleep 1; dialog && {!isNull _lb}} do {
			private _bat = ["list", side player] call MCCMK_fnc_artyBattery;
			for "_r" from 0 to ((lbSize _lb) - 1) do {
				if ((_lb lbData _r) == "vr") then {
					private _n = _lb lbValue _r;
					private _e = _bat param [_n - 1, []];
					if (_e isNotEqualTo []) then {_lb lbSetText [_r, format ["Battery %1 - %2 (%3)", _n, _e select 0, _e select 2]]};
					_lb lbSetColor [_r, [[1, 0.35, 0.3, 1], [1, 1, 1, 1]] select (MCC_server getVariable [format ["Arti_%2_Cannon%1_available", _n, side player], true])];
				};
			};
		};
	};

	[] spawn
		{
			while{dialog} do
			{
				if(arti_already_adjusting) then{
					ctrlEnable [BON_ARTY_ADJUSTBUTTON, false];
				} else {
					ctrlEnable [BON_ARTY_ADJUSTBUTTON, true];
				};
				sleep 1;
			};
		};
}
else
{
	//Hide controls
	for "_i" from 0 to 4 do {ctrlShow [_i,false]};
	//Get real art pieces
	_cannon = vehicle player;
	_displayName = getText (configfile >> "CfgVehicles" >> typeof (vehicle _cannon) >> "displayName");
	_index = _ctrlListBox lbAdd format["%1 (%2)", _displayName, name _cannon];
	MCCMK_artyList set [_index, _cannon];
	_ctrlListBox lbsetData [_index, typeof (vehicle _cannon)];
	_ctrlListBox lbSetValue [_index, 101 + _index];
	_ctrlListBox lbSetCurSel 0;
	_ctrlListBox lbSetSelected [0,true];
};


_comboBox = _artidialog displayCtrl BON_ARTY_NRSHELLS;
lbClear _comboBox;
for "_i" from 1 to HW_arti_maxnrshells do {
	_comboBox lbAdd str _i
};
_comboBox lbSetCurSel 0;

_comboBox = _artidialog displayCtrl BON_ARTY_SPREAD;
lbClear _comboBox;
{
	_displayname = _x select 0;
	_comboBox lbAdd _displayname;
} foreach HW_arti_spreads;
_comboBox lbSetCurSel 0;

_comboBox = _artidialog displayCtrl BON_ARTY_MISSIONTYPE;
lbClear _comboBox;
{
	_displayname = _x;
	_comboBox lbAdd _displayname;
} foreach ["FOR EFFECT","ADJUSTMENT"];
_comboBox lbSetCurSel 0;

sliderSetRange [BON_ARTY_HEIGHT,0,50];
sliderSetPosition [BON_ARTY_HEIGHT,0];

[] spawn
{
	While{sleep 0.12; dialog} do{
		ctrlSetText [BON_ARTY_HEIGHTINDEX,format["%1m",round abs sliderPosition BON_ARTY_HEIGHT]];
	};
};

if(not isNil "arty_LastData") then
{
	_req_cannons = player getVariable "requesting_cannons";
	ctrlSetText [BON_ARTY_XRAYEDIT,format["%1",arty_LastData select 0]]; //xpos
	ctrlSetText [BON_ARTY_YANKEEEDIT,format["%1",arty_LastData select 1]]; //ypos
	ctrlSetText [BON_ARTY_DIRECTION,format["%1",arty_LastData select 2]]; //degrees
	ctrlSetText [BON_ARTY_DISTANCE,format["%1",arty_LastData select 3]]; //distance
	sliderSetPosition [BON_ARTY_HEIGHT,(arty_LastData select 4)]; //height_disp
	ctrlSetText [BON_ARTY_DELAYEDIT,format["%1",arty_LastData select 5]]; //firedelay
};
//(MK) a ruler line drawn on this map or the Commander console's (F1): its cross is the target
if ((missionNamespace getVariable ["MCCMK_rulerLine", []]) isNotEqualTo []) then {["texts"] call MCCMK_fnc_mapMarks};
//(MK) numbers typed into the Observer / Direction / Distance boxes move the line and its cross to match
{(_artidialog displayCtrl _x) ctrlAddEventHandler ["EditChanged", {["boxes"] call MCCMK_fnc_mapMarks}]} forEach [BON_ARTY_XRAYEDIT, BON_ARTY_YANKEEEDIT, BON_ARTY_DIRECTION, BON_ARTY_DISTANCE];