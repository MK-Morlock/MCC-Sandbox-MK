//(MK) The 3D Editor's Type list (MCCMK_fnc_lists3D) for the faction and the menu's own Scope (8050, kept in the profile);
// the Type chosen last is chosen again, which fills the Class list (group_change3d.sqf). The first time, Eden's prop
// lists are read (every object class) - the panel says so meanwhile. The Type Filter box (8055, kept in the profile)
// narrows the rows to names with a word starting with its text (the first name starting with it is chosen); [true]: the filter was typed, the rows already read are used again.
// The All / Units / Props button (8056, kept in the profile) narrows them too: Units - soldiers, vehicles and groups;
// Props - everything else (Eden's props, Ammo, Other, D.O.C); [true, true]: the button was clicked - on to the next.
params [["_reuse", false, [false]], ["_cycle", false, [false]]];
disableSerialization;
private _d = findDisplay 8000;
if (isNull _d) exitWith {};
private _rows = missionNamespace getVariable ["MCC_3D_typeRows", []];
if (!_reuse || {_rows isEqualTo []}) then {
	private _sc = ((profileNamespace getVariable ["MCCMK_3DScope", 2]) max 0) min 5;
	private _busy = isNil "MCCMK_props3D";
	if (_busy && {!isNil "MCC_3D_panel"}) then {MCC_3D_msg = "Reading the object lists..."; [] call MCC_3D_panel};
	_rows = [missionNamespace getVariable ["mcc_faction", ""], _sc] call MCCMK_fnc_lists3D;
	if (_busy && {!isNil "MCC_3D_panel"}) then {MCC_3D_msg = ""; [] call MCC_3D_panel};
	MCC_3D_typeRows = _rows;
};
private _show = ((profileNamespace getVariable ["MCCMK_3DTypeShow", 0]) max 0) min 2;
if (_cycle) then {_show = (_show + 1) % 3; profileNamespace setVariable ["MCCMK_3DTypeShow", _show]};
(_d displayCtrl 8056) ctrlSetText (["All", "Units", "Props"] select _show);
private _filter = toLower (ctrlText (_d displayCtrl 8055));
profileNamespace setVariable ["MCCMK_3DTypeFilter", ctrlText (_d displayCtrl 8055)];
private _ct = _d displayCtrl 8001;
private _want = profileNamespace getVariable ["MCCMK_3DType", ""];
lbClear _ct;
private _sel = 0;
{
	private _unit = ((_x select 1) select [0, 2]) in ["u:", "g:"];
	if ((_show == 0 || {_unit isEqualTo (_show == 1)}) && {[_x select 0, _filter] call MCCMK_fnc_wordMatch}) then {
		private _i = _ct lbAdd (_x select 0);
		_ct lbSetData [_i, _x select 1];
		if ((_x select 1) == _want) then {_sel = _i};
	};
} forEach _rows;
if (_filter != "" && {((toLower (_ct lbText _sel)) find _filter) != 0}) then {
	for "_i" from 0 to ((lbSize _ct) - 1) do {if (((toLower (_ct lbText _i)) find _filter) == 0) exitWith {_sel = _i}};
};
_ct lbSetCurSel _sel;
