params [["_mode", ""], ["_a", []]];
private _fnSel = {
	params [["_d", displayNull], ["_fi", 9101]];
	if (isNull _d) exitWith {objNull};
	private _cc = _fi == 9101;
	private _i = lbCurSel (_d displayCtrl ([42, 9103] select _cc));
	if (_i < 0) exitWith {objNull};
	private _ev = (missionNamespace getVariable [format ["MCC_evacVehicles_%1", if (_cc) then {playerSide} else {call MCC_fnc_evacSide}], []]) param [_i, objNull];
	if (isNil "_ev" || {!(_ev isEqualType objNull)} || {isNull _ev} || {!alive _ev} || {!([_ev] call MCCMK_fnc_evacFlies)}) exitWith {objNull};
	_ev
};
if (_mode == "sel") exitWith {_a call _fnSel};
if (_mode == "hovWant") exitWith {
	private _ev = _a call _fnSel;
	if (isNull _ev) exitWith {-1};
	_ev getVariable ["MCCMK_evacHov", -1]
};
if (_mode == "hook") exitWith {
	_a params [["_c", controlNull], ["_kind", "fly"], ["_fi", 9101]];
	if (isNull _c || {_c getVariable ["MCCMK_ehsHook", false]}) exitWith {};
	_c setVariable ["MCCMK_ehsHook", true];
	_c setVariable ["MCCMK_ehsArgs", [_kind, _fi]];
	_c ctrlAddEventHandler ["LBSelChanged", {
		params ["_c"];
		["set", [_c] + (_c getVariable ["MCCMK_ehsArgs", ["fly", 9101]])] call MCCMK_fnc_evacHeightSet;
	}];
};
if (_mode == "show") exitWith {
	_a params [["_d", displayNull], ["_fi", 9101]];
	private _ev = [_d, _fi] call _fnSel;
	if (isNull _ev) exitWith {};
	private _c = _d displayCtrl _fi;
	if (isNull _c) exitWith {};
	private _h = _ev getVariable ["MCCMK_evacLastH", 25];
	private _k = MCC_evacFlyInHight_array findIf {(_x select 1) == _h};
	if (_k < 0 || {_k >= (lbSize _c)} || {_k == (lbCurSel _c)}) exitWith {};
	uiNamespace setVariable ["MCCMK_ehsQuiet", true];
	_c lbSetCurSel _k;
	uiNamespace setVariable ["MCCMK_ehsQuiet", false];
};
if (_mode == "set") exitWith {
	_a params [["_c", controlNull], ["_kind", "fly"], ["_fi", 9101]];
	if (isNull _c || {uiNamespace getVariable ["MCCMK_ehsQuiet", false]}) exitWith {};
	private _i = lbCurSel _c;
	if (_i < 0) exitWith {};
	private _ev = [ctrlParent _c, _fi] call _fnSel;
	if (isNull _ev) exitWith {};
	private _v = if (_kind == "fly") then {(MCC_evacFlyInHight_array param [_i, ["", -1]]) select 1} else {_c lbValue _i};
	if (_v <= 0) exitWith {};
	private _var = ["MCCMK_evacHov", "MCCMK_evacLastH"] select (_kind == "fly");
	if ((_ev getVariable [_var, -1]) == _v) exitWith {};
	_ev setVariable [_var, _v, true];
	[_ev, _kind, _v] remoteExec ["MCCMK_fnc_evacHeightLive", _ev];
};
