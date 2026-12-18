params [["_mode", "", [""]], ["_args", []]];
disableSerialization;
private _disp = uiNamespace getVariable ["CP_RESPAWNPANEL_IDD", displayNull];

private _fnGroups = {
	allGroups select {
		(side _x == side player) && {_x getVariable ["MCC_canbecontrolled", false]} && {_x != group player} && {(units _x) findIf {alive _x} >= 0}
	}
};
private _fnCanAct = {
	!isMultiplayer || {(MCC_server getVariable [format ["CP_commander%1", side player], ""]) == getPlayerUID player}
};
private _fnIcon = {
	private _ic = getText (configFile >> "CfgVehicles" >> typeOf _this >> "icon");
	if !(".paa" in toLower _ic) then {_ic = getText (configFile >> "CfgVehicleIcons" >> _ic)};
	_ic
};
private _fnAmmo = {
	private _have = 0;
	private _max = 0;
	{
		_x params ["_mag", "", "_cnt"];
		private _m = getNumber (configFile >> "CfgMagazines" >> _mag >> "count");
		if (_m > 0) then {_have = _have + _cnt; _max = _max + _m};
	} forEach (magazinesAllTurrets _this);
	private _armed = false;
	{
		{
			private _sim = toLower getText (configFile >> "CfgWeapons" >> _x >> "simulation");
			private _w = toLower _x;
			if (!(_sim in ["cmlauncher"]) && {(_w find "horn") < 0} && {(_w find "smokelauncher") < 0} && {(_w find "cmflare") < 0}) exitWith {_armed = true};
		} forEach (_this weaponsTurret _x);
		if (_armed) exitWith {};
	} forEach ((allTurrets [_this, true]) + [[-1]]);
	if (!_armed) then {"unarmed"} else {format ["%1%2", if (_max <= 0) then {0} else {round (100 * _have / _max)}, "%"]}
};
private _fnType = {
	private _t = _this getVariable ["MCCMK_groupType", ""];
	private _alive = (units _this) select {alive _x};
	if (_t == "" && {count _alive == 1}) then {
		private _v = vehicle (_alive select 0);
		_t = getText (configFile >> "CfgVehicles" >> typeOf (_alive select 0) >> "displayName");
		if (_v != (_alive select 0)) then {_t = getText (configFile >> "CfgVehicles" >> typeOf _v >> "displayName")};
	};
	if (_t == "" && {vehicle leader _this != leader _this}) then {_t = getText (configFile >> "CfgVehicles" >> typeOf (vehicle leader _this) >> "displayName")};
	_t
};
private _fnVehKind = {
	switch (true) do {
		case (_this isKindOf "Helicopter"): {"Helicopter"};
		case (_this isKindOf "Plane"): {"Plane"};
		case (_this isKindOf "Ship"): {"Boat"};
		case (_this isKindOf "StaticWeapon"): {"Static weapon"};
		case (_this isKindOf "Tank"): {"Tank"};
		case (_this isKindOf "Wheeled_APC_F"): {"APC"};
		case (_this isKindOf "Car"): {"Car"};
		default {""};
	}
};
private _fnTarget = {
	if (_this isEqualType grpNull) then {vehicle leader _this} else {_this}
};
private _fnMapTo = {
	params ["_obj", "_scale"];
	//(MK) both maps (the Map Layers button shows one or the other), at the scale of the one shown
	private _sc = if (_scale > 0) then {_scale} else {ctrlMapScale ([_disp displayCtrl 4, _disp displayCtrl 94887] select (ctrlShown (_disp displayCtrl 94887)))};
	{
		private _m = _disp displayCtrl _x;
		if (!isNull _m) then {_m ctrlMapAnimAdd [0.3, _sc, getPosVisual _obj]; ctrlMapAnimCommit _m};
	} forEach [4, 94887];
};

switch (_mode) do {
	case "load": {
		_disp = _args;
		uiNamespace setVariable ["CP_RESPAWNPANEL_IDD", _disp];
		uiNamespace setVariable ["MCCMK_fpSel", grpNull];
		uiNamespace setVariable ["MCCMK_fpFollow", false];
		uiNamespace setVariable ["MCCMK_fpDelArm", grpNull];
		uiNamespace setVariable ["MCCMK_fpGroups", call _fnGroups];
		{
			_x params ["_idc", "_pos"];
			(_disp displayCtrl _idc) ctrlSetPosition _pos;
			(_disp displayCtrl _idc) ctrlCommit 0;
		} forEach [
			[44, [0.1595 * safezoneW + safezoneX, 0.115 * safezoneH + safezoneY, 0.6355 * safezoneW, 0.775 * safezoneH]],
			[4, [0.1647 * safezoneW + safezoneX, 0.117 * safezoneH + safezoneY, 0.6251 * safezoneW, 0.771 * safezoneH]]
		];

		private _c = _disp displayCtrl 94879;
		lbClear _c;
		{_c lbAdd str _x} forEach ([] call MCCMK_fnc_zoneNumbers);	//(MK) the zones that exist
		_c lbSetCurSel 0;
		_c = _disp displayCtrl 94880;
		lbClear _c;
		{
			private _i = _c lbAdd (_x select 0);
			_c lbSetData [_i, _x select 1];
			_c lbSetTooltip [_i, _x select 2];
		} forEach (missionNamespace getVariable ["MCC_GAIA_spawn_behaviors", []]);
		_c lbSetCurSel 0;

		private _lb = _disp displayCtrl 94874;
		_lb ctrlAddEventHandler ["LBSelChanged", {
			params ["_c", "_i"];
			if (_i < 0) exitWith {};
			private _d = _c lbData _i;
			_c lbSetCurSel -1;
			["select", [_d, false]] call MCCMK_fnc_forcesPanel;
		}];
		_lb ctrlAddEventHandler ["LBDblClick", {
			params ["_c", "_i"];
			if (_i < 0) exitWith {};
			["select", [_c lbData _i, true]] call MCCMK_fnc_forcesPanel;
		}];

		//(MK) on both maps - the normal one and the contour one (Map Layers)
		{
			private _map = _disp displayCtrl _x;
			_map ctrlAddEventHandler ["MouseButtonDown", {uiNamespace setVariable ["MCCMK_fpFollow", false]; ["buttons"] call MCCMK_fnc_forcesPanel}];
			_map ctrlAddEventHandler ["Draw", {
				params ["_map"];
				private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
				{
					private _v = vehicle leader _x;
					private _ic = getText (configFile >> "CfgVehicles" >> typeOf _v >> "icon");
					if !(".paa" in toLower _ic) then {_ic = getText (configFile >> "CfgVehicleIcons" >> _ic)};
					private _s = [20, 26] select (_x == _sel);
					_map drawIcon [_ic, [[1,0.6,0.1,1], [1,0.9,0.2,1]] select (_x == _sel), getPosVisual _v, _s, _s, getDirVisual _v, groupId _x, 0, 0.035, "PuristaBold", "right"];
					if (_x == _sel) then {
						_map drawIcon ["\A3\ui_f\data\map\groupicons\selector_selectable_ca.paa", [1,0.9,0.2,1], getPosVisual _v, 34, 34, 0];
					};
				} forEach (uiNamespace getVariable ["MCCMK_fpGroups", []]);
				if ((uiNamespace getVariable ["MCCMK_fpFollow", false]) && {!isNull _sel}) then {
					_map ctrlMapAnimAdd [0, ctrlMapScale _map, getPosVisual (vehicle leader _sel)];
					ctrlMapAnimCommit _map;
				};
			}];
		} forEach [4, 94887];
		["refresh"] call MCCMK_fnc_forcesPanel;
	};

	case "refresh": {
		if (isNull _disp) exitWith {};
		private _groups = call _fnGroups;
		uiNamespace setVariable ["MCCMK_fpGroups", _groups];
		private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
		if (!isNull _sel && {!(_sel in _groups)}) then {
			uiNamespace setVariable ["MCCMK_fpSel", grpNull];
			uiNamespace setVariable ["MCCMK_fpFollow", false];
			_sel = grpNull;
		};

		private _rows = [];
		private _men = 0;
		{
			private _g = _x;
			private _alive = (units _g) select {alive _x};
			_men = _men + count _alive;
			private _gaia = count (_g getVariable ["GAIA_ZONE_INTEND", []]) > 1;
			_rows pushBack [
				format ["%1%4 (%2)%3", groupId _g, count _alive, ["", " GAIA"] select _gaia, if ((_g call _fnType) == "") then {""} else {" - " + (_g call _fnType)}],
				"", (vehicle leader _g) call _fnIcon,
				if ((missionNamespace getVariable ["MCCMK_allowNoUpkeep", false]) && {_g getVariable ["MCCMK_noUpkeep", false]}) then {""} else {MCC_path + "data\IconFood.paa"},
				"g|" + netId _g, _g == _sel
			];
			private _vehs = [];
			{if (vehicle _x != _x) then {_vehs pushBackUnique vehicle _x}} forEach _alive;
			{
				_rows pushBack [
					"   " + getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName") + (if ((_x call _fnVehKind) == "") then {""} else {" - " + (_x call _fnVehKind)}),
					format ["%1%2", round (100 * fuel _x), "%"], _x call _fnIcon, "",
					"v|" + netId _x, _g == _sel
				];
			} forEach _vehs;
		} forEach _groups;

		private _lb = _disp displayCtrl 94874;
		if !(_rows isEqualTo (_lb getVariable ["MCCMK_rows", []])) then {
			_lb setVariable ["MCCMK_rows", _rows];
			lbClear _lb;
			if (count _rows == 0) then {
				private _i = _lb lbAdd "No groups under your command";
				_lb lbSetColor [_i, [0.55,0.55,0.55,1]];
				_lb lbSetData [_i, ""];
			};
			{
				_x params ["_t", "_r", "_ic", "_food", "_d", "_isSel"];
				private _i = _lb lbAdd _t;
				_lb lbSetTextRight [_i, _r];
				_lb lbSetPicture [_i, _ic];
				if (_food != "") then {_lb lbSetPictureRight [_i, _food]};
				_lb lbSetData [_i, _d];
				if (_isSel) then {_lb lbSetColor [_i, [1,0.9,0.2,1]]};
				if ((_d select [0, 2]) == "v|") then {
					private _v = objectFromNetId (_d select [2]);
					if (!isNull _v) then {
						_lb lbSetTooltip [_i, format ["Fuel %1%2, ammo %3, damage %4%2", round (100 * fuel _v), "%", _v call _fnAmmo, round (100 * damage _v)]];
					};
				} else {
					_lb lbSetTooltip [_i, if (_food != "") then {"Counts for food and bunks"} else {"Does not count for food and bunks"}];
				};
			} forEach _rows;
		};

		private _txt = format ["<t size='0.75' color='#E3E5E8'>Groups %1  ·  Men %2</t>", count _groups, _men];
		if (missionNamespace getVariable ["MCC_allowlogistics", true]) then {
			private _side = side player;
			private _need = [_side] call MCC_fnc_rtsCountPersonnel;
			private _bunks = [["units"], _side, false] call MCC_fnc_rtsCalculateResourceTreshold;
			private _food = ((missionNamespace getVariable [format ["MCC_res%1", _side], [0,0,0,0,0]]) param [3, 0]);
			_txt = _txt + format ["<br/><t size='0.75' color='#E3E5E8'>Upkeep %1 %6  ·  Bunks %2%3  ·  Food %4 a day (%5 left)</t>",
				_need, _bunks,
				if (_need > _bunks) then {format ["<t color='#FF5555'> (%1 short)</t>", _need - _bunks]} else {""},
				_need * 2, floor _food, ["men", "man"] select (_need == 1)];
		};
		(_disp displayCtrl 94873) ctrlSetStructuredText parseText _txt;
		["buttons"] call MCCMK_fnc_forcesPanel;
	};

	case "buttons": {
		if (isNull _disp) exitWith {};
		private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
		private _ok = !isNull _sel && {call _fnCanAct};
		private _gaia = !isNull _sel && {count (_sel getVariable ["GAIA_ZONE_INTEND", []]) > 1};
		private _info = "";
		if (!isNull _sel) then {
			private _alive = (units _sel) select {alive _x};
			private _hp = 0;
			{_hp = _hp + (1 - damage _x)} forEach _alive;
			_info = format ["<t size='0.75' color='#E3E5E8'>%1%8: %2 men, health %3%4, %5 away%6%7</t>",
				groupId _sel, count _alive, if (count _alive > 0) then {round (100 * _hp / count _alive)} else {0}, "%",
				if ((player distance2D leader _sel) >= 1000) then {format ["%1 km", ((player distance2D leader _sel) / 1000) toFixed 1]} else {format ["%1 m", round (player distance2D leader _sel)]},
				if (_gaia) then {format [", GAIA zone %1 %2", (_sel getVariable ["GAIA_ZONE_INTEND", []]) select 0, (((missionNamespace getVariable ["MCC_GAIA_spawn_behaviors", []]) select {(_x select 1) == ((_sel getVariable ["GAIA_ZONE_INTEND", []]) select 1)}) apply {_x select 0}) param [0, ""]]} else {""},
				if ((missionNamespace getVariable ["MCCMK_allowNoUpkeep", false]) && {_sel getVariable ["MCCMK_noUpkeep", false]}) then {", no upkeep"} else {""},
				if ((_sel call _fnType) == "") then {""} else {" - " + (_sel call _fnType)}];
		} else {
			_info = "<t size='0.75' color='#9EA6AD'>Click a group to show it on the map</t>";
		};
		(_disp displayCtrl 94875) ctrlSetStructuredText parseText _info;

		(_disp displayCtrl 94876) ctrlEnable !isNull _sel;
		(_disp displayCtrl 94876) ctrlSetText (["Follow", "Following"] select (uiNamespace getVariable ["MCCMK_fpFollow", false]));
		(_disp displayCtrl 94877) ctrlShow (missionNamespace getVariable ["MCCMK_allowNoUpkeep", false]);
		(_disp displayCtrl 94877) ctrlEnable _ok;
		(_disp displayCtrl 94877) ctrlSetText (["Upkeep on", "Upkeep off"] select (!isNull _sel && {_sel getVariable ["MCCMK_noUpkeep", false]}));
		(_disp displayCtrl 94878) ctrlEnable _ok;
		(_disp displayCtrl 94878) ctrlSetText (["Delete", "Sure?"] select (!isNull _sel && {(uiNamespace getVariable ["MCCMK_fpDelArm", grpNull]) isEqualTo _sel}));
		private _zones = count (missionNamespace getVariable ["MCC_zones_numbers", []]) > 0;
		(_disp displayCtrl 94881) ctrlEnable (_ok && {_gaia || _zones});
		(_disp displayCtrl 94881) ctrlSetText (["To GAIA", "Take back"] select _gaia);
		(_disp displayCtrl 94881) ctrlSetTooltip (if (_gaia) then {"Take the group back from GAIA under your command"} else {if (_zones) then {"Give the group to GAIA in the zone and with the behaviour on the left"} else {"Make a zone in the MCC console first"}});
	};

	case "select": {
		_args params ["_d", "_zoom"];
		if (_d == "") exitWith {};
		private _obj = objNull;
		private _g = grpNull;
		if ((_d select [0, 2]) == "g|") then {
			_g = groupFromNetId (_d select [2]);
			if (!isNull _g) then {_obj = vehicle leader _g};
		} else {
			_obj = objectFromNetId (_d select [2]);
			if (!isNull _obj) then {_g = group (effectiveCommander _obj)};
			if !(_g in (uiNamespace getVariable ["MCCMK_fpGroups", []])) then {
				_g = (uiNamespace getVariable ["MCCMK_fpGroups", []]) param [((uiNamespace getVariable ["MCCMK_fpGroups", []]) findIf {_obj in ((units _x) apply {vehicle _x})}), grpNull];
			};
		};
		if (isNull _obj) exitWith {};
		if !(_g isEqualTo (uiNamespace getVariable ["MCCMK_fpSel", grpNull])) then {
			uiNamespace setVariable ["MCCMK_fpFollow", false];
			uiNamespace setVariable ["MCCMK_fpDelArm", grpNull];
		};
		uiNamespace setVariable ["MCCMK_fpSel", _g];
		[_obj, [0, 0.02] select _zoom] call _fnMapTo;
		(_disp displayCtrl 94874) setVariable ["MCCMK_rows", []];
		["refresh"] call MCCMK_fnc_forcesPanel;
	};

	case "follow": {
		private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
		if (isNull _sel) exitWith {};
		uiNamespace setVariable ["MCCMK_fpFollow", !(uiNamespace getVariable ["MCCMK_fpFollow", false])];
		["buttons"] call MCCMK_fnc_forcesPanel;
	};

	case "upkeep": {
		private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
		if (isNull _sel || {!(call _fnCanAct)} || {!(missionNamespace getVariable ["MCCMK_allowNoUpkeep", false])}) exitWith {};
		_sel setVariable ["MCCMK_noUpkeep", !(_sel getVariable ["MCCMK_noUpkeep", false]), true];
		["refresh"] call MCCMK_fnc_forcesPanel;
	};

	case "delete": {
		private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
		if (isNull _sel || {!(call _fnCanAct)}) exitWith {};
		if !((uiNamespace getVariable ["MCCMK_fpDelArm", grpNull]) isEqualTo _sel) exitWith {
			uiNamespace setVariable ["MCCMK_fpDelArm", _sel];
			["buttons"] call MCCMK_fnc_forcesPanel;
		};
		private _vehs = [];
		{
			if (vehicle _x != _x) then {_vehs pushBackUnique vehicle _x};
			if (!isPlayer _x) then {deleteVehicle _x};
		} forEach (units _sel);
		{
			if (((crew _x) findIf {isPlayer _x}) < 0) then {deleteVehicle _x};
		} forEach _vehs;
		uiNamespace setVariable ["MCCMK_fpSel", grpNull];
		uiNamespace setVariable ["MCCMK_fpFollow", false];
		uiNamespace setVariable ["MCCMK_fpDelArm", grpNull];
		["refresh"] call MCCMK_fnc_forcesPanel;
	};

	case "gaia": {
		private _sel = uiNamespace getVariable ["MCCMK_fpSel", grpNull];
		if (isNull _sel || {!(call _fnCanAct)}) exitWith {};
		if (count (_sel getVariable ["GAIA_ZONE_INTEND", []]) > 1) then {
			_sel setVariable ["MCC_canbecontrolled", true, true];
			_sel setVariable ["GAIA_ZONE_INTEND", [], true];
		} else {
			private _z = _disp displayCtrl 94879;
			private _b = _disp displayCtrl 94880;
			if ((lbCurSel _z) < 0 || {(lbCurSel _b) < 0}) exitWith {};
			_sel setVariable ["GAIA_ZONE_INTEND", [_z lbText (lbCurSel _z), _b lbData (lbCurSel _b)], true];
		};
		["refresh"] call MCCMK_fnc_forcesPanel;
	};
};
