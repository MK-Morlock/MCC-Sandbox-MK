params [["_h", objNull], ["_spot", [0, 0, 0]], ["_fly", 20]];
if (isNull _h || {!alive _h} || {isNull (driver _h)}) exitWith {false};
_spot = [_spot select 0, _spot select 1, 0];
_h setVariable ["MCCMK_glideId", -1];
private _id = (_h getVariable ["MCCMK_ropePosId", 0]) + 1;
_h setVariable ["MCCMK_ropePosId", _id, true];
[_h] remoteExec ["MCCMK_fnc_heliRopeHold", _h];
[_h] remoteExec ["MCCMK_fnc_heliHold", _h];
_h land "NONE";
private _low = (_h distance2D _spot) < 600;
if (_low) then {_h flyInHeight _fly};
private _g = group (driver _h);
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
waitUntil {
	sleep 0.25;
	private _v = vectorMagnitude (velocity _h);
	private _air = ((getPos _h) select 2) > 5;
	if (_v > 5) then {_hasFlown = true};
	if (!_low && {(_h distance2D _spot) < 600}) then {_low = true; _h flyInHeight _fly};
	if (_air && {_hasFlown || {(time - _t0) > 20}} && {(_h distance2D _spot) < 300} && {_v < 2}) then {
		if (_stillSince < 0) then {_stillSince = time};
	} else {
		_stillSince = -1;
	};
	private _pg = group (driver _h);
	!alive _h || {isNull (driver _h)}
	|| {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}
	|| {_air && {(currentWaypoint _pg) >= (count (waypoints _pg))} && {_v < 6}}
	|| {_stillSince > 0 && {(time - _stillSince) > 2}}
	|| {_air && {_hasFlown} && {(_h distance2D _spot) < 150} && {(_v * 3.6) < 60}}
};
if (!alive _h || {isNull (driver _h)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}) exitWith {false};
_g = group (driver _h);
for "_w" from ((count (waypoints _g)) - 1) to 0 step -1 do {deleteWaypoint [_g, _w]};
_h doMove _spot;
["INFO", "evac", "sling load: %1 flight taken over by script - %2 m from the spot, %3 m up, %4 km/h", [typeOf _h, round (_h distance2D _spot), round ((getPos _h) select 2), round (speed _h)]] call MCC_fnc_log;
[_h, _spot, [20, 0, 15, 2, 16, 4], _id] remoteExec ["MCCMK_fnc_heliRopeHold", _h];
true
