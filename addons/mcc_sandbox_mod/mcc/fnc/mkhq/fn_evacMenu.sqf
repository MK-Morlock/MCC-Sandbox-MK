params [["_mode", "add", [""]], ["_heli", objNull, [objNull]], ["_entry", "", [""]], ["_arg", objNull]];

if (_mode == "list") exitWith {
	private _maxMass = getNumber (configOf _heli >> "slingLoadMaxCargoMass");
	private _side = side (group (driver _heli));
	private _c = getPosATL _heli;
	_c = [_c select 0, _c select 1, 0];
	((nearestObjects [_c, ["LandVehicle", "Ship", "Air", "StaticWeapon", "ReammoBox_F", "ThingX"], 250, true]) select {
		private _v = _x;
		_v != _heli && {alive _v} && {!(_v isKindOf "Man")}
		&& {(_heli canSlingLoad _v) || {(_v isKindOf "Ship") && {(count (getArray (configOf _v >> "slingLoadCargoMemoryPoints")) > 0)} && {_maxMass > 0} && {(getMass _v) <= _maxMass}}}
		&& {isNull (ropeAttachedTo _v)} && {isNull (attachedTo _v)}
		&& {((crew _v) findIf {alive _x && {[_side, side (group _x)] call BIS_fnc_sideIsEnemy}}) < 0}
		&& {isNil "ANC_fnc_slingBlock" || {([_v] call ANC_fnc_slingBlock) == ""}}
	}) select [0, 10]
};

if (_mode == "slingList") exitWith {
	private _old = if (time < (_heli getVariable ["MCCMK_slRowsT", -1])) then {[0]} else {[]};
	_heli setVariable ["MCCMK_slRowsT", -1];
	["INFO", "evac", "Sling Load clicked (scroll menu) - %1 at grid %2, %3 m up, %4 km/h, engine %5 | ACE interaction %6, MCC actions with ACE %7 | player %8 in it %9 | list already open %10", [typeOf _heli, mapGridPosition _heli, round ((getPosATL _heli) select 2), round (speed _heli), isEngineOn _heli, !isNil "ace_interact_menu_fnc_createAction", call MCCMK_fnc_aceMode, name player, (vehicle player) == _heli, _old isNotEqualTo []]] call MCC_fnc_log;
	if (_old isNotEqualTo []) exitWith {["INFO", "evac", "Sling Load: the open list closed (second click)", []] call MCC_fnc_log};
	private _list = ["list", _heli] call MCCMK_fnc_evacMenu;
	if (missionNamespace getVariable ["MCC_debug", false]) then {
		private _maxMass = getNumber (configOf _heli >> "slingLoadMaxCargoMass");
		private _side = side (group (driver _heli));
		private _c = getPosATL _heli;
		private _all = (nearestObjects [[_c select 0, _c select 1, 0], ["LandVehicle", "Ship", "Air", "StaticWeapon", "ReammoBox_F", "ThingX"], 250, true]) select {_x != _heli};
		["INFO", "evac", "Sling Load: %1 object(s) within 250 m, %2 listed, sling limit %3 kg", [count _all, count _list, _maxMass]] call MCC_fnc_log;
		{
			private _v = _x;
			private _why = switch (true) do {
				case (_v in _list): {"listed"};
				case (!alive _v): {"destroyed"};
				case (_v isKindOf "Man"): {"a man"};
				case (!((_heli canSlingLoad _v) || {(_v isKindOf "Ship") && {(count (getArray (configOf _v >> "slingLoadCargoMemoryPoints")) > 0)} && {_maxMass > 0} && {(getMass _v) <= _maxMass}})): {format ["cannot be lifted (canSlingLoad %1, sling points %2, mass %3 kg)", _heli canSlingLoad _v, count (getArray (configOf _v >> "slingLoadCargoMemoryPoints")), round (getMass _v)]};
				case (!isNull (ropeAttachedTo _v)): {"on a rope"};
				case (!isNull (attachedTo _v)): {"attached to something"};
				case (((crew _v) findIf {alive _x && {[_side, side (group _x)] call BIS_fnc_sideIsEnemy}}) >= 0): {"enemy crew"};
				case (!isNil "ANC_fnc_slingBlock" && {([_v] call ANC_fnc_slingBlock) != ""}): {[_v] call ANC_fnc_slingBlock};
				default {"left out - over the first 10"};
			};
			["INFO", "evac", "Sling Load: %1 %2 m - %3", [typeOf _v, round (_heli distance2D _v), _why]] call MCC_fnc_log;
		} forEach (_all select [0, 15]);
	};
	if (_list isEqualTo []) exitWith {["Sling load: nothing within 250 m that this helicopter can lift"] call MCCMK_fnc_hint; ["INFO", "evac", "Sling Load: nothing listed - hint shown", []] call MCC_fnc_log};
	private _slP = if (_arg isEqualType 0) then {_arg} else {5.38};
	{_heli removeAction _x} forEach (_heli getVariable ["MCCMK_slRowIds", []]);
	private _ids = [];
	{
		private _dn = getText (configOf _x >> "displayName");
		if (_dn == "") then {_dn = typeOf _x};
		_ids pushBack (_heli addAction [
			format ["<t color='#C040FF'>&#160;&#160;&#160;%1 - %2 m</t>", _dn, round (_heli distance2D _x)],
			{
				params ["_target", "_caller", "_id", "_i"];
				["slingPick", _target, "", _i] call MCCMK_fnc_evacMenu;
			},
			_forEachIndex, _slP - 0.001 - (_forEachIndex * 0.001), false, true, "", "[_this, _target] call MCCMK_fnc_evacMenuCan && {isNull (getSlingLoad _target)} && {time < (_target getVariable ['MCCMK_slRowsT', -1])}", -1, false, ""
		]);
	} forEach _list;
	_heli setVariable ["MCCMK_slRowIds", _ids];
	_heli setVariable ["MCCMK_slRows", _list];
	_heli setVariable ["MCCMK_slRowsT", time + 10];
	MCCMK_slOpenHeli = _heli;
	[_heli, _ids] spawn {
		params ["_h", "_ids"];
		waitUntil {sleep 0.5; isNull _h || {time >= (_h getVariable ["MCCMK_slRowsT", -1])} || {(_h getVariable ["MCCMK_slRowIds", []]) isNotEqualTo _ids}};
		if (isNull _h) exitWith {};
		{_h removeAction _x} forEach _ids;
		if ((_h getVariable ["MCCMK_slRowIds", []]) isEqualTo _ids) then {_h setVariable ["MCCMK_slRowIds", []]};
	};
	if (missionNamespace getVariable ["MCC_debug", false]) then {
		private _near = [];
		{
			private _o = _x;
			{
				private _pr = (_o actionParams _x) param [3, 0];
				if (!(_x in _ids && {_o == _heli}) && {_pr < _slP} && {_pr > (_slP - 0.1)}) then {_near pushBack format ["%1 at %2 (%3)", (_o actionParams _x) param [0, ""], _pr, typeOf _o]};
			} forEach (actionIDs _o);
		} forEach ([_heli, player, vehicle player] arrayIntersect [_heli, player, vehicle player]);
		["INFO", "evac", "Sling Load: rows made at %1 (Sling Load at %2) | other entries within 0.1 below Sling Load: %3", [_ids apply {(_heli actionParams _x) param [3, 0]}, _slP, _near]] call MCC_fnc_log;
	};
	private _d46 = findDisplay 46;
	if (!isNull _d46 && {!(_d46 getVariable ["MCCMK_slRc", false])}) then {
		_d46 setVariable ["MCCMK_slRc", true];
		_d46 displayAddEventHandler ["MouseButtonDown", {
			if ((_this select 1) == 1) then {
				private _h = missionNamespace getVariable ["MCCMK_slOpenHeli", objNull];
				if (!isNull _h) then {_h setVariable ["MCCMK_slRowsT", -1]};
			};
			false
		}];
	};
	["Sling load: pick the vehicle under Sling Load"] call MCCMK_fnc_hint;
	["INFO", "evac", "Sling Load: %1 vehicles listed in %2's scroll menu (for %3) in %4 rows made right under Sling Load", [count _list, typeOf _heli, name player, count _ids]] call MCC_fnc_log;
};

if (_mode == "slingPick") exitWith {
	private _v = (_heli getVariable ["MCCMK_slRows", []]) param [_arg, objNull];
	_heli setVariable ["MCCMK_slRowsT", -1];
	["do", _heli, "sling", _v] spawn MCCMK_fnc_evacMenu;
};

if (_mode == "do") exitWith {
	if (isNull _heli || {!alive _heli}) exitWith {};
	["INFO", "evac", "menu order '%1' - %2%3, can order %4", [_entry, typeOf _heli, if (_arg isEqualType objNull && {!isNull _arg}) then {format [" - vehicle %1 %2 m away", typeOf _arg, round (_heli distance2D _arg)]} else {""}, [player, _heli] call MCCMK_fnc_evacMenuCan]] call MCC_fnc_log;
	if !([player, _heli] call MCCMK_fnc_evacMenuCan) exitWith {["The evac helicopter cannot take that order now"] call MCCMK_fnc_hint};
	private _h = _heli getVariable ["MCCMK_evacLastH", 50];
	private _load = getSlingLoad _heli;
	private _send = {
		params ["_route", "_landing", ["_sl", [objNull, false, player]]];
		[_route, _h, _landing, [netId _heli, _heli], [0, 0], _sl] remoteExec ["MCC_fnc_evacMove", _heli, false];
		private _label = ["infil", "exfil", "move", "land", "slinglz", "sling", "rtb", "hold", "wave", "pmove"] find _entry;
		if (_label >= 0) then {
			private _to = allPlayers select {private _g = group _x; ((units _g) findIf {vehicle _x == _heli}) >= 0};
			["show", _heli, _route select ((count _route) - 1), ["Infil", "Exfil", "Move", "Land", "Sling Load LZ", "Sling Load", "RTB", "Hold", "Wave Off", "Precise Move"] select _label] remoteExec ["MCCMK_fnc_evacMark", _to];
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
		if ((count _p) > 0) then {openMap [false, false]};
		_p
	};
	switch (_entry) do {
		case "infil": {private _p = call _click; if ((count _p) > 0) then {[[_p], 12] call _send}};
		case "exfil": {private _p = call _click; if ((count _p) > 0) then {[[_p], 13] call _send}};
		case "move": {private _p = call _click; if ((count _p) > 0) then {[[_p], 16] call _send}};
		case "pmove": {private _p = call _click; if ((count _p) > 0) then {[[_p], 2] call _send}};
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
			([_heli, _start] call MCCMK_fnc_evacLandPos) params ["_lp", "_onPad"];
			[[_lp], 1] call _send;
			[if (_onPad) then {"Evac returning to its start position"} else {format ["Evac will land at grid %1, %2 m from its start position - the start position is blocked.", mapGridPosition _lp, round (_lp distance2D _start)]}] call MCCMK_fnc_hint;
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
	["pmove", "Precise Move", "#FFFFFF", {true}],
	["land", "Land", "#FFFFFF", {true}],
	["slinglist", "Sling Load", "#C040FF", {isNull (getSlingLoad _target)}],
	["slinglz", "Sling Load LZ", "#C040FF", {!isNull (getSlingLoad _target)}],
	["slingdrop", "Sling Load Drop", "#C040FF", {!isNull (getSlingLoad _target) && {(speed _target) < 8}}],
	["rtb", "RTB", "#90EE90", {true}],
	["hold", "Hold", "#FFA500", {true}],
	["wave", "Wave Off", "#FF0000", {true}]
];
if (_ace && {_menu in [0, 2]}) then {
	private _root = ["MCCMK_evacMenu", "Evac helicopter", "", {}, {!visibleMap && {[_player, _target] call MCCMK_fnc_evacMenuCan}}] call ace_interact_menu_fnc_createAction;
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
							format ["MCCMK_evacMenu_sl%1", _forEachIndex], format ["%1 - %2 m", _dn, round (_target distance2D _x)], "",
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
				if (_k == "slinglist") then {["slingList", _target, "", (_target actionParams _id) param [3, 5.38]] call MCCMK_fnc_evacMenu} else {["do", _target, _k] spawn MCCMK_fnc_evacMenu};
			},
			_key, 5.5 - (_forEachIndex * 0.03), false, _key != "slinglist", "", _c, -1, false, ""
		];
	} forEach _rows;
};
