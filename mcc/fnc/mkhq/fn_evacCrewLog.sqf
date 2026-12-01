params [["_heli", objNull, [objNull]], ["_orderId", 0], ["_when", "", [""]]];

if (isNull _heli || {!(missionNamespace getVariable ["MCC_debug", false])}) exitWith {};

private _fnc_who = {
	params ["_u"];
	if (isNull _u) exitWith {"nobody"};
	private _r = "not aboard";
	{if ((_x select 0) isEqualTo _u) exitWith {_r = format ["%1 %2", _x select 1, _x select 3]}} forEach (fullCrew _heli);
	format ["%1 (%2)", name _u, _r]
};

private _pilot = driver _heli;
private _mags = magazinesAllTurrets _heli;

["INFO", "evac crew", "order %1, %2: %3 | %4 m above ground, touching the ground %5, %6 km/h, engine on %7 | commanded by %8 | 'gunner' seat %9 | 'commander' seat %10 | pilot %11 | helicopter's order %12 | pilot's order %13 | pilot local here %14", [
	_orderId, _when, typeOf _heli, ((getPosATL _heli) select 2) toFixed 1, isTouchingGround _heli, round (speed _heli), isEngineOn _heli,
	[effectiveCommander _heli] call _fnc_who, [gunner _heli] call _fnc_who, [commander _heli] call _fnc_who, [_pilot] call _fnc_who,
	currentCommand _heli, if (isNull _pilot) then {"-"} else {currentCommand _pilot}, local _pilot
]] call MCC_fnc_log;

{
	_x params ["_u", "_role", "", "_path"];
	if (_role != "cargo" && {!isPlayer _u} && {alive _u}) then {
		private _g = group _u;
		private _ammo = 0;
		private _guns = [];
		if (_role == "driver") then {
			_guns = _heli weaponsTurret [-1];
			{if ((_x select 1) isEqualTo [-1]) then {_ammo = _ammo + (_x select 2)}} forEach _mags;
		} else {
			_guns = _heli weaponsTurret _path;
			{if ((_x select 1) isEqualTo _path) then {_ammo = _ammo + (_x select 2)}} forEach _mags;
		};
		private _known = _u targets [true, 1000];
		private _near = _u findNearestEnemy _u;
		private _wp = currentWaypoint _g;
		private _wps = count (waypoints _g);
		private _ai = ["TARGET", "AUTOTARGET", "AUTOCOMBAT", "MOVE", "FSM", "WEAPONAIM"] select {!(_u checkAIFeature _x)};

		["INFO", "evac crew", "order %1, %2: %3 %4 %5 | group %6 (%7 in it, leader %8) | side %9, captive %10 | behaviour %11, group combat mode %12, own combat mode %13 | waypoint %14 of %15: combat mode %16, behaviour %17 | guns %18, rounds %19 | enemies known %20, nearest %21 | target given %22, attacking %23 | switched off %24 | local here %25", [
			_orderId, _when, _role, _path, name _u,
			groupId _g, count (units _g), name (leader _g),
			side _g, captive _u,
			behaviour _u, combatMode _g, unitCombatMode _u,
			_wp, _wps, if (_wp < _wps) then {waypointCombatMode [_g, _wp]} else {"-"}, if (_wp < _wps) then {waypointBehaviour [_g, _wp]} else {"-"},
			_guns, _ammo,
			count _known, if (isNull _near) then {"none"} else {format ["%1 at %2 m, knows %3", typeOf _near, round (_u distance _near), (_u knowsAbout _near) toFixed 1]},
			if (isNull (assignedTarget _u)) then {"none"} else {typeOf (assignedTarget _u)},
			if (isNull (getAttackTarget _u)) then {"none"} else {typeOf (getAttackTarget _u)},
			_ai, local _u
		]] call MCC_fnc_log;
	};
} forEach (fullCrew _heli);
