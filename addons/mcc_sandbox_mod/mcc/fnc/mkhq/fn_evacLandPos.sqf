params [["_h", objNull], ["_pad", []]];
if (_pad isEqualTo []) then {_pad = _h getVariable ["MCC_evacStartPos", getPosATL _h]};
_pad = [_pad select 0, _pad select 1, 0];
private _cls = typeOf _h;
private _size = if (_cls != "" && {isClass (configFile >> "CfgVehicles" >> _cls)}) then {(sizeOf _cls) max 14} else {26};
private _ign = if (isNull _h) then {[]} else {[_h, getSlingLoad _h]};
private _hr = _size * 0.35;
private _fnR = {
	params ["_o"];
	(boundingBoxReal _o) params ["_b1", "_b2"];
	0.5 * sqrt ((((_b2 select 0) - (_b1 select 0)) ^ 2) + (((_b2 select 1) - (_b1 select 1)) ^ 2))
};
private _fnBlk = {
	params ["_p"];
	private _b = (nearestObjects [_p, ["AllVehicles", "Thing", "Static", "Building", "House", "Wall", "ReammoBox_F"], (_size / 2) + 25]) select {
		!(_x in _ign) && {!(_x isKindOf "Man")} && {!(_x isKindOf "Logic")} && {!(_x isKindOf "HeliH")} && {!((typeOf _x) in ["ClutterCutter_EP1"])} && {((typeOf _x) select [0, 2]) isNotEqualTo "Fx"}
		&& {(_x distance2D _p) < (_hr + ([_x] call _fnR) + 2)}
	};
	_b append ((_p nearEntities ["CAManBase", (_size / 2) + 4]) select {alive _x && {isNull objectParent _x}});
	_b
};
private _blk = [_pad] call _fnBlk;
if (_blk isEqualTo []) exitWith {[_pad, true]};
private _spot = [];
for "_r" from (_hr + 6) to 300 step 6 do {
	if (_spot isNotEqualTo []) exitWith {};
	private _n = (round ((2 * pi * _r) / 6)) max 6;
	for "_i" from 0 to (_n - 1) do {
		if (_spot isNotEqualTo []) exitWith {};
		private _p = _pad getPos [_r, (360 / _n) * _i];
		_p = [_p select 0, _p select 1, 0];
		if (!(surfaceIsWater _p) && {((surfaceNormal _p) select 2) >= 0.95} && {!isOnRoad _p}
			&& {(nearestTerrainObjects [_p, ["BUILDING", "HOUSE", "WALL", "FENCE", "TREE", "SMALL TREE", "ROCK", "ROCKS", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL", "RUIN", "TOWER", "TRANSMITTER", "POWER LINES", "BUNKER", "FORTRESS", "WATERTOWER", "LIGHTHOUSE", "VIEW-TOWER"], _hr + 4, false, true]) isEqualTo []}
			&& {([_p] call _fnBlk) isEqualTo []}) then {_spot = _p};
	};
};
["INFO", "evac", "RTB: the start position at grid %1 is blocked by %2 - %3", [mapGridPosition _pad, _blk apply {format ["%1 at %2 m", typeOf _x, (round ((_x distance2D _pad) * 10)) / 10]}, if (_spot isEqualTo []) then {"no clear spot within 300 m, landing at the start position"} else {format ["landing at grid %1, %2 m from it", mapGridPosition _spot, round (_spot distance2D _pad)]}]] call MCC_fnc_log;
if (_spot isEqualTo []) exitWith {[_pad, true]};
[_spot, false]
