//(MK) Delete Zone (["one"], the default): the zone chosen in the zone list, after a question. Delete Zones (["list"]): every
// zone in a panel with tick boxes, none ticked to start with (MCCMK_fnc_deleteZonePanel). Deleting ALL of a
// generated mission's zones deletes the mission as Delete Missions does (only what belongs to it, hidden map objects back)
// - or, with "Count the missions as accomplished", its open objectives are marked done first (its message and rewards).
// Deleting only some of them deletes just those zones: the mission carries on. A zone drawn by hand is just deleted.
params [["_mode", "one", [""]]];
private _zones = [] call MCCMK_fnc_zoneNumbers;
if (_zones isEqualTo []) exitWith {["There are no zones to delete"] call MCCMK_fnc_hint};
private _byZone = ([_zones] call MCCMK_fnc_missionColours) select 0;
private _res = [];
if (_mode == "list") then {
	_res = [_zones, "zones"] call MCCMK_fnc_deleteZonePanel;
} else {
	private _zn = ["number"] call MCC_fnc_zoneList;
	if (_zn < 1) exitWith {["Choose a zone number first"] call MCCMK_fnc_hint};
	private _gaia = {((_x getVariable ["GAIA_ZONE_INTEND", []]) param [0, ""]) isEqualTo (str _zn)} count allGroups;
	private _q = format ["Delete zone %1?%2", _zn, if (_gaia > 0) then {format ["<br/>%1 GAIA group%2 use%3 this zone as %4 area and will lose it.", _gaia, ["s", ""] select (_gaia == 1), ["", "s"] select (_gaia == 1), ["their", "its"] select (_gaia == 1)]} else {""}];
	if (_zn in _byZone) then {
		private _mid = (_byZone get _zn) select 2;
		private _mz = (keys _byZone) select {((_byZone get _x) select 2) == _mid};
		_mz sort true;
		_q = _q + (if (count _mz > 1) then {
			format ["<br/><t color='#E8A33C'>It belongs to %1 (zones %2) - only this zone is deleted, the mission carries on.</t>", (_byZone get _zn) select 0, (_mz apply {str _x}) joinString ", "]
		} else {
			format ["<br/><t color='#E8A33C'>It is %1's only zone - the mission will be deleted (no rewards).</t>", (_byZone get _zn) select 0]
		});
	};
	if (["<t size='0.8' align='center'>" + _q + "</t>", "Delete Zone", nil, true, true] call MCC_fnc_messageBox) then {_res = [[_zn], false]};
};
if (_res isEqualTo []) exitWith {};
_res params ["_del", ["_win", false]];
// the missions with ALL their zones deleted: deleted (or won, then deleted) on the server; a mission with only some of
// its zones deleted carries on
private _ids = [];
{
	if (_x in _byZone) then {_ids pushBackUnique ((_byZone get _x) select 2)};
} forEach _del;
_ids = _ids select {private _mid = _x; ((keys _byZone) findIf {((_byZone get _x) select 2) == _mid && {!(_x in _del)}}) < 0};
{
	[["delete", "win"] select _win, [_x]] remoteExec ["MCC_fnc_generatedMissions", 2];
} forEach _ids;
_del sort true;
{
	private _zn = _x;
	if (!isNil "mcc_zone_pos" && {count mcc_zone_pos > _zn}) then {mcc_zone_pos set [_zn, [-5000,-5000,0]]};
	if (!isNil "mcc_zone_size" && {count mcc_zone_size > _zn}) then {mcc_zone_size set [_zn, [1,1]]};
	deleteMarker str _zn; deleteMarker format ["LABEL_%1", _zn];
	{_x setVariable ["GAIA_ZONE_INTEND", nil, true]} forEach (allGroups select {((_x getVariable ["GAIA_ZONE_INTEND", []]) param [0, ""]) isEqualTo (str _zn)});
	MCC_zones_numbers = ((missionNamespace getVariable ["MCC_zones_numbers", []]) select {!isNil "_x" && {_x isEqualType 0}}) - [_zn];	//(MK) and any gaps
	["call", [[str _zn], {params ["_m"]; deleteMarkerLocal _m; deleteMarkerLocal format ["LABEL_%1", _m]}], 0, false] call MCC_fnc_secRemote;
} forEach _del;
publicVariable "mcc_zone_pos"; publicVariable "mcc_zone_size";
publicVariable "MCC_zones_numbers";
//(MK) no longer any mission's - for a won mission, once it is deleted (its record keeps them until then)
if (!_win) then {["zoneGone", [_del apply {str _x}]] remoteExec ["MCC_fnc_generatedMissions", 2]};
["fill"] call MCC_fnc_zoneList;
private _n = _del apply {str _x};
[format ["%1 %2 deleted%3", ["Zones", "Zone"] select (count _del == 1), if (count _n > 1) then {format ["%1 and %2", (_n select [0, (count _n) - 1]) joinString ", ", _n select ((count _n) - 1)]} else {_n select 0}, if (_ids isEqualTo []) then {""} else {format [" - %1 mission%2 %3", count _ids, ["s", ""] select (count _ids == 1), ["deleted", "accomplished"] select _win]}]] call MCCMK_fnc_hint;
