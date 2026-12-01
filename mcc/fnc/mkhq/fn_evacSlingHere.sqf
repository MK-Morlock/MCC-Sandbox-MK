params ["_heli", "_current", "_orderId", ["_who", ""]];
private _load = getSlingLoad _heli;
if (isNull _load) exitWith {false};
private _grp = group (driver _heli);
private _max = (getNumber (configOf _heli >> "slingLoadMaxCargoMass")) max 1;
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "MCC_fnc_evacMove", "order %1: %2 - no closer to its waypoint (%3 m from it, %4 km/h, %5 m above ground) - the load is set down here | %6 weighs %7 of the helicopter's %8 (%9 percent)", [
		_orderId, _who, round (_heli distance2D (waypointPosition [_grp, currentWaypoint _grp])), round (speed _heli), round ((getPosATL _heli) select 2),
		typeOf _load, round (getMass _load), _max, round (100 * (getMass _load) / _max)
	]] call MCC_fnc_log;
};
private _in = (crew _heli) select {isPlayer _x};
if (_in isNotEqualTo []) then {[_heli, "Too heavy to carry - load set down here"] remoteExec ["vehicleChat", _in]};
for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
private _p = getPosATL _heli;
private _wp = _grp addWaypoint [[_p select 0, _p select 1, 0], 0];
_wp setWaypointType "UNHOOK";
_wp setWaypointSpeed "LIMITED";
_wp setWaypointBehaviour "CARELESS";
_wp setWaypointCombatMode "BLUE";
_grp setCurrentWaypoint _wp;
private _t = time + 25;
waitUntil {sleep 0.5; isNull (getSlingLoad _heli) || {!alive _heli} || {!alive (driver _heli)} || {!(call _current)} || {time > _t}};
private _how = "by the pilot";
if ((call _current) && {alive _heli} && {!isNull (getSlingLoad _heli)}) then {
	_heli flyInHeight 12;
	private _t2 = time + 20;
	waitUntil {sleep 0.5; isNull (getSlingLoad _heli) || {!alive _heli} || {!(call _current)} || {((getPos _load) select 2) < 2} || {time > _t2}};
	if ((call _current) && {!isNull (getSlingLoad _heli)} && {((getPos _load) select 2) < 3}) then {
		_heli setSlingLoad objNull;
		_how = "by the safety net";
		sleep 2;
	};
};
private _off = isNull (getSlingLoad _heli);
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "MCC_fnc_evacMove", "order %1: %2 - set down here ended: load off %3 (%4), still this order %5 | helicopter %6 m above ground, load %7 m above ground", [
		_orderId, _who, _off, _how, call _current, round ((getPosATL _heli) select 2), ((getPos _load) select 2) toFixed 1
	]] call MCC_fnc_log;
};
if (!_off && {call _current} && {_in isNotEqualTo []}) then {[_heli, "Could not set the load down - use Sling Load Drop"] remoteExec ["vehicleChat", _in]};
if (_off) then {[_load, _heli, _load getVariable ["MCCMK_slingSmoke", false], false, _orderId, [], _how] spawn MCCMK_fnc_evacSlingDone};
_off
