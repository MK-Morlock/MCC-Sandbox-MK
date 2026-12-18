/*
	MCCMK_fnc_sarDropSpot - (server) (MK) where a rescue helicopter drops people off on land:
	[side, from, the point the caller chose ([] for none)] -> [position, what it is ("chosen", "base" or "land"), can it land there?]
	  - chosen: a clear spot within 50 m of it to land on; none: the people roped down at the point itself;
	  - none chosen: the side's nearest HQ or F.O.B. (MCCMK_fnc_sarHome), as before;
	  - no HQ or F.O.B.: the nearest helipad on land, then airfield, then clear flat ground 25 m across, within 8 km -
	    not within 500 m of an enemy the side has spotted, and (helipads and flat ground) not on a small island or at the
	    shore (land all round 60 m out);
	  - none of those: the nearest dry land (as before), and the people roped down there instead of a landing.
*/
params [["_side", sideUnknown], ["_from", [0, 0, 0]], ["_chosen", []]];
private _flatOk = {
	params ["_p", "_rad"];
	!(surfaceIsWater _p) && {count (_p isFlatEmpty [_rad, -1, 0.25, _rad, 0, false, objNull]) > 0}
};
if (_chosen isNotEqualTo []) exitWith {
	private _c = [_chosen select 0, _chosen select 1, 0];
	private _spot = [];
	for "_r" from 0 to 50 step 5 do {
		private _steps = if (_r == 0) then {1} else {(ceil (2 * pi * _r / 5)) max 6};
		for "_a" from 0 to (_steps - 1) do {
			private _p = if (_r == 0) then {_c} else {_c getPos [_r, 360 * _a / _steps]};
			_p = [_p select 0, _p select 1, 0];
			if ([_p, 11] call _flatOk) exitWith {_spot = _p};
		};
		if (_spot isNotEqualTo []) exitWith {};
	};
	if (_spot isEqualTo []) then {[_c, "chosen", false]} else {[_spot, "chosen", true]}
};
private _bases = (([_side, false] call BIS_fnc_getRespawnPositions) apply {
	if (_x isEqualType "") then {getMarkerPos _x} else {if (_x isEqualType objNull) then {getPos _x} else {_x}}
}) select {(_x select 0) > 0};
if (_bases isNotEqualTo []) exitWith {[[_side, _from, false] call MCCMK_fnc_sarHome, "base", true]};

// (MK) enemies the side has spotted, and the tests every spot has to pass
private _seen = (allUnits select {alive _x && {[_side, side group _x] call BIS_fnc_sideIsEnemy} && {(_side knowsAbout _x) >= 1.5}}) apply {getPos _x};
private _safe = {params ["_p"]; (_seen findIf {(_x distance2D _p) < 500}) < 0};
private _inland = {params ["_p"]; !(surfaceIsWater _p) && {({surfaceIsWater (_p getPos [60, _x])} count [0, 45, 90, 135, 180, 225, 270, 315]) == 0}};
private _spot = [];

// 1. a helipad on the ground (not on a ship or a roof), nothing parked on it
{
	private _p = getPos _x;
	_p = [_p select 0, _p select 1, 0];
	if ((((getPosASL _x) select 2) - (getTerrainHeightASL _p)) < 2
		&& {[_p] call _inland} && {[_p] call _safe}
		&& {(((nearestObjects [_p, ["Air", "LandVehicle", "Ship"], 11]) select {!(_x isKindOf "StaticWeapon")}) isEqualTo [])}) exitWith {_spot = _p};
} forEach (nearestObjects [_from, ["HeliH"], 8000]);

// 2. an airfield (the map's runways), a clear spot on it
if (_spot isEqualTo []) then {
	private _w = configFile >> "CfgWorlds" >> worldName;
	private _ils = [getArray (_w >> "ilsPosition")];
	{_ils pushBack (getArray (_x >> "ilsPosition"))} forEach ("true" configClasses (_w >> "SecondaryAirports"));
	_ils = (_ils select {(count _x) >= 2}) apply {[_x select 0, _x select 1, 0]};
	_ils = (_ils select {(_x distance2D _from) < 8000}) apply {[_x distance2D _from, _x]};
	_ils sort true;
	{
		private _p = ([_x select 1, 1, 11] call MCCMK_fnc_lzSpots) select 0;
		if ([_p, 11] call _flatOk && {[_p] call _safe}) exitWith {_spot = _p};
	} forEach _ils;
};

// 3. clear flat ground 25 m across, searched outwards in 250 m rings
if (_spot isEqualTo []) then {
	for "_r" from 250 to 8000 step 250 do {
		for "_a" from 0 to 345 step 15 do {
			private _p = _from getPos [_r, _a];
			_p = [_p select 0, _p select 1, 0];
			if ([_p] call _inland && {[_p] call _safe} && {[_p, 12.5] call _flatOk}) exitWith {_spot = _p};
		};
		if (_spot isNotEqualTo []) exitWith {};
	};
};
if (_spot isNotEqualTo []) exitWith {[_spot, "land", true]};

// 4. nowhere suitable: the nearest dry land, as before - roped down there
private _hit = [];
for "_r" from 250 to 8000 step 250 do {
	for "_a" from 0 to 345 step 15 do {private _p = _from getPos [_r, _a]; if !(surfaceIsWater _p) exitWith {_hit = _p}};
	if (_hit isNotEqualTo []) exitWith {};
};
if (_hit isEqualTo []) then {_hit = _from};
[[_hit select 0, _hit select 1, 0], "land", false]
