params [["_mode", "open"], ["_evac", objNull], ["_p", [0, 0, 0]], ["_h", 100], ["_pre", [], [[]]]];
disableSerialization;
private _d = findDisplay 2993;
private _old = uiNamespace getVariable ["MCCMK_slingPick", []];
if (_mode != "ok") then {
	{ctrlDelete _x} forEach (_old param [3, []]);
	uiNamespace setVariable ["MCCMK_slingPick", []];
};
if (_mode == "cancel" || {isNull _d}) exitWith {{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];};

if (_mode == "ok") exitWith {
	_old params [["_evac", objNull], ["_objs", []], ["_h", 100], ["_ctrls", []], ["_pre", []]];
	private _sel = lbCurSel (_ctrls param [2, controlNull]);
	private _smoke = cbChecked (_ctrls param [3, controlNull]);
	profileNamespace setVariable ["MCCMK_slingSmoke", _smoke];
	{ctrlDelete _x} forEach _ctrls;
	uiNamespace setVariable ["MCCMK_slingPick", []];
	private _v = _objs param [_sel, objNull];
	if (isNull _v || {!alive _v} || {isNull _evac} || {!alive _evac}) exitWith {
		["Sling load: that vehicle can no longer be lifted"] call MCCMK_fnc_hint;
		["INFO", "sling pick", "refused: the picked vehicle can no longer be lifted (row %1 of %2, vehicle %3, evac alive %4)", [_sel, count _objs, _v, alive _evac]] call MCC_fnc_log;
		{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
	};
	private _why = if (isNil "ANC_fnc_slingBlock") then {""} else {[_v] call ANC_fnc_slingBlock};
	if (_why != "") exitWith {
		[format ["Cannot sling load a boat when %1", _why]] call MCCMK_fnc_hint;
		["INFO", "sling pick", "refused: %1 - %2", [typeOf _v, _why]] call MCC_fnc_log;
		{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
	};
	private _dn = getText (configOf _v >> "displayName");
	if (_dn == "") then {_dn = typeOf _v};
	[format ["Sling load: %1", _dn]] call MCCMK_fnc_hint;
	["INFO", "sling pick", "picked row %1 of %2: %3 at %4, smoke ticked %5 | evac %6 at %7, slung under it now: %8 | route points before it %9", [_sel, count _objs, typeOf _v, mapGridPosition _v, _smoke, typeOf _evac, mapGridPosition _evac, getSlingLoad _evac, _pre apply {mapGridPosition _x}]] call MCC_fnc_log;
	[_pre + [getPosATL _v], _h, 14, [netId _evac, _evac], [0, 0], [_v, _smoke, player]] remoteExec ["MCC_fnc_evacMove", _evac, false];
	["watch", _evac, getPosATL _v, "", ["evac_marker1", "evac_marker2", "evac_marker3"], "MCCMK_evacWpPress", missionNamespace getVariable ["MCCMK_evacWpPress", 0]] spawn MCCMK_fnc_evacMark;
	missionNamespace setVariable ["MCCMK_ccLastEvac", _evac];
	if !(profileNamespace getVariable ["MCCMK_ccZoomHold", true]) then {[_d displayCtrl 9120, _evac] spawn MCC_fnc_consoleMapFollow};
};

private _maxMass = getNumber (configOf _evac >> "slingLoadMaxCargoMass");
private _side = side (group (driver _evac));
private _c = [_p select 0, _p select 1, 0];
private _objs = (nearestObjects [_c, ["LandVehicle", "Ship", "Air", "StaticWeapon", "ReammoBox_F", "ThingX"], 250, true]) select {
	private _v = _x;
	_v != _evac && {alive _v} && {!(_v isKindOf "Man")}
	&& {(_evac canSlingLoad _v) || {(count (getArray (configOf _v >> "slingLoadCargoMemoryPoints")) > 0) && {_maxMass > 0} && {(getMass _v) <= _maxMass}}}
	&& {isNull (ropeAttachedTo _v)} && {isNull (attachedTo _v)}
	&& {((crew _v) findIf {alive _x && {[_side, side (group _x)] call BIS_fnc_sideIsEnemy}}) < 0}
	&& {isNil "ANC_fnc_slingBlock" || {([_v] call ANC_fnc_slingBlock) == ""}}
};
_objs = _objs select [0, 10];
if (_objs isEqualTo []) exitWith {
	["Sling load: nothing within 250 m of the click that this helicopter can lift"] call MCCMK_fnc_hint;
	{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
	["INFO", "sling pick", "refused: nothing liftable within 250 m of the click at %1 | evac %2 at %3, slung under it now: %4 | vehicles and boxes within 250 m [type, m, the game's lift test, slung or attached]: %5", [
		mapGridPosition _c, typeOf _evac, mapGridPosition _evac, getSlingLoad _evac,
		((nearestObjects [_c, ["LandVehicle", "Ship", "Air", "StaticWeapon", "ReammoBox_F"], 250, true]) select [0, 12]) apply {[typeOf _x, round (_x distance2D _c), _evac canSlingLoad _x, !isNull (ropeAttachedTo _x) || {!isNull (attachedTo _x)}]}
	]] call MCC_fnc_log;
};
["INFO", "sling pick", "list opened for the click at %1: %2 | evac %3, slung under it now: %4", [mapGridPosition _c, _objs apply {[typeOf _x, round (_x distance2D _c)]}, typeOf _evac, getSlingLoad _evac]] call MCC_fnc_log;

private _fs = ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7;
private _x0 = 0.205 * safezoneW + safezoneX;
private _y0 = 0.52 * safezoneH + safezoneY;
private _w = 0.24 * safezoneW;

private _bg = _d ctrlCreate ["MCC_RscText", -1];
_bg ctrlSetPosition [_x0, _y0, _w, 0.19 * safezoneH];
_bg ctrlSetBackgroundColor [0.11, 0.12, 0.13, 0.96];
_bg ctrlCommit 0;

private _title = _d ctrlCreate ["MCC_RscText", -1];
_title ctrlSetPosition [_x0 + 0.005 * safezoneW, _y0 + 0.006 * safezoneH, _w - 0.01 * safezoneW, 0.022 * safezoneH];
_title ctrlSetFontHeight _fs;
_title ctrlSetTextColor [0.62, 0.65, 0.68, 1];
_title ctrlSetText "Sling load - pick the vehicle";
_title ctrlCommit 0;

private _lb = _d ctrlCreate ["MCCMK_RscListboxPick", -1];
_lb ctrlSetPosition [_x0 + 0.005 * safezoneW, _y0 + 0.032 * safezoneH, _w - 0.01 * safezoneW, 0.118 * safezoneH];
_lb ctrlSetFontHeight _fs;
_lb ctrlCommit 0;
{
	private _dn = getText (configOf _x >> "displayName");
	if (_dn == "") then {_dn = typeOf _x};
	private _i = _lb lbAdd format ["%1 - %2 m%3", _dn, round (_x distance2D _c), ["", " (heavy)"] select (_maxMass > 0 && {(getMass _x) > (0.7 * _maxMass)})];
	_lb lbSetColor [_i, [1, 1, 1, 1]];
} forEach _objs;
_lb lbSetCurSel 0;
_lb ctrlAddEventHandler ["LBDblClick", {["ok"] call MCCMK_fnc_evacSlingPick}];

private _cb = _d ctrlCreate ["MCC_RscCheckBox", -1];
_cb ctrlSetPosition [_x0 + 0.005 * safezoneW, _y0 + 0.1615 * safezoneH, 0.0085 * safezoneW, 0.015 * safezoneH];
_cb ctrlSetTooltip "Ticked: green smoke marks this load when it is dropped - on\nthe load once it is down, or at the drop point as the\nhelicopter comes in when a player is aboard";
_cb cbSetChecked (profileNamespace getVariable ["MCCMK_slingSmoke", false]);
_cb ctrlCommit 0;

private _cbText = _d ctrlCreate ["MCC_RscText", -1];
_cbText ctrlSetPosition [_x0 + 0.016 * safezoneW, _y0 + 0.158 * safezoneH, 0.05 * safezoneW, 0.022 * safezoneH];
_cbText ctrlSetFontHeight _fs;
_cbText ctrlSetTextColor [1, 1, 1, 1];
_cbText ctrlSetText "Smoke";
_cbText ctrlCommit 0;

private _btn = ["MCC_RscButtonRoundSmall", "MCC_RscButtonRoundSmall3D"] select (profileNamespace getVariable ["MCC_consoleButtons", false]);
private _ok = _d ctrlCreate [_btn, -1];
_ok ctrlSetPosition [_x0 + _w - 0.13 * safezoneW, _y0 + 0.158 * safezoneH, 0.06 * safezoneW, 0.022 * safezoneH];
_ok ctrlSetText "Sling load";
_ok ctrlSetTooltip "Send the helicopter to lift the selected vehicle";
_ok ctrlCommit 0;
_ok ctrlAddEventHandler ["ButtonClick", {["ok"] call MCCMK_fnc_evacSlingPick}];

private _no = _d ctrlCreate [_btn, -1];
_no ctrlSetPosition [_x0 + _w - 0.065 * safezoneW, _y0 + 0.158 * safezoneH, 0.06 * safezoneW, 0.022 * safezoneH];
_no ctrlSetText "Cancel";
_no ctrlCommit 0;
_no ctrlAddEventHandler ["ButtonClick", {["cancel"] call MCCMK_fnc_evacSlingPick}];

uiNamespace setVariable ["MCCMK_slingPick", [_evac, _objs, _h, [_bg, _title, _lb, _cb, _cbText, _ok, _no], _pre]];
ctrlSetFocus _lb;
[missionNamespace getVariable ["MCCMK_evacWpPress", 0]] spawn {
	params ["_press"];
	waitUntil {uiSleep 0.5; isNull (findDisplay 2993) || {(uiNamespace getVariable ["MCCMK_slingPick", []]) isEqualTo []}};
	if (isNull (findDisplay 2993) && {(missionNamespace getVariable ["MCCMK_evacWpPress", 0]) == _press}) then {
		{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
		["INFO", "sling pick", "the console was closed with the list open - console dots removed", []] call MCC_fnc_log;
	};
};
