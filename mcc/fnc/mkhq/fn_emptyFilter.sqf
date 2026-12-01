params [["_mode", "init", [""]], ["_arg", objNull]];
disableSerialization;
private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];

if (_mode == "name") exitWith {
	private _n = getText (configOf _arg >> "displayName");
	if (_n == "") then {_n = typeOf _arg};
	format ["%1%2 - %3", _n, ["", " (wreck)"] select (!alive _arg), mapGridPosition _arg]
};

if (_mode == "refresh") exitWith {
	private _l = (entities [["LandVehicle", "Air", "Ship", "StaticWeapon", "ReammoBox_F"], ["ParachuteBase"], false, false]) select {
		({alive _x} count (crew _x)) == 0 && {isNull (attachedTo _x)} && {isNull (ropeAttachedTo _x)} && {!(isObjectHidden _x)}
	};
	_l = [_l, [], {player distance2D _x}, "ASCEND"] call BIS_fnc_sortBy;
	private _old = missionNamespace getVariable ["MCCMK_emptyList", []];
	MCCMK_emptyList = _l;
	MCCMK_emptySel = (missionNamespace getVariable ["MCCMK_emptySel", []]) select {!isNull _x && {_x in _l}};
	if !(_old isEqualTo _l) then {MCC_UMListSig = []};
	_l
};

if (_mode == "loop") exitWith {
	if (missionNamespace getVariable ["MCCMK_emptyLoop", false]) exitWith {};
	MCCMK_emptyLoop = true;
	[] spawn {
		while {(missionNamespace getVariable ["MCCMK_showEmpty", false]) && {!isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull])}} do {
			["refresh"] call MCCMK_fnc_emptyFilter;
			uiSleep 3;
		};
		MCCMK_emptyLoop = false;
	};
};

if (_mode == "toggled") exitWith {
	private _on = missionNamespace getVariable ["MCCMK_showEmpty", false];
	MCC_UMListSig = [];
	if (_on) then {
		private _l = ["refresh"] call MCCMK_fnc_emptyFilter;
		["loop"] call MCCMK_fnc_emptyFilter;
		["INFO", "empty filter", "on: %1 empty vehicle(s), crate(s) and wreck(s) | wrecks %2, crates %3 | nearest ten: %4", [count _l, {!alive _x} count _l, {_x isKindOf "ReammoBox_F"} count _l, (_l select [0, 10]) apply {[typeOf _x, mapGridPosition _x]}]] call MCC_fnc_log;
	} else {
		MCCMK_emptySel = [];
		MCCMK_emptyList = [];
		["INFO", "empty filter", "off", []] call MCC_fnc_log;
	};
	[] call MCC_fnc_groupGenUMRefresh;
};

if (_mode == "init") exitWith {
	if (isNull _d) exitWith {};
	{
		private _c = _d displayCtrl _x;
		if (!isNull _c && {!(_c getVariable ["MCCMK_emptyEH", false])}) then {
			_c setVariable ["MCCMK_emptyEH", true];
			_c ctrlAddEventHandler ["Draw", {["draw", _this select 0] call MCCMK_fnc_emptyFilter}];
			_c ctrlAddEventHandler ["MouseButtonDown", {["click", _this] call MCCMK_fnc_emptyFilter}];
		};
	} forEach [9000, 9010];
	if (missionNamespace getVariable ["MCCMK_showEmpty", false]) then {
		["refresh"] call MCCMK_fnc_emptyFilter;
		["loop"] call MCCMK_fnc_emptyFilter;
	};
};

if (_mode == "draw") exitWith {
	if !(missionNamespace getVariable ["MCCMK_showEmpty", false]) exitWith {};
	private _map = _arg;
	if (isNil "MCCMK_emptyIcons") then {MCCMK_emptyIcons = createHashMap};
	private _sel = missionNamespace getVariable ["MCCMK_emptySel", []];
	private _near = (ctrlMapScale _map) < 0.03;
	{
		if (!isNull _x) then {
			private _t = typeOf _x;
			private _i = MCCMK_emptyIcons getOrDefault [_t, ""];
			if (_i == "") then {
				_i = getText (configOf _x >> "icon");
				if ((_i find "\") < 0) then {_i = getText (configFile >> "CfgVehicleIcons" >> _i)};
				if (_i == "") then {_i = "\A3\ui_f\data\map\vehicleicons\iconObject_ca.paa"};
				MCCMK_emptyIcons set [_t, _i];
			};
			private _s = _x in _sel;
			_map drawIcon [
				_i,
				if (_s) then {[1, 0.92, 0.45, 1]} else {if (alive _x) then {[0.85, 0.75, 0.35, 1]} else {[0.55, 0.50, 0.30, 1]}},
				getPosWorldVisual _x, [22, 28] select _s, [22, 28] select _s, getDirVisual _x,
				if (_s || _near) then {["name", _x] call MCCMK_fnc_emptyFilter} else {""},
				1, 0.03, "RobotoCondensed", "right"
			];
		};
	} forEach (missionNamespace getVariable ["MCCMK_emptyList", []]);
};

if (_mode == "click") exitWith {
	if !(missionNamespace getVariable ["MCCMK_showEmpty", false]) exitWith {};
	_arg params ["_c", "_btn", "_mx", "_my", "_shift", "_ctrlK", "_alt"];
	if (_btn != 0) exitWith {};
	private _best = objNull;
	private _bd = 0.02;
	{
		if (!isNull _x) then {
			private _sp = _c ctrlMapWorldToScreen (getPosWorldVisual _x);
			private _dd = sqrt ((((_sp select 0) - _mx) ^ 2) + (((_sp select 1) - _my) ^ 2));
			if (_dd < _bd) then {_bd = _dd; _best = _x};
		};
	} forEach (missionNamespace getVariable ["MCCMK_emptyList", []]);
	if (isNull _best) exitWith {};
	MCC_groupIconClickTime = diag_tickTime;
	private _sel = missionNamespace getVariable ["MCCMK_emptySel", []];
	if (_ctrlK) then {
		if (_best in _sel) then {_sel = _sel - [_best]} else {_sel pushBack _best};
	} else {
		_sel = [_best];
		{_x removeGroupIcon (_x getVariable ["MCCgroupIconDataSelected", -1])} forEach ((missionNamespace getVariable ["MCC_GroupGenGroupSelected", []]) select {!isNull _x});
		MCC_GroupGenGroupSelected = [];
	};
	MCCMK_emptySel = _sel;
	["INFO", "empty filter", "map click on %1 at %2 (%3 from the pointer, screen units) | selected now: %4 | list mode %5", [typeOf _best, mapGridPosition _best, _bd toFixed 3, _sel apply {typeOf _x}, ["Units", "Groups"] select ((missionNamespace getVariable ["MCC_UMUnit", 0]) != 0)]] call MCC_fnc_log;
	[_best] spawn {
		params ["_best"];
		disableSerialization;
		private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];
		if (isNull _d) exitWith {};
		if ((missionNamespace getVariable ["MCC_UMUnit", 0]) != 0) then {
			(_d displayCtrl 9134) lbSetCurSel 0;
			[0] call MCC_fnc_umModeSwitch;
			[9134, 0] call MCC_fnc_umToolboxHighlight;
			["INFO", "empty filter", "the list was on Groups: switched to Units (now %1)", [missionNamespace getVariable ["MCC_UMUnit", -1]]] call MCC_fnc_log;
		};
		MCC_UMFocus = false;
		MCC_UMListSig = [];
		MCC_selectedUnits = +(missionNamespace getVariable ["MCCMK_emptySel", []]);
		[] call MCC_fnc_groupGenUMRefresh;
		private _l = _d displayCtrl 3069;
		private _row = (missionNamespace getVariable ["MCC_UMunitsNames", []]) find _best;
		["INFO", "empty filter", "list after the click: %1 row(s), %2 on row %3", [lbSize _l, typeOf _best, _row]] call MCC_fnc_log;
		if (_row >= 0) then {
			_l lbSetSelected [_row, true];
			[4, [_l, _row]] execVM format ["%1mcc\general_scripts\unitManage\um.sqf", MCC_path];
		};
	};
};
