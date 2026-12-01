params [["_mode", "add", [""]], ["_heli", objNull, [objNull]], ["_entry", "", [""]], ["_arg", objNull]];

if (_mode == "list") exitWith {
	private _maxMass = getNumber (configOf _heli >> "slingLoadMaxCargoMass");
	private _side = side (group (driver _heli));
	private _c = getPosATL _heli;
	_c = [_c select 0, _c select 1, 0];
	((nearestObjects [_c, ["LandVehicle", "Ship", "Air", "StaticWeapon", "ReammoBox_F", "ThingX"], 250, true]) select {
		private _v = _x;
		_v != _heli && {alive _v} && {!(_v isKindOf "Man")}
		&& {(_heli canSlingLoad _v) || {(count (getArray (configOf _v >> "slingLoadCargoMemoryPoints")) > 0) && {_maxMass > 0} && {(getMass _v) <= _maxMass}}}
		&& {isNull (ropeAttachedTo _v)} && {isNull (attachedTo _v)}
		&& {((crew _v) findIf {alive _x && {[_side, side (group _x)] call BIS_fnc_sideIsEnemy}}) < 0}
		&& {isNil "ANC_fnc_slingBlock" || {([_v] call ANC_fnc_slingBlock) == ""}}
	}) select [0, 10]
};

if (_mode == "slingList") exitWith {
	private _old = player getVariable ["MCCMK_evacSlingActs", []];
	{player removeAction _x} forEach _old;
	player setVariable ["MCCMK_evacSlingActs", []];
	if (_old isNotEqualTo []) exitWith {};
	private _list = ["list", _heli] call MCCMK_fnc_evacMenu;
	if (_list isEqualTo []) exitWith {["Sling load: nothing within 250 m that this helicopter can lift"] call MCCMK_fnc_hint};
	private _acts = [];
	{
		private _dn = getText (configOf _x >> "displayName");
		if (_dn == "") then {_dn = typeOf _x};
		_acts pushBack (player addAction [
			format ["<t color='#C040FF'>&#160;&#160;&#160;%1 - %2 m%3</t>", _dn, round (_heli distance2D _x), ["", " (heavy)"] select ((getMass _x) > (0.7 * ((getNumber (configOf _heli >> "slingLoadMaxCargoMass")) max 1)))],
			{
				params ["_target", "_caller", "_id", "_a"];
				{player removeAction _x} forEach (player getVariable ["MCCMK_evacSlingActs", []]);
				player setVariable ["MCCMK_evacSlingActs", []];
				["do", _a select 0, "sling", _a select 1] spawn MCCMK_fnc_evacMenu;
			},
			[_heli, _x], 5.379 - (_forEachIndex * 0.001), false, true, "", "true", -1, false, ""
		]);
	} forEach _list;
	player setVariable ["MCCMK_evacSlingActs", _acts];
	["Sling load: pick the vehicle under Sling Load"] call MCCMK_fnc_hint;
	[_acts] spawn {
		params ["_acts"];
		sleep 15;
		if ((player getVariable ["MCCMK_evacSlingActs", []]) isEqualTo _acts) then {
			{player removeAction _x} forEach _acts;
			player setVariable ["MCCMK_evacSlingActs", []];
		};
	};
};

if (_mode == "do") exitWith {
	if (isNull _heli || {!alive _heli}) exitWith {};
	if !([player, _heli] call MCCMK_fnc_evacMenuCan) exitWith {["The evac helicopter cannot take that order now"] call MCCMK_fnc_hint};
	private _h = _heli getVariable ["MCCMK_evacLastH", 50];
	private _load = getSlingLoad _heli;
	private _send = {
		params ["_route", "_landing", ["_sl", [objNull, false, player]]];
		["INFO", "evac menu", "%1 picked '%2' aboard %3 at %4 | insertion %5, route %6, height %7 m | slung now: %8", [name player, _entry, typeOf _heli, mapGridPosition _heli, _landing, _route apply {mapGridPosition _x}, _h, _load]] call MCC_fnc_log;
		[_route, _h, _landing, [netId _heli, _heli], [0, 0], _sl] remoteExec ["MCC_fnc_evacMove", _heli, false];
		private _label = ["infil", "exfil", "move", "land", "slinglz", "sling", "rtb"] find _entry;
		if (_label >= 0) then {
			private _to = allPlayers select {private _g = group _x; ((units _g) findIf {vehicle _x == _heli}) >= 0};
			["show", _heli, _route select ((count _route) - 1), ["Infil", "Exfil", "Move", "Land", "Sling Load LZ", "Sling Load", "RTB"] select _label] remoteExec ["MCCMK_fnc_evacMark", _to];
			["INFO", "evac menu", "order marker '%1' sent to %2", [_entry, _to apply {name _x}]] call MCC_fnc_log;
		};
	};
	private _click = {
		MCCMK_evacMenuClick = [];
		openMap [true, false];
		["Left click on the map"] call MCCMK_fnc_hint;
		onMapSingleClick "MCCMK_evacMenuClick = _pos; onMapSingleClick ''; true";
		private _t = time + 2;
		waitUntil {uiSleep 0.05; visibleMap || {time > _t}};
		waitUntil {uiSleep 0.05; (count MCCMK_evacMenuClick) > 0 || {!visibleMap}};
		onMapSingleClick "";
		private _p = +MCCMK_evacMenuClick;
		if ((count _p) > 0) then {openMap [false, false]} else {
			["INFO", "evac menu", "%1 picked '%2' - the map was closed without a click, no order given", [name player, _entry]] call MCC_fnc_log;
		};
		_p
	};
	switch (_entry) do {
		case "infil": {private _p = call _click; if ((count _p) > 0) then {[[_p], 12] call _send}};
		case "exfil": {private _p = call _click; if ((count _p) > 0) then {[[_p], 13] call _send}};
		case "move": {private _p = call _click; if ((count _p) > 0) then {[[_p], [2, 16] select (!isNull _load)] call _send}};
		case "land": {private _p = call _click; if ((count _p) > 0) then {[[_p], 1] call _send}};
		case "slinglz": {
			if (isNull _load) exitWith {["Sling load drop: nothing is slung under this helicopter"] call MCCMK_fnc_hint};
			private _p = call _click;
			if ((count _p) > 0) then {[[_p], 15] call _send};
		};
		case "slingdrop": {
			if (isNull _load) exitWith {["Sling load drop: nothing is slung under this helicopter"] call MCCMK_fnc_hint};
			private _p = getPosATL _heli;
			[[[_p select 0, _p select 1, 0]], 15] call _send;
		};
		case "sling": {
			if (!isNull _load) exitWith {["Sling load: this helicopter already carries a load"] call MCCMK_fnc_hint};
			if (isNull _arg || {!alive _arg}) exitWith {["Sling load: that vehicle can no longer be lifted"] call MCCMK_fnc_hint};
			[[getPosATL _arg], 14, [_arg, profileNamespace getVariable ["MCCMK_slingSmoke", false], player]] call _send;
		};
		case "rtb": {
			private _start = _heli getVariable ["MCC_evacStartPos", []];
			if ((count _start) < 2) exitWith {["This evac has no start position"] call MCCMK_fnc_hint};
			[[_start], 1] call _send;
			["Evac returning to its start position"] call MCCMK_fnc_hint;
		};
		case "hold": {
			if (isTouchingGround _heli || {((getPosATL _heli) select 2) < 3}) exitWith {["Hold: the helicopter is on the ground"] call MCCMK_fnc_hint};
			private _p = getPosATL _heli;
			[[[_p select 0, _p select 1, 0]], 16] call _send;
		};
		case "wave": {
			if (isTouchingGround _heli || {((getPosATL _heli) select 2) < 3}) exitWith {["Wave off: the helicopter is on the ground"] call MCCMK_fnc_hint};
			private _v = velocity _heli;
			private _dir = if ((vectorMagnitude [_v select 0, _v select 1, 0]) > 2) then {(_v select 0) atan2 (_v select 1)} else {getDir _heli};
			private _p = _heli getPos [500, _dir + 180];
			[[[_p select 0, _p select 1, 0]], 16] call _send;
		};
	};
};

if (!hasInterface || {isNull _heli} || {_heli getVariable ["MCCMK_evacMenuAdded", false]}) exitWith {};
_heli setVariable ["MCCMK_evacMenuAdded", true];
private _menu = call MCCMK_fnc_aceMode;
private _ace = !isNil "ace_interact_menu_fnc_createAction";
private _rows = [
	["infil", "Infil", "#FFFF00", {true}],
	["exfil", "Exfil", "#FFFF00", {true}],
	["move", "Move", "#FFFFFF", {true}],
	["land", "Land", "#FFFFFF", {true}],
	["slinglist", "Sling Load", "#C040FF", {isNull (getSlingLoad _target)}],
	["slinglz", "Sling Load LZ", "#C040FF", {!isNull (getSlingLoad _target)}],
	["slingdrop", "Sling Load Drop", "#C040FF", {!isNull (getSlingLoad _target) && {(speed _target) < 8}}],
	["rtb", "RTB", "#90EE90", {true}],
	["hold", "Hold", "#FFA500", {true}],
	["wave", "Wave Off", "#FF0000", {true}]
];
if (_ace && {_menu in [0, 2]}) then {
	private _root = ["MCCMK_evacMenu", "Evac helicopter", "", {}, {[_player, _target] call MCCMK_fnc_evacMenuCan}] call ace_interact_menu_fnc_createAction;
	[_heli, 1, ["ACE_SelfActions"], _root] call ace_interact_menu_fnc_addActionToObject;
	{
		_x params ["_key", "_text", "_col", "_cond"];
		private _a = if (_key == "slinglist") then {
			[
				"MCCMK_evacMenu_" + _key, _text, "", {}, _cond,
				{
					params ["_target", "_player"];
					private _r = [];
					{
						private _dn = getText (configOf _x >> "displayName");
						if (_dn == "") then {_dn = typeOf _x};
						private _k = [
							format ["MCCMK_evacMenu_sl%1", _forEachIndex], format ["%1 - %2 m%3", _dn, round (_target distance2D _x), ["", " (heavy)"] select ((getMass _x) > (0.7 * ((getNumber (configOf _target >> "slingLoadMaxCargoMass")) max 1)))], "",
							{params ["_t", "_p", "_v"]; ["do", _t, "sling", _v] spawn MCCMK_fnc_evacMenu}, {true}, {}, _x
						] call ace_interact_menu_fnc_createAction;
						_r pushBack [_k, [], _target];
					} forEach (["list", _target] call MCCMK_fnc_evacMenu);
					_r
				}
			] call ace_interact_menu_fnc_createAction
		} else {
			["MCCMK_evacMenu_" + _key, _text, "", {params ["_t", "_p", "_k"]; ["do", _t, _k] spawn MCCMK_fnc_evacMenu}, _cond, {}, _key] call ace_interact_menu_fnc_createAction
		};
		[_heli, 1, ["ACE_SelfActions", "MCCMK_evacMenu"], _a] call ace_interact_menu_fnc_addActionToObject;
	} forEach _rows;
};
if (!_ace || {_menu in [0, 1]}) then {
	{
		_x params ["_key", "_text", "_col", "_cond"];
		private _c = "[_this, _target] call MCCMK_fnc_evacMenuCan";
		switch (_key) do {
			case "slinglist": {_c = _c + " && {isNull (getSlingLoad _target)}"};
			case "slinglz": {_c = _c + " && {!isNull (getSlingLoad _target)}"};
			case "slingdrop": {_c = _c + " && {!isNull (getSlingLoad _target)} && {(speed _target) < 8}"};
		};
		_heli addAction [
			format ["<t color='%1'>%2</t>", _col, _text],
			{
				params ["_target", "_caller", "_id", "_k"];
				if (_k == "slinglist") then {["slingList", _target] call MCCMK_fnc_evacMenu} else {["do", _target, _k] spawn MCCMK_fnc_evacMenu};
			},
			_key, 5.5 - (_forEachIndex * 0.03), false, _key != "slinglist", "", _c, -1, false, ""
		];
	} forEach _rows;
};
