//==================================================================MCC_fnc_consoleClickGroupIcon===============================================================================================
// Define what will happen once a group icon has been pressed in the MCC conosle
// Example:[_group,_button,_pos,_shift,_ctrl,_alt] call MCC_fnc_consoleClickGroupIcon;
// _group	 = group
// _button = integer, 0 - left mouse button, 1 - right mouse button
// _pos = _x, _y
//_shift = boolean
//_ctrl = boolean
//_alt = boolean
//==================================================================================================================================================================================
#define mcc_playerConsole_IDD 2993
#define mcc_playerConsole2_IDD 5000
#define mcc_playerConsole3_IDD 5010

#define MCC_CONSOLEINFOTEXT 9150
#define MCC_CONSOLEINFOLIVEFEED 9151
#define MCC_CONSOLEINFOUAVCONTROL 9162
private _mccdialog = controlNull;
private "_posX";
private "_posY";
private "_shift";
private "_ctrl";
private "_alt";
private _html = "";
private _info = [];
private _rank = [];
private "_icon";
private _groupControl = nil;
private _groupSize = "";
private _properCfg = 0;
private _lineCounter = 0;
private "_rtsMenuOpen";
disableSerialization;

if (MCC_Console1Open) then {_mccdialog = findDisplay mcc_playerConsole_IDD};
if (MCC_Console2Open) then {_mccdialog = findDisplay mcc_playerConsole2_IDD};
if (MCC_Console3Open) then {_mccdialog = findDisplay mcc_playerConsole3_IDD};

params ["_group", "_button"];
if (_button == 0 && {["active"] call MCCMK_fnc_wpChain}) exitWith {};
_posX = (_this select 2) select 0;
_posY = (_this select 2) select 1;
_shift = _this select 3;
_ctrl = _this select 4;
_alt = _this select 5;
_groupControl = if ((isplayer (leader _group)) || (getText (configfile >> "CfgVehicles" >> typeOF vehicle (leader _group) >> "vehicleClass")== "Autonomous") || {_group in (hcAllGroups player)}) then {true} else {_group getvariable "MCC_canbecontrolled"};	//Can we control this group
_properCfg = 8; 		//if the cfg file is good then take from array number 8  else false - count on sim not vehicleClass take from array 5

if (isnil "MCC_ConsoleGroupSelected") then {MCC_ConsoleGroupSelected = []};
_rtsMenuOpen = !(isnil "MCC_CONST_CAM");

//if it is an object
if (typeName _group == typeName objNull) then {_group == group _group};

//remove non groups
for "_i" from 0 to (count MCC_ConsoleGroupSelected)-1 do {
	_grp = MCC_ConsoleGroupSelected select _i;
	if (typeName _grp != typeName grpNull) then {
		if (isnull group _grp || side _grp in [sideLogic,civilian]) then {
			MCC_ConsoleGroupSelected set [_i,-1];
		} else {
			MCC_ConsoleGroupSelected set [_i,group _grp]
		}
	};
};

MCC_ConsoleGroupSelected = MCC_ConsoleGroupSelected - [-1];

//multi-select
if ((_button == 0) && (_ctrl) && (!isnil "_groupControl") && !(_group in MCC_ConsoleGroupSelected)) then {
	MCC_ConsoleGroupSelected pushBack _group;
	_icon = _group addGroupIcon ["selector_selectedFriendly",[0,0]];
	_group setvariable ["MCCgroupIconDataSelected",_icon,false];
};

//Not multi-select
if (((!isnil "_groupControl") && (_button == 0) && (!_ctrl)) || (_button == 1 )) then
{
	MCC_ConsoleGroupFocused = _group;
	if (isnil "_groupControl") exitWith {};
	{_x removeGroupIcon (_x getvariable ["MCCgroupIconDataSelected",-1])} foreach MCC_ConsoleGroupSelected;
	MCC_ConsoleGroupSelected = [];
	MCC_ConsoleGroupSelected pushBack _group;
	_icon = _group addGroupIcon ["selector_selectedFriendly",[0,0]];
	_group setvariable ["MCCgroupIconDataSelected",_icon,false];
};

//If we have selected it from the 3D commander
if (_rtsMenuOpen) then {
	[] spawn MCC_fnc_rtsMakeMarkersGroups;

	[MCC_ConsoleGroupSelected] spawn MCC_fnc_baseSelected;
};

//Left Click
if (_button == 0) then {

};

//Right click - get info
if (_button == 1) then {
	_rank = [leader _group,"displayNameShort"] call BIS_fnc_rankParams;

	//(MK) the size from the console's own size marker - or, for a group the console doesn't draw (its icon Arma's Military
	// Symbols' or Map Intel's: a spotted enemy aircraft), worked out from the group as the console does
	private _szData = _group getvariable ["MCCgroupIconSize", []];
	private _szMarker = if ((count _szData) > 1) then {_szData select 1} else {
		private _c = [_group] call MCC_fnc_countGroupHC;
		if (isNil "_c" || {!(_c isEqualType [])}) then {_c = [0,0,0,0,0,0,0,0]};
		private _n = 0;
		{_n = _n + ((_c param [_forEachIndex, 0]) * _x)} forEach [1, 3, 3, 3, 3, 1, 3, 1];
		format ["group_%1", (floor (_n / 4)) min 10]
	};
	_groupSize	= gettext (configfile >> "CfgMarkers" >> _szMarker >> "name");
	_html = "<t color='#818960' size='1' shadow='1' align='left' underline='true'>" +groupID _group + " - " + toupper _groupSize +"</t><br/>";

	_info = [_group] call MCC_fnc_countGroupHC;
	if (_info select 0 == 0 && _info select 1 == 0 && _info select 2 == 0 && _info select 3 == 0 && _info select 4 == 0 && _info select 5 == 0 && _info select 6 == 0 && _info select 5 == 0) then {
		_info = [_group] call MCC_fnc_countGroup;
		_properCfg = 5;
	};

	_html = _html + "<t font='puristaMedium' color='#fefefe' size='0.9' shadow='1' align='left' underline='false'>" + _rank + " " + name leader _group + " - " + behaviour leader _group + " </t><br/>";

	_lineCounter = 0;

	//Infantry
	private "_infCount";
	_infCount = if (_properCfg > 5) then {(_info select 0) + (_info select 5)} else {(_info select 0)};

	if (_infCount > 0) then
	{
		_lineCounter = _lineCounter + 1;
		_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Infantry: " + str (_info select 0) + " </t>";
		for [{_x = 0},{_x < (_info select 0)},{_x = _x+1}] do
			{
				_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>|</t>";
			};
		_html = _html +	"<br/>";
	};

	//Vehicles
	if ((_info select 1) > 0) then
	{
		_lineCounter = _lineCounter + 1;
		_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Motorized: " + str (_info select 1) + " </t>";
			{
				_html = _html + format ["<img size='0.7' color='#fefefe' image=%1/><t> </t>",str _x];
			} foreach ((_info select _properCfg) select 0);
		_html = _html +	"<br/>";
	};

	//Armor
	if ((_info select 2) > 0) then
	{
		_lineCounter = _lineCounter + 1;
		_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Armored: " + str (_info select 2) + " </t>";
			{
				_html = _html + format ["<img size='0.7' color='#fefefe' image=%1/><t> </t>",str _x];
			} foreach ((_info select _properCfg) select 1);
		_html = _html +	"<br/>";
	};

	//Air
	if ((_info select 3) > 0) then
	{
		_lineCounter = _lineCounter + 1;
		_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Air: " + str (_info select 3) + " </t>";
			{
				_html = _html + format ["<img size='0.7' color='#fefefe' image=%1/><t> </t>",str _x];
			} foreach ((_info select _properCfg) select 2);
		_html = _html +	"<br/>";
	};

	//Naval
	if ((_info select 4) > 0) then
	{
		_lineCounter = _lineCounter + 1;
		_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Naval: " + str (_info select 4) + " </t>";
			{
				_html = _html + format ["<img size='0.7' color='#fefefe' image=%1/><t> </t>",str _x];
			} foreach ((_info select _properCfg) select 3);
		_html = _html +	"<br/>";
	};

	if (_properCfg > 5) then
	{
		//Support
		if ((_info select 6) > 0) then
		{
			_lineCounter = _lineCounter + 1;
			_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Support: " + str (_info select 4) + " </t>";
				{
					_html = _html + format ["<img size='0.7' color='#fefefe' image=%1/><t> </t>",str _x];
				} foreach ((_info select 8) select 4);
			_html = _html +	"<br/>";
		};

		//autonomous
		if ((_info select 7) > 0) then
		{
			_lineCounter = _lineCounter + 1;
			_html = _html + "<t color='#fefefe' size='0.8' shadow='1' align='left' underline='false'>Autonomous: " + str (_info select 4) + " </t>";
				{
					_html = _html + format ["<img size='0.7' color='#fefefe' image=%1/><t> </t>",str _x];
				} foreach ((_info select 8) select 5);
			_html = _html +	"<br/>";
		};
	};

	private "_UIFactor";
	private _ctrl = controlNull;

	_UIFactor = (0.02 * _lineCounter)* safezoneH;

	//Prase the text :)
	_ctrl = _mccdialog displayctrl MCC_CONSOLEINFOTEXT;
	_ctrl ctrlSetStructuredText parseText _html;

	while {! ctrlShown _ctrl} do {

		//Reveal background info
		_ctrl ctrlSetPosition [_posX,_posY,0,0];
		_ctrl ctrlShow true;
		_ctrl ctrlCommit 0;
		_ctrl ctrlSetPosition [_posX, _posY,0.15 * safezoneW,_UIFactor + (0.09 * safezoneH)];
		_ctrl ctrlCommit 0.1;
		waituntil {ctrlCommitted _ctrl};

		ctrlsetFocus _ctrl;
	};

	//ctrlsetFocus _ctrl;

	//Reveal Live feed button
	if (!MCC_ConsoleLiveFeedHelmetsOnly || (headgear (leader _group) in MCC_ConsoleLiveFeedHelmets) || (vehicle(leader _group) !=  (leader _group))) then
	{
		_ctrl = _mccdialog displayctrl MCC_CONSOLEINFOLIVEFEED;
		_ctrl ctrlShow true;
		_ctrl ctrlSetPosition [_posX + (0.005 * safezoneW), _posY + (_UIFactor + (0.055 * safezoneH)),0.045 * safezoneW,0.0219914 * safezoneH];	//small button, text centred
		_ctrl ctrlCommit 0;
		//ctrlsetFocus _ctrl;
	};

	//Reveal UAV Control
	if ((vehicle leader _group) in allUnitsUav || (_group getvariable ["MCC_canbecontrolledUAV",false])) then {
		MCC_ConolseUAV = (vehicle leader _group);
		MCC_ConolseUAV disableAI "TARGET";
		MCC_ConolseUAV disableAI "AUTOTARGET";
		_ctrl = _mccdialog displayctrl MCC_CONSOLEINFOUAVCONTROL;
		_ctrl ctrlShow true;
		_ctrl ctrlSetPosition [_posX + (0.055 * safezoneW), _posY + (_UIFactor + (0.0485 * safezoneH)),0.07 * safezoneW,0.0329871 * safezoneH];	//standard height: text centred
		_ctrl ctrlCommit 0;
		//ctrlsetFocus _ctrl;
	};

	_ctrl = _mccdialog displayctrl 9235;
	if (!isPlayer (leader _group) && {((_group getVariable ["MCCMK_dropNowAir", []]) findIf {alive _x && {_x getVariable ["MCCMK_dropArmed", false]} && {!(_x getVariable ["MCCMK_dropNow", false])}}) >= 0}) then {
		MCCMK_ccDropGrp = _group;
		_ctrl ctrlShow true;
		_ctrl ctrlSetPosition [_posX + (0.055 * safezoneW), _posY + (_UIFactor + (0.055 * safezoneH)), 0.045 * safezoneW, 0.0219914 * safezoneH];
		_ctrl ctrlCommit 0;
	} else {_ctrl ctrlShow false};
};



