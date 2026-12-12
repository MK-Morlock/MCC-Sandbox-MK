params ["_heli", "_tp", "_current", "_orderId", ["_height", 100]];
private _load = getSlingLoad _heli;
if (isNull _load) exitWith {};
_tp = [_tp select 0, _tp select 1, 0];

if (isNil "MCCMK_runwaySegs") then {
	MCCMK_runwaySegs = [];
	private _w = configFile >> "CfgWorlds" >> worldName;
	private _airports = [_w];
	{_airports pushBack _x} forEach ("true" configClasses (_w >> "SecondaryAirports"));
	{
		private _ip = getArray (_x >> "ilsPosition");
		private _id = getArray (_x >> "ilsDirection");
		if (count _ip >= 2 && {count _id >= 3}) then {
			private _d = [_id select 0, _id select 2];
			private _l = sqrt (((_d select 0) ^ 2) + ((_d select 1) ^ 2));
			if (_l > 0) then {
				_d = [(_d select 0) / _l, (_d select 1) / _l];
				MCCMK_runwaySegs pushBack [[(_ip select 0) - ((_d select 0) * 3000), (_ip select 1) - ((_d select 1) * 3000)], [(_ip select 0) + ((_d select 0) * 3000), (_ip select 1) + ((_d select 1) * 3000)], 50];
			};
		};
		{
			private _t = getArray _x;
			for "_i" from 0 to ((count _t) - 4) step 2 do {
				MCCMK_runwaySegs pushBack [[_t select _i, _t select (_i + 1)], [_t select (_i + 2), _t select (_i + 3)], 20];
			};
		} forEach [_x >> "ilsTaxiIn", _x >> "ilsTaxiOff"];
	} forEach _airports;
};
private _fnRunway = {
	params ["_p"];
	(MCCMK_runwaySegs findIf {
		_x params ["_a", "_b", "_hw"];
		private _ab = [(_b select 0) - (_a select 0), (_b select 1) - (_a select 1)];
		private _l2 = ((_ab select 0) ^ 2) + ((_ab select 1) ^ 2);
		private _t = if (_l2 == 0) then {0} else {(((((_p select 0) - (_a select 0)) * (_ab select 0)) + (((_p select 1) - (_a select 1)) * (_ab select 1))) / _l2) max 0 min 1};
		([(_a select 0) + (_t * (_ab select 0)), (_a select 1) + (_t * (_ab select 1)), 0] distance2D [_p select 0, _p select 1, 0]) < _hw
	}) >= 0
};
private _fnOk = {
	params ["_p", "_strict"];
	if (surfaceIsWater _p || {((surfaceNormal _p) select 2) < 0.95} || {(_p distance2D _tp) < _clr}) exitWith {false};
	if ([_p] call _fnRunway) exitWith {false};
	if (_strict && {isOnRoad _p}) exitWith {false};
	private _objs = ((nearestTerrainObjects [_p, ["BUILDING", "HOUSE", "WALL", "FENCE", "TREE", "SMALL TREE", "ROCK", "ROCKS", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL", "RUIN", "TOWER", "TRANSMITTER", "POWER LINES", "BUNKER", "FORTRESS", "WATERTOWER", "LIGHTHOUSE", "VIEW-TOWER"], 40, false, true]) + (nearestObjects [_p, ["House", "Building", "Wall", "Strategic", "NonStrategic", "ReammoBox_F", "Thing"], 40]) + (_p nearEntities [["LandVehicle", "Air", "Ship", "StaticWeapon"], 40])) - [_load, _heli];
	(_objs findIf {
		(boundingBoxReal _x) params ["_b1", "_b2"];
		private _r = 0.5 * sqrt ((((_b2 select 0) - (_b1 select 0)) ^ 2) + (((_b2 select 1) - (_b1 select 1)) ^ 2));
		(_p distance2D _x) < ((_r + _lr + 2) max 6)
	}) < 0
};
(boundingBoxReal _load) params ["_lb1", "_lb2"];
private _lr = 0.5 * sqrt ((((_lb2 select 0) - (_lb1 select 0)) ^ 2) + (((_lb2 select 1) - (_lb1 select 1)) ^ 2));
(boundingBoxReal _heli) params ["_vb1", "_vb2"];
private _clr = ((0.5 * sqrt ((((_vb2 select 0) - (_vb1 select 0)) ^ 2) + (((_vb2 select 1) - (_vb1 select 1)) ^ 2))) + _lr + 5) max 20;
private _rtbP = _heli getVariable ["MCC_evacStartPos", []];
private _rtb = (_rtbP isEqualType []) && {count _rtbP >= 2} && {(_tp distance2D _rtbP) < 1 || {(_tp distance2D (([_heli, _rtbP] call MCCMK_fnc_evacLandPos) select 0)) < 1}};
private _from = _load getVariable ["MCCMK_slingFrom", []];
private _centre = _tp;
if (_rtb && {_from isEqualType []} && {count _from >= 2} && {(_from distance2D _tp) < 50}) then {_centre = [_from select 0, _from select 1, 0]};
private _max = [150, 200] select _rtb;
private _spot = [];
{
	_x params ["_strict", "_mx"];
	for "_r" from 0 to _mx step 6 do {
		if (_spot isNotEqualTo []) exitWith {};
		private _n = if (_r == 0) then {1} else {(round ((2 * pi * _r) / 6)) max 6};
		for "_i" from 0 to (_n - 1) do {
			if (_spot isNotEqualTo []) exitWith {};
			private _p = if (_r == 0) then {_centre} else {_centre getPos [_r, (360 / _n) * _i]};
			_p = [_p select 0, _p select 1, 0];
			if ([_p, _strict] call _fnOk) then {_spot = _p};
		};
	};
	if (_spot isNotEqualTo []) exitWith {};
} forEach [[true, _max], [false, _max], [true, 400], [false, 400]];

private _name = getText (configOf _load >> "displayName");
if (_name == "") then {_name = typeOf _load};
_name = (_name splitString "()") joinString "";
private _in = (crew _heli) select {isPlayer _x};
private _grp = group (driver _heli);
if (_spot isEqualTo []) exitWith {
	if (_in isNotEqualTo []) then {[_heli, format ["No clear spot to set the %1 down - holding with it.", _name]] remoteExec ["vehicleChat", _in]};
	["INFO", "evac", "sling load: no clear spot within 400 m to set %1 down before landing - holding with it", [typeOf _load]] call MCC_fnc_log;
	for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
	false
};
if (_in isNotEqualTo []) then {[_heli, format ["Setting the %1 down before we land", _name]] remoteExec ["vehicleChat", _in]};
_heli setVariable ["MCCMK_glideId", -1];
_heli setVariable ["MCCMK_ropePosId", (_heli getVariable ["MCCMK_ropePosId", 0]) + 1, true];
[_heli] remoteExec ["MCCMK_fnc_heliRopeHold", _heli];
[_heli] remoteExec ["MCCMK_fnc_heliHold", _heli];
_heli land "NONE";
private _low = (_heli distance2D _spot) < 600;
if (_low) then {_heli flyInHeight 40};
for "_i" from (count (waypoints _grp)) - 1 to 0 step -1 do {deleteWaypoint [_grp, _i]};
private _fromP = getPosATL _heli;
private _past = if ((_fromP distance2D _spot) > 5) then {_spot getPos [90, _fromP getDir _spot]} else {_spot};
private _wp = _grp addWaypoint [[_past select 0, _past select 1, 0], 0];
_wp setWaypointType "MOVE";
_wp setWaypointStatements ["isNull (getSlingLoad (vehicle this))", ""];
_wp setWaypointSpeed "FULL";
_wp setWaypointBehaviour "CARELESS";
_wp setWaypointCombatMode "BLUE";
_grp setCurrentWaypoint _wp;
private _tSlow = -1;
private _tMax = time + 1500;
waitUntil {
	sleep 0.5;
	if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {time > _tMax}) exitWith {true};
	if (!_low && {(_heli distance2D _spot) < 600}) then {_low = true; _heli flyInHeight 40};
	if ((_heli distance2D _spot) < 150 && {(abs (speed _heli)) < 10}) then {
		if (_tSlow < 0) then {_tSlow = time};
		if ((time - _tSlow) > 2) then {
			["INFO", "evac", "sling load: %1 stopped %2 m from the set-down spot, %3 m up - coming down to set %4 down before landing", [typeOf _heli, round (_heli distance2D _spot), round ((getPos _heli) select 2), typeOf _load]] call MCC_fnc_log;
			[_heli, _orderId, _spot] call MCCMK_fnc_slingLower;
			private _t3 = time + 95;
			waitUntil {sleep 0.5; !(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {time > _t3}};
			_tSlow = -1;
		};
	} else {_tSlow = -1};
	false
};
private _down = alive _heli && {isNull (getSlingLoad _heli)};
if !(call _current) exitWith {false};
if (!alive _heli || {!alive (driver _heli)}) exitWith {false};
if (!_down) exitWith {
	if (_in isNotEqualTo []) then {[_heli, format ["Could not set the %1 down - holding with it.", _name]] remoteExec ["vehicleChat", _in]};
	["INFO", "evac", "sling load: %1 not set down before landing - holding with it", [typeOf _load]] call MCC_fnc_log;
	false
};
for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
[_load, _heli, _load getVariable ["MCCMK_slingSmoke", false], false, _orderId, _spot, "by the script"] spawn MCCMK_fnc_evacSlingDone;
true
