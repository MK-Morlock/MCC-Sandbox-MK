/*
	MCCMK_fnc_lists3D - (MK; client) the 3D Editor's Type list: [faction, scope (0 to 5, the console bar's choices)] ->
	rows [[label, key], ...], A to Z with D.O.C (MCC's own) last; and MCC_3D_typeData (key -> [kind, entries]) for
	group_change3d.sqf / spawn_group3d.sqf. The rows:
	- "u:<name>": the faction's soldiers and vehicles by their Arma editor category (MCC's kind name for a class without
	  one), with the factions the scope adds (their faction after the name, as on the evac panel)
	- "g:<class>": "Groups: <name>", one per group category of the faction - its groups are listed when it is chosen
	- "p:<name>": Eden's prop categories (MCCMK_fnc_props3D)
	- "ammo": MCC's ammo boxes and the Taru pods; "other": objects MCC lists that Eden hides; "doc": MCC's compositions
	Each entry: [type, class, side, [name, picture], kind] - kind as MCC places it: "MAN", "VEHICLE", "AMMO" (an object),
	"MINES", "ANIMAL", "DOC"; a group category's entries are MCC's group entries (kind "GROUP3D" for the row).
*/
params [["_fac", "", [""]], ["_sc", 2, [0]]];
private _data = createHashMap;
private _rows = [];
private _facs = [_fac, _sc] call MCCMK_fnc_scopeFactions;
if (_facs isEqualTo []) then {_facs = [_fac]};
if (isNil "MCCMK_edCat") then {MCCMK_edCat = createHashMap};
private _cfgF = configFile >> "CfgFactionClasses";
//Soldiers and vehicles: editor categories (the same names as the Spawn panel's)
{
	_x params ["_key", "_kind", "_fb"];
	{
		private _f = _x;
		private _list = missionNamespace getVariable [format ["MCC_faction_%1_U_GEN_%2", _f, _key], []];
		if (_sc < 2) then {_list = _list select {[_x select 1, _fac, _sc] call MCC_fnc_contentAllowed}};
		private _other = (toLower _f) != (toLower _fac);
		private _fn = getText (_cfgF >> _f >> "displayName");
		{
			if (_x isEqualType [] && {count _x >= 4}) then {
				private _cl = _x select 1;
				private _n = MCCMK_edCat getOrDefault [_cl, ""];
				if (_n == "") then {
					private _sub = getText (configFile >> "CfgVehicles" >> _cl >> "editorSubcategory");
					if (_sub != "") then {_n = getText (configFile >> "CfgEditorSubcategories" >> _sub >> "displayName")};
					if (_n == "") then {_n = _fb};
					MCCMK_edCat set [_cl, _n];
				};
				private _shown = if (_other) then {[format ["%1 [%2]", (_x select 3) select 0, _fn], (_x select 3) select 1]} else {_x select 3};
				private _k = "u:" + _n;
				private _d = _data getOrDefault [_k, [_kind, []]];
				(_d select 1) pushBack [_x select 0, _cl, _x select 2, _shown, _kind];
				_data set [_k, _d];
			};
		} forEach _list;
	} forEach _facs;
} forEach [["SOLDIER", "MAN", "Infantry"], ["CAR", "VEHICLE", "Vehicles"], ["TANK", "VEHICLE", "Tracked/Static"], ["MOTORCYCLE", "VEHICLE", "Motorcycle"],
	["HELICOPTER", "VEHICLE", "Helicopter"], ["AIRPLANE", "VEHICLE", "Fixed-wing"], ["SHIP", "VEHICLE", "Boat"]];
{_rows pushBack [_x select [2], _x]} forEach (keys _data);
//Groups: the faction's group categories (MCC's own Reinforcement / Garrison / Custom are not placed here)
{
	_x params ["_gc", "_gn"];
	private _k = "g:" + _gc;
	if (!(_gc in ["Reinforcement", "Garrison", "Custom"]) && {!(_k in _data)}) then {
		_data set [_k, ["GROUP3D", []]];
		_rows pushBack [format ["Groups: %1", _gn], _k];
	};
} forEach (missionNamespace getVariable ["MCC_groupTypes", []]);
//Props: Eden's categories
(call MCCMK_fnc_props3D) params ["_pc", "_seen"];
{
	_data set ["p:" + _x, ["AMMO", _y]];
	_rows pushBack [_x, "p:" + _x];
} forEach _pc;
//Ammo: MCC's boxes and the Taru pods
_data set ["ammo", ["AMMO", ((missionNamespace getVariable ["U_AMMO", []]) select {_x isEqualType [] && {count _x >= 4}}) apply {[_x select 0, _x select 1, _x select 2, _x select 3, "AMMO"]}]];
_rows pushBack ["Ammo", "ammo"];
//Other: what MCC's own object lists hold that Eden does not show (its hidden scope 1 objects, and ones with no editor category),
// leaving out the ones with nothing to see
private _oth = [];
private _had = createHashMap;
{
	_x params ["_v", "_kind"];
	{
		if (_x isEqualType [] && {count _x >= 4} && {(_x select 1) isEqualType ""}) then {
			private _lc = toLower (_x select 1);
			private _cfg = configFile >> "CfgVehicles" >> (_x select 1);
			//(MK) not template classes (scope 0), ones with no model - nothing would show (Wreck_Base) - or paintable ones with no
			// textures set (the white Spiderhole (VC)); MCC's sound,
			// respawn and helper lists are kept, their objects are meant to be invisible
			private _real = (_v in ["O_SOUNDS", "O_RESPWN", "U_HELPERS"]) || {isClass _cfg && {getNumber (_cfg >> "scope") > 0} && {getText (_cfg >> "model") != ""}
				&& {(getArray (_cfg >> "hiddenSelections")) isEqualTo [] || {(getArray (_cfg >> "hiddenSelectionsTextures")) isNotEqualTo []}}};	//(MK) not a paintable parent with no paint (shows white)
			if (_real && {!(_lc in _seen)} && {!(_lc in _had)}) then {
				_had set [_lc, true];
				_oth pushBack [_x select 0, _x select 1, _x select 2, _x select 3, _kind];
			};
		};
	} forEach (missionNamespace getVariable [_v, []]);
} forEach [["U_FORT", "AMMO"], ["U_DEAD_BODIES", "AMMO"], ["U_FURNITURE", "AMMO"], ["U_MARKET", "AMMO"], ["U_MISC", "AMMO"], ["U_SIGHNS", "AMMO"],
	["U_FLAGS", "AMMO"], ["U_MILITARY", "AMMO"], ["U_SMALL_ITEMS", "AMMO"], ["U_WRECKS", "AMMO"], ["U_SUBMERGED", "AMMO"], ["U_TENTS", "AMMO"],
	["U_GARBAGE", "AMMO"], ["U_LAMPS", "AMMO"], ["U_CONTAINER", "AMMO"], ["U_HELPERS", "AMMO"], ["U_TRAINING", "AMMO"], ["U_MINES", "MINES"],
	["U_ANIMALS", "ANIMAL"], ["S_AIRPORT", "AMMO"], ["S_MILITARY", "AMMO"], ["S_CULTURAL", "AMMO"], ["S_WALLS", "AMMO"], ["S_INFRAS", "AMMO"],
	["S_COMMERSIAL", "AMMO"], ["S_INDUSTRIAL", "AMMO"], ["S_TOWN", "AMMO"], ["S_VILLAGE", "AMMO"], ["S_FENCES", "AMMO"], ["U_STRUCTERS", "AMMO"],
	["O_BACKPACKS", "AMMO"], ["O_INTEL", "AMMO"], ["O_ITEMS", "AMMO"], ["O_HEADGEAR", "AMMO"], ["O_UNIFORMS", "AMMO"], ["O_VESTS", "AMMO"],
	["O_WEAPONSACCES", "AMMO"], ["O_WEAPONSHANDGUNS", "AMMO"], ["O_WEAPONSPRIMARY", "AMMO"], ["O_WEAPONSSECONDARY", "AMMO"], ["O_RESPWN", "AMMO"], ["O_SOUNDS", "AMMO"]];
if (_oth isNotEqualTo []) then {
	_data set ["other", ["AMMO", _oth]];
	_rows pushBack ["Other", "other"];
};
_rows = [_rows, [], {toLower (_x select 0)}] call BIS_fnc_sortBy;
//D.O.C: MCC's compositions, at the bottom
_data set ["doc", ["DOC", ((missionNamespace getVariable ["GEN_DOC1", []]) select {_x isEqualType [] && {count _x >= 4}}) apply {[_x select 0, _x select 1, _x select 2, _x select 3, "DOC"]}]];
_rows pushBack ["D.O.C", "doc"];
MCC_3D_typeData = _data;
_rows
