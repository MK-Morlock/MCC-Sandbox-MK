if !(call MCCMK_fnc_mccActive) exitWith {_this spawn {waitUntil {sleep 2; call MCCMK_fnc_mccActive}; _this call MCCMK_fnc_squadRearmInit}};
if (!hasInterface) exitWith {};

MCCMK_srHasIDs = (supportInfo "u:actionIDs*") isNotEqualTo [];
MCCMK_srHeld = {
	params ["_u", "_v"];
	private _i = _u getVariable [_v, -1];
	if (MCCMK_srHasIDs) then {(_i >= 0) && {_i in (actionIDs _u)}} else {_i >= 0}
};
MCCMK_srUseAce = {isClass (configFile >> "CfgPatches" >> "ace_arsenal") && {(missionNamespace getVariable ["MCCMK_squadArsenalType", 0]) == 0}};
MCCMK_srVATitle = {["Virtual Arsenal", "ACE Arsenal"] select (call MCCMK_srUseAce)};
MCCMK_srOn = {(missionNamespace getVariable ["MCCMK_squadRearm", true]) && {(call MCCMK_fnc_trgmMode) != 1}};
MCCMK_srBoxTypes = ["ReammoBox_F", "ReammoBox", "Cargo_base_F"];
MCCMK_srAmmoTypes = ["MCC_ammoBox", "MCC_crateAmmo", "MCC_crateAmmoBigWest", "MCC_crateAmmoBigEast", "MCC_crateAmmoBigEast_black"];
MCCMK_srNoTypes = ["MCC_crateSupply", "MCC_crateFuel", "MCC_crateSupplyBigWest", "MCC_crateFuelBigWest", "MCC_crateSupplyBigEast", "MCC_crateFuelBigEast", "MCC_crateSupplyBigEast_black", "MCC_crateFuelBigEast_black"];
MCCMK_srExcluded = {
	params ["_o"];
	(_o getVariable ["MCC_vaultNoInventory", false])
	|| {_o getVariable ["MCCMK_noRearm", false]}
	|| {(typeOf _o) in MCCMK_srNoTypes}
	|| {_o isKindOf "WeaponHolder"}
	|| {_o isKindOf "WeaponHolderSimulated"}
};
MCCMK_srIsMainBox = {
	params ["_o"];
	private _s = _o getVariable "mcc_mainBoxSide";
	if (isNil "_s") exitWith {false};
	private _me = side group player;
	if (_s isEqualType "") exitWith {(toUpper _s) in [toUpper (str _me), ["", "GUER"] select (_me isEqualTo resistance)]};
	_s isEqualTo _me
};
MCCMK_srIsBox = {
	params ["_o"];
	if (isNull _o || {!alive _o} || {[_o] call MCCMK_srExcluded}) exitWith {false};
	if ((typeOf _o) in MCCMK_srAmmoTypes) exitWith {true};
	if (!isNil {_o getVariable "mcc_mainBoxSide"} || {!isNil {_o getVariable "MCC_virtual_cargo"}}) exitWith {true};
	((MCCMK_srBoxTypes findIf {_o isKindOf _x}) >= 0)
	&& {!(
		(magazineCargo _o) isEqualTo [] &&
		{(weaponCargo _o) isEqualTo []} &&
		{(itemCargo _o) isEqualTo []} &&
		{(backpackCargo _o) isEqualTo []}
	)}
};
MCCMK_srIsVABox = {
	params ["_o"];
	private _m = missionNamespace getVariable ["MCCMK_squadArsenal", 0];
	if (_m == 0 || {isNull _o} || {!alive _o} || {[_o] call MCCMK_srExcluded}) exitWith {false};
	if ([_o] call MCCMK_srIsMainBox) exitWith {true};
	(_m == 2) && {(typeOf _o) in MCCMK_srAmmoTypes}
};
MCCMK_srCan = {
	params ["_u"];
	if (isNull _u) exitWith {false};
	if (time > (_u getVariable ["MCCMK_srCanT", -1])) then {
		_u setVariable ["MCCMK_srCanT", time + 0.75];
		private _side = side group _u;
		private _ok = (([_side] call MCCMK_fnc_spawnPoints) findIf {(_x distance2D _u) < 100}) >= 0;
		if (!_ok) then {
			_ok = ((missionNamespace getVariable ["MCC_staticShips", []]) findIf {!isNull _x && {(_x getVariable ["MCC_side", sideUnknown]) isEqualTo _side} && {(_x distance2D _u) < 100}}) >= 0;
		};
		if (!_ok) then {_ok = ((nearestObjects [_u, [], 20]) findIf {[_x] call MCCMK_srIsBox}) >= 0};
		_u setVariable ["MCCMK_srCan", _ok];
	};
	_u getVariable ["MCCMK_srCan", false]
};
MCCMK_srSel = {
	params ["_c", "_t"];
	(_c == _t) || {_c == player && {_t in (groupSelectedUnits player)}}
};

MCCMK_srUnstick = {
	params ["_t"];
	if (isNull _t) exitWith {};
	if (!alive _t) exitWith {[format ["%1 is dead - can't unstick.", name _t]] call MCCMK_fnc_hint};
	if (vehicle _t != _t) exitWith {[format ["%1 is in a vehicle - can't unstick.", name _t]] call MCCMK_fnc_hint};
	private _old = getPosATL _t;
	private _new = _t getPos [(1 + random 4), random 360];
	_t setPosATL _new;
	["INFO", "squad rearm", "unstick: %1 moved %2 m from %3", [name _t, (_old distance2D _new) toFixed 1, mapGridPosition _old]] call MCC_fnc_log;
};

MCCMK_srAddUnitActions = {
	params ["_u"];
	if (isNull _u || {_u == player}) exitWith {};
	if !([_u, "MCCMK_srActDef"] call MCCMK_srHeld) then {
		_u setVariable ["MCCMK_srActDef", _u addAction [
			"Rearm - Default Loadout",
			{
				[[_this select 0], "default"] call MCCMK_fnc_squadRearmUnits;
			},
			nil, 1.35, false, true, "",
			"(call MCCMK_srOn) && {[_this, _target] call MCCMK_srSel} && {[_target] call MCCMK_srCan}"
		]];
	};
	if !([_u, "MCCMK_srActVA"] call MCCMK_srHeld) then {
		_u setVariable ["MCCMK_srActVA", _u addAction [
			"Rearm - Last VA Loadout",
			{
				[[_this select 0], "va"] call MCCMK_fnc_squadRearmUnits;
			},
			nil, 1.3, false, true, "",
			"(call MCCMK_srOn) && {[_this, _target] call MCCMK_srSel} && {[_target] call MCCMK_srCan}"
		]];
	};
	if !([_u, "MCCMK_srActUnstick"] call MCCMK_srHeld) then {
		_u setVariable ["MCCMK_srActUnstick", _u addAction [
			"Unstick AI",
			{[_this select 0] call MCCMK_srUnstick},
			nil, -100, false, true, "",
			"(call MCCMK_srOn) && {[_this, _target] call MCCMK_srSel}",
			12
		]];
	};
};

MCCMK_srAddBoxAction = {
	params ["_u"];
	if (isNull _u || {[_u, "MCCMK_srActBox"] call MCCMK_srHeld}) exitWith {};
	_u setVariable ["MCCMK_srActBox", _u addAction [
		"<t color='#90EE90'>Rearm</t>",
		{
			private _box = cursorObject;
			if !([_box] call MCCMK_srIsBox) then {
				_box = objNull;
				{
					if (isNull _box && {[_x] call MCCMK_srIsBox}) then {_box = _x};
				} forEach (nearestObjects [player, [], 7]);
			};
			if (isNull _box) exitWith {};
			private _ai = (units group player) select {_x != player && {alive _x} && {!isPlayer _x}};
			private _near = _ai select {(_x distance _box) <= 50};
			private _far = _ai - _near;
			private _note = "";
			if (count _far > 0) then {
				_note = format ["Not rearmed (more than 50 m from the box): %1", (_far apply {name _x}) joinString ", "];
			};
			[[player] + _near, "auto", _note] call MCCMK_fnc_squadRearmUnits;
		},
		nil, 1.5, false, true, "",
		"(call MCCMK_srOn) && {_this == player} && {(_this distance cursorObject) < 5} && {[cursorObject] call MCCMK_srIsBox}"
	]];
};

MCCMK_srAddSelfActions = {
	params ["_u"];
	if (isNull _u) exitWith {};
	if !([_u, "MCCMK_srActSelfDef"] call MCCMK_srHeld) then {
		_u setVariable ["MCCMK_srActSelfDef", _u addAction [
			"Rearm - Default Loadout",
			{[[player], "default_p"] call MCCMK_fnc_squadRearmUnits},
			nil, 1.4, false, true, "",
			"(call MCCMK_srOn) && {_this == player} && {_target == player} && {[player] call MCCMK_srCan}"
		]];
	};
	if !([_u, "MCCMK_srActSelfVA"] call MCCMK_srHeld) then {
		_u setVariable ["MCCMK_srActSelfVA", _u addAction [
			"Rearm - Last VA Loadout",
			{[[player], "va_p"] call MCCMK_fnc_squadRearmUnits},
			nil, 1.38, false, true, "",
			"(call MCCMK_srOn) && {_this == player} && {_target == player} && {[player] call MCCMK_srCan}"
		]];
	};
	if !([_u, "MCCMK_srActVABox"] call MCCMK_srHeld) then {
		_u setVariable ["MCCMK_srActVABox", _u addAction [
			call MCCMK_srVATitle,
			{
				private _box = cursorObject;
				["INFO", "squad rearm", "arsenal opened by %1 at %2 (%3)", [name player, typeOf _box, mapGridPosition _box]] call MCC_fnc_log;
				if (call MCCMK_srUseAce) then {
					[player, player, true] call ace_arsenal_fnc_openBox;
				} else {
					["Open", true] spawn BIS_fnc_arsenal;
				};
			},
			nil, 1.45, false, true, "",
			"((missionNamespace getVariable ['MCCMK_squadArsenal', 0]) > 0) && {_this == player} && {(_this distance cursorObject) < 5} && {[cursorObject] call MCCMK_srIsVABox} && {private _vt = call MCCMK_srVATitle; if ((_target getVariable ['MCCMK_srVATitleNow', '']) != _vt) then {_target setUserActionText [_target getVariable ['MCCMK_srActVABox', -1], _vt]; _target setVariable ['MCCMK_srVATitleNow', _vt]}; true}"
		]];
	};
};

MCCMK_srSwitchAdded = [];
MCCMK_srEnsure = {
	if (isNull player || {missionNamespace getVariable ["MCCMK_srRefreshBusy", false]}) exitWith {};
	private _g = group player;
	private _us = units _g;
	{
		private _i = player getVariable [_x, -1];
		if (_i >= 0) then {player removeAction _i; player setVariable [_x, -1]};
	} forEach ["MCCMK_srActDef", "MCCMK_srActVA", "MCCMK_srActUnstick"];
	{
		private _u = _x;
		if (alive _u && {local _u} && {isNil {_u getVariable "MCCMK_defaultLoadout"}}) then {
			_u setVariable ["MCCMK_defaultLoadout", getUnitLoadout _u, true];
			["INFO", "squad rearm", "default loadout saved for %1 (as he started)", [name _u]] call MCC_fnc_log;
		};
		if (_u != player) then {[_u] call MCCMK_srAddUnitActions};
	} forEach _us;
	[player] call MCCMK_srAddBoxAction;
	[player] call MCCMK_srAddSelfActions;
	if (!isMultiplayer) then {
		private _ts = missionNamespace getVariable ["MCCMK_squadTeamSwitch", true];
		if (_ts) then {
			{
				if (alive _x && {!isPlayer _x} && {!(_x in switchableUnits)}) then {
					addSwitchableUnit _x;
					MCCMK_srSwitchAdded pushBackUnique _x;
					["INFO", "squad rearm", "team switch: %1 made switchable", [name _x]] call MCC_fnc_log;
				};
			} forEach _us;
		};
		private _gone = MCCMK_srSwitchAdded select {isNull _x || {!alive _x} || {!(_x in _us)} || {!_ts}};
		{
			if (!isNull _x) then {
				removeSwitchableUnit _x;
				["INFO", "squad rearm", "team switch: %1 no longer switchable", [name _x]] call MCC_fnc_log;
			};
		} forEach _gone;
		MCCMK_srSwitchAdded = MCCMK_srSwitchAdded - _gone;
	};
};

MCCMK_srNoteOpen = {
	params ["_k"];
	missionNamespace setVariable ["MCCMK_srOpen_" + _k, [player, getUnitLoadout player]];
};
MCCMK_srNoteClose = {
	params ["_k", "_var", "_label"];
	private _rec = missionNamespace getVariable ["MCCMK_srOpen_" + _k, []];
	missionNamespace setVariable ["MCCMK_srOpen_" + _k, nil];
	[_rec, _var, _label] spawn {
		params ["_rec", "_var", "_label"];
		sleep 0.2;
		private _u = _rec param [0, player];
		if (isNull _u || {!alive _u}) exitWith {};
		private _now = getUnitLoadout _u;
		if ((count _rec) > 1 && {(_rec select 1) isEqualTo _now}) exitWith {
			["INFO", "squad rearm", "%1 closed with no change for %2 - not saved", [_label, name _u]] call MCC_fnc_log;
		};
		_u setVariable [_var, _now, true];
		["INFO", "squad rearm", "%1 saved for %2 - %3", [["last VA loadout", "default loadout"] select (_var == "MCCMK_defaultLoadout"), name _u, _label]] call MCC_fnc_log;
	};
};

[missionNamespace, "arsenalOpened", {
	if !(missionNamespace getVariable ["MCCMK_garageOpen", false]) then {["bis"] call MCCMK_srNoteOpen};
}] call BIS_fnc_addScriptedEventHandler;
[missionNamespace, "arsenalClosed", {
	if (missionNamespace getVariable ["MCCMK_garageOpen", false]) exitWith {};
	["bis", "MCCMK_lastVALoadout", "arsenal"] call MCCMK_srNoteClose;
}] call BIS_fnc_addScriptedEventHandler;
if (isClass (configFile >> "CfgPatches" >> "ace_arsenal")) then {
	["ace_arsenal_displayOpened", {["ace"] call MCCMK_srNoteOpen}] call CBA_fnc_addEventHandler;
	["ace_arsenal_displayClosed", {["ace", "MCCMK_lastVALoadout", "ACE arsenal"] call MCCMK_srNoteClose}] call CBA_fnc_addEventHandler;
};

[] spawn {
	waitUntil {sleep 1; !isNull player};
	sleep 2;
	call MCCMK_srEnsure;

	player addEventHandler ["Respawn", {
		params ["_new", "_old"];
		if (!isNull _old) then {
			{
				private _v = _old getVariable [_x, []];
				if (count _v > 0) then {_new setVariable [_x, _v, true]};
			} forEach ["MCCMK_defaultLoadout", "MCCMK_lastVALoadout"];
		};
		{_new setVariable [_x, -1]} forEach ["MCCMK_srActBox", "MCCMK_srActSelfDef", "MCCMK_srActSelfVA", "MCCMK_srActVABox"];
		[] spawn {sleep 1; call MCCMK_srEnsure};
	}];
	addMissionEventHandler ["PlayerViewChanged", {
		params ["_oldUnit", "_newUnit"];
		if (_oldUnit != _newUnit) then {[] spawn {sleep 0.5; call MCCMK_srEnsure}};
	}];

	private _vOpen = false;
	private _gOpen = false;
	private _next = time + 3;
	while {true} do {
		sleep 0.25;
		private _vd = uiNamespace getVariable ["MCC_rtsMainBox", displayNull];
		private _vNow = (_vd isEqualType displayNull) && {!isNull _vd};
		if (_vNow && {!_vOpen}) then {["vault"] call MCCMK_srNoteOpen};
		if (!_vNow && {_vOpen}) then {["vault", "MCCMK_lastVALoadout", "Vault"] call MCCMK_srNoteClose};
		_vOpen = _vNow;

		private _gd = uiNamespace getVariable ["CP_GEARPANEL_IDD", displayNull];
		private _gNow = (_gd isEqualType displayNull) && {!isNull _gd};
		if (_gNow && {!_gOpen}) then {["role"] call MCCMK_srNoteOpen};
		if (!_gNow && {_gOpen}) then {["role", "MCCMK_defaultLoadout", "Change Role"] call MCCMK_srNoteClose};
		_gOpen = _gNow;

		if (time >= _next) then {
			_next = time + 3;
			call MCCMK_srEnsure;
		};
	};
};
