/*
    ANC_fnc_listMenu  (client)
    A numbered menu in the same style as the anchor and tow line menus (number keys or mouse). Opened once any menu
    that is still closing has gone (so it can follow straight on from another menu's choice).
    [title, labels, code run with the index picked, greyed first line, rows kept on every page, page]
    (MK) More than fits (9 slots): pages - each full page ends with "More...", the last one with "Back to page 1"; the
    first "kept" labels (an "Everyone") are on every page. The code always gets the label's index in the whole list.
*/
params [["_title", "", [""]], ["_labels", [], [[]]], ["_code", {}, [{}]], ["_note", "", [""]], ["_keep", 0, [0]], ["_page", 0, [0]]];	// (MK) _note: a greyed first line
if (!hasInterface || {count _labels == 0}) exitWith {};
ANC_listMenuCode = _code;
ANC_listMenuArgs = [_title, _labels, _code, _note, _keep];
_keep = (_keep max 0) min ((count _labels) - 1);
private _rest = (count _labels) - _keep;
private _per = 8 - _keep;	// (MK) the last slot of a page is kept for "More..." / "Back to page 1"
private _one = _rest <= (9 - _keep);
private _pages = if (_one) then {1} else {ceil (_rest / _per)};
_page = (_page max 0) min (_pages - 1);
private _idx = [];
for "_i" from 0 to (_keep - 1) do {_idx pushBack _i};
if (_one) then {for "_i" from _keep to ((count _labels) - 1) do {_idx pushBack _i}} else {
    for "_i" from (_keep + (_page * _per)) to (((_keep + ((_page + 1) * _per)) min (count _labels)) - 1) do {_idx pushBack _i};
};
ANC_listMenuDef = [[if (_pages > 1) then {format ["%1 (%2/%3)", _title, _page + 1, _pages]} else {_title}, false]];
if (_note != "") then {ANC_listMenuDef pushBack [_note, [], "", -5, [["expression", ""]], "1", "0"]};	// (MK) shown, not choosable
{
    ANC_listMenuDef pushBack [_labels select _x, [_forEachIndex + 2], "", -5,
        [["expression", format ["[{[%1] call ANC_listMenuCode}, [], 0.1] call CBA_fnc_waitAndExecute;", _x]]], "1", "1"];
} forEach _idx;
if (_pages > 1) then {
    private _next = [0, _page + 1] select (_page < (_pages - 1));
    ANC_listMenuDef pushBack [["Back to page 1", "More..."] select (_page < (_pages - 1)), [(count _idx) + 2], "", -5,
        [["expression", format ["[{(ANC_listMenuArgs + [%1]) call ANC_fnc_listMenu}, [], 0.1] call CBA_fnc_waitAndExecute;", _next]]], "1", "1"];
};
[{commandingMenu isEqualTo ""}, {showCommandingMenu "#USER:ANC_listMenuDef"}, [], 1, {showCommandingMenu "#USER:ANC_listMenuDef"}] call CBA_fnc_waitUntilAndExecute;
