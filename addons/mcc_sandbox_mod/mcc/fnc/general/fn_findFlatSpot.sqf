params [["_pos", [], [[]]], ["_maxRange", 250, [0]], ["_footprint", 20, [0]], ["_large", true, [false]], ["_minSp", 0, [0]]];
private _fp = (_footprint max 12) min 60;
private _reserved = missionNamespace getVariable ["MCC_MWPlacedSpots", []];
if (count _pos < 2) exitWith {[]};
private _c = [_pos select 0, _pos select 1, 0];
private _zone = "";
{
	private _m = str _x;
	if ((markerShape _m) != "" && {_c inArea _m}) exitWith {_zone = _m};
} forEach (missionNamespace getVariable ["MCC_zones_numbers", []]);
private _range = _maxRange;
if (_zone != "") then {
	private _sz = markerSize _zone;
	_range = (_c distance2D (getMarkerPos _zone)) + sqrt (((_sz select 0) ^ 2) + ((_sz select 1) ^ 2));
};
_range = _range max 60;
private _f = 1 max (_range / 500);
private _ringStep = 20 * _f;
private _arcStep = 25 * _f;
private _fnNearObj = { params ["_p"]; private _ds = _reserved apply {_p distance2D (_x select 0)}; if (_ds isEqualTo []) then {-1} else {round (selectMin _ds)} };
private _fnSpot = {
	params ["_p", "_needOpen"];
	private _h = getTerrainHeightASL _p;
	private _devFar = 0;
	private _devNear = 0;
	private _wet = false;
	{
		_x params ["_r", "_a"];
		private _q = _p getPos [_r, _a];
		if (surfaceIsWater _q) exitWith {_wet = true};
		private _dh = abs ((getTerrainHeightASL _q) - _h);
		if (_r < _fp) then {_devNear = _devNear max _dh} else {_devFar = _devFar max _dh};
	} forEach ([0, 45, 90, 135, 180, 225, 270, 315] apply {[_fp, _x]}) + ([0, 45, 90, 135, 180, 225, 270, 315] apply {[_fp * 0.5, _x]});
	if (_wet) exitWith {[]};
	if ((_reserved findIf {(_p distance2D (_x select 0)) < (((_x select 1) + _fp + 10) max _minSp)}) >= 0) exitWith {[]};
	if !((_p nearEntities [["LandVehicle", "Air", "Ship", "StaticWeapon"], _fp]) isEqualTo []) exitWith {[]};
	if (_needOpen && {[_p, _fp] call MCC_fnc_structuresNear}) exitWith {[]};
	[_devFar, _devNear]
};
private _fnOk = {
	params ["_p"];
	(_zone == "" || {_p inArea _zone}) && {!(surfaceIsWater _p)} && {!isOnRoad _p} && {(count (_p nearRoads (_fp max 15))) == 0}
};
private _best = [];
private _rule = "";
private _how = "";
{
	private _needOpen = _x;
	for "_d" from 0 to _range step _ringStep do {
		private _n = if (_d == 0) then {1} else {(ceil ((2 * pi * _d) / _arcStep)) max 8};
		private _step = 360 / _n;
		for "_i" from 0 to (_n - 1) do {
			private _p = if (_d == 0) then {_c} else {_c getPos [_d, _i * _step]};
			if ([_p] call _fnOk) then {
				private _s = [_p, _needOpen] call _fnSpot;
				if (_s isNotEqualTo []) then {
					_s params ["_devFar", "_devNear"];
					private _good = if (_large) then {(_devFar max _devNear) <= 1.5} else {(_devFar <= (0.268 * _fp)) && {_devNear <= (0.268 * _fp * 0.5)}};
					if (_good) exitWith {
						_best = [_p select 0, _p select 1, 0];
						_rule = "nearest acceptable spot";
						_how = format ["%1 m from its point, rise %2 m across %3 m (%4)", round _d, (round ((_devFar max _devNear) * 10)) / 10, round _fp, ["small props / vehicles: up to about 15 deg", "large objects: up to 1.5 m"] select _large];
					};
				};
			};
			if (count _best > 0) exitWith {};
		};
		if (count _best > 0) exitWith {};
	};
	if (count _best > 0) exitWith {};
} forEach [true, false];
if (count _best == 0) then {
	{
		_x params ["_grad", "_rad", "_needFlat", "_needOpen"];
		private _bestScore = 1e9;
		for "_d" from 0 to _range step _ringStep do {
			private _n = if (_d == 0) then {1} else {(ceil ((2 * pi * _d) / _arcStep)) max 8};
			private _step = 360 / _n;
			for "_i" from 0 to (_n - 1) do {
				private _p = if (_d == 0) then {_c} else {_c getPos [_d, _i * _step]};
				if (([_p] call _fnOk) && {!_needFlat || {!((_p isFlatEmpty [-1, -1, _grad, _rad, 0, false]) isEqualTo [])}}) then {
					private _s = [_p, _needOpen] call _fnSpot;
					if (_s isNotEqualTo []) then {
						private _score = ((_s select 0) max (_s select 1)) + (_d * 0.002);
						if (_score < _bestScore) then {_bestScore = _score; _best = [_p select 0, _p select 1, 0]; _how = format ["%1 m from its point, rise %2 m across %3 m", round _d, (round (((_s select 0) max (_s select 1)) * 10)) / 10, round _fp]};
					};
				};
			};
		};
		if (count _best > 0) exitWith {_rule = "flattest spot (no acceptable spot)"};
	} forEach [[0.12, _fp, true, true], [0.2, _fp, true, true], [1, _fp, false, true], [0.12, _fp, true, false], [0.2, _fp, true, false], [1, _fp, false, false]];
};
if (count _best == 0) then {
	["INFO", "fn_findFlatSpot", "objective at grid %1: no spot found - left at its original point (nearest other objective %2 m)", [mapGridPosition _c, [_c] call _fnNearObj]] call MCC_fnc_log;
} else {
	["INFO", "fn_findFlatSpot", "objective at grid %1: %2 - %3, nearest other objective %4 m", [mapGridPosition _best, _rule, _how, [_best] call _fnNearObj]] call MCC_fnc_log;
};
_best
