/*
	MCCMK_fnc_props3D - (MK; client) the 3D Editor's props as Eden lists them: every public object (scope 2) with an editor
	category that is not a soldier or a vehicle, under "Category: Subcategory" (the category alone when it has none).
	Built once (it reads every CfgVehicles class), then kept.
	-> [hashmap "Category: Subcategory" -> entries [type, class, side, [name, picture], kind], hashmap of their classes (lower case)]
	kind: "MINES" a mine, "ANIMAL" an animal, else "AMMO" (MCC's "placed as an object").
*/
private _done = missionNamespace getVariable "MCCMK_props3D";
if (!isNil "_done") exitWith {_done};
private _cats = createHashMap;
private _seen = createHashMap;
private _cfgCat = configFile >> "CfgEditorCategories";
private _cfgSub = configFile >> "CfgEditorSubcategories";
{
	private _cls = configName _x;
	private _ec = getText (_x >> "editorCategory");
	if (_ec != "" && {getNumber (_x >> "scope") == 2}
		&& {!(_cls isKindOf "CAManBase")} && {!(_cls isKindOf "LandVehicle")} && {!(_cls isKindOf "Air")} && {!(_cls isKindOf "Ship")} && {!(_cls isKindOf "Logic")}) then {
		private _cn = getText (_cfgCat >> _ec >> "displayName");
		if (_cn == "") then {_cn = _ec};
		private _sc = getText (_x >> "editorSubcategory");
		private _sn = if (_sc == "") then {""} else {getText (_cfgSub >> _sc >> "displayName")};
		private _key = if (_sn == "") then {_cn} else {format ["%1: %2", _cn, _sn]};
		private _kind = switch (true) do {
			case (_cls isKindOf "MineBase"): {"MINES"};
			case (_cls isKindOf "Animal"): {"ANIMAL"};
			default {"AMMO"};
		};
		private _n = getText (_x >> "displayName");
		if (_n == "") then {_n = _cls};
		private _l = _cats getOrDefault [_key, []];
		_l pushBack ["LAND", _cls, "CIV", [_n, getText (_x >> "picture")], _kind];
		_cats set [_key, _l];
		_seen set [toLower _cls, true];
	};
} forEach ("true" configClasses (configFile >> "CfgVehicles"));
_done = [_cats, _seen];
missionNamespace setVariable ["MCCMK_props3D", _done];
_done
