/*
	(MK) MCCMK_fnc_shipAttack - (server) the campaign's attack on a side's HQ when it is a ship (MCCMK_fnc_baseAttack): from
	the sea or the air, with what the enemy faction has - armed boats, else attack helicopters, else attack planes (found
	from each vehicle's profile, MCCMK_fnc_vehicleProfile - no vehicle is named). In proportion to the side's units, as the
	land attack is: up to 20 units - 2 boats / 1 helicopter / 1 plane; 21 to 40 - 3 / 2 / 1; more - 4 / 2 / 2.
	[side attacked, enemy faction, the ship's position]        -> the plan: [] (nothing suitable) or
	                                                              ["boats" / "helicopters" / "planes", classes, how many, boat spawn points]
	[side attacked, enemy faction, the ship's position, plan]  -> carries it out (run scheduled): boats from open water 1 to
	    1.5 km out, aircraft from 3 km out, sent to search and destroy round the ship. After 15 minutes the survivors make
	    for the nearest map edge: aircraft are deleted there, boats there or on reaching land, with no player within 1 km;
	    10 minutes later whatever is left is deleted as soon as no player is within 1 km (given up after an hour in all).
*/
params [["_side", sideUnknown, [west]], ["_faction", "", [""]], ["_pos", [0, 0, 0], [[]]], ["_plan", [], [[]]]];
if (!isServer || {_faction == ""}) exitWith {[]};
private _enemySide = if ((toLower _faction) == toLower (missionNamespace getVariable ["MCC_campaignEnemyFaction", ""]) && {!isNil "MCC_campaignEnemySide"}) then {MCC_campaignEnemySide} else {([_faction] call MCC_fnc_factionSide) call BIS_fnc_sideType};

if (_plan isEqualTo []) exitWith {
	private _units = _side countSide allUnits;
	private _tier = if (_units > 40) then {2} else {if (_units > 20) then {1} else {0}};
	private _fnList = {
		params ["_sims", "_test"];
		private _out = [];
		{
			{
				private _c = if (_x isEqualType "") then {_x} else {_x param [0, ""]};
				if (_c != "" && {!(_c in _out)}) then {
					private _p = [_c] call MCCMK_fnc_vehicleProfile;
					if (count _p > 19 && {!(_p select 2)} && {_p call _test}) then {_out pushBack _c};
				};
			} forEach ([_faction, _x] call MCC_fnc_makeUnitsArray);
		} forEach _sims;
		_out
	};
	// boats: armed, and open water to start from (deep, and water all the way to the ship)
	private _boats = [["ship", "shipx"], {(_this select 1) == "ship" && {(_this select 4) >= 1}}] call _fnList;
	private _n = [2, 3, 4] select _tier;
	private _spots = [];
	if (_boats isNotEqualTo []) then {
		for "_i" from 1 to 60 do {
			if (count _spots >= _n) exitWith {};
			private _sp = _pos getPos [1000 + random 500, random 360];
			if (surfaceIsWater _sp && {(getTerrainHeightASL _sp) < -5} && {([0.2, 0.4, 0.6, 0.8] findIf {!surfaceIsWater [((_sp select 0) * _x) + ((_pos select 0) * (1 - _x)), ((_sp select 1) * _x) + ((_pos select 1) * (1 - _x))]}) < 0}) then {_spots pushBack _sp};
		};
	};
	if (_spots isNotEqualTo []) exitWith {["boats", _boats, _n, _spots]};
	private _helis = [["helicopter", "helicopterrtd", "helicopterx"], {(_this select 1) == "heli" && {(_this select 19) >= 3 || {(_this select 18) > 0}}}] call _fnList;
	if (_helis isNotEqualTo []) exitWith {["helicopters", _helis, [1, 2, 2] select _tier, []]};
	private _planes = [["airplane", "airplanex"], {(_this select 1) == "plane" && {(_this select 4) >= 1}}] call _fnList;
	if (_planes isNotEqualTo []) exitWith {["planes", _planes, [1, 1, 2] select _tier, []]};
	[]
};

_plan params ["_kind", "_classes", "_n", "_spots"];
private _air = _kind != "boats";
private _vehs = [];
for "_i" from 0 to (_n - 1) do {
	private _cls = selectRandom _classes;
	private _sp = if (_air) then {
		private _a = _pos getPos [3000, random 360];
		[_a select 0, _a select 1, [150, 400] select (_kind == "planes")]
	} else {_spots select (_i mod (count _spots))};
	private _sv = [_sp, _sp getDir _pos, _cls, _enemySide, true, true, _faction] call MCC_fnc_spawnVehicle;
	private _veh = _sv param [0, objNull];
	private _grp = _sv param [2, grpNull];
	if (!isNull _veh && {!isNull _grp}) then {
		_vehs pushBack _veh;
		_grp setBehaviour "COMBAT";
		_grp setCombatMode "RED";
		_grp setSpeedMode "FULL";
		if (_air) then {_veh flyInHeight ([80, 300] select (_kind == "planes"))};
		{
			private _wp = _grp addWaypoint [_pos, 150];
			_wp setWaypointType _x;
		} forEach ["SAD", "SAD", "CYCLE"];
		{_grp reveal [_x, 2]} forEach ((_pos nearEntities [["CAManBase", "AllVehicles"], 400]) select {(side _x) isEqualTo _side});
	};
	sleep 1;
};
if (_vehs isEqualTo []) exitWith {};

private _fnLive = {_vehs = _vehs select {!isNull _x && {alive _x} && {((crew _x) findIf {alive _x}) >= 0}}};
private _end = time + 900;
waitUntil {sleep 10; call _fnLive; time > _end || {_vehs isEqualTo []}};
if (_vehs isEqualTo []) exitWith {};

// off to the nearest map edge
private _ws = worldSize;
{
	private _p = getPosATL _x;
	private _edges = [[_p select 0, -500, 0], [_p select 0, _ws + 500, 0], [-500, _p select 1, 0], [_ws + 500, _p select 1, 0]];
	private _d = _edges apply {_p distance2D _x};
	private _to = _edges select (_d find (selectMin _d));
	_x setVariable ["MCCMK_leaveTo", _to];
	private _g = group ((crew _x) select 0);
	while {count (waypoints _g) > 0} do {deleteWaypoint ((waypoints _g) select 0)};
	_g setCombatMode "BLUE";
	_g setBehaviour "CARELESS";
	_g setSpeedMode "FULL";
	(_g addWaypoint [_to, 0]) setWaypointType "MOVE";
} forEach _vehs;
private _fnGone = {
	params ["_v"];
	private _g = group ((crew _v) param [0, objNull]);
	{deleteVehicle _x} forEach (crew _v);
	deleteVehicle _v;
	if (!isNull _g) then {deleteGroup _g};
};
private _grace = time + 600;
private _giveUp = time + 2700;
while {call _fnLive; _vehs isNotEqualTo [] && {time < _giveUp}} do {
	{
		private _v = _x;
		private _p = getPosATL _v;
		private _out = (_p select 0) < 0 || {(_p select 0) > _ws} || {(_p select 1) < 0} || {(_p select 1) > _ws} || {(_p distance2D (_v getVariable ["MCCMK_leaveTo", _p])) < 600};
		private _alone = (allPlayers findIf {(_x distance2D _v) < 1000}) < 0;
		private _beached = !_air && {!surfaceIsWater (_v getPos [40, getDir _v])};
		if ((_out && {_air || {_alone}}) || {_beached && {_alone}} || {time > _grace && {_alone}}) then {[_v] call _fnGone};
	} forEach +_vehs;
	sleep 10;
};
