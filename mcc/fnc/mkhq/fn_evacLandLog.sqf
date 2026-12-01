params [["_heli", objNull, [objNull]], ["_pos", [], [[]]], ["_orderId", 0]];

if (isNull _heli || {(count _pos) < 2} || {!(missionNamespace getVariable ["MCC_debug", false])}) exitWith {};

private _p = [_pos select 0, _pos select 1, 0];
private _slope = acos (((surfaceNormal _p) select 2) min 1);
private _terr = nearestTerrainObjects [_p, [], 15, true, true];
private _terrTxt = (_terr select [0, 8]) apply {format ["%1 %2 m", ((getModelInfo _x) select 0), round (_x distance2D _p)]};
private _objs = (nearestObjects [_p, ["AllVehicles", "Static", "Thing"], 15]) select {!(_x isKindOf "CAManBase") && {!(_x isEqualTo _heli)} && {typeOf _x != "Land_HelipadEmpty_F"}};
private _objsTxt = (_objs select [0, 8]) apply {format ["%1 %2 m", typeOf _x, round (_x distance2D _p)]};

["INFO", "evac landing", "order %1: landing spot %2 - ground slope %3 deg | terrain objects within 15 m: %4 %5 | mission objects within 15 m: %6 %7", [
	_orderId, mapGridPosition _p, _slope toFixed 1, count _terr, _terrTxt, count _objs, _objsTxt
]] call MCC_fnc_log;

private _t0 = time;
while {alive _heli && {(_heli getVariable ["MCC_evacOrder", 0]) == _orderId} && {(time - _t0) < 240}} do {
	private _h = (getPosATL _heli) select 2;
	if (isTouchingGround _heli || {_h < 1}) exitWith {
		["INFO", "evac landing", "order %1: touched down after %2 s at %3, %4 m from the point", [_orderId, round (time - _t0), mapGridPosition _heli, round (_heli distance2D _p)]] call MCC_fnc_log;
	};
	private _d = driver _heli;
	private _en = if (alive _d) then {_d findNearestEnemy _d} else {objNull};
	["INFO", "evac landing", "order %1: %2 s after the landing order | at %3, %4 m from the point, %5 m above ground, %6 km/h | pilot %7 | nearest enemy the pilot knows: %8", [
		_orderId, round (time - _t0), mapGridPosition _heli, round (_heli distance2D _p), _h toFixed 1, round (speed _heli),
		["dead", "alive"] select (alive _d),
		if (isNull _en) then {"none"} else {format ["%1 at %2 m", typeOf _en, round (_heli distance _en)]}
	]] call MCC_fnc_log;
	sleep 3;
};
