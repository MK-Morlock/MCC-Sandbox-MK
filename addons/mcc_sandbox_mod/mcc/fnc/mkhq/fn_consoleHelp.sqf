/*
	MCCMK_fnc_consoleHelp - (MK; client, spawned) a console's help: its text shows in a panel of its own while the mouse is
	on the (?) button. [show, which console: "mcc" (default) / "cc"]
	MCC console: the (?) is under the map, the panel at the top left of the map. Commander console: the (?) is at the bottom
	left of the map, the panel beside the support tabs, its top in line with the first tab's.
	The text is MCC_fnc_help's ("mccmain" / "console"), written into the panel the first time it is shown.
*/
disableSerialization;
params [["_show", false, [false]], ["_which", "mcc", [""]]];
private _cfg = if (_which == "cc") then {
	[findDisplay 2993, 94908, "console"]
} else {
	[uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull], 94907, "mccmain"]
};
_cfg params ["_d", "_idc", "_text"];
private _p = _d displayCtrl _idc;
if (isNull _p) exitWith {};
_p ctrlShow _show;
if (_show && {!(_p getVariable ["MCCMK_helpSet", false])}) then {
	_p setVariable ["MCCMK_helpSet", true];
	[[_p], true, [1, 1], _text] call MCC_fnc_help;
	_p ctrlRemoveAllEventHandlers "MouseExit";
};
