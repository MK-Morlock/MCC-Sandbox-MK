//Made by Shay_Gman (c) 02.11
#define MCC3D_IDD 8000

#define MCC_UNIT_TYPE 8001
#define MCC_UNIT_CLASS 8002
#define MCC_PRESETS 8005

//(MK) The Type row's data names its list (MCCMK_fnc_lists3D: MCC_3D_typeData - its kind and entries). Class shows the
// entries A to Z, each row's value its place in that list (spawn_group3d.sqf reads it), narrowed by the Filter box
// (8049); the Type, the class and the preset last chosen are kept in the profile. [0]: Type changed, [2]: filter typed.
disableSerialization;
params [["_spawn", 0]];
private _d = findDisplay MCC3D_IDD;
if (isNull _d) exitWith {};
private _ct = _d displayCtrl MCC_UNIT_TYPE;
private _key = _ct lbData (lbCurSel _ct);
if (_key == "") exitWith {};
profileNamespace setVariable ["MCCMK_3DType", _key];
((missionNamespace getVariable ["MCC_3D_typeData", createHashMap]) getOrDefault [_key, ["", []]]) params ["_kind", "_ents"];
//A group category: its groups, the first time it is chosen
if (_kind == "GROUP3D" && {_ents isEqualTo []}) then {
	_ents = [mcc_sidename, mcc_faction, _key select [2], "LAND"] call mcc_make_array_grps;
	if (isNil "_ents") then {_ents = []};
	MCC_3D_typeData set [_key, [_kind, _ents]];
};
MCC_3D_curKind = _kind;
MCC_3D_curEntries = _ents;

//Presets: soldiers, vehicles or objects (none for groups and compositions)
private _first = if (_kind == "GROUP3D") then {"GROUP3D"} else {(_ents param [0, []]) param [4, _kind]};
if (_spawn != 2) then {
	private _presets = switch (_first) do {
		case "MAN": {mccPresetsUnits};
		case "VEHICLE": {mccPresetsVehicle};
		case "GROUP3D";
		case "DOC": {[]};
		default {mccPresetsObjects};
	};
	private _cp = _d displayCtrl MCC_PRESETS;
	lbClear _cp;
	private _pWant = profileNamespace getVariable ["MCCMK_3DPreset", ""];
	private _pSel = 0;
	{
		private _i = _cp lbAdd (_x select 0);
		if ((_x select 0) == _pWant) then {_pSel = _i};
	} forEach _presets;
	_cp lbSetCurSel _pSel;
};

//Class: A to Z, filtered
private _filter = toLower (ctrlText (_d displayCtrl 8049));
profileNamespace setVariable ["MCCMK_3DFilter", ctrlText (_d displayCtrl 8049)];
private _rows = [];
//(MK) the names shown: a row with no name shows its class, and names used by more than one row get their class added
// ("Bag (B_AssaultPack_khk)") so the rows can be told apart
private _names = _ents apply {
	if (_kind == "GROUP3D") then {format ["%1 (%2 Units)", _x param [3, ""], _x param [4, ""]]} else {
		private _s = _x select 3;
		private _t = format ["%1", if (_s isEqualType []) then {_s param [0, ""]} else {_s}];
		if (_t == "") then {_t = format ["%1", _x select 1]};
		_t
	}
};
if (_kind != "GROUP3D") then {
	private _count = createHashMap;
	{_count set [toLower _x, (_count getOrDefault [toLower _x, 0]) + 1]} forEach _names;
	{
		if ((_count getOrDefault [toLower _x, 0]) > 1 && {_x != format ["%1", (_ents select _forEachIndex) select 1]}) then {
			_names set [_forEachIndex, format ["%1 (%2)", _x, (_ents select _forEachIndex) select 1]];
		};
	} forEach +_names;
};
{
	private _n = _names select _forEachIndex;
	if ([_n, _filter] call MCCMK_fnc_wordMatch) then {	//(MK) a word starting with the text
		private _pic = if (_kind != "GROUP3D" && {(_x param [4, ""]) == "VEHICLE"}) then {((_x select 3) param [1, ""])} else {""};
		_rows pushBack [_n, _forEachIndex, _pic, if (_kind == "GROUP3D") then {_n} else {_x select 1}];
	};
} forEach _ents;
_rows = [_rows, [], {toLower (_x select 0)}] call BIS_fnc_sortBy;
private _cc = _d displayCtrl MCC_UNIT_CLASS;
private _want = profileNamespace getVariable ["MCCMK_3DClass", ""];
lbClear _cc;
private _sel = 0;
{
	private _i = _cc lbAdd (_x select 0);
	_cc lbSetValue [_i, _x select 1];
	_cc lbSetData [_i, _x select 3];
	if ((_x select 2) != "") then {_cc lbSetPicture [_i, _x select 2]};
	if ((_x select 3) == _want) then {_sel = _i};
} forEach _rows;
//(MK) typing jumps to the first name starting with the text, unless the class chosen before does
if (_filter != "" && {((toLower (_cc lbText _sel)) find _filter) != 0}) then {
	for "_i" from 0 to ((lbSize _cc) - 1) do {if (((toLower (_cc lbText _i)) find _filter) == 0) exitWith {_sel = _i}};
};
_cc lbSetCurSel _sel;
["3d"] spawn MCCMK_fnc_spawnStartRefresh;
