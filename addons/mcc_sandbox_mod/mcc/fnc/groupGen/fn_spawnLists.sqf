#define TYPE_IDC 3012
#define BRANCH_IDC 3010
#define CLASS_IDC 3011
disableSerialization;
params [["_mode", "branch", [""]], ["_evIndex", -1, [0]]];
if (missionNamespace getVariable ["MCC_spawnListsBusy", false]) exitWith {};	//our own Branch refill fires the Branch event too
private _d = findDisplay 2994;
if (isNull _d) exitWith {};
private _cType = _d displayCtrl TYPE_IDC;
private _cBranch = _d displayCtrl BRANCH_IDC;
private _cClass = _d displayCtrl CLASS_IDC;
if (isNull _cType || {isNull _cBranch} || {isNull _cClass}) exitWith {};

//Type: the row the Type event reported, otherwise the list
private _typeRow = if (_mode == "type" && {_evIndex >= 0}) then {_evIndex} else {lbCurSel _cType};
private _groups = _typeRow == 1;
if (_mode == "type" && {_evIndex >= 0}) then {MCC_spawnTypeMem = _typeRow};
private _singles = ["Infantry", "Vehicles", "Tracked/Static", "Motorcycle", "Helicopter", "Fixed-wing", "Boat", "Ammo"];
private _faction = missionNamespace getVariable ["mcc_faction", ""];
//(MK) single units: the Type list shows Arma's editor categories (each class's editorSubcategory, by its display name;
// a class without one goes under MCC's basic kind name), A to Z with Ammo among them. One category can hold several of MCC's kinds
// (drones: wheeled, helicopters, planes), so each Class row carries its kind (MCCMK_fnc_spawnKind).
private _kindLists = ["U_GEN_SOLDIER", "U_GEN_CAR", "U_GEN_TANK", "U_GEN_MOTORCYCLE", "U_GEN_HELICOPTER", "U_GEN_AIRPLANE", "U_GEN_SHIP", "U_AMMO"] apply {
	private _l = missionNamespace getVariable [_x, []];
	if (_l isEqualType []) then {_l} else {[]}
};
private _cats = createHashMap;
private _catNames = [];
if (!_groups) then {
	if (isNil "MCCMK_edCat") then {MCCMK_edCat = createHashMap};
	for "_kind" from 0 to 6 do {
		private _fb = _singles select _kind;
		{
			private _cl = _x select 1;
			private _n = MCCMK_edCat getOrDefault [_cl, ""];
			if (_n == "") then {
				private _sub = getText (configFile >> "CfgVehicles" >> _cl >> "editorSubcategory");
				if (_sub != "") then {_n = getText (configFile >> "CfgEditorSubcategories" >> _sub >> "displayName")};
				if (_n == "") then {_n = _fb};
				MCCMK_edCat set [_cl, _n];
			};
			private _ents = _cats getOrDefault [_n, []];
			_ents pushBack [_kind, _forEachIndex];
			_cats set [_n, _ents];
		} forEach (_kindLists select _kind);
	};
	_catNames = [keys _cats, [], {toLower _x}] call BIS_fnc_sortBy;
};
private _wanted = [["units", "groups"] select _groups, _faction, _catNames];
private _built = _cBranch getVariable ["MCC_spawnBranchFor", []];
private _mismatch = !(_built isEqualTo _wanted) || {lbSize _cBranch == 0};

//(MK) Start (aircraft): shown for Helicopter and Fixed-wing single units - set here too, before the "sync" early exit
private _kNow = [] call MCCMK_fnc_spawnKind;	//(MK) the chosen Class row's kind
{(_d displayCtrl _x) ctrlShow (!_groups && {_kNow in [4, 5]})} forEach [3091, 3092];
{(_d displayCtrl _x) ctrlShow (_groups || {_kNow in [1, 2, 3, 6]})} forEach [3097, 3098];
(_d displayCtrl 3093) ctrlEnable (!_groups && {_kNow in [1, 2, 3, 4, 5, 6]});	//(MK) Garage: vehicles only

//"sync": nothing to do while the lists belong to what is shown
if (_mode == "sync" && {!_mismatch}) exitWith {};

//Remembered branch for Groups (category name); for Units it is the editor category's name (MCCMK_spawnCatMem)
private _mem = missionNamespace getVariable ["MCC_spawnBranchMem", [0, ""]];

//---------------------------------------------------------------- Branch list ----------------------------------------------------------------
if (_mode in ["type", "open", "sync"] || {_mismatch}) then {
	MCC_spawnListsBusy = true;	//lbClear / lbSetCurSel below fire the Branch event; it must not run half way through
	lbClear _cBranch;
	private _sel = 0;
	if (_groups) then {
		//(MK) the faction's group categories A to Z, then MCC's own (Custom, Garrison, Reinforcement) A to Z
		private _gt = missionNamespace getVariable ["MCC_groupTypes", []];
		private _own = ["Custom", "Garrison", "Reinforcement"];
		{
			private _i = _cBranch lbAdd (_x select 1);
			_cBranch lbSetData [_i, _x select 0];
			if ((_x select 0) == (_mem select 1)) then {_sel = _i};
		} forEach (([_gt select {!((_x select 0) in _own)}, [], {toLower (_x select 1)}] call BIS_fnc_sortBy) + ([_gt select {(_x select 0) in _own}, [], {toLower (_x select 1)}] call BIS_fnc_sortBy));
	} else {
		private _catMem = missionNamespace getVariable ["MCCMK_spawnCatMem", ""];
		{
			private _i = _cBranch lbAdd (_x select 0);
			_cBranch lbSetData [_i, _x select 1];
			if ((_x select 1) == _catMem) then {_sel = _i};
		} forEach ([(_catNames apply {[_x, _x]}) + [["Ammo", "\ammo"]], [], {toLower (_x select 0)}] call BIS_fnc_sortBy);
	};
	if (_sel < 0 || {_sel >= lbSize _cBranch}) then {_sel = 0};
	_cBranch lbSetCurSel _sel;
	_cBranch setVariable ["MCC_spawnBranchFor", _wanted];
	MCC_spawnListsBusy = false;
	_evIndex = -1;	//the event row belonged to the old list
};

MCC_type_index = [0, 1] select _groups;
private _b = if (_mode == "branch" && {_evIndex >= 0}) then {_evIndex} else {lbCurSel _cBranch};
if (_b < 0 || {_b >= lbSize _cBranch}) then {_b = 0};

//---------------------------------------------------------------- Class list ----------------------------------------------------------------
MCC_spawnListsBusy = true;
lbClear _cClass;
private _gType = "";
private _catSel = "";
if (_groups) then {
	_gType = _cBranch lbData _b;
	if (_gType == "") then {_gType = ((missionNamespace getVariable ["MCC_groupTypes", []]) param [_b, [""]]) select 0};
	_mem set [1, _gType];
	private _rows = [];	//(MK) [text, place in the full list, data], shown A to Z
	switch (_gType) do {
		case "Reinforcement": {
			{_rows pushBack [_x, _forEachIndex, ""]} forEach ["Paradrop: Small - Spec-Ops", "Paradrop: Medium - QRF", "Paradrop: Large - Airborne",
				"Drop-off: Small - Spec-Ops", "Drop-off: Medium - QRF", "Drop-off: Large - Airborne",
				"Fast-rope: Small - Spec-Ops", "Fast-rope: Medium - QRF", "Fast-rope: Large - Airborne",
				"Motorized: Small", "Motorized: Medium", "Motorized: Large"];
		};
		case "Garrison": {{_rows pushBack [_x, _forEachIndex, ""]} forEach ["Light", "Light With Vehicles", "Heavy", "Heavy With Vehicles"]};
		case "Custom": {
			private _n = 0;
			{
				if (MCC_faction == (_x select 0)) then {
					_rows pushBack [format ["%1 (%2 Units)", _x select 3, _x select 4], _n, str _forEachIndex];
					_n = _n + 1;
				};
			} forEach (missionNamespace getVariable ["MCC_customGroupsSave", []]);
		};
		default {
			MCC_groupArray = [mcc_sidename, mcc_faction, _gType, "LAND"] call mcc_make_array_grps;
			{_rows pushBack [format ["%1 (%2 Units)", _x select 3, _x select 4], _forEachIndex, ""]} forEach MCC_groupArray;
		};
	};
	{
		private _i = _cClass lbAdd (_x select 0);
		_cClass lbSetValue [_i, _x select 1];
		if ((_x select 2) != "") then {_cClass lbSetData [_i, _x select 2]};
	} forEach ([_rows, [], {toLower (_x select 0)}] call BIS_fnc_sortBy);
	(_d displayCtrl 3016) ctrlShow false;	//Empty: single units only
	(_d displayCtrl 3017) ctrlShow false;
	{(_d displayCtrl _x) ctrlShow false} forEach [3091, 3092];	//(MK) Start: aircraft only
	{(_d displayCtrl _x) ctrlShow true} forEach [3097, 3098];
	(_d displayCtrl 3093) ctrlEnable false;	//(MK) Garage: not for groups
} else {
	//(MK) the chosen category's classes; each row's value is its kind x 100000 + its place in that kind's list
	// (MCCMK_fnc_spawnKind / MCCMK_fnc_classRow read them)
	_catSel = _cBranch lbData _b;
	missionNamespace setVariable ["MCCMK_spawnCatMem", _catSel];
	private _ents = if (_catSel == "\ammo") then {
		private _a = [];
		{_a pushBack [7, _forEachIndex]} forEach (_kindLists select 7);
		_a
	} else {_cats getOrDefault [_catSel, []]};
	{
		_x params ["_k", "_ix", "_e"];
		private _i = _cClass lbAdd format ["%1", (_e select 3) select 0];
		if !(_k in [0, 7]) then {_cClass lbSetPicture [_i, (_e select 3) select 1]};
		_cClass lbSetValue [_i, (_k * 100000) + _ix];
	} forEach ([_ents apply {[_x select 0, _x select 1, (_kindLists select (_x select 0)) select (_x select 1)]}, [], {toLower format ["%1", ((_x select 2) select 3) select 0]}] call BIS_fnc_sortBy);	//(MK) A to Z
};
//(MK) every row carries its place in the full list (MCCMK_fnc_classRow reads it), set as it is added - the rows are shown
// A to Z; then the class search narrows the list (names with a word starting with the text)
_cClass setVariable ["MCCMK_classValues", true];
_cClass setVariable ["MCCMK_classKinds", !_groups];
private _flt = uiNamespace getVariable ["MCCMK_classFilter", ""];
if (_flt != "") then {
	for "_r" from ((lbSize _cClass) - 1) to 0 step -1 do {
		if !([_cClass lbText _r, _flt] call MCCMK_fnc_wordMatch) then {_cClass lbDelete _r};
	};
};
missionNamespace setVariable ["MCC_spawnBranchMem", _mem];
//its first row, e.g. after a spawn closed the panel). The memory is kept in missionNamespace as
//MCC_spawnClassMem_<units|groups>_<faction>_<branch>; the list's own selection event stores it.
private _classKey = format ["MCC_spawnClassMem_%1_%2_%3", _wanted select 0, _faction, [_catSel, _gType] select _groups];
_cClass setVariable ["MCC_spawnClassKey", _classKey];
if !(_cClass getVariable ["MCC_spawnClassEH", false]) then {
	_cClass setVariable ["MCC_spawnClassEH", true];
	_cClass ctrlAddEventHandler ["LBSelChanged", {
		params ["_c", "_i"];
		if (_i >= 0 && {!(missionNamespace getVariable ["MCC_spawnListsBusy", false])}) then {
			missionNamespace setVariable [_c getVariable ["MCC_spawnClassKey", "MCC_spawnClassMem_none"], _c lbValue _i];
			["ui"] call MCCMK_fnc_spawnKind;	//(MK) Empty, Start, lights and Garage follow the chosen class's kind
		};
	}];
};
MCC_spawnListsBusy = false;
private _classWant = missionNamespace getVariable [_classKey, 0];
private _classRow = 0;
for "_r" from 0 to ((lbSize _cClass) - 1) do {if ((_cClass lbValue _r) == _classWant) exitWith {_classRow = _r}};
//(MK) a class search typed: the first name starting with it, unless the remembered class does
if (_flt != "" && {((toLower (_cClass lbText _classRow)) find _flt) != 0}) then {
	for "_i" from 0 to ((lbSize _cClass) - 1) do {if (((toLower (_cClass lbText _i)) find _flt) == 0) exitWith {_classRow = _i}};
};
if ((lbSize _cClass) > 0) then {_cClass lbSetCurSel _classRow};
if (!_groups) then {["ui"] call MCCMK_fnc_spawnKind};

//Buttons that belong to Units (add to list, the list, save) or Groups
{(_d displayCtrl _x) ctrlShow !_groups} forEach [3013, 3014, 3015, 3018, 3019, 3020, 9003];
if (!_groups) then {
	(_d displayCtrl 3020) ctrlSetTooltip "Save the group as a custom group";
	(_d displayCtrl 3020) ctrlSetText "Save as Custom";
	(_d displayCtrl 3021) ctrlShow true;
} else {
	(_d displayCtrl 3021) ctrlShow !(_gType in ["Reinforcement", "Garrison"]);
	if (_gType == "Custom") then {
		(_d displayCtrl 3020) ctrlShow true;
		(_d displayCtrl 3020) ctrlSetText "Delete Group";
		(_d displayCtrl 3020) ctrlSetTooltip "Delete the group from the custom groups";
	};
};

