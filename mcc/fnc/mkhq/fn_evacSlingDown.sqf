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
	if (surfaceIsWater _p || {((surfaceNormal _p) select 2) < 0.95} || {(_p distance2D _tp) < 20}) exitWith {false};
	if ([_p] call _fnRunway) exitWith {false};
	if (_strict && {isOnRoad _p}) exitWith {false};
	if ((nearestTerrainObjects [_p, ["BUILDING", "HOUSE", "WALL", "FENCE", "TREE", "SMALL TREE", "ROCK", "ROCKS", "CHURCH", "CHAPEL", "FUELSTATION", "HOSPITAL", "RUIN", "TOWER", "TRANSMITTER", "POWER LINES", "BUNKER", "FORTRESS", "WATERTOWER", "LIGHTHOUSE", "VIEW-TOWER"], 6, false, true]) isNotEqualTo []) exitWith {false};
	(((nearestObjects [_p, ["House", "Building", "Wall", "Strategic", "NonStrategic", "ReammoBox_F", "Thing"], 6]) + (_p nearEntities [["LandVehicle", "Air", "Ship", "StaticWeapon"], 7])) - [_load, _heli]) isEqualTo []
};
private _spot = [];
{
	private _strict = _x;
	for "_r" from 0 to 150 step 6 do {
		if (_spot isNotEqualTo []) exitWith {};
		private _n = if (_r == 0) then {1} else {(round ((2 * pi * _r) / 6)) max 6};
		for "_i" from 0 to (_n - 1) do {
			if (_spot isNotEqualTo []) exitWith {};
			private _p = if (_r == 0) then {_tp} else {_tp getPos [_r, (360 / _n) * _i]};
			_p = [_p select 0, _p select 1, 0];
			if ([_p, _strict] call _fnOk) then {_spot = _p};
		};
	};
	if (_spot isNotEqualTo []) exitWith {};
} forEach [true, false];
private _found = _spot isNotEqualTo [];
if (!_found) then {_spot = _tp getPos [40, random 360]; _spot = [_spot select 0, _spot select 1, 0]};

private _name = getText (configOf _load >> "displayName");
if (_name == "") then {_name = typeOf _load};
private _in = (crew _heli) select {isPlayer _x};
if (_in isNotEqualTo []) then {[_heli, format ["Setting the %1 down before we land", _name]] remoteExec ["vehicleChat", _in]};
private _grp = group (driver _heli);
for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
_heli flyInHeight (_height max 40);
private _wp = _grp addWaypoint [_spot, 0];
_wp setWaypointType "UNHOOK";
_wp setWaypointSpeed "FULL";
_wp setWaypointBehaviour "CARELESS";
_wp setWaypointCombatMode "BLUE";
_grp setCurrentWaypoint _wp;
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "MCC_fnc_evacMove", "order %1: a landing ordered while carrying %2 - it is set down first at %3, %4 m from the landing point (%5)", [
		_orderId, typeOf _load, mapGridPosition _spot, round (_spot distance2D _tp), ["no clear spot found - 40 m off", "nearest clear spot"] select _found
	]] call MCC_fnc_log;
};

private _tSlow = -1;
private _tOut = time + 900;
private _net = false;
private _tLog = time;
private _stuck = false;
private _stuckT = [30, 10] select ((getMass _load) > (0.7 * ((getNumber (configOf _heli >> "slingLoadMaxCargoMass")) max 1)));
private _lastWp = -1;
private _dBest = 0;
private _tProg = time;
waitUntil {
	sleep 0.5;
	if (time >= _tLog) then {
		_tLog = time + 5;
		if (missionNamespace getVariable ["MCC_debug", false]) then {
			["INFO", "MCC_fnc_evacMove", "order %1: set down first - %2 m from the spot, %3 m above ground, %4 km/h, load %5 m above ground | waypoint %6 of %7 (%8), %9 m from it | slow near the spot for %10 s | slung %11, ropes %12, pilot's order %13", [
				_orderId, round (_heli distance2D _spot), round ((getPosATL _heli) select 2), round (speed _heli), ((getPos _load) select 2) toFixed 1,
				currentWaypoint _grp, count (waypoints _grp), waypointType [_grp, currentWaypoint _grp], round (_heli distance2D (waypointPosition [_grp, currentWaypoint _grp])),
				if (_tSlow < 0) then {"-"} else {round (time - _tSlow)}, getSlingLoad _heli, count (ropes _heli), currentCommand (driver _heli)
			]] call MCC_fnc_log;
		};
	};
	if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {time > _tOut}) exitWith {true};
	private _wpi = currentWaypoint _grp;
	private _dW = _heli distance2D (waypointPosition [_grp, _wpi]);
	if (_wpi != _lastWp) then {_lastWp = _wpi; _dBest = _dW; _tProg = time};
	if (_dW < (_dBest - 10)) then {_dBest = _dW; _tProg = time};
	if ((time - _tProg) > _stuckT && {_dW > 60}) exitWith {_stuck = true; true};
	if ((_heli distance2D _spot) < 50 && {(speed _heli) < 10}) then {
		if (_tSlow < 0) then {_tSlow = time};
		if ((time - _tSlow) > 25) then {
			_heli flyInHeight 12;
			private _t2 = time + 15;
			waitUntil {sleep 0.5; isNull (getSlingLoad _heli) || {!alive _heli} || {((getPos _load) select 2) < 1.5} || {time > _t2}};
			if (!isNull (getSlingLoad _heli)) then {
				private _mkRel = _heli setSlingLoad objNull;
				_net = true;
				if (missionNamespace getVariable ["MCC_debug", false]) then {
					["INFO", "MCC_fnc_evacMove", "order %1: set down first - safety net: released for the pilot, the game answered %2 | slung afterwards %3 | helicopter %4 m above ground, load %5 m above ground", [_orderId, _mkRel, getSlingLoad _heli, round ((getPosATL _heli) select 2), ((getPos _load) select 2) toFixed 1]] call MCC_fnc_log;
				};
			};
		};
	} else {
		_tSlow = -1;
	};
	false
};
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "MCC_fnc_evacMove", "order %1: set down first - wait ended: still this order %2, helicopter alive %3, pilot alive %4, slung %5, timed out %6", [_orderId, call _current, alive _heli, alive (driver _heli), getSlingLoad _heli, time > _tOut]] call MCC_fnc_log;
};
private _here = false;
if (_stuck && {call _current} && {alive _heli} && {alive (driver _heli)} && {!isNull (getSlingLoad _heli)}) then {_here = [_heli, _current, _orderId, "set down first"] call MCCMK_fnc_evacSlingHere};
if !(call _current) exitWith {};
if (!alive _heli || {!alive (driver _heli)}) exitWith {};
if (_stuck && {!_here}) exitWith {};
if (!_stuck && {!isNull (getSlingLoad _heli)}) then {_heli setSlingLoad objNull; _net = true; sleep 2};
for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
_heli flyInHeight _height;
if (!_here) then {[_load, _heli, _load getVariable ["MCCMK_slingSmoke", false], false, _orderId, _spot, ["by the pilot", "by the safety net"] select _net] spawn MCCMK_fnc_evacSlingDone};
