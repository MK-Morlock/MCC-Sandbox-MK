params [["_ctrl", controlNull, [controlNull]], ["_index", -1, [0]], ["_where", "cc", [""]]];
if (isNull _ctrl || {_index < 0}) exitWith {};
if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac: insertion chosen (%1 console) - %2", _where, _ctrl lbText _index]};	//(MK) debug
//(MK) the Hover height box beside Flight Height, for the insertions that hover (MCCMK_fnc_hoverCombo)
[ctrlParent _ctrl, [44, 9101] select (_where == "cc"), (_ctrl lbText _index) in ["Hover", "Precise Move", "Fast-Rope", "Rope extraction"], (_ctrl lbText _index) in ["Hover", "Precise Move"], (_ctrl lbText _index) == "Fast-Rope"] call MCCMK_fnc_hoverCombo;
//(MK) a panel refilling its list (MCCMK_evacInsQuiet): the Hover height box is set above, nothing is remembered or done
if (uiNamespace getVariable ["MCCMK_evacInsQuiet", false]) exitWith {};
private _key = ["MCC_mccEvacInsertion", "MCC_ccEvacInsertion"] select (_where == "cc");
if ((_ctrl lbText _index) != "RTB") exitWith {profileNamespace setVariable [_key, _ctrl lbText _index]};
private _d = ctrlParent _ctrl;
private _evacs = [];
private _evac = objNull;
private _height = 100;
if (_where == "cc") then {
	_evacs = missionNamespace getVariable [format ["MCC_evacVehicles_%1", playerSide], []];
	_evac = _evacs param [lbCurSel (_d displayCtrl 9103), objNull];
	_height = (MCC_evacFlyInHight_array param [lbCurSel (_d displayCtrl 9101), ["", 100]]) select 1;
} else {
	_evacs = missionNamespace getVariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide], []];
	_evac = _evacs param [lbCurSel (_d displayCtrl 42), objNull];
	_height = (MCC_evacFlyInHight_array param [lbCurSel (_d displayCtrl 44), ["", 100]]) select 1;
};
private _back = profileNamespace getVariable [_key, ""];
private _sel = 0;
for "_i" from 0 to ((lbSize _ctrl) - 1) do {if ((_ctrl lbText _i) == _back) exitWith {_sel = _i}};
_ctrl lbSetCurSel _sel;
if (isNull _evac || {!alive _evac}) exitWith {["No evac selected"] call MCCMK_fnc_hint};
private _start = _evac getVariable ["MCC_evacStartPos", []];
if (count _start < 2) exitWith {["This evac has no start position"] call MCCMK_fnc_hint};
if !([_evac] call MCCMK_fnc_evacFlies) then {_height = 5000};
private _lp = _start;
private _onPad = true;
if ([_evac] call MCCMK_fnc_evacFlies) then {
	private _r = [_evac, _start] call MCCMK_fnc_evacLandPos;
	_lp = _r select 0;
	_onPad = _r select 1;
};
[[_lp], _height, 1, [netid _evac, _evac]] remoteExec ["MCC_fnc_evacMove", _evac, false];
[if (_onPad) then {"Evac is RTB"} else {format ["Evac will land at grid %1, %2 m from its start position - the start position is blocked.", mapGridPosition _lp, round (_lp distance2D _start)]}] call MCCMK_fnc_hint;
if (_where == "cc") then {[2030] call MCC_fnc_consoleFolderClose};
