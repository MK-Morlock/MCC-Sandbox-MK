/*
	MCCMK_fnc_artyRange - (client) (MK) the nearest and furthest a gun can hit with one kind of ammo, for the artillery
	screen's range rings: [vehicle, magazine, towards (a position)] -> [min m, max m] ([0, 0] if it can't fire it).
	Worked out with the game's own range check (inRangeOfArtillery) along the line towards the given position (or the
	way the gun faces): tried out to 100 km, then narrowed down at each end. Height makes a little difference, so the
	rings are close rather than exact.
*/
params [["_v", objNull], ["_mag", ""], ["_toward", []]];
if (isNull _v || {_mag == ""}) exitWith {[0, 0]};
private _dir = if (_toward isEqualTo [] || {(_v distance2D _toward) < 10}) then {getDir _v} else {_v getDir _toward};
private _in = {
	params ["_d"];
	private _p = _v getPos [_d, _dir];
	[_p select 0, _p select 1, 0] inRangeOfArtillery [[_v], _mag]
};
private _ds = [];
private _d = 20;
while {_d < 100000} do {_ds pushBack _d; _d = _d * 1.12};
private _ok = _ds apply {[_x] call _in};
private _first = _ok find true;
if (_first < 0) exitWith {[0, 0]};
private _last = _first;
{if (_x) then {_last = _forEachIndex}} forEach _ok;
// the near edge, between the last distance out of range and the first in range
private _min = 0;
if (_first > 0) then {
	private _lo = _ds select (_first - 1);
	private _hi = _ds select _first;
	for "_i" from 1 to 12 do {private _m = (_lo + _hi) / 2; if ([_m] call _in) then {_hi = _m} else {_lo = _m}};
	_min = _hi;
};
// the far edge, between the last distance in range and the next one out
private _lo = _ds select _last;
private _hi = _ds param [_last + 1, (_ds select _last) * 1.12];
for "_i" from 1 to 12 do {private _m = (_lo + _hi) / 2; if ([_m] call _in) then {_lo = _m} else {_hi = _m}};
[_min, _lo]
