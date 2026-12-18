params [["_mode", "open"], ["_evac", objNull], ["_p", [0, 0, 0]], ["_h", 100], ["_pre", [], [[]]]];
disableSerialization;
private _d = findDisplay 2993;
private _cc = !isNull _d;
if (!_cc) then {_d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]};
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
	//(MK) the smoke's colour (MCCMK_fnc_evacGround "smokeCombo")
	private _scb = _ctrls param [7, controlNull];
	if (!isNull _scb && {(lbCurSel _scb) >= 0}) then {profileNamespace setVariable ["MCCMK_slingSmokeCol", _scb lbData (lbCurSel _scb)]};
	{ctrlDelete _x} forEach _ctrls;
	uiNamespace setVariable ["MCCMK_slingPick", []];
	private _v = _objs param [_sel, objNull];
	if (isNull _v || {!alive _v} || {isNull _evac} || {!alive _evac}) exitWith {
		["Sling load: that vehicle can no longer be lifted"] call MCCMK_fnc_hint;
		{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
	};
	private _why = if (isNil "ANC_fnc_slingBlock") then {""} else {[_v] call ANC_fnc_slingBlock};
	if (_why != "") exitWith {
		[format ["Cannot sling load a boat when %1", _why]] call MCCMK_fnc_hint;
		{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
	};
	private _dn = getText (configOf _v >> "displayName");
	if (_dn == "") then {_dn = typeOf _v};
	[format ["Sling load: %1", _dn]] call MCCMK_fnc_hint;
	[_pre + [getPosATL _v], _h, 14, [netId _evac, _evac], [0, 0], [_v, _smoke, player, profileNamespace getVariable ["MCCMK_slingSmokeCol", "SmokeShellGreen"]]] remoteExec ["MCC_fnc_evacMove", _evac, false];
	["watch", _evac, getPosATL _v, "Sling Load", ["evac_marker1", "evac_marker2", "evac_marker3"], "MCCMK_evacWpPress", missionNamespace getVariable ["MCCMK_evacWpPress", 0]] spawn MCCMK_fnc_evacMark;
	missionNamespace setVariable ["MCCMK_ccLastEvac", _evac];
	if (_cc && {!(profileNamespace getVariable ["MCCMK_ccZoomHold", true])}) then {[_d displayCtrl 9120, _evac] spawn MCC_fnc_consoleMapFollow};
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
};
_objs = _objs select [0, 10];
if (_objs isEqualTo []) exitWith {
	["Sling load: nothing within 250 m of the click that this helicopter can lift"] call MCCMK_fnc_hint;
	{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
};

private _fs = ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7;
private _x0 = 0.205 * safezoneW + safezoneX;
private _y0 = ([0.52, 0.5675] select _cc) * safezoneH + safezoneY;
private _w = 0.24 * safezoneW;
//(MK) MCC console full screen: the same place against the evac panel as in the window
private _fsBox = _d getVariable ["MCCMK_fullBox", []];
if (!_cc && {count _fsBox >= 10}) then {
	_y0 = (_y0 min ((_fsBox select 3) + (_fsBox select 5) - 0.2 * safezoneH)) + (_fsBox select 8);
	_x0 = _x0 + (_fsBox select 6);
};
//(MK) kept inside the map window (on the MCC console it came out over the buttons under the map)
private _maps = (allControls _d) select {ctrlType _x == 101 && {ctrlShown _x}};
if (_maps isNotEqualTo []) then {
	_maps = [_maps, [], {(ctrlPosition _x) select 2}, "DESCEND"] call BIS_fnc_sortBy;
	(ctrlPosition (_maps select 0)) params ["_mx", "_my", "_mw", "_mh"];
	_y0 = _y0 min ((_my + _mh) - 0.2 * safezoneH);
	_x0 = _x0 max (_mx + 0.005 * safezoneW);
};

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
	//(MK) a boat Anchors has tied up (anchored, moored, a line out): listed in grey with the reason - it cannot be lifted
	private _why = if (isNil "ANC_fnc_slingBlock") then {""} else {[_x] call ANC_fnc_slingBlock};
	private _i = _lb lbAdd format ["%1%3 - %2 m", _dn, round (_x distance2D _c), if (_why == "") then {""} else {format [" (%1)", ((_why splitString " ") select [1]) joinString " "]}];
	_lb lbSetColor [_i, [[1, 1, 1, 1], [0.5, 0.5, 0.5, 1]] select (_why != "")];
} forEach _objs;
_lb lbSetCurSel 0;
_lb ctrlAddEventHandler ["LBDblClick", {["ok"] call MCCMK_fnc_evacSlingPick}];

private _cb = _d ctrlCreate ["MCC_RscCheckBox", -1];
_cb ctrlSetPosition [_x0 + 0.005 * safezoneW, _y0 + 0.1615 * safezoneH, 0.0085 * safezoneW, 0.015 * safezoneH];
_cb ctrlSetTooltip "Ticked: smoke (the colour beside it) marks this load when it is dropped -\non the load once it is down, or at the drop point as the\nhelicopter comes in when a player is aboard";
_cb cbSetChecked (profileNamespace getVariable ["MCCMK_slingSmoke", false]);
_cb ctrlCommit 0;

private _cbText = _d ctrlCreate ["MCC_RscText", -1];
_cbText ctrlSetPosition [_x0 + 0.016 * safezoneW, _y0 + 0.158 * safezoneH, 0.028 * safezoneW, 0.022 * safezoneH];
_cbText ctrlSetFontHeight _fs;
_cbText ctrlSetTextColor [1, 1, 1, 1];
_cbText ctrlSetText "Smoke";
_cbText ctrlCommit 0;

//(MK) the smoke's colour
private _scb = _d ctrlCreate ["MCC_RscCombo", -1];
_scb ctrlSetPosition [_x0 + 0.046 * safezoneW, _y0 + 0.158 * safezoneH, 0.05 * safezoneW, 0.022 * safezoneH];
_scb ctrlSetFontHeight _fs;
_scb ctrlSetTooltip "The smoke's colour";
_scb ctrlCommit 0;
["smokeCombo", _scb] call MCCMK_fnc_evacGround;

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

uiNamespace setVariable ["MCCMK_slingPick", [_evac, _objs, _h, [_bg, _title, _lb, _cb, _cbText, _ok, _no, _scb], _pre]];
ctrlSetFocus _lb;
[missionNamespace getVariable ["MCCMK_evacWpPress", 0]] spawn {
	params ["_press"];
	waitUntil {uiSleep 0.5; (isNull (findDisplay 2993) && {isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull])}) || {(uiNamespace getVariable ["MCCMK_slingPick", []]) isEqualTo []}};
	if (isNull (findDisplay 2993) && {isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull])} && {(missionNamespace getVariable ["MCCMK_evacWpPress", 0]) == _press}) then {
		{deleteMarkerLocal _x} forEach ["evac_marker1", "evac_marker2", "evac_marker3"];
	};
};
