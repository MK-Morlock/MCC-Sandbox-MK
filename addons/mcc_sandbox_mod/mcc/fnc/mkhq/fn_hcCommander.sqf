/*
	MCCMK_fnc_hcCommander - (server, postInit) "Commandable groups go to High Command": the side's commander (the
	Commander Console role) gets Arma's High Command of every COMMANDABLE AI group of his side - spawned with Commandable:
	Yes, RTS-bought, UAVs - as they appear (checked every 3 s) once the commander's machine has given them their map symbol,
	so he can order them from the map (Ctrl+Space by default) as well as from the Commander Console.
	Left out: his own squad, player-led squads, GAIA groups (not commandable).
	A new commander (the role taken, the mutiny rule, a respawn) gets them instead. As the original MCC's own High Command
	(hc_server.sqf): a "HighCommand" module created on the server and synchronised with the commander - but under its own
	names (MCCMK_hcModules), since the Commander Console skips its group handling when the original's HCWest/HCEast/HCGuer
	exist. Only the groups this added are ever taken away again.
*/
if (hasInterface && {isNil "MCCMK_hcPickEH"}) then {
	MCCMK_hcPickEH = addMissionEventHandler ["GroupIconClick", {
		params ["", "_group", "", "_btn", "", "", "_shift", "_ctrl"];
		if (!isNil "TRGM2_hcIconEH") exitWith {};
		if (_btn == 0 && {!_shift} && {_group isEqualTo (group player)} && {!isNull (objectParent player)}) then {
			private _mine = hcAllGroups player;
			private _hg = grpNull;
			{ if ((group _x) in _mine) exitWith { _hg = group _x; }; } forEach (crew (objectParent player));
			if (!isNull _hg && {isNil "MCCMK_hcPick"}) then {
				MCCMK_hcPick = [_hg, _ctrl] spawn {
					params ["_hg", "_ctrl"];
					uiSleep 0.3;
					private _t = diag_tickTime + 0.6;
					while {diag_tickTime < _t && {!isNull _hg}} do {
						if !(_hg in (hcSelected player)) then {
							if (!_ctrl) then { { player hcSelectGroup [_x, false]; } forEach (hcSelected player); };
							player hcSelectGroup [_hg, true];
						};
						uiSleep 0.05;
					};
					MCCMK_hcPick = nil;
				};
			};
		};
	}];
};
// Main map: handlers wiped by Arma's High Command, put back. Arma's High Command loop (hc_local.sqf in modules_f.pbo)
// ends when the commander's unit changes (team switch, selectPlayer, respawn) or he has no High Command groups left, and
// it then resets the main map with ctrlSetEventHandler [..., ""] for MouseMoving, MouseHolding, MouseButtonDown,
// MouseButtonUp, KeyDown and KeyUp - which removes every handler of those kinds that any mod added, ACE's included (the
// ACE map light stuck at the map's bottom-left corner, the map tool and plotting board that could not be dragged).
// Only one copy of this runs: MK_hcMapFix names the mod that set it up first (MCC Sandbox MK or TRGM2MK).
if (hasInterface && {isNil "MK_hcMapFix"}) then {
	MK_hcMapFix = "MCC Sandbox MK";
	MCCMK_mapWipeDue = false;
	MCCMK_mapTestT = -1;
	// (the handlers put on the map: the test handler always, and after a wipe the ACE ones too - each one removed first,
	//  so there is never a second copy)
	MCCMK_fnMapAdd = {
		params ["_c", "_full"];
		{ _c ctrlRemoveEventHandler _x; } forEach (_c getVariable ["MCCMK_mapIds", []]);
		private _ids = [];
		private _fnAdd = { params ["_ev", "_code"]; _ids pushBack [_ev, _c ctrlAddEventHandler [_ev, _code]]; };
		// (the test handler: it notes when it last ran - once it stops running while the mouse moves on the map, the
		//  handlers have been wiped)
		["MouseMoving", { MCCMK_mapTestT = diag_tickTime; }] call _fnAdd;
		["MouseHolding", { MCCMK_mapTestT = diag_tickTime; }] call _fnAdd;
		if (_full) then {
			// (ACE map, ace_map\functions\fnc_initMainMap.sqf, ACE 3.21.4: map shake panning with the right mouse button,
			//  and the light following the mouse)
			if (isClass (configFile >> "CfgPatches" >> "ace_map")) then {
				["MouseButtonDown", {
					params ["", "_button", "_x", "_y"];
					if (_button == 1) then { ace_map_rightMouseButtonLastPos = [_x, _y]; };
				}] call _fnAdd;
				["MouseMoving", {
					params ["_control", "_x", "_y"];
					if (ace_map_isShaking && {count ace_map_rightMouseButtonLastPos == 2}) then {
						private _lastPos = _control ctrlMapScreenToWorld ace_map_rightMouseButtonLastPos;
						private _newPos = _control ctrlMapScreenToWorld [_x, _y];
						ace_map_lastStillPosition set [0, (ace_map_lastStillPosition select 0) + (_lastPos select 0) - (_newPos select 0)];
						ace_map_lastStillPosition set [1, (ace_map_lastStillPosition select 1) + (_lastPos select 1) - (_newPos select 1)];
						ace_map_rightMouseButtonLastPos = [_x, _y];
					};
				}] call _fnAdd;
				["MouseButtonUp", {
					params ["", "_button"];
					if (_button == 1) then { ace_map_rightMouseButtonLastPos = []; };
				}] call _fnAdd;
				["MouseMoving", {
					params ["_control", "_x", "_y"];
					ace_map_mousePos = _control ctrlMapScreenToWorld [_x, _y];
				}] call _fnAdd;
				["MouseHolding", {
					params ["_control", "_x", "_y"];
					ace_map_mousePos = _control ctrlMapScreenToWorld [_x, _y];
				}] call _fnAdd;
			};
			// (ACE map tools, ace_maptools\XEH_postInitClient.sqf, ACE 3.21.4: dragging and turning the map tool and the
			//  plotting board - ACE's own functions)
			if (isClass (configFile >> "CfgPatches" >> "ace_maptools")) then {
				["MouseMoving", { _this call ace_maptools_fnc_handleMouseMove }] call _fnAdd;
				["MouseButtonDown", { [1, _this] call ace_maptools_fnc_handleMouseButton; }] call _fnAdd;
				["MouseButtonUp", { [0, _this] call ace_maptools_fnc_handleMouseButton }] call _fnAdd;
			};
			// (ACE map gestures, ace_map_gestures\functions\fnc_initDisplayDiary.sqf, ACE 3.21.4: pointing on the map)
			if (isClass (configFile >> "CfgPatches" >> "ace_map_gestures")) then {
				["MouseMoving", {
					if (!ace_map_gestures_enabled) exitWith {};
					params ["_control", "_posX", "_posY"];
					ace_map_gestures_cursorPosition = _control ctrlMapScreenToWorld [_posX, _posY];
					if (!ace_map_gestures_EnableTransmit || {(["ace_maptools"] call ace_common_fnc_isModLoaded) && {ace_maptools_mapTool_isDragging || ace_maptools_mapTool_isRotating}}) exitWith {};
					if (ace_map_gestures_cursorPosition distance2D (ACE_player getVariable ["ace_map_gestures_pointPosition", [0, 0, 0]]) >= 1) then {
						[ACE_player, "ace_map_gestures_pointPosition", ace_map_gestures_cursorPosition, ace_map_gestures_interval] call ace_common_fnc_setVariablePublic;
					};
				}] call _fnAdd;
				["MouseButtonDown", {
					if (!ace_map_gestures_enabled) exitWith {};
					params ["", "_button", "_x", "_y", "_shift", "_ctrl", "_alt"];
					if (_button == 0 && {[_shift, _ctrl, _alt] isEqualTo [false, false, false]}) then {
						ace_map_gestures_EnableTransmit = true;
						[ACE_player, "ace_map_gestures_pointPosition", ace_map_gestures_cursorPosition, ace_map_gestures_interval] call ace_common_fnc_setVariablePublic;
					};
				}] call _fnAdd;
				["MouseButtonUp", {
					if (!ace_map_gestures_enabled) exitWith {};
					params ["", "_button"];
					if (_button == 0) then {
						ace_map_gestures_EnableTransmit = false;
						ACE_player setVariable ["ace_map_gestures_pointPosition", nil, true];
					};
				}] call _fnAdd;
			};
		};
		_c setVariable ["MCCMK_mapIds", _ids];
	};
	// (the watcher, on the map's Draw - High Command leaves Draw handlers alone. It notes a wipe as due when the player
	//  had High Command groups and now has none (a unit change is noted by PlayerViewChanged below), and once a wipe is
	//  due and the mouse has moved over the open map for 10 frames with the test handler not running, it puts the
	//  handlers back)
	MCCMK_fnMapWatch = {
		params ["_c"];
		private _hc = (count (hcAllGroups player)) > 0;
		if ((_c getVariable ["MCCMK_mapHC", false]) && {!_hc}) then { MCCMK_mapWipeDue = true; };
		_c setVariable ["MCCMK_mapHC", _hc];
		private _now = diag_tickTime;
		private _prevT = _c getVariable ["MCCMK_mapDrawT", _now];
		_c setVariable ["MCCMK_mapDrawT", _now];
		if (!MCCMK_mapWipeDue) exitWith { _c setVariable ["MCCMK_mapN", 0]; };
		private _m = getMousePosition;
		if (_m isEqualTo (_c getVariable ["MCCMK_mapMouse", []])) exitWith {};
		_c setVariable ["MCCMK_mapMouse", _m];
		if (MCCMK_mapTestT >= _prevT) exitWith { _c setVariable ["MCCMK_mapN", 0]; };
		private _n = (_c getVariable ["MCCMK_mapN", 0]) + 1;
		_c setVariable ["MCCMK_mapN", _n];
		private _aceP = missionNamespace getVariable ["ace_map_mousePos", []];
		if (_n == 1) then { _c setVariable ["MCCMK_mapAceP", +_aceP]; };
		if (_n >= 10) then {
			MCCMK_mapWipeDue = false;
			_c setVariable ["MCCMK_mapN", 0];
			// (ACE's light still following the mouse with the test handler gone: another mod has already put ACE's handlers back -
			//  only the test handler is added again, no second copies)
			private _back = isClass (configFile >> "CfgPatches" >> "ace_map") && {_aceP isNotEqualTo (_c getVariable ["MCCMK_mapAceP", _aceP])};
			[_c, !_back] call MCCMK_fnMapAdd;
			if (_back) then { ["INFO", "map", "handlers wiped by High Command already put back by another mod - only the test handler added", []] call MCC_fnc_log; } else { ["INFO", "map", "handlers wiped by High Command put back (ACE map %1, map tools %2, map gestures %3)", [isClass (configFile >> "CfgPatches" >> "ace_map"), isClass (configFile >> "CfgPatches" >> "ace_maptools"), isClass (configFile >> "CfgPatches" >> "ace_map_gestures")]] call MCC_fnc_log; };
		};
	};
	// (hooked when the map is opened, once per map control)
	MCCMK_fnMapHook = {
		private _c = (findDisplay 12) displayCtrl 51;
		if (isNull _c || {_c getVariable ["MCCMK_mapHooked", false]}) exitWith {};
		_c setVariable ["MCCMK_mapHooked", true];
		_c setVariable ["MCCMK_mapHC", (count (hcAllGroups player)) > 0];
		_c ctrlAddEventHandler ["Draw", { _this call MCCMK_fnMapWatch; }];
		[_c, false] call MCCMK_fnMapAdd;
	};
	addMissionEventHandler ["Map", { params ["_open"]; if (_open) then { call MCCMK_fnMapHook; }; }];
	// (the player's unit changed - team switch, selectPlayer, respawn: a wipe is due if the unit left had High Command groups)
	addMissionEventHandler ["PlayerViewChanged", {
		params ["_oldUnit", "_newUnit"];
		if (!isNull _oldUnit && {_oldUnit != _newUnit} && {(count (hcAllGroups _oldUnit)) > 0}) then { MCCMK_mapWipeDue = true; };
	}];
	call MCCMK_fnMapHook;
};
if (!isServer) exitWith {};
[] spawn {
	waitUntil {sleep 1; time > 10};
	MCCMK_hcModules = createHashMap;	// side -> [module, commander unit]
	private _teardown = {
		params ["_key"];
		(MCCMK_hcModules getOrDefault [_key, [objNull, objNull]]) params ["_mod", "_old", ["_shared", false]];
		// (MK) EVERY group this module's High Command holds is taken away, not only the ones added here: Arma's module, given
		// no subordinates, puts ALL the side's groups under the commander by itself (his own squad, the evac helicopter...), and
		// those would stay behind when the option is switched off. (Not when the original MCC's own HCWest/HCEast/HCGuer
		// exists:
		// its groups are its own.)
		private _orig = !isNil ((["HCWest", "HCEast", "HCGuer"] select ((["WEST", "EAST", "GUER"] find _key) max 0)));
		if (!isNull _mod && {!isNull (_mod getVariable ["MCCMK_hcSub", objNull])}) then {_orig = true};
		if (_shared) then {_orig = true};
		if (!isNull _old) then {{if (!_orig || {_x getVariable ["MCCMK_hcAdded", false]}) then {_old hcRemoveGroup _x; _x setVariable ["MCCMK_hcAdded", nil, true]}} forEach (hcAllGroups _old)};
		private _sub = if (isNull _mod) then {objNull} else {_mod getVariable ["MCCMK_hcSub", objNull]};
		if (!isNull _mod && {!isNull _old} && {(hcAllGroups _old) isNotEqualTo []}) then {
			["INFO", "MCCMK_fnc_hcCommander", "%1: its High Command module is left in place - %2 still commands other groups with it: %3", [_key, name _old, (hcAllGroups _old) apply {groupId _x}]] call MCC_fnc_log;
			_mod = objNull;
		};
		if (!isNull _mod) then {_mod synchronizeObjectsRemove (synchronizedObjects _mod); private _g = group _mod; if (!isNull _sub) then {deleteVehicle _sub}; deleteVehicle _mod; deleteGroup _g};
		MCCMK_hcModules set [_key, [objNull, objNull]];
	};
	while {true} do {
		private _on = missionNamespace getVariable ["MCCMK_hcCommandable", true];
		{
			private _sd = _x;
			private _key = str _sd;
			if (!_on) then {[_key] call _teardown} else {
				private _uid = (missionNamespace getVariable ["MCC_server", objNull]) getVariable [format ["CP_commander%1", _sd], ""];
				private _cmd = if (_uid == "") then {objNull} else {(allPlayers select {(getPlayerUID _x) == _uid && {alive _x}}) param [0, objNull]};
				(MCCMK_hcModules getOrDefault [_key, [objNull, objNull]]) params ["_mod", "_old"];
				if !(_cmd isEqualTo _old) then {
					[_key] call _teardown;
					if (!isNull _cmd) then {
						private _ex = _cmd getVariable ["BIS_HC_scope", objNull];
						if (!isNull _ex) exitWith {
							MCCMK_hcModules set [_key, [objNull, _cmd, true]];
							["INFO", "MCCMK_fnc_hcCommander", "%1 commander %2: High Command of the side's commandable groups - with the High Command module he already has (%3), none made", [_sd, name _cmd, _ex]] call MCC_fnc_log;
						};
						private _lg = createGroup [sideLogic, true];
						private _m = _lg createUnit ["HighCommand", getPosATL _cmd, [], 0, "NONE"];
						// (MK) ONLY the commandable groups. Arma's High Command module with no "Subordinate" module linked to it adds
						// every group of the commander's side by itself, and it keeps writing those groups' map icons (its own colour,
						// no name) - the MCC console and the Commander Console write theirs twice a second, so every friendly icon
						// flashed, the commander's own squad included. An (empty) Subordinate module is linked: Arma's own rule then
						// adds nothing by itself, and the groups are the ones given below.
						private _sb = _lg createUnit ["HighCommandSubordinate", getPosATL _cmd, [], 0, "NONE"];
						if (isNull _sb) then {_m synchronizeObjectsAdd [_cmd]} else {_m synchronizeObjectsAdd [_cmd, _sb]; _m setVariable ["MCCMK_hcSub", _sb]};
						_m setVariable ["addAllGroups", false, true];
						// (MK) "the waypoint under the mouse" given its empty value from the start. Arma's script (HC_GUI.sqf) only
						// sets it when the mouse passes over a group icon on the main map, and its right-click code reads it without
						// checking: a right-click on a group icon before that - on the MCC console's map, say - gave "Undefined
						// variable _wpover" (lines 196 and 224). With the empty value it simply does nothing.
						_m setVariable ["wpover", [grpNull]];
						_m setVariable ["groupover", grpNull];
						_m setVariable ["wpover_click", []];
						MCCMK_hcModules set [_key, [_m, _cmd]];
					};
				};
				if (!isNull _cmd) then {
					private _want = allGroups select {
						(side _x) isEqualTo _sd && {_x getVariable ["MCC_canbecontrolled", false]} && {!isPlayer (leader _x)}
						&& {_x != group _cmd} && {((units _x) findIf {alive _x}) >= 0}
					};
					private _have = hcAllGroups _cmd;
					private _new = _want - _have;
					{
						if ((_x getVariable ["MCCMK_hcSym", ""]) == _uid) then {
							_cmd hcSetGroup [_x]; _x setVariable ["MCCMK_hcAdded", true, true];
						} else {
							if ((_x getVariable ["MCCMK_hcAsked", ""]) != _uid) then {_x setVariable ["MCCMK_hcAsked", _uid]; [_x] remoteExec ["MCCMK_fnc_hcSymbolWait", _cmd]};
						};
					} forEach _new;
					// (MK) anything else Arma's module put under him by itself is taken away again (see above), and said in the log
					private _orig = !isNil ((["HCWest", "HCEast", "HCGuer"] select ((["WEST", "EAST", "GUER"] find _key) max 0)));
					private _modSub = (MCCMK_hcModules getOrDefault [_key, [objNull, objNull]]) select 0;
					if (!isNull _modSub && {!isNull (_modSub getVariable ["MCCMK_hcSub", objNull])}) then {_orig = true};
					if ((MCCMK_hcModules getOrDefault [_key, []]) param [2, false]) then {_orig = true};
					private _kept = _have select {!(_x in _want) && {!(_x getVariable ["MCCMK_hcAdded", false])}};
					if (_orig && {(_cmd getVariable ["MCCMK_hcKeptLogged", ""]) != str _kept}) then {
						_cmd setVariable ["MCCMK_hcKeptLogged", str _kept];
						if (_kept isNotEqualTo []) then {["INFO", "MCCMK_fnc_hcCommander", "%1: left in High Command - put there by another script, not by MCC: %2", [_sd, (_kept apply {format ["%1 (%2)", groupId _x, typeOf (vehicle (leader _x))]}) joinString ", "]] call MCC_fnc_log;};
					};
					private _out = _have select {!(_x in _want) && {!_orig || {_x getVariable ["MCCMK_hcAdded", false]}}};
					{
						_cmd hcRemoveGroup _x; _x setVariable ["MCCMK_hcAdded", nil, true];
					} forEach _out;
					private _modNow = (MCCMK_hcModules getOrDefault [_key, [objNull, objNull]]) select 0;
					if (!isNull _modNow) then {_modNow setVariable ["addAllGroups", false, true]};
				};
			};
		} forEach [west, east, independent];
		sleep 3;
	};
};
