/*
	(MK) MCCMK_fnc_missionColours - (client) each generated mission's colour in Delete Zones and Delete Missions (so the two
	match): the missions with a zone that still exists, in the order they were made, get Orange, Blue, Pink, Green, White,
	Brown, then round again (MCCMK_genZones). [existing zone numbers] ->
	[zone number -> [mission name, marker colour, mission id], mission id -> marker colour]
*/
params [["_zones", [], [[]]]];
private _cols = ["ColorOrange", "ColorBlue", "ColorPink", "ColorGreen", "ColorWhite", "ColorBrown"];
private _byZone = createHashMap;
private _byId = createHashMap;
private _gen = +(missionNamespace getVariable ["MCCMK_genZones", []]);
_gen = [_gen, [], {_x param [2, 0]}, "ASCEND"] call BIS_fnc_sortBy;
private _ci = 0;
{
	_x params ["_id", ["_name", ""], "", ["_zs", []]];
	private _mz = (_zs apply {parseNumber _x}) select {_x in _zones};
	if (count _mz > 0) then {
		private _mc = _cols select (_ci mod (count _cols));
		_ci = _ci + 1;
		_byId set [_id, _mc];
		{_byZone set [_x, [_name, _mc, _id]]} forEach _mz;
	};
} forEach _gen;
[_byZone, _byId]
