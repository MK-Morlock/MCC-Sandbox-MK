params [["_sel", -1, [0]], ["_types", false, [false]]];
disableSerialization;
if (missionNamespace getVariable ["MCCMK_adTypeBusy", false]) exitWith {};	//(MK) our own Type list refill fires its event
isNil {
	private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];
	if (isNull _d) exitWith {};
	if (isNil "MCCMK_adMem") then {MCCMK_adMem = createHashMap};
	if (isNil "MCCMK_massCache") then {MCCMK_massCache = createHashMap};
	if (isNil "MCCMK_vivCache") then {MCCMK_vivCache = createHashMap};
	if (isNil "MCCMK_edCat") then {MCCMK_edCat = createHashMap};
	private _cType = _d displayCtrl 1031;
	private _cAir = _d displayCtrl 1038;
	private _c = _d displayCtrl 1032;
	//(MK) a class's Arma editor category by its display name (MCC's old kind name if it has none - as the Spawn panel)
	private _fnCat = {
		params ["_cl", "_fb"];
		private _n = MCCMK_edCat getOrDefault [_cl, ""];
		if (_n == "") then {
			private _sub = getText (configFile >> "CfgVehicles" >> _cl >> "editorSubcategory");
			if (_sub != "") then {_n = getText (configFile >> "CfgEditorSubcategories" >> _sub >> "displayName")};
			if (_n == "") then {_n = _fb};
			MCCMK_edCat set [_cl, _n];
		};
		_n
	};
	private _vehLists = [["U_GEN_CAR", "Car", "Vehicles"], ["U_GEN_TANK", "Tank", "Tracked/Static"], ["U_GEN_MOTORCYCLE", "", "Motorcycle"], ["U_GEN_SHIP", "Ship", "Boat"]];
	private _fnVehs = {	//(MK) the faction's cars, tracked vehicles, motorcycles and ships, each checked as its own kind
		private _out = [];
		{
			_x params ["_key", "_kind", "_fb"];
			{
				if ((_x isEqualType []) && {(_x select 1) isEqualType ""} && {_kind == "" || {(_x select 1) isKindOf _kind}}) then {_out pushBack [_x, [_x select 1, _fb] call _fnCat]};
			} forEach (missionNamespace getVariable [_key, []]);
		} forEach _vehLists;
		_out
	};
	//(MK) _types: (re)fill the Type list first - the editor categories of those vehicles, Ammo and (Slingload only) Taru
	// Pods, A to Z; each row's data is its category, "\ammo" or "\pods"; the row chosen last is kept
	if (_types) then {
		private _keep = MCCMK_adMem getOrDefault ["type", ""];
		if !(_keep isEqualType "") then {_keep = ""};
		private _rows = [["Ammo", "\ammo"]];
		if ((missionNamespace getVariable ["MCC_airdropIsParachute", 0]) == 1) then {_rows pushBack ["Taru Pods", "\pods"]};
		{_rows pushBackUnique [_x select 1, _x select 1]} forEach (call _fnVehs);
		_rows = [_rows, [], {toLower (_x select 0)}] call BIS_fnc_sortBy;
		MCCMK_adTypeBusy = true;
		lbClear _cType;
		{_cType lbSetData [_cType lbAdd (_x select 0), _x select 1]} forEach _rows;
		_cType lbSetCurSel ((_rows findIf {(_x select 1) == _keep}) max 0);
		MCCMK_adTypeBusy = false;
	};
	private _type = if (_sel >= 0) then {_sel} else {lbCurSel _cType};
	private _row = if (_type >= 0) then {_cType lbData _type} else {""};
	private _isVeh = !(_row in ["\ammo", "\pods"]);
	if (_type < 0) exitWith {};
	private _airI = lbCurSel _cAir;
	private _air = if (_airI >= 0) then {_cAir lbData _airI} else {""};
	private _mode = missionNamespace getVariable ["MCC_airdropIsParachute", 0];
	if (_mode == 1 && {_air != ""} && {_air isKindOf "Plane"}) then {
		_mode = 0;
		MCC_airdropIsParachute = 0;
		[3, 0] execVM (MCC_path + "mcc\general_scripts\CAS\airdropReq.sqf");
		(_d displayCtrl 1037) lbSetCurSel 0;
	};
	private _sig = format ["%1|%2|%3", _row, _mode, _air];
	private _old = _c getVariable ["MCC_airdropSig", ""];
	if (_old != "" && {lbCurSel _c >= 0}) then {MCCMK_adMem set ["class|" + _old, _c lbData (lbCurSel _c)]};
	MCCMK_adMem set ["type", _row];
	MCCMK_adMem set ["air", _air];
	MCCMK_adMem set ["mode", _mode];
	MCCMK_adAircraft = _air;
	if (_sel == -2 && {_old == _sig}) exitWith {};
	private _sideS = missionNamespace getVariable ["mcc_sidename", "west"];
	private _carrier = _air;
	if (_carrier == "") then {
		_carrier = MCCMK_adMem getOrDefault ["auto|" + toLower _sideS, ""];
		if (_carrier == "") then {_carrier = [_sideS] call MCCMK_fnc_supplyAutoHeli; MCCMK_adMem set ["auto|" + toLower _sideS, _carrier]};
	};
	private _cfgCar = configFile >> "CfgVehicles" >> _carrier;
	private _arr = switch (true) do {
		case (_isVeh): {((call _fnVehs) select {(_x select 1) == _row}) apply {_x select 0}};	//(MK) the vehicles of the chosen editor category
		case (_row == "\pods"): {	//(MK) Taru pods - slingload only (Arma's own sling loading), in the livery set for the side; no livery in the
			// names (one per side), and no pictures (the pods' config picture is broken: "picturething not found")
			if (_mode != 1) then {[]} else {	// (not listed under Parachute)
				private _sd = switch (toLower _sideS) do {case "east": {east}; case "guer": {resistance}; default {west}};
				((["box", "ammo", "fuel", "repair", "medevac", "bench", "covered"] apply {([_sd, _x] call MCCMK_fnc_podClasses) select 1}) select {isClass (configFile >> "CfgVehicles" >> _x)}) apply {
					["", _x, "", [trim (((getText (configFile >> "CfgVehicles" >> _x >> "displayName")) splitString "(") select 0), ""]]
				}
			};
		};
		//(MK) Ammo: real supply containers only - the Spawn panel's Ammo list also has single weapons, items, tents and the
		// Taru pods. Parachute: boxes and crates (ReammoBox_F); Slingload: those and the large slingload containers.
		default {
			(missionNamespace getVariable ["U_AMMO", []]) select {
				private _cl = _x param [1, ""];
				(_cl != "") && {!(_cl isKindOf "Pod_Heli_Transport_04_base_F")} && {!(_cl isKindOf "WeaponHolder")} && {
					(_cl isKindOf "ReammoBox_F") || {_mode == 1 && {_cl isKindOf "Slingload_base_F"}}
				}
			}
		};
	};
	private _fnc_mass = {
		params ["_cl"];
		private _m = MCCMK_massCache getOrDefault [_cl, -1];
		if (_m < 0) then {
			private _o = _cl createVehicleLocal [0, 0, 3000];
			_o enableSimulation false;
			_m = getMass _o;
			_o hideObject true;
			[_o] spawn {uiSleep 2; deleteVehicle (_this select 0)};
			MCCMK_massCache set [_cl, _m];
		};
		_m
	};
	if (_mode == 0 && {_isVeh}) then {
		if !(isClass (_cfgCar >> "VehicleTransport" >> "Carrier")) then {_arr = []} else {
			private _need = (_arr select {(_x isEqualType []) && {getNumber (configFile >> "CfgVehicles" >> (_x select 1) >> "VehicleTransport" >> "Cargo" >> "canBeTransported") == 1}}) apply {_x select 1};
			_need = _need select {!((_carrier + "|" + _x) in MCCMK_vivCache)};
			if (count _need > 0) then {
				private _cv = _carrier createVehicleLocal [0, 0, 3000];
				_cv enableSimulation false;
				private _gone = [_cv];
				{
					private _o = _x createVehicleLocal [400, 0, 3000];
					_o enableSimulation false;
					MCCMK_vivCache set [_carrier + "|" + _x, (_cv canVehicleCargo _o) param [1, false]];
					_gone pushBack _o;
				} forEach _need;
				{_x hideObject true} forEach _gone;
				[_gone] spawn {uiSleep 2; {deleteVehicle _x} forEach (_this select 0)};
			};
			_arr = _arr select {(_x isEqualType []) && {MCCMK_vivCache getOrDefault [_carrier + "|" + (_x select 1), false]}};
		};
	};
	if (_mode == 1) then {
		private _maxSling = if (_carrier isKindOf "Helicopter") then {getNumber (_cfgCar >> "slingLoadMaxCargoMass")} else {0};
		_arr = if (_maxSling <= 0) then {[]} else {
			_arr select {
				(_x isEqualType []) && {count (getArray (configFile >> "CfgVehicles" >> (_x select 1) >> "slingLoadCargoMemoryPoints")) > 0} && {_row == "\pods" || {([_x select 1] call _fnc_mass) <= _maxSling}}	//(MK) Taru pods: any (lightened while slung)
			}
		};
	};
	lbClear _c;
	{
		private _i = _c lbAdd format ["%1", (_x select 3) select 0];
		if (_isVeh) then {_c lbSetPicture [_i, (_x select 3) select 1]};
		_c lbSetData [_i, _x select 1];
	} forEach ([_arr, [], {toLower format ["%1", (_x select 3) select 0]}] call BIS_fnc_sortBy);	//(MK) A to Z
	private _want = MCCMK_adMem getOrDefault ["class|" + _sig, ""];
	private _pick = 0;
	if (_want != "") then {for "_i" from 0 to ((lbSize _c) - 1) do {if ((_c lbData _i) == _want) exitWith {_pick = _i}}};
	_c lbSetCurSel _pick;
	_c setVariable ["MCC_airdropSig", _sig];
	[] call MCCMK_fnc_airdropLive;
};
