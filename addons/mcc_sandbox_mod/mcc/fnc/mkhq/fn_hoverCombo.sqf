/*
	MCCMK_fnc_hoverCombo - (client) the Evac panels' "Hover height": [display, the Flight Height list's idc, show it?,
	a plain Hover?]. For the hover insertions (Hover, Fast-Rope, Precise Landing, Rope extraction) the Flight Height box is
	split in two - the travelling height on the left, the hover height on the right (5-50 m; 75 and 100 m too for a plain
	Hover; 25 m to start with, the last one chosen after that). For the others the Flight Height box has its full width
	again. The choice goes to everyone as MCCMK_evacHover (MCC_fnc_evacMove reads it).
*/
params [["_d", displayNull], ["_flyIdc", 9101], ["_show", false], ["_plain", false], ["_fast", false]];
//(MK) debug: where the Hover height box goes, or why it doesn't
private _dbg = missionNamespace getVariable ["MCC_debug", false];
if (isNull _d) exitWith {if (_dbg) then {diag_log format ["MCC MK evac: Hover height box (list %1) - no window", _flyIdc]}};
private _fly = _d displayCtrl _flyIdc;
if (isNull _fly) exitWith {if (_dbg) then {diag_log format ["MCC MK evac: Hover height box (list %1) - Flight Height box not found", _flyIdc]}};
if (isNil {_fly getVariable "MCCMK_flyPos"}) then {_fly setVariable ["MCCMK_flyPos", ctrlPosition _fly]};
//(MK) the MCC console's evac panel has its own box (mcc_groupGenEvac.hpp); the Commander console's is made here
private _hc = _d displayCtrl 94811;
if (isNull _hc) then {
	private _grp = ctrlParentControlsGroup _fly;
	_hc = if (isNull _grp) then {_d ctrlCreate ["RscCombo", 94811]} else {_d ctrlCreate ["RscCombo", 94811, _grp]};
	_hc ctrlSetTooltip "Hover height - above the ground, or the top of whatever is on\nthe spot";
	_hc ctrlSetFontHeight (ctrlFontHeight _fly);
};
if !(_hc getVariable ["MCCMK_hovHook", false]) then {
	_hc setVariable ["MCCMK_hovHook", true];
	_hc ctrlAddEventHandler ["LBSelChanged", {
		params ["_c", "_i"];
		if (_i >= 0 && {!(uiNamespace getVariable ["MCCMK_ehsQuiet", false])}) then {
			profileNamespace setVariable ["MCCMK_evacHoverVal", _c lbValue _i];
			missionNamespace setVariable ["MCCMK_evacHover", _c lbValue _i, true];
		};
		["set", [_c] + (_c getVariable ["MCCMK_ehsArgs", ["hover", 9101]])] call MCCMK_fnc_evacHeightSet;
	}];
};
(_fly getVariable ["MCCMK_flyPos", ctrlPosition _fly]) params ["_x0", "_y0", "_w0", "_h0"];
if (_show) then {
	_fly ctrlSetPosition [_x0, _y0, _w0 * 0.48, _h0];
	_hc ctrlSetPosition [_x0 + (_w0 * 0.52), _y0, _w0 * 0.48, _h0];
	private _vals = ([[], [1, 2]] select _plain) + [5, 10, 15, 20, 25, 30, 40, 50] + ([[], [75, 100]] select (_plain || _fast));
	private _want = profileNamespace getVariable ["MCCMK_evacHoverVal", 25];
	private _evH = ["hovWant", [_d, _flyIdc]] call MCCMK_fnc_evacHeightSet;
	if (_evH > 0) then {_want = _evH};
	_hc setVariable ["MCCMK_ehsArgs", ["hover", _flyIdc]];
	uiNamespace setVariable ["MCCMK_ehsQuiet", true];
	lbClear _hc;
	private _sel = 4;
	{
		private _i = _hc lbAdd format ["Hover %1m", _x];
		_hc lbSetValue [_i, _x];
		if (_x <= _want) then {_sel = _i};
	} forEach _vals;
	_hc lbSetCurSel _sel;
	uiNamespace setVariable ["MCCMK_ehsQuiet", false];
	missionNamespace setVariable ["MCCMK_evacHover", _hc lbValue _sel, true];
} else {
	_fly ctrlSetPosition [_x0, _y0, _w0, _h0];
};
{_x ctrlCommit 0} forEach [_fly, _hc];
_hc ctrlShow _show;
if (_dbg) then {diag_log format ["MCC MK evac: Hover height box (list %1) - show %2, box found %3, in a group %4, shown %5, at %6, Flight Height box at %7, %8 choices", _flyIdc, _show, !isNull _hc, !isNull (ctrlParentControlsGroup _hc), ctrlShown _hc, ctrlPosition _hc, ctrlPosition _fly, lbSize _hc]};
