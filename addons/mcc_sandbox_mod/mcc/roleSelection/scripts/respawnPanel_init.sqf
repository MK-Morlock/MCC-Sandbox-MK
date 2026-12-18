private _activeSides = [];
private _idc = 0;
private "_sidePlayer";
disableSerialization;

params ["_disp"];
uiNamespace setVariable ["CP_RESPAWNPANEL_IDD", _disp];
uiNamespace setVariable ["CP_ticketsWestText", _disp displayCtrl 1];
uiNamespace setVariable ["CP_ticketsEastText", _disp displayCtrl 2];
uiNamespace setVariable ["CP_deployPanelMiniMap", _disp displayCtrl 4];

uiNamespace setVariable ["CP_flag", _disp displayCtrl ([20, 94882] select (player getVariable ["cpReady", true]))];	//(MK) squad / commander window: the flag in the Forces panel
uiNamespace setVariable ["CP_side1", _disp displayCtrl 21];
uiNamespace setVariable ["CP_side1Score", _disp displayCtrl 22];
uiNamespace setVariable ["CP_side2", _disp displayCtrl 23];
uiNamespace setVariable ["CP_side2Score", _disp displayCtrl 24];
uiNamespace setVariable ["CP_side3", _disp displayCtrl 25];
uiNamespace setVariable ["CP_side3Score", _disp displayCtrl 26];
uiNamespace setVariable ["CP_missionName",_disp displayCtrl 1021];

uiNamespace setVariable ["messeges", _disp displayCtrl 102];
uiNamespace setVariable ["XPTitle", _disp displayCtrl 103];
uiNamespace setVariable ["XPValue", _disp displayCtrl 104];

#define messeges (uiNamespace getVariable "messeges")
#define XPTitle (uiNamespace getVariable "XPTitle")
#define XPValue (uiNamespace getVariable "XPValue")

#define CP_RESPAWNPANEL_IDD (uiNamespace getVariable "CP_RESPAWNPANEL_IDD")
#define CP_ticketsWestText (uiNamespace getVariable "CP_ticketsWestText")
#define CP_ticketsEastText (uiNamespace getVariable "CP_ticketsEastText")
#define CP_deployPanelMiniMap (uiNamespace getVariable "CP_deployPanelMiniMap")

#define CP_flag (uiNamespace getVariable "CP_flag")
#define CP_side1 (uiNamespace getVariable "CP_side1")
#define CP_side1Score (uiNamespace getVariable "CP_side1Score")
#define CP_side2 (uiNamespace getVariable "CP_side2")
#define CP_side2Score (uiNamespace getVariable "CP_side2Score")
#define CP_side3 (uiNamespace getVariable "CP_side3")
#define CP_side3Score (uiNamespace getVariable "CP_side3Score")
#define CP_missionName (uiNamespace getVariable "CP_missionName")
#define CP_CreateSquadName (uiNamespace getVariable "CP_CreateSquadName")

#define CP_maxUnits 10

//Respawn panel indecator
missionNamespace setVariable ["CP_respawnPanelOpen",true];

//If we did not got here after respawn
if (player getVariable ["cpReady",true]) then {
	//Esc will close dialog
	CP_disableEsc = CP_RESPAWNPANEL_IDD displayAddEventHandler ["KeyDown", "if ((_this select 1) == 1) then { closeDialog 0}"];
	{
		(_disp displayCtrl _x) ctrlShow false;
	} forEach [28,29,32,1006];
	CP_deployPanelMiniMap ctrlAddEventHandler ["Draw","_this call MCC_fnc_mapDrawPlayersWPConsole"];
	{
		private _cp = ctrlPosition (_disp displayCtrl _x);
		_cp set [0, 0.36 * safezoneW];	//(MK) inside the bar under the map (as wide as the map)
		_cp set [2, 0.27 * safezoneW];
		(_disp displayCtrl _x) ctrlSetPosition _cp;
		(_disp displayCtrl _x) ctrlCommit 0;
	} forEach [9999,104,102];
	//(MK) the panels lined up: the top bar and the bar under the map as wide as the map, the same gap all round; the
	// Forces panel (with the flag) the full height on the right
	{
		_x params ["_idc", "_pos"];
		(_disp displayCtrl _idc) ctrlSetPosition _pos;
		(_disp displayCtrl _idc) ctrlCommit 0;
	} forEach [
		[2300, [0.1595 * safezoneW + safezoneX, 0.005 * safezoneH + safezoneY, 0.6355 * safezoneW, 0.105 * safezoneH]],
		[94886, [0, 0, 0.6355 * safezoneW, 0.105 * safezoneH]],
		[2301, [0.1595 * safezoneW + safezoneX, 0.895 * safezoneH + safezoneY, 0.6355 * safezoneW, 0.1 * safezoneH]],
		[103, [0.33 * safezoneW, 0.049 * safezoneH, 0.0257812 * safezoneW, 0.033 * safezoneH]],
		[1919, [0.01 * safezoneW, 0.035 * safezoneH, 0.15 * safezoneW, 0.03 * safezoneH]]
	];
	{(_disp displayCtrl _x) ctrlShow false} forEach [20, 94885];	// (the flag in the top bar; the bar's own background - the panel is under it)
	//(MK) the Map Layers button bottom right of the map: the contour map set up, shown if it was chosen last time
	["init", "cp"] call MCC_fnc_consoleMapLayers;

	(_disp displayCtrl 94864) ctrlAddEventHandler ["LBSelChanged", {
		params ["_c","_i"];
		if (_i < 0 || {(_c lbValue _i) < 0}) exitWith {_c lbSetCurSel -1};
		private _p = ((_c getVariable ["MCCMK_taskPos",[]]) param [_c lbValue _i, [0,0,0]]);
		_c lbSetCurSel -1;
		if ((_p distance2D [0,0,0]) > 1) then {
			//(MK) both maps (normal and contour)
			{
				private _m = (ctrlParent _c) displayCtrl _x;
				if (!isNull _m) then {_m ctrlMapAnimAdd [0.3, ctrlMapScale _m, _p]; ctrlMapAnimCommit _m};
			} forEach [4, 94887];
		};
	}];
} else {
	{(_disp displayCtrl _x) ctrlShow false} forEach [94834, 94835, 94860];
	CP_deployPanelMiniMap ctrlAddEventHandler ["Draw","_this call MCC_fnc_mapDrawPlayersWPConsole"];

	//Esc will exit mission
	CP_disableEsc = CP_RESPAWNPANEL_IDD displayAddEventHandler ["KeyDown", 'if ((_this select 1) == 1) then {["LOSER", false, 0.1,false,false] call BIS_fnc_endMission;}'];
};

//Roles enables or just after regular respawn
if !(CP_activated) then {
	/*
	{
		_x ctrlshow false;
	} foreach [CP_ticketsWestText,CP_ticketsEastText,CP_side1,CP_side1Score,CP_side2,CP_side2Score,CP_side3,CP_side3Score];
	*/
	for "_i" from 27 to 29 do {
		ctrlshow [_i,false];
	};
};

//Hide resource if logistics is off
if !(missionNamespace getVariable ["MCC_allowlogistics",true]) then {
	for "_i" from 1 to 5 step 1 do {
		ctrlshow [_i+80,false];
		ctrlshow [_i+90,false];
	};
};

MCC_CPMap_mouseMoving =
{
	missionNamespace setVariable ["MC_MWMap_mousePos",[_this select 1,_this select 2]];
};

MCC_CPMap_mouseUp =
{
	if (player getVariable ["cpReady",true]) exitWith {};
	private _selected = missionNameSpace getVariable ["MCCSpawnPosSelected",[]];
	//Not a valid start location

	if (typeName _selected == "ARRAY") exitWith {};
	if !(_selected in (missionNamespace getVariable ["MCCActiveSpawnPosArray",[]])) exitWith {};

	missionNamespace setVariable ["CP_activeSpawn",_selected];
};

MCC_fnc_CPMapOpen_draw =
{
	private "_spawnArray";
	private _textureAnimPhase = 0;
	private _color = [];
	_map = _this select 0;
	_display = ctrlparent _map;
	_time = diag_ticktime;

	_mousePos = _map ctrlmapscreentoworld (missionNamespace getVariable ["MC_MWMap_mousePos",[0.5,0.5]]);
	_mouseLimit = 3.5 / safezoneh;
	missionNamespace setVariable ["MCCSpawnPosSelected",[]];

	_spawnArray = (missionNamespace getVariable "MCCActiveSpawnPosArray");

	_alpha = 0.95;

	{
		if ((alive _x) && !(isnull _x) && !(_x getVariable ["dead",false])) then {
			_size = 22;
			_dir = 0;

			//Animate if selected
			if (str (missionNamespace getVariable ["CP_activeSpawn",objNull])== str _x) then {
				_textureAnimPhase = abs(6 - floor (_time * 16) % 12);
				_color = [0,1,1,_alpha];
			} else {
				_textureAnimPhase = 0;
				_color = [1,1,1,_alpha];
			};

			_pos = if (typeName _x == "GROUP") then {getpos leader _x} else {getpos _x};

			//Squad leader
			_title = 	if (_x == leader player) then {
							format ["%1- %2",(_foreachIndex +1), "Leader"];
						} else {
							format ["%1- %2",(_foreachIndex +1), if (_x getVariable ["MCC_isLHD",false]) then {_x getVariable ["MCC_LHDDisplayName","Ship"]} else {_x getvariable ["type","FOB"]}];
						};

			//Mobile respawn
			if (_x isKindOf "air" || _x isKindOf "car" || _x isKindOf "tank" || _x isKindOf "ship") then {
 				_title = format ["%1- %2",(_foreachIndex +1), getText (configfile >> "CfgVehicles" >> typeof _x >> "displayName")];
			};
			if (typeName _x != "GROUP" && {((_x getVariable ["MCCMK_repositionUntil", 0]) - serverTime) > 0}) then {
				_title = _title + " (arriving " + ([((_x getVariable ["MCCMK_repositionUntil", 0]) - serverTime), "MM:SS"] call BIS_fnc_secondsToString) + ")";
			};

			_texture = format ["\A3\Ui_f\data\Map\GroupIcons\badge_rotate_%1_gs.paa",_textureAnimPhase];

			//--- Icon is under cursor
			if ((_pos distance2d _mousePos) < (_mouseLimit * _size * (ctrlMapScale (uiNamespace getVariable "CP_deployPanelMiniMap") *7))) then {
				_size = _size * 1.6;
				_alpha = 1;
				missionNamespace setVariable ["MCCSpawnPosSelected",_x];
			};

			//If the player is the leader don't let him spawn on himself
			if !(_x == leader player && _X == player) then {
				_map drawIcon [
					_texture,
					_color,
					_pos,
					_size,
					_size,
					_dir,
					" " + _title,
					2,
					0.08,
					"PuristaBold"
				];
			};
		};
	} foreach _spawnArray;
};

_sidePlayer = player getVariable ["CP_side", side player];

//Draw Icons
_map = uiNameSpace getVariable "CP_deployPanelMiniMap";
_map ctrladdeventhandler ["draw","_this call MCC_fnc_CPMapOpen_draw;"];
_map ctrladdeventhandler ["mousemoving","_this call MCC_CPMap_mouseMoving;"];
_map ctrladdeventhandler ["mouseholding","_this call MCC_CPMap_mouseMoving;"];
_map ctrladdeventhandler ["MouseButtonUp","_this call MCC_CPMap_mouseUp;"];

//Find relevent spawn points
missionNamespace setVariable ["MCCActiveSpawnPosArray",[player] call MCC_fnc_respawnObjects];

//Set side flag
private _facFlag = getText (configFile >> "CfgFactionClasses" >> (faction player) >> "flag");
CP_flag ctrlSetText (if (_facFlag != "") then {_facFlag} else {missionNamespace getVariable [format ["CP_flag%1", _sidePlayer],""]});

//Mission Name
CP_missionName ctrlSetText (if (briefingName != "") then {briefingName} else {missionName regexReplace ["%20", " "]});

//Sets sides Tickets
_activeSides = [] call MCC_fnc_getActiveSides;

_idc = 21;
{
	_tickets = [_x] call BIS_fnc_respawnTickets;
	if (_tickets > 0) then {ctrlSetText [_idc, str _x]};
	_idc = _idc + 2;
} foreach _activeSides;

if (missionNamespace getvariable ["CP_activated",false]) then {
	//Set XP
	_role = player getvariable "CP_role";
	if (isnil "_role") exitWith {};

	_exp 	 = ((missionNamespace getVariable [format ["%1Level", _role], [0, 0]]) param [1, 0]);
	if (isnil "_exp") exitWith {};

	if (_exp < 0) then {_exp = 0};
	_oldLevel = ((missionNamespace getVariable [format ["%1Level", _role], [0]]) param [0, 0]);
	_html = "<t color='#818960' size='0.8' shadow='1' align='center' underline='false'>"+ _role+ " Level " + str _oldLevel + "</t>";
	messeges ctrlSetStructuredText parseText _html;

	_needXP 			= (CP_XPperLevel * _oldLevel);
	_needXPPrevLevel 	= (CP_XPperLevel * (_oldLevel-1));

	XPValue progressSetPosition (1-((_needXP-_exp)/(_needXP - _needXPPrevLevel)));
	XPValue ctrlSetTooltip format ["%1/%2", _exp,_needXP];
} else {
	{
		(_disp displayCtrl _x) ctrlShow false
	} forEach [102,103,104];
};

//Refresh
[] spawn {
	private _idc = 0;
	private _activeSides = [];
	private "_array";
	private "_disp";
	private _ctrlGroup = controlNull;
	private _createGroupButton = {};
	private _groupNames = [];
	private _oldCommander = "";
	private "_commander";
	private "_pos";
	disableSerialization;

	_createGroupButton = {
		params ["_disp","_idc","_ctrlGroup","_hight","_groupName","_group"];
		_buttonCtrlGroup = _disp ctrlCreate ["RscControlsGroupNoScrollbars",_idc,_ctrlGroup];
		_buttonCtrlGroup ctrlSetPosition [0*safezoneW, 0, 0.15 * safezoneW, _hight];
		_buttonCtrlGroup ctrlCommit 0;

		//Button
		_ctrl = _disp ctrlCreate ["RscText",_idc+300,_buttonCtrlGroup];
		_ctrl ctrlSetPosition [0*safezoneW, 0, 0.2 * safezoneW, _hight];
		_ctrl ctrlsetText _groupName;
		_ctrl ctrlSetFontHeight (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8);
		_ctrl ctrlSetBackgroundColor [0.14,0.16,0.18,1];
		_ctrl ctrlCommit 0;

		//Join
		_ctrl = _disp ctrlCreate [(["MCC_RscButtonRoundSmall", "MCC_RscButtonRoundSmall3D"] select (profileNamespace getVariable ["MCC_consoleButtons", false])),_idc+400,_buttonCtrlGroup];	//rounded MCC button
		_ctrl ctrlSetPosition [0.113*safezoneW, (_hight - 0.0219914 * safezoneH) / 2, 0.025 * safezoneW, 0.0219914 * safezoneH];
		_ctrl ctrlsetText "Join";
		_ctrl ctrlAddEventHandler ["MouseButtonClick",format ["['%1','%2',%3] spawn MCC_fnc_RSSquadJoin",netId _group, _groupName, _idc-500]];
		_ctrl ctrlCommit 0;

		//Lock
		_ctrl = _disp ctrlCreate ["RscActivePicture",_idc+500,_buttonCtrlGroup];
		_ctrl ctrlSetPosition [0.091*safezoneW, 0.003* safezoneH, 0.015 * safezoneW, _hight*0.8];
		_ctrl ctrlsetText (if (_group getVariable ["locked",false]) then {(MCC_path +"data\locked.paa")} else {(MCC_path +"data\unlocked.paa")});
		_ctrl ctrlSetTooltip "Open or lock the squad (squad leader)";
		_ctrl ctrlAddEventHandler ["MouseButtonClick",format ["[%1] spawn MCC_fnc_RSSquadLock",_idc-500]];
		_ctrl ctrlCommit 0;

		//edit
		_ctrl = _disp ctrlCreate ["RscActivePicture",_idc+600,_buttonCtrlGroup];
		_ctrl ctrlSetPosition [0.055*safezoneW, 0.003* safezoneH, 0.012 * safezoneW, _hight*0.7];
		_ctrl ctrlsetText (MCC_path +"mcc\roleSelection\data\edit.paa");
		_ctrl ctrlAddEventHandler ["MouseButtonClick",format ["[%1,%2,_this select 0] spawn MCC_fnc_RSSquadRename",_idc-500,_idc]];
		_ctrl ctrlCommit 0;

		//units count
		_ctrl = _disp ctrlCreate ["RscText",_idc+800,_buttonCtrlGroup];
		_ctrl ctrlSetPosition [0.07*safezoneW, 0.003* safezoneH, 0.02 * safezoneW, _hight*0.7];
		_ctrl ctrlSetFontHeight (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.8);
		_ctrl ctrlsetText "";
		_ctrl ctrlCommit 0;
	};

	_disp = CP_RESPAWNPANEL_IDD;

	//Map focus
	_pos = position player;
	if (!isNull ( missionNamespace getVariable ["CP_activeSpawn",objNull])) then {
		_pos = position (missionNamespace getVariable ["CP_activeSpawn",objNull]);
	} else {
		if (count ([player] call MCC_fnc_respawnObjects)>0) then {
			_pos = (position (([player] call MCC_fnc_respawnObjects) select (count ([player] call MCC_fnc_respawnObjects)-1)));
		};
	};
	if (player getVariable ["cpReady",true]) then {_pos = position player};
	CP_deployPanelMiniMap ctrlmapAnimAdd [0, 0.1, _pos];
	ctrlmapAnimCommit CP_deployPanelMiniMap;


	_ctrlGroup =_disp displayCtrl 2302;
	_groupNames = [];
	_oldCommander = "-";

	while {dialog && (missionNamespace getVariable ["CP_respawnPanelOpen",false])} do {

		missionNamespace setVariable ["MCCActiveSpawnPosArray",[player] call MCC_fnc_respawnObjects];

		//Load available resources
		_array = (missionNamespace getVariable format ["MCC_res%1",playerside]);
		{_disp displayCtrl _x ctrlSetText ([(_array select _forEachIndex)] call MCC_fnc_formatNumber)} foreach [81,82,83,84,85];

		//Load available valor
		_disp displayCtrl 86 ctrlSetText ([(player getVariable ["MCC_valorPoints",50])] call MCC_fnc_formatNumber);

		//Clear unavailable spawn points
		/*
		_array = missionNamespace getVariable ["MCCActiveSpawnPosArray",[]];

		{
			if (! (alive _x) || isnull _x || _x getVariable ["dead",false]) then {_array set [_forEachIndex,-1]};
		} forEach _array;

		_array = _array - [-1];
		missionNamespace setVariable ["MCCActiveSpawnPosArray",_array];


		{
			if (typeName _x != "GROUP") then {
				if (! (alive _x) || isnull _x || _x getVariable ["dead",false]) then {[player, _forEachIndex] call BIS_fnc_removeRespawnPosition};
			}
		} foreach (missionNamespace getVariable "MCCActiveSpawnPosArray");
		*/

		//Time
		//Mission time left (set by the mission with estimatedTimeLeft), 00:00:00 without a time limit - as in the original MCC
		_t = if ((estimatedEndServerTime - serverTime)>0) then {[estimatedEndServerTime - serverTime] call MCC_fnc_time} else {""};
		ctrlSetText [1919,_t];
		if ((player getVariable ["cpReady", true]) && {!(missionNamespace getVariable ["CP_activated", false])}) then {
			(_disp displayCtrl 2301) ctrlShow (_t != "" || {(ctrlText 9999) != ""});
		};

		//Tickets && XP
		_activeSides = [] call MCC_fnc_getActiveSides;

		_idc = 22;
		{
			_tickets = [_x] call BIS_fnc_respawnTickets;
			if (_tickets > 0) then {ctrlSetText [_idc, str _tickets]};
			_idc = _idc + 2;
		} foreach _activeSides;


		//Groups
		private "_groups";
		private "_group";
		private _xPos = 0;
		private _yPos = 0;
		private "_space";
		private _ctrl = controlNull;
		private "_groupName";
		private "_ctrlUnits";
		private "_buttonCtrlGroup";
		if (str (side player) == "ENEMY") then {player addrating (abs (rating player))};
		_groups	 = switch (player getVariable ["CP_side", playerside]) do {
						case west:			{CP_westGroups};
						case east:			{CP_eastGroups};
						case resistance:	{CP_guerGroups};
					};
		private _spSquad = (player getVariable ["cpReady",true]) && {!isMultiplayer};
		if (_spSquad) then {_groups = []};

		//Commander name
		_commander = MCC_server getVariable [format ["CP_commander%1",side player],""];

		//We have a new commander
		if (_oldCommander != _commander) then {
			//Get commanderName
			_commanderName = "";
			{
				if ((getPlayerUID _x) == _commander) then {_commanderName = name _x};
			} foreach allplayers;

			if (_commander == "") then {
				(_disp displayCtrl 919192) ctrlSetText "Take command";
			} else {
				if (_commander == getPlayerUID player) then	{
					(_disp displayCtrl 919192) ctrlSetText "Leave command";
				} else {
					(_disp displayCtrl 919192) ctrlSetText "Mutiny";
				};
			};

			private _cn = _disp displayCtrl 919191;
			private _full = if (_commanderName == "") then {"No commander"} else {_commanderName};
			private _show = _full;
			_cn ctrlSetText _show;
			while {(count _show > 1) && {(ctrlTextWidth _cn) > ((ctrlPosition _cn) select 2)}} do {
				_show = _show select [0, count _show - 1];
				_cn ctrlSetText (_show + "…");
			};
			_cn ctrlSetTooltip _full;
			_oldCommander = _commander;
		};

		_xPos = 0;
		_yPos = 0;
		_space = 0.001* safezoneH;
		_hight = 0.03* safezoneH;
		_lbHight = 0.023* safezoneH;
		_ctrl = controlNull;
		_ctrlUnits = nil;

		{
			_group = (_x select 0);
			_groupName = (_x select 1);

			//Not exist
			if !(_foreachIndex in _groupNames) then {
				_groupNames pushBack _foreachIndex;
				_idc = _foreachIndex+500;
				_null = [_disp,_idc,_ctrlGroup,_hight,_groupName,_group] call _createGroupButton;
			};

			_idc = _foreachIndex+500;

			//Have IDC but no control
			if ((isnull (_disp displayCtrl _idc) || !ctrlShown (_disp displayCtrl _idc))) then {
				if (isnull (_disp displayCtrl _idc)) then {
					_null =[_disp,_idc,_ctrlGroup,_hight,_groupName,_group] call _createGroupButton;
				} else {
					(_disp displayCtrl _idc) ctrlShow true;
				};
			};

			//Set group name again if it has been edited
			(_disp displayCtrl _idc+300) ctrlsetText _groupName;
			(_disp displayCtrl _idc) ctrlCommit 0;

			//Number of units
			(_disp displayCtrl _idc+800) ctrlsetText format ["%1/%2",count units _group, CP_maxUnits];
			(_disp displayCtrl _idc) ctrlCommit 0;

			if (ctrlShown (_disp displayCtrl _idc) && !isNull(_disp displayCtrl _idc)) then {
				(_disp displayCtrl _idc) ctrlSetPosition [_xPos*safezoneW, _yPos, 0.2 * safezoneW, _hight];
				(_disp displayCtrl _idc) ctrlCommit 0;

				//disable buttons
				(_disp displayCtrl _idc+400) ctrlenable !(group player == _group);
				(_disp displayCtrl _idc+300) ctrlSetBackgroundColor ([[0.14,0.16,0.18,1], [0.23,0.29,0.18,1]] select (group player == _group));
				(_disp displayCtrl _idc+500) ctrlsetText (if (_group getVariable ["locked",false]) then {(MCC_path +"data\locked.paa")} else {(MCC_path +"data\unlocked.paa")});
				(_disp displayCtrl _idc+600) ctrlShow (player == leader _group);
				_yPos = _yPos + _hight + _space;

				//Units
				_idc = _idc+100;
				//Have IDC but no control
				if ((isnull (_disp displayCtrl _idc) || !ctrlShown (_disp displayCtrl _idc)) && (count units _group > 0 )) then {
					if (isnull (_disp displayCtrl _idc)) then {
						_ctrl = _disp ctrlCreate ["RscListbox",_idc,_ctrlGroup];
						(_disp displayCtrl _idc) ctrlAddEventHandler ["LBSelChanged",format ["if ((_this select 1) > -1) then {
																							(_this select 0) lbSetCurSel -1;
																							[(_this select 0),((_this select 0) lbData (_this select 1)),(_this select 1),%1] spawn MCC_fnc_RSunitSelected;
																						}",ctrlIDC _ctrlGroup]];
					} else {
						(_disp displayCtrl _idc) ctrlShow true;
					};
				};

				(_disp displayCtrl _idc) ctrlCommit 0;
				if (ctrlShown (_disp displayCtrl _idc) && !isNull(_disp displayCtrl _idc)) then {
					_buffer = count units _group * _lbHight;
					(_disp displayCtrl _idc) ctrlSetPosition [_xPos*safezoneW, _yPos, 0.14 * safezoneW, _buffer];
					(_disp displayCtrl _idc) ctrlCommit 0;

					lbClear (_disp displayCtrl _idc);
					{
						_class			= netId _x;
						_displayname 	= name _x;
						_pic 			= _x getvariable ["CP_roleImage",""];
						_index 			= (_disp displayCtrl _idc) lbAdd (if (missionNamespace getVariable ["CP_activated",false]) then {
						                                            	format ["(%1) %2", (_x getvariable ["CP_roleLevel",1]), _displayname];
																	} else {_displayname});
						(_disp displayCtrl _idc) lbSetPicture [_index, _pic];
						(_disp displayCtrl _idc) lbSetData [_index, _class];
						if (_x == leader _group) then {(_disp displayCtrl _idc) lbSetPictureRight [_index, "\A3\Ui_f\data\GUI\Cfg\Ranks\colonel_gs.paa"]};
					} forEach units _group;

					_yPos = _yPos + _buffer;
				};
			};

		} forEach _groups;

		if (_spSquad) then {
			private _lb = _disp displayCtrl 94870;
			if (isNull _lb) then {
				_lb = _disp ctrlCreate ["RscListbox", 94870, _ctrlGroup];
				_lb ctrlAddEventHandler ["LBSelChanged", {
					params ["_c","_i"];
					if (_i < 0) exitWith {};
					private _u = objectFromNetId (_c lbData _i);
					_c lbSetCurSel -1;
					if (!isNull _u) then {
						//(MK) both maps (normal and contour)
						{
							private _m = (ctrlParent _c) displayCtrl _x;
							if (!isNull _m) then {_m ctrlMapAnimAdd [0.3, ctrlMapScale _m, getPosVisual (vehicle _u)]; ctrlMapAnimCommit _m};
						} forEach [4, 94887];
					};
				}];
			};
			private _rows = [];
			{
				if (alive _x) then {
					private _veh = vehicle _x;
					private _ic = getText (configFile >> "CfgVehicles" >> typeOf _veh >> "icon");
					if !(".paa" in toLower _ic) then {_ic = getText (configFile >> "CfgVehicleIcons" >> _ic)};
					private _tip = getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName");
					if (_x == leader _x) then {_tip = _tip + ", squad leader"};
					if (_veh != _x) then {_tip = _tip + ", in " + getText (configFile >> "CfgVehicles" >> typeOf _veh >> "displayName")};
					_rows pushBack [
						name _x,
						if ((lifeState _x) == "INCAPACITATED") then {"Down"} else {str (round ((1 - damage _x) * 100)) + "%"},
						_ic, _tip, netId _x
					];
				};
			} forEach (units group player);
			if !(_rows isEqualTo (_lb getVariable ["MCCMK_rows", []])) then {
				_lb setVariable ["MCCMK_rows", _rows];
				lbClear _lb;
				{
					_x params ["_n","_h","_ic","_tip","_id"];
					private _i = _lb lbAdd _n;
					_lb lbSetTextRight [_i, _h];
					_lb lbSetPicture [_i, _ic];
					_lb lbSetTooltip [_i, _tip];
					_lb lbSetData [_i, _id];
					if (_h == "Down") then {_lb lbSetColor [_i, [0.9,0.3,0.3,1]]};
				} forEach _rows;
			};
			_yPos = (count _rows) * _lbHight;
			_lb ctrlSetPosition [0, 0, 0.14 * safezoneW, _yPos];
			_lb ctrlCommit 0;
		};

		if (player getVariable ["cpReady",true]) then {
			["refresh"] call MCCMK_fnc_forcesPanel;
			private _tl = _disp displayCtrl 94864;
			private _cur = currentTask player;
			private _rows = [];
			{
				private _st = toUpper (taskState _x);
				private _k = ["ASSIGNED","CREATED","SUCCEEDED","FAILED","CANCELED"] find _st;
				if (_x isEqualTo _cur) then {_k = -1};
				private _t = (taskDescription _x) param [1, ""];
				if (_t == "") then {_t = (taskDescription _x) param [0, ""]};
				if !(isNull (taskParent _x)) then {_t = "   " + _t};
				_rows pushBack [_k, _forEachIndex, _t, _st, taskDestination _x];
			} forEach (simpleTasks player);
			_rows sort true;
			private _sig = _rows apply {[_x select 2, _x select 3, _x select 0]};
			if !(_sig isEqualTo (_tl getVariable ["MCCMK_rows", "-"])) then {
				_tl setVariable ["MCCMK_rows", _sig];
				_tl setVariable ["MCCMK_taskPos", _rows apply {_x select 4}];
				lbClear _tl;
				if (count _rows == 0) then {
					private _i = _tl lbAdd "No tasks";
					_tl lbSetColor [_i, [0.55,0.55,0.55,1]];
					_tl lbSetValue [_i, -1];
				};
				{
					_x params ["_k","","_t","_st"];
					private _i = _tl lbAdd _t;
					_tl lbSetValue [_i, _forEachIndex];
					_tl lbSetPicture [_i, switch (_st) do {
						case "SUCCEEDED": {"\A3\ui_f\data\map\mapcontrol\taskIconDone_CA.paa"};
						case "FAILED": {"\A3\ui_f\data\map\mapcontrol\taskIconFailed_CA.paa"};
						case "CANCELED": {"\A3\ui_f\data\map\mapcontrol\taskIconCanceled_CA.paa"};
						case "CREATED": {"\A3\ui_f\data\map\mapcontrol\taskIconCreated_CA.paa"};
						default {"\A3\ui_f\data\map\mapcontrol\taskIcon_CA.paa"};
					}];
					_tl lbSetColor [_i, switch (_st) do {
						case "SUCCEEDED": {[0.45,0.8,0.35,1]};
						case "FAILED": {[0.9,0.3,0.3,1]};
						case "CANCELED": {[0.55,0.55,0.55,1]};
						default {[0.89,0.90,0.91,1]};
					}];
					_tl lbSetTooltip [_i, (["Current task","Assigned","Not started","Done","Failed","Cancelled"] param [_k + 1, ""]) + (if ((count _t) > 25) then {": " + _t} else {""})];
				} forEach _rows;
			};
		};

		private _lh = (_yPos max (0.03 * safezoneH)) min ((if (player getVariable ["cpReady",true]) then {0.34} else {0.74}) * safezoneH);
		{
			_x params ["_cIdc", "_cI", "_cV"];
			private _cc = _disp displayCtrl _cIdc;
			if (!isNull _cc) then {
				private _cp = ctrlPosition _cc;
				if (abs ((_cp select _cI) - _cV) > 0.0005) then {_cp set [_cI, _cV]; _cc ctrlSetPosition _cp; _cc ctrlCommit 0};
			};
		} forEach ([[2302, 3, _lh], [94832, 3, _lh], [94831, 3, (0.165 * safezoneH) + _lh + (0.05 * safezoneH)], [94833, 1, safezoneY + (0.17 * safezoneH) + _lh + (0.008 * safezoneH)]] + (if (player getVariable ["cpReady",true]) then {
			private _mY = safezoneY + (0.228 * safezoneH) + _lh;
			private _mH = (safezoneY + (0.995 * safezoneH)) - _mY;
			[[94862, 1, _mY], [94862, 3, _mH], [94863, 1, _mY + (0.006 * safezoneH)], [94864, 1, _mY + (0.04 * safezoneH)], [94864, 3, _mH - (0.05 * safezoneH)]]
		} else {[]}));
		sleep 1;
	};
};