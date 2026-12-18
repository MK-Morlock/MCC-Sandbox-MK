params [["_h", objNull], ["_spot", [0, 0, 0]], ["_hover", 25], ["_cond", {true}], ["_doors", false]];
if (isNull _h || {!alive _h} || {isNull (driver _h)}) exitWith {false};
_spot = [_spot select 0, _spot select 1, 0];
_hover = _hover max 1;
private _band = [_hover, 0, 15, 1, 12, 4];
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
	|| {_air && {_hasFlown} && {(_h distance2D _spot) < 150} && {(_v * 3.6) < 60}}
};
if (!alive _h || {isNull (driver _h)} || {!(call _cond)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}) exitWith {false};
_g = group (driver _h);
for "_w" from ((count (waypoints _g)) - 1) to 0 step -1 do {deleteWaypoint [_g, _w]};
private _tw = _g addWaypoint [[_spot select 0, _spot select 1, 0], 0];
_tw setWaypointType "MOVE";
_tw setWaypointBehaviour "CARELESS";
_tw setWaypointCombatMode "BLUE";
_tw setWaypointCompletionRadius 100;
_g setCurrentWaypoint _tw;
_h setVariable ["MCCMK_ropeMH", _id, true];
_h setVariable ["MCCMK_mhSpot", _spot];
[_h, _spot, _band, _id] remoteExec ["MCCMK_fnc_heliRopeHold", _h];
private _opened = !_doors;
private _near = -1;
waitUntil {
	sleep 0.1;
	if (!_opened && {(_h distance2D _spot) < 20}) then {_opened = true; [_h, true] call MCCMK_fnc_heliRopeDoors};
	if ((_h distance2D _spot) < 0.75) then {if (_near < 0) then {_near = time}} else {_near = -1};
	!alive _h || {isNull (driver _h)} || {!(call _cond)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id} || {_near >= 0 && {(time - _near) >= 1}}
};
if (!alive _h || {isNull (driver _h)} || {!(call _cond)} || {(_h getVariable ["MCCMK_ropePosId", 0]) != _id}) exitWith {false};
_h setVariable ["MCCMK_ropeLevel", _id, true];
_g = group (driver _h);
for "_w" from ((count (waypoints _g)) - 1) to 0 step -1 do {deleteWaypoint [_g, _w]};
private _hw = _g addWaypoint [[_spot select 0, _spot select 1, 0], 0];
_hw setWaypointType "MOVE";
_hw setWaypointBehaviour "CARELESS";
_hw setWaypointCombatMode "BLUE";
_hw setWaypointCompletionRadius 100;
_g setCurrentWaypoint _hw;
(_h getVariable ["MCCMK_ropeAimLive", [-1, 0]]) params ["_la", "_lv"];
if (_la == _id) then {_hover = _lv};
_h setVariable ["MCCMK_ropeUpT", 0];
true
