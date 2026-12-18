/*
	(MK) MCCMK_fnc_mwDeleteSelected - (client, scheduled) the Mission Generator's Delete Selected: the groups selected on
	the map (click, Ctrl + click or a dragged box - MCC_GroupGenGroupSelected) and any empty vehicles selected on the MCC
	console (MCCMK_emptySel), after an in-window question. Players, and anything a player is in, are never deleted.
*/
private _grps = (missionNamespace getVariable ["MCC_GroupGenGroupSelected", []]) select {!isNull _x};
private _empty = (missionNamespace getVariable ["MCCMK_emptySel", []]) select {!isNull _x && {((crew _x) findIf {isPlayer _x}) < 0}};
private _men = [];
{_men append ((units _x) select {!isPlayer _x})} forEach _grps;
private _vehs = [];
{
	private _v = vehicle _x;
	if (_v != _x && {((crew _v) findIf {isPlayer _x}) < 0}) then {_vehs pushBackUnique _v};
} forEach _men;
{_vehs pushBackUnique _x} forEach _empty;
if (_men isEqualTo [] && {_vehs isEqualTo []}) exitWith {["Select groups on the map first (click, Ctrl + click or drag a box)"] call MCCMK_fnc_hint};
private _parts = [];
if (count _grps > 0) then {_parts pushBack format ["%1 group%2 (%3 unit%4)", count _grps, ["s", ""] select (count _grps == 1), count _men, ["s", ""] select (count _men == 1)]};
if (count _vehs > 0) then {_parts pushBack format ["%1 vehicle%2", count _vehs, ["s", ""] select (count _vehs == 1)]};
if !([format ["<t size='0.8' align='center'>Delete the selected %1?</t>", _parts joinString " and "], "Delete Selected", nil, true, true] call MCC_fnc_messageBox) exitWith {};
{deleteVehicle _x} forEach _vehs;
{if (!isNull _x) then {deleteVehicle _x}} forEach _men;
{_x removeGroupIcon (_x getVariable ["MCCgroupIconDataSelected", -1])} forEach _grps;
MCC_GroupGenGroupSelected = [];
MCCMK_emptySel = [];
[format ["Deleted the selected %1", _parts joinString " and "]] call MCCMK_fnc_hint;
