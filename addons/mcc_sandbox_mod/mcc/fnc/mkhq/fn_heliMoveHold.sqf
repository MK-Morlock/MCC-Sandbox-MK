params [["_h", objNull], ["_spot", [0, 0, 0]], ["_hover", 20], ["_cond", {true}], ["_doors", false]];
if (isNull _h || {!alive _h} || {isNull (driver _h)}) exitWith {false};
_spot = [_spot select 0, _spot select 1, 0];
_hover = _hover max 5;
private _band = [_hover, 0, 15, 2, 16, 4];
_h setVariable ["MCCMK_glideId", -1];
private _id = (_h getVariable ["MCCMK_ropePosId", 0]) + 1;
_h setVariable ["MCCMK_ropePosId", _id, true];
[_h] remoteExec ["MCCMK_fnc_heliRopeHold", _h];
[_h] remoteExec ["MCCMK_fnc_heliHold", _h];
_h land "NONE";
_h flyInHeight _hover;
private _drv = driver _h;
private _g = group _drv;
for "_w" from ((count (waypoints _g)) - 1) to 0 step -1 do {deleteWaypoint [_g, _w]};
private _from = getPos _h;
private _wpPos = _spot;
if ((_from distance2D _spot) > 5) then {
	private _pp = _spot getPos [90, _from getDir _spot];
	_wpPos = [_pp select 0, _pp select 1, 0];
};
private _wp = _g addWaypoint [_wpPos, 0];
_wp setWaypointType "MOVE";
_wp setWaypointSpeed "FULL";
_wp setWaypointBehaviour "CARELESS";
_wp setWaypointCombatMode "BLUE";
_wp setWaypointCompletionRadius 100;
_g setCurrentWaypoint _wp;
private _t0 = time;
private _stillSince = -1;
private _hasFlown = false;
private _early = false;
waitUntil {
	sleep 0.25;
	private _v = vectorMagnitude (velocity _h);
	private _air = ((getPos _h) select 2) > 5;
	if (_v > 5) then {_hasFlown = true};
	if (_air && {_hasFlown || {(time - _t0) > 20}} && {(_h distance2D _spot) < 300} && {_v < 2}) then {
		if (_stillSince < 0) then {_stillSince = time};
	} else {
		_stillSince = -1;
	};
	private _pg = group (driver _h);
	!alive _h || {isNull (driver _h)} || {!(call _cond)}
	|| {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}
	|| {_air && {(currentWaypoint _pg) >= (count (waypoints _pg))} && {_v < 6}}
	|| {_stillSince > 0 && {(time - _stillSince) > 2}}
	|| {_air && {_hasFlown} && {(_h distance2D _spot) < 150} && {(_v * 3.6) < 60} && {_early = true; true}}
};
if (!alive _h || {isNull (driver _h)} || {!(call _cond)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}) exitWith {false};
_g = group (driver _h);
for "_w" from ((count (waypoints _g)) - 1) to 0 step -1 do {deleteWaypoint [_g, _w]};
_h doMove _spot;
["INFO", "evac", "Move: %1 - the script takes over the last of the flight to its exact spot, %2 m away, %3 m up, %4 km/h%5", [typeOf _h, round (_h distance2D _spot), round ((getPos _h) select 2), round (speed _h), if (_early) then {" - early takeover (within 150 m, under 60 km/h)"} else {""}]] call MCC_fnc_log;
[_h, _spot, _band, _id] remoteExec ["MCCMK_fnc_heliRopeHold", _h];
private _t1 = time;
private _opened = !_doors;
private _near = -1;
waitUntil {
	sleep 0.1;
	if (!_opened && {(_h distance2D _spot) < 20}) then {_opened = true; [_h, true] call MCCMK_fnc_heliDoorsAll};
	if ((_h distance2D _spot) < 0.75) then {if (_near < 0) then {_near = time}} else {_near = -1};
	!alive _h || {isNull (driver _h)} || {!(call _cond)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id} || {_near >= 0 && {(time - _near) >= 1}}
};
if (!alive _h || {isNull (driver _h)} || {!(call _cond)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}) exitWith {false};
[_h] remoteExec ["MCCMK_fnc_heliRopeHold", _h];
_g = group (driver _h);
for "_w" from ((count (waypoints _g)) - 1) to 0 step -1 do {deleteWaypoint [_g, _w]};
private _hp = getPos _h;
private _hw = _g addWaypoint [[_hp select 0, _hp select 1, 0], 0];
_hw setWaypointType "MOVE";
_hw setWaypointBehaviour "CARELESS";
_hw setWaypointCombatMode "BLUE";
_hw setWaypointCompletionRadius 100;
_g setCurrentWaypoint _hw;
_h flyInHeight _hover;
(_h call BIS_fnc_getPitchBank) params [["_pt", 0], ["_bk", 0]];
["INFO", "evac", "Move: %1 within 0.75 m of its spot for 1 s (%2 m from it, %3 m up, %4 km/h, nose-up %5 deg, bank %6 deg, %7 s after the takeover) - Hold given", [typeOf _h, (round ((_h distance2D _spot) * 100)) / 100, round ((getPos _h) select 2), round (speed _h), round _pt, round _bk, round (time - _t1)]] call MCC_fnc_log;
[_h, _spot, _id] spawn {
	params ["_h", "_spot", "_id"];
	{
		sleep _x;
		if (!alive _h || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}) exitWith {};
		["INFO", "evac", "Move: %1 %2 s after the Hold - %3 m from its spot, %4 m up, %5 km/h", [typeOf _h, [5, 15] select _forEachIndex, (round ((_h distance2D _spot) * 100)) / 100, round ((getPos _h) select 2), round (speed _h)]] call MCC_fnc_log;
	} forEach [5, 10];
};
true
