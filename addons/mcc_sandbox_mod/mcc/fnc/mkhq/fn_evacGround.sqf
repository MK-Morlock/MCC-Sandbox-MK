/*
	MCCMK_fnc_evacGround - (MK) evac vehicle names and ground control: its orders for players out of the vehicle, from
	anywhere - "Call <name>" in the scroll menu (and / or the ACE self-interaction menu, as "MCC actions with ACE" says).
	Clicking it opens the orders under it for 10 s (right click closes them): the same orders as aboard (MCCMK_fnc_evacMenu
	"do" flies them - this only gives them from a second place). Sling Load lists what it can lift within 250 m of you, or
	within 250 m of the helicopter, in turquoise, when it is more than 250 m away; picking one: it picks it up and holds.
	["name", heli]                  its name (MCCMK_evacName, else its type's name)
	["init", heli, side]            (server, MCC_fnc_setEvac) its name and ground control, from the MCC evac panel's Name box
	                                and tick if they came with it (MCCMK_evacNext), else its type's name (numbered if another
	                                evac of the side has it) and ground control on
	["can", unit, heli]             may the unit give it ground orders now ("Evac ground control - who can use it", MCCMK_fnc_evacWho)
	["rowOk", order key, heli]       is that order shown now (the sling orders: with or without a load)
	["refresh"]                     the player's "Call <name>" entries made again (a new evac, a rename, a tick, respawn)
	["rename" / "tick" / "focus", "mcc" / "cc", (ticked)]   the MCC evac panel's / Commander console's controls
	["open", heli] / ["order", heli, key] / ["slingList", heli, priority] / ["slingPick", heli, index]   the ground menu
	["vorder", vehicle, key]        a car's or boat's ground order: Move (the plain move order), RTB
	["lightsCombo", list, ("next")] / ["lightsSet", list, index, "mcc" / "cc"]   the selected evac car's or boat's lights
	["lightsNext", list, index]     the MCC evac panel's Lights list for the next car or boat spawned
	["garageSel"]                   (spawned) the garage on the selected evac itself
	["smokeCombo", list] / ["smokeSet", list, index]   the sling load smoke colour list (MCCMK_slingSmokeCol)
*/
params [["_mode", "", [""]], ["_a", objNull], ["_b", objNull], ["_c", objNull]];

private _rows = [
	["infil", "Infil", "#FFFF00"],
	["exfil", "Exfil", "#FFFF00"],
	["move", "Move", "#FFFFFF"],
	["pmove", "Precise Move", "#FFFFFF"],
	["land", "Land", "#FFFFFF"],
	["slinglist", "Sling Load", "#C040FF"],
	["slinglz", "Sling Load LZ", "#C040FF"],
	["slingdrop", "Sling Load Drop", "#C040FF"],
	["rtb", "RTB", "#90EE90"],
	["hold", "Hold", "#FFA500"],
	["wave", "Wave Off", "#FF0000"]
];
//(MK) a car's or boat's ground menu: the orders its console list has (Move: the plain move order, engine left alone)
private _vrows = [
	["von", "Move", "#FFFFFF"],
	["vrtb", "RTB", "#90EE90"]
];
private _smokes = [["Green", "SmokeShellGreen"], ["Red", "SmokeShellRed"], ["Yellow", "SmokeShellYellow"], ["Purple", "SmokeShellPurple"], ["Blue", "SmokeShellBlue"], ["Orange", "SmokeShellOrange"], ["White", "SmokeShell"]];
//(MK) the menu's vehicles by their id (the entries hold the id; looking a deleted vehicle up by its net id filled the log)
if (isNil "MCCMK_gcMap") then {MCCMK_gcMap = createHashMap};
//(MK) a name not yet used by another of the side's evacs: "Huron", "Huron 2", ...
private _fnUnique = {
	params ["_nm", "_veh", "_side"];
	private _taken = ((missionNamespace getVariable [format ["MCC_evacVehicles_%1", _side], []]) - [_veh]) apply {["name", _x] call MCCMK_fnc_evacGround};
	private _out = _nm;
	private _i = 2;
	while {_out in _taken} do {_out = format ["%1 %2", _nm, _i]; _i = _i + 1};
	_out
};
private _rowCond = {
	params ["_k", "_h"];
	switch (_k) do {
		case "slinglist": {isNull (getSlingLoad _h)};
		case "slinglz": {!isNull (getSlingLoad _h)};
		case "slingdrop": {!isNull (getSlingLoad _h) && {(speed _h) < 8}};
		default {true};
	}
};

switch (_mode) do {
	case "name": {
		if (isNull _a) exitWith {""};
		private _n = _a getVariable ["MCCMK_evacName", ""];
		if (_n == "") then {_n = getText (configOf _a >> "displayName")};
		if (_n == "") then {_n = typeOf _a};
		_n
	};
	case "init": {
		private _next = missionNamespace getVariable ["MCCMK_evacNext", ["", true]];
		MCCMK_evacNext = nil;
		_next params [["_nm", ""], ["_on", true], ["_lights", ""]];
		if ((_nm splitString " ") isEqualTo []) then {
			_nm = getText (configOf _a >> "displayName");
			if (_nm == "") then {_nm = typeOf _a};
		};
		_a setVariable ["MCCMK_evacName", [_nm, _a, _b] call _fnUnique, true];
		_a setVariable ["MCCMK_groundCtrl", _on, true];
		// a car's or boat's lights, from the MCC evac panel's Lights list for the next spawn
		if (_lights in ["parked", "drl"] && {(_a isKindOf "LandVehicle") || {_a isKindOf "Ship"}}) then {["apply", _a, _lights] remoteExec ["MCCMK_fnc_vehLights", _a]};
	};
	case "can": {
		private _u = _a;
		private _h = _b;
		//(MK) aboard: a helicopter or VTOL has its own on-board menu; a car or boat shows this one to its passengers too
		if (isNull _u || {isNull _h} || {!alive _h} || {(_u in (crew _h)) && {[_h] call MCCMK_fnc_evacFlies}}) exitWith {false};
		if !(_h getVariable ["MCCMK_groundCtrl", true]) exitWith {false};
		private _d = driver _h;
		if (isNull _d || {!alive _d} || {isPlayer _d}) exitWith {false};
		if !(_h in (missionNamespace getVariable [format ["MCC_evacVehicles_%1", _h getVariable ["MCC_evacSide", side (group _u)]], []])) exitWith {false};
		if ((_h getVariable ["MCC_evacSide", side (group _u)]) != (side (group _u))) exitWith {false};
		//(MK) "Evac ground control - who can use it" (values: 0 squad leaders, 2 squad leaders carrying a Commander console,
		// 1 everyone with a Commander console, 3 everyone on the vehicle's side); the side's commander always
		[_u, ["sl", "evc", "slc", "ev"] param [missionNamespace getVariable ["MCCMK_evacGroundWho", 0], "sl"]] call MCCMK_fnc_evacWho
	};
	case "rowOk": {[_a, _b] call _rowCond};
	case "refresh": {
		if (!hasInterface) exitWith {};
		// (several asked at once - a new evac on every machine - make it once)
		MCCMK_gcRefreshT = time + 0.5;
		uiSleep 0.6;
		if (time < (missionNamespace getVariable ["MCCMK_gcRefreshT", 0])) exitWith {};
		waitUntil {uiSleep 0.2; !isNull player};
		{player removeAction _x} forEach (missionNamespace getVariable ["MCCMK_gcIds", []]);
		if (!isNil "ace_interact_menu_fnc_removeActionFromObject") then {
			{[player, 1, ["ACE_SelfActions", "MCCMK_gcEvac", _x]] call ace_interact_menu_fnc_removeActionFromObject} forEach (missionNamespace getVariable ["MCCMK_gcAce", []]);
			if (missionNamespace getVariable ["MCCMK_gcAceRoot", false]) then {[player, 1, ["ACE_SelfActions", "MCCMK_gcEvac"]] call ace_interact_menu_fnc_removeActionFromObject; MCCMK_gcAceRoot = false};
		};
		MCCMK_gcIds = [];
		MCCMK_gcAce = [];
		// (a Respawn handler goes with the player to his new body: added once)
		if (isNil "MCCMK_gcRespawn") then {
			MCCMK_gcRespawn = player addEventHandler ["Respawn", {["refresh"] spawn MCCMK_fnc_evacGround}];
		};
		private _menu = call MCCMK_fnc_aceMode;
		private _ace = !isNil "ace_interact_menu_fnc_createAction";
		private _helis = (missionNamespace getVariable [format ["MCC_evacVehicles_%1", side (group player)], []]) select {alive _x && {([_x] call MCCMK_fnc_evacFlies) || {_x isKindOf "LandVehicle"} || {_x isKindOf "Ship"}}};
		MCCMK_gcMap = createHashMapFromArray (_helis apply {[netId _x, _x]});
		// the ACE menu: one "Evac" entry, the vehicles under it by name, their orders under those
		if (_ace && {_menu in [0, 2]} && {_helis isNotEqualTo []}) then {
			private _ev = ["MCCMK_gcEvac", "Evac", "", {}, {
				!visibleMap && {((missionNamespace getVariable [format ["MCC_evacVehicles_%1", side (group _player)], []]) findIf {["can", _player, _x] call MCCMK_fnc_evacGround}) >= 0}
			}] call ace_interact_menu_fnc_createAction;
			[player, 1, ["ACE_SelfActions"], _ev] call ace_interact_menu_fnc_addActionToObject;
			MCCMK_gcAceRoot = true;
		};
		{
			private _h = _x;
			private _slot = _forEachIndex;
			private _nid = netId _h;
			private _hv = format ["((MCCMK_gcMap getOrDefault ['%1', objNull]))", _nid];
			private _can = format ["['can', _this, %1] call MCCMK_fnc_evacGround", _hv];
			private _open = format ["{((missionNamespace getVariable ['MCCMK_gcOpen', [objNull, -1]]) select 0) isEqualTo %1} && {time < ((missionNamespace getVariable ['MCCMK_gcOpen', [objNull, -1]]) select 1)}", _hv];
			//(MK) whole numbers, far apart: entries with priorities a fraction apart changed places in the menu
			private _p0 = -100000 - (_slot * 100000);
			//(MK) a VTOL plane: no Precise Move and no sling orders
			private _rw = if ([_h] call MCCMK_fnc_evacFlies) then {
				if (_h isKindOf "Plane") then {_rows select {!((_x select 0) in ["pmove", "slinglist", "slinglz", "slingdrop"])}} else {_rows}
			} else {_vrows};
			if (!_ace || {_menu in [0, 1]}) then {
				MCCMK_gcIds pushBack (player addAction [
					format ["Call %1", ["name", _h] call MCCMK_fnc_evacGround],
					{(_this select 3) params ["_n"]; ["open", (MCCMK_gcMap getOrDefault [_n, objNull])] call MCCMK_fnc_evacGround},
					[_nid], _p0, false, false, "", _can + " && {!visibleMap}", -1, false, ""
				]);
				{
					_x params ["_k", "_t", "_col"];
					private _pr = _p0 - (1000 * (_forEachIndex + 1));
					MCCMK_gcIds pushBack (player addAction [
						format ["<t color='%1'>&#160;&#160;&#160;%2</t>", _col, _t],
						{(_this select 3) params ["_n", "_k", "_pr"]; ["order", (MCCMK_gcMap getOrDefault [_n, objNull]), _k, _pr] call MCCMK_fnc_evacGround},
						[_nid, _k, _pr], _pr, false, _k != "slinglist", "",
						format ["%1 && %2 && {['rowOk', '%3', %4] call MCCMK_fnc_evacGround}", _can, _open, _k, _hv], -1, false, ""
					]);
				} forEach _rw;
			};
			if (_ace && {_menu in [0, 2]}) then {
				private _id = "MCCMK_gc_" + _nid;
				private _root = [
					_id, ["name", _h] call MCCMK_fnc_evacGround, "", {},
					{(_this select 2) params ["_n"]; !visibleMap && {["can", _player, (MCCMK_gcMap getOrDefault [_n, objNull])] call MCCMK_fnc_evacGround}},
					{
						params ["_target", "_player", "_args"];
						_args params ["_n"];
						private _h = (MCCMK_gcMap getOrDefault [_n, objNull]);
						private _r = [];
						{
							_x params ["_k", "_t"];
							if ([_k, _h] call (_args select 1)) then {
								private _a = if (_k == "slinglist") then {
									[
										format ["MCCMK_gc_%1_%2", _n, _k], _t, "", {}, {true},
										{
											params ["_target", "_player", "_args"];
											_args params ["_n"];
											private _h = (MCCMK_gcMap getOrDefault [_n, objNull]);
											private _far = (_player distance2D _h) > 250;
											private _rr = [];
											{
												private _dn = getText (configOf _x >> "displayName");
												if (_dn == "") then {_dn = typeOf _x};
												_rr pushBack [[
													format ["MCCMK_gc_%1_sl%2", _n, _forEachIndex], format ["%1 - %2 m", _dn, round (([_player, _h] select _far) distance2D _x)], "",
													{(_this select 2) params ["_n", "_v"]; ["do", (MCCMK_gcMap getOrDefault [_n, objNull]), "sling", _v] spawn MCCMK_fnc_evacMenu}, {true}, {}, [_n, _x]
												] call ace_interact_menu_fnc_createAction, [], _target];
											} forEach (["list", _h, "", [_player, _h] select _far] call MCCMK_fnc_evacMenu);
											_rr
										}, [_n]
									] call ace_interact_menu_fnc_createAction
								} else {
									[format ["MCCMK_gc_%1_%2", _n, _k], _t, "", {(_this select 2) params ["_n", "_k"]; ["order", (MCCMK_gcMap getOrDefault [_n, objNull]), _k, 0] call MCCMK_fnc_evacGround}, {true}, {}, [_n, _k]] call ace_interact_menu_fnc_createAction
								};
								_r pushBack [_a, [], _target];
							};
						} forEach (_args select 2);
						_r
					},
					[_nid, _rowCond, _rw]
				] call ace_interact_menu_fnc_createAction;
				[player, 1, ["ACE_SelfActions", "MCCMK_gcEvac"], _root] call ace_interact_menu_fnc_addActionToObject;
				MCCMK_gcAce pushBack _id;
			};
		} forEach _helis;
	};
	case "open": {
		if (isNull _a) exitWith {};
		MCCMK_gcOpen = [_a, time + 10];
		private _d46 = findDisplay 46;
		if (!isNull _d46 && {!(_d46 getVariable ["MCCMK_gcRc", false])}) then {
			_d46 setVariable ["MCCMK_gcRc", true];
			_d46 displayAddEventHandler ["MouseButtonDown", {
				if ((_this select 1) == 1) then {MCCMK_gcOpen = [objNull, -1]; MCCMK_gcSlT = -1};
				false
			}];
		};
	};
	case "order": {
		if (isNull _a) exitWith {};
		if (_b == "slinglist") exitWith {["slingList", _a, _c] call MCCMK_fnc_evacGround};	// (the list's place: under this entry's priority)
		MCCMK_gcOpen = [objNull, -1];
		MCCMK_gcSlT = -1;
		if (_b in ["von", "voff", "vrtb"]) exitWith {["vorder", _a, _b] spawn MCCMK_fnc_evacGround};
		["do", _a, _b] spawn MCCMK_fnc_evacMenu;
	};
	case "vorder": {
		// a car's or boat's order, as its console list sends it (Move engine on 0, engine off 1, RTB 8; no flying height)
		if !(["can", player, _a] call MCCMK_fnc_evacGround) exitWith {["The evac vehicle cannot take that order now"] call MCCMK_fnc_hint};
		private _p = [];
		private _ld = [0, 1, 8] select (["von", "voff", "vrtb"] find _b);
		if (_b == "vrtb") then {
			_p = _a getVariable ["MCC_evacStartPos", []];
			if ((count _p) < 2) exitWith {["This evac has no start position"] call MCCMK_fnc_hint};
		} else {
			MCCMK_evacMenuClick = [];
			openMap [true, false];
			["Left click on the map"] call MCCMK_fnc_hint;
			onMapSingleClick "MCCMK_evacMenuClick = _pos; onMapSingleClick ''; true";
			private _t = time + 2;
			waitUntil {uiSleep 0.05; visibleMap || {time > _t}};
			waitUntil {uiSleep 0.05; (count MCCMK_evacMenuClick) > 0 || {!visibleMap}};
			onMapSingleClick "";
			_p = +MCCMK_evacMenuClick;
			if ((count _p) > 0) then {openMap [false, false]};
		};
		if ((count _p) < 2) exitWith {};
		_p = [_p select 0, _p select 1, 0];
		[[_p], 5000, _ld, [netId _a, _a]] remoteExec ["MCC_fnc_evacMove", _a, false];
		["show", _a, _p, ["Move", "Move", "RTB"] select (["von", "voff", "vrtb"] find _b)] remoteExec ["MCCMK_fnc_evacMark", [player]];
	};
	case "smokeCombo": {
		// the sling load smoke colour list (Commander console evac tab, the sling load vehicle list)
		lbClear _a;
		private _cur = profileNamespace getVariable ["MCCMK_slingSmokeCol", "SmokeShellGreen"];
		private _sel = 0;
		{
			private _i = _a lbAdd (_x select 0);
			_a lbSetData [_i, _x select 1];
			if ((_x select 1) == _cur) then {_sel = _i};
		} forEach _smokes;
		_a lbSetCurSel _sel;
	};
	case "lightsCombo": {
		// the evac lights list (_b: the short names, for the Commander console)
		lbClear _a;
		{
			private _i = _a lbAdd (_x select 0);
			_a lbSetData [_i, _x select 1];
		} forEach [["Default", ""], ["Parked", "parked"], ["DRL", "drl"]];
		// (filling it is not a choice by the player - "lightsSet" leaves the vehicle alone; "focus" shows its setting)
		MCCMK_gcFocusing = true;
		_a lbSetCurSel (if (_b isEqualTo "next") then {(["", "parked", "drl"] find (missionNamespace getVariable ["MCCMK_evacLightsNext", ""])) max 0} else {0});
		MCCMK_gcFocusing = false;
	};
	case "lightsSet": {
		// the selected evac car's or boat's lights (MCCMK_fnc_vehLights, as the Spawn panel's Lights list)
		if (missionNamespace getVariable ["MCCMK_gcFocusing", false]) exitWith {};
		private _d = ctrlParent _a;
		private _h = if (_c isEqualTo "cc") then {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", playerSide], []]) param [lbCurSel (_d displayCtrl 9103), objNull]
		} else {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []]) param [lbCurSel (_d displayCtrl 42), objNull]
		};
		if (isNull _h || {!alive _h} || {_b < 0} || {!((_h isKindOf "LandVehicle") || {_h isKindOf "Ship"})}) exitWith {};
		private _m = _a lbData _b;
		if (_m == (_h getVariable ["MCCMK_lights", ""])) exitWith {};
		if (_m == "") then {["remove", _h] remoteExec ["MCCMK_fnc_vehLights", _h]} else {["apply", _h, _m] remoteExec ["MCCMK_fnc_vehLights", _h]};
		[format ["%1: lights - %2", ["name", _h] call MCCMK_fnc_evacGround, ["default", "off when parked", "DRL"] select (["", "parked", "drl"] find _m)]] call MCCMK_fnc_hint;
	};
	case "lightsNext": {
		// the MCC evac panel's Lights list for the next car or boat spawned
		if (missionNamespace getVariable ["MCCMK_gcFocusing", false]) exitWith {};
		if (_b >= 0) then {MCCMK_evacLightsNext = _a lbData _b};
	};
	case "garageSel": {
		// (spawned) the Garage button for the selected evac: the garage on that vehicle itself, where it stands - its paint
		// and parts are changed on it alone (no saved look for its class). The MCC console is closed while it is open.
		disableSerialization;
		private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];
		if (isNull _d) exitWith {};
		private _h = (missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []]) param [lbCurSel (_d displayCtrl 42), objNull];
		if (isNull _h || {!alive _h}) exitWith {["Garage: no evac selected"] call MCCMK_fnc_hint};
		if (!isNil "MCCMK_garageBusy" || {!isNil "MCCMK_zgActive"}) exitWith {};
		MCCMK_garageBusy = true;
		private _panel = [501,502,503,504,500,505,506,507,508,509,511,512,513,514,515,516,517,518,521] findIf {ctrlShown (_d displayCtrl _x)};
		while {dialog} do {closeDialog 0};
		uiSleep 0.2;
		if !([_h, "zeus", findDisplay 46] call MCCMK_fnc_zgOpen) then {
			["Garage: it did not open"] call MCCMK_fnc_hint;
		} else {
			// (its "apply to the others selected" button is Zeus's - not shown here)
			(findDisplay 10511 displayCtrl 341) ctrlShow false;
			waitUntil {uiSleep 0.2; isNil "MCCMK_zgActive"};
		};
		MCCMK_garageBusy = nil;
		uiSleep 0.2;
		createDialog (["mcc_groupGen", "mcc_groupGenButtons"] select (profileNamespace getVariable ["MCC_consoleButtons", false]));
		if (_panel >= 0) then {
			waitUntil {uiSleep 0.1; !isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull])};
			uiSleep 0.3;
			[_panel, true] execVM ((missionNamespace getVariable ["MCC_path", "\mcc_sandbox_mod\"]) + "mcc\general_scripts\groupGen\controlsHandle.sqf");
		};
	};
	case "smokeSet": {
		if (_b >= 0) then {profileNamespace setVariable ["MCCMK_slingSmokeCol", _a lbData _b]};
	};
	case "slingList": {
		// (_b: the Sling Load entry's priority - the rows go just under it)
		// (picking Sling Load again while the list is open closes it)
		if (time < (missionNamespace getVariable ["MCCMK_gcSlT", -1])) exitWith {MCCMK_gcSlT = -1};
		{player removeAction _x} forEach (missionNamespace getVariable ["MCCMK_gcSlIds", []]);
		private _far = (player distance2D _a) > 250;
		private _from = [player, _a] select _far;
		private _list = ["list", _a, "", _from] call MCCMK_fnc_evacMenu;
		private _nm = ["name", _a] call MCCMK_fnc_evacGround;
		if (_list isEqualTo []) exitWith {
			[if (_far) then {format ["Sling load: nothing within 250 m of %1 that it can lift", _nm]} else {format ["Sling load: nothing within 250 m of you that %1 can lift", _nm]}] call MCCMK_fnc_hint;
		};
		private _col = ["#C040FF", "#40E0D0"] select _far;
		private _ids = [];
		{
			private _dn = getText (configOf _x >> "displayName");
			if (_dn == "") then {_dn = typeOf _x};
			_ids pushBack (player addAction [
				format ["<t color='%1'>&#160;&#160;&#160;&#160;&#160;&#160;%2 - %3 m</t>", _col, _dn, round (_from distance2D _x)],
				{(_this select 3) params ["_n", "_i"]; ["slingPick", (MCCMK_gcMap getOrDefault [_n, objNull]), _i] call MCCMK_fnc_evacGround},
				[netId _a, _forEachIndex], _b - 1 - _forEachIndex, false, true, "",
				format ["time < (missionNamespace getVariable ['MCCMK_gcSlT', -1]) && {['can', _this, (MCCMK_gcMap getOrDefault ['%1', objNull])] call MCCMK_fnc_evacGround}", netId _a], -1, false, ""
			]);
		} forEach _list;
		MCCMK_gcSlIds = _ids;
		MCCMK_gcSlRows = _list;
		MCCMK_gcSlT = time + 10;
		MCCMK_gcOpen = [_a, time + 10];
		[_ids] spawn {
			params ["_ids"];
			waitUntil {uiSleep 0.5; time >= (missionNamespace getVariable ["MCCMK_gcSlT", -1]) || {(missionNamespace getVariable ["MCCMK_gcSlIds", []]) isNotEqualTo _ids}};
			{player removeAction _x} forEach _ids;
			if ((missionNamespace getVariable ["MCCMK_gcSlIds", []]) isEqualTo _ids) then {MCCMK_gcSlIds = []};
		};
		["Sling load: pick the vehicle under Sling Load"] call MCCMK_fnc_hint;
	};
	case "slingPick": {
		private _v = (missionNamespace getVariable ["MCCMK_gcSlRows", []]) param [_b, objNull];
		MCCMK_gcSlT = -1;
		MCCMK_gcOpen = [objNull, -1];
		["do", _a, "sling", _v] spawn MCCMK_fnc_evacMenu;
	};
	case "rename": {
		disableSerialization;
		private _cc = _a == "cc";
		private _d = if (_cc) then {findDisplay 2993} else {uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]};
		if (isNull _d) exitWith {};
		private _h = if (_cc) then {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", playerSide], []]) param [lbCurSel (_d displayCtrl 9103), objNull]
		} else {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []]) param [lbCurSel (_d displayCtrl 42), objNull]
		};
		if (isNull _h || {!alive _h}) exitWith {["No evac selected"] call MCCMK_fnc_hint};
		private _nm = ctrlText (_d displayCtrl ([94896, 94894] select _cc));
		if ((_nm splitString " ") isEqualTo []) exitWith {["Type a name in the box beside Rename first"] call MCCMK_fnc_hint};
		private _old = ["name", _h] call MCCMK_fnc_evacGround;
		_nm = [_nm, _h, [call MCC_fnc_evacSide, playerSide] select _cc] call _fnUnique;
		_h setVariable ["MCCMK_evacName", _nm, true];
		[format ["%1 is now %2", _old, _nm]] call MCCMK_fnc_hint;
		[] call MCC_fnc_evacPanelRefresh;
		[] call MCC_fnc_evacConsoleRefresh;
		["refresh"] remoteExec ["MCCMK_fnc_evacGround", 0];
	};
	case "tick": {
		disableSerialization;
		private _cc = _a == "cc";
		private _d = if (_cc) then {findDisplay 2993} else {uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]};
		if (isNull _d || {missionNamespace getVariable ["MCCMK_gcFocusing", false]}) exitWith {};
		private _h = if (_cc) then {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", playerSide], []]) param [lbCurSel (_d displayCtrl 9103), objNull]
		} else {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []]) param [lbCurSel (_d displayCtrl 42), objNull]
		};
		if (isNull _h || {!alive _h}) exitWith {};
		_h setVariable ["MCCMK_groundCtrl", _b, true];
		[format ["%1: ground control %2", ["name", _h] call MCCMK_fnc_evacGround, ["off", "on"] select _b]] call MCCMK_fnc_hint;
		["refresh"] remoteExec ["MCCMK_fnc_evacGround", 0];
	};
	case "focus": {
		disableSerialization;
		private _cc = _a == "cc";
		private _d = if (_cc) then {findDisplay 2993} else {uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]};
		if (isNull _d) exitWith {};
		private _h = if (_cc) then {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", playerSide], []]) param [lbCurSel (_d displayCtrl 9103), objNull]
		} else {
			(missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []]) param [lbCurSel (_d displayCtrl 42), objNull]
		};
		// (setting the ticks here is not a change by the player - "tick" leaves it alone)
		MCCMK_gcFocusing = true;
		private _tk = _d displayCtrl ([94893, 94895] select _cc);
		if (!isNull _tk) then {
			_tk cbSetChecked (!isNull _h && {_h getVariable ["MCCMK_groundCtrl", true]});
			_tk ctrlEnable (!isNull _h);
		};
		private _nb = _d displayCtrl ([94896, 94894] select _cc);
		if (!isNull _nb) then {_nb ctrlSetText (if (isNull _h) then {""} else {["name", _h] call MCCMK_fnc_evacGround})};
		// its lights (cars and boats only - the lights code does not do helicopters)
		private _lt = _d displayCtrl ([94899, 94901] select _cc);
		if (!isNull _lt) then {
			_lt lbSetCurSel ((["", "parked", "drl"] find (if (isNull _h) then {""} else {_h getVariable ["MCCMK_lights", ""]})) max 0);
			_lt ctrlEnable (!isNull _h && {(_h isKindOf "LandVehicle") || {_h isKindOf "Ship"}});
		};
		if (_cc) then {
			private _sk = _d displayCtrl 94897;
			if (!isNull _sk) then {_sk cbSetChecked (profileNamespace getVariable ["MCCMK_slingSmoke", false])};
		} else {
			private _nx = _d displayCtrl 94892;
			if (!isNull _nx) then {_nx cbSetChecked (profileNamespace getVariable ["MCCMK_evacGroundNext", true])};
		};
		MCCMK_gcFocusing = false;
	};
};
