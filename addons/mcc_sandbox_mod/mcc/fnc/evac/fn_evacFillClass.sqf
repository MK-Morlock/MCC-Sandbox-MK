params [["_tIdx", -1, [0]]];
disableSerialization;
private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];
if (isNull _d) exitWith {};
if (missionNamespace getVariable ["MCCMK_evacFillBusy", false]) exitWith {};	//(MK) our own refill of the Type list fires its event
private _fac = missionNamespace getVariable ["MCCMK_evacFaction", faction player];
//(MK) the Type list shows Arma's editor categories (each class's editorSubcategory, by its display name; a class without
// one goes under MCC's old type name), A to Z - of the faction's helicopters, wheeled and tracked vehicles, boats, and
// the planes that take off and land vertically (MCCMK_fnc_evacFlies), with at least one passenger seat (a plane: or a vehicle bay), drones left out.
if (isNil "MCCMK_evacSeats") then {MCCMK_evacSeats = createHashMap};
if (isNil "MCCMK_evacEdCat") then {MCCMK_evacEdCat = createHashMap};
private _cats = createHashMap;
private _fnAdd = {
	params ["_e", "_fb"];
	private _cl = _e select 1;
	if (getNumber (configFile >> "CfgVehicles" >> _cl >> "isUav") == 1) exitWith {};
	if (((toLower _cl) find "pod_heli_transport_04") >= 0) exitWith {};	//(MK) not the Taru's pods
	private _n = MCCMK_evacSeats getOrDefault [_cl, -1];
	if (_n < 0) then {_n = [_cl, "allCargo"] call MCC_fnc_crewCount; MCCMK_evacSeats set [_cl, _n]};
	//(MK) no passenger seat: only a plane that carries vehicles inside (a vehicle-transport VTOL)
	if (_n < 1 && {!((_cl isKindOf "Plane") && {getNumber (configFile >> "CfgVehicles" >> _cl >> "VehicleTransport" >> "Carrier" >> "maxLoadMass") > 0})}) exitWith {};
	private _cn = MCCMK_evacEdCat getOrDefault [_cl, ""];
	if (_cn == "") then {
		private _sub = getText (configFile >> "CfgVehicles" >> _cl >> "editorSubcategory");
		if (_sub != "") then {_cn = getText (configFile >> "CfgEditorSubcategories" >> _sub >> "displayName")};
		if (_cn == "") then {_cn = _fb};
		MCCMK_evacEdCat set [_cl, _cn];
	};
	private _l = _cats getOrDefault [_cn, []];
	_l pushBack _e;
	_cats set [_cn, _l];
};
//(MK) the factions the panel's own scope list covers (MCCMK_evacScope: as the bar's, MCCMK_fnc_spawnScopeLists - the
// faction alone, with its DLC / mods' additions, the whole side, all sides); another faction's vehicle has its faction
// after its name
private _sc = ((missionNamespace getVariable ["MCCMK_evacScope", profileNamespace getVariable ["MCCMK_evacScope", 2]]) max 0) min 5;
private _facs = [_fac, _sc] call MCCMK_fnc_scopeFactions;
if (_facs isEqualTo []) then {_facs = [_fac]};
{
	_x params ["_key", "_fb"];
	{
		private _f = _x;
		private _list = missionNamespace getVariable [format ["MCC_faction_%1_%2", _f, _key], []];
		if (_sc < 2) then {_list = _list select {[_x select 1, _fac, _sc] call MCC_fnc_contentAllowed}};
		private _other = (toLower _f) != (toLower _fac);
		private _fn = getText (configFile >> "CfgFactionClasses" >> _f >> "displayName");
		{
			if (_key != "U_GEN_AIRPLANE" || {[_x select 1] call MCCMK_fnc_evacFlies}) then {
				[if (_other) then {[_x select 0, _x select 1, _x select 2, [format ["%1 [%2]", (_x select 3) select 0, _fn], (_x select 3) select 1]]} else {_x}, _fb] call _fnAdd;
			};
		} forEach _list;
	} forEach _facs;
} forEach [["U_GEN_HELICOPTER", "Helicopters"], ["U_GEN_CAR", "Vehicles"], ["U_GEN_TANK", "Tracked"], ["U_GEN_SHIP", "Ships"], ["U_GEN_AIRPLANE", "Planes"]];
// The Taru as an evac helicopter, for every side: the bench (8 seats) and the transport pod (16), in the livery set for
// the side (Taru livery setting), unless the faction has them already.
private _fHelis = missionNamespace getVariable [format ["MCC_faction_%1_U_GEN_HELICOPTER", _fac], []];
private _fSide = [east, west, resistance, civilian] param [getNumber (configFile >> "CfgFactionClasses" >> _fac >> "side"), west];
private _sl = ["B", "O", "I"] param [[west, east, resistance] find _fSide, "B"];
private _blk = ["", "_black"] select ((missionNamespace getVariable [format ["MCC_taruLivery%1", _sl], [1, 0, 0] select ((["B", "O", "I"] find _sl) max 0)]) == 1);
{
	_x params ["_cls", "_nm"];
	if (isClass (configFile >> "CfgVehicles" >> _cls) && {(_fHelis findIf {(_x select 1) == _cls}) < 0}) then {
		[["helicopter", _cls, str _fSide, [_nm, getText (configFile >> "CfgVehicles" >> _cls >> "picture")]], "Helicopters"] call _fnAdd;
	};
} forEach [[format ["O_Heli_Transport_04_bench%1_F", _blk], "Mi-290 Taru (Bench, 8 seats)"], [format ["O_Heli_Transport_04_covered%1_F", _blk], "Mi-290 Taru (Transport pod, 16 seats)"]];
private _names = [keys _cats, [], {toLower _x}] call BIS_fnc_sortBy;
private _ct = _d displayCtrl 40;
private _cat = missionNamespace getVariable ["MCCMK_evacCat", ""];
//(MK) nothing chosen yet: the first category that flies (helicopters, as the panel always opened on)
if !(_cat in _names) then {
	private _i = _names findIf {[((_cats get _x) select 0) select 1] call MCCMK_fnc_evacFlies};
	_cat = _names param [_i max 0, ""];
};
private _sig = [_fac, _sc, _names];
if (!((_ct getVariable ["MCCMK_evacTypeFor", []]) isEqualTo _sig) || {(lbSize _ct) == 0}) then {
	MCCMK_evacFillBusy = true;
	lbClear _ct;
	{_ct lbSetData [_ct lbAdd _x, _x]} forEach _names;
	if (_names isEqualTo []) then {_ct lbSetData [_ct lbAdd "None available", ""]};
	_ct setVariable ["MCCMK_evacTypeFor", _sig];
	_ct lbSetCurSel ((_names find _cat) max 0);
	MCCMK_evacFillBusy = false;
} else {
	//the row the Type event reported (the list itself could still give the old row)
	if (_tIdx >= 0 && {_tIdx < count _names}) then {_cat = _names select _tIdx};
};
missionNamespace setVariable ["MCCMK_evacCat", _cat];
private _arr = _cats getOrDefault [_cat, []];
private _fly = _arr isNotEqualTo [] && {[(_arr select 0) select 1] call MCCMK_fnc_evacFlies};	//(MK) this Type takes the helicopter orders
missionNamespace setVariable ["MCCMK_evacCatFlies", _fly];
private _c = _d displayCtrl 41;
if !(_c getVariable ["MCC_evacClassEH", false]) then {
	_c setVariable ["MCC_evacClassEH", true];
	_c ctrlAddEventHandler ["LBSelChanged", {
		params ["_cc", "_i"];
		private _cl = if (_i >= 0) then {_cc lbData _i} else {""};
		if (_cl != "") then {missionNamespace setVariable ["MCCMK_evacClassLast", _cl]};
		((ctrlParent _cc) displayCtrl 46) ctrlSetText (if (_cl == "") then {""} else {format ["Seats: %1", (missionNamespace getVariable ["MCCMK_evacSeats", createHashMap]) getOrDefault [_cl, 0]]});
		[ctrlParent _cc] call MCCMK_fnc_evacTaruCheck;
	}];
};
// A Taru's passengers sit in its pod / on its bench: no fast-rope or helocasting, and no hover for the enclosed pod.
private _ins = _d displayCtrl 43;
if !(_ins getVariable ["MCCMK_taruEH", false]) then {
	_ins setVariable ["MCCMK_taruEH", true];
	_ins ctrlAddEventHandler ["LBSelChanged", {[ctrlParent (_this select 0)] call MCCMK_fnc_evacTaruCheck}];
};
private _last = missionNamespace getVariable ["MCCMK_evacClassLast", ""];
lbClear _c;
private _sel = 0;
if (count _arr == 0) then {
	private _i = _c lbAdd "None available";
	_c lbSetData [_i, ""];
} else {
	{
		private _i = _c lbAdd ((_x select 3) select 0);
		_c lbSetPicture [_i, (_x select 3) select 1];
		_c lbSetData [_i, _x select 1];
		if ((_x select 1) == _last) then {_sel = _i};
	} forEach ([_arr, [], {toLower ((_x select 3) select 0)}] call BIS_fnc_sortBy);	//(MK) A to Z
};
_c lbSetCurSel _sel;
private _scl = _c lbData _sel;
(_d displayCtrl 46) ctrlSetText (if (_scl == "") then {""} else {format ["Seats: %1", MCCMK_evacSeats getOrDefault [_scl, 0]]});
(_d displayCtrl 94902) ctrlEnable !_fly;	//(MK) the next spawn's Lights list: cars and boats only
//(MK) and while the selected evac is a helicopter (its orders use it)
(_d displayCtrl 44) ctrlShow (_fly || {[missionNamespace getVariable ["MCC_evacSelectedObj", objNull]] call MCCMK_fnc_evacFlies});
private _ic = _d displayCtrl 43;
lbClear _ic;
{_ic lbAdd _x} forEach ([if (_fly) then {["Infil", "Exfil", "Move", "Precise Move", "Land", "Land (engine on)", "Fast-Rope", "Smoke Signal", "Helocasting(Water)", "Water landing (engine on)", "Water landing (engine off)"]} else {["Move", "RTB"]}, if (_fly) then {(_arr select 0) select 1} else {""}] call MCCMK_fnc_evacVtolList);
[_ic] call MCCMK_fnc_evacInfilTips;
//(MK) back on the insertion chosen last (a refill is not a choice - MCC_fnc_evacInsertionChanged)
uiNamespace setVariable ["MCCMK_evacInsQuiet", true];
[_ic, "MCC_mccEvacInsertion"] call MCC_fnc_consoleListMemory;
uiNamespace setVariable ["MCCMK_evacInsQuiet", false];
