params ["_heli", "_current", "_orderId", ["_height", 50]];
private _load = getSlingLoad _heli;
if (isNull _load) exitWith {};
private _grp = group (driver _heli);
private _stuckT = [30, 10] select ((getMass _load) > (0.7 * ((getNumber (configOf _heli >> "slingLoadMaxCargoMass")) max 1)));
private _stuck = false;
private _lastWp = -1;
private _dBest = 0;
private _tProg = time;
waitUntil {
	sleep 1;
	if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)}) exitWith {true};
	private _wpi = currentWaypoint _grp;
	if (_wpi >= (count (waypoints _grp))) exitWith {true};
	private _dW = _heli distance2D (waypointPosition [_grp, _wpi]);
	if (_wpi != _lastWp) then {_lastWp = _wpi; _dBest = _dW; _tProg = time};
	if (_dW < (_dBest - 10)) then {_dBest = _dW; _tProg = time};
	if ((time - _tProg) > _stuckT && {_dW > 60}) exitWith {_stuck = true; true};
	false
};
if (_stuck && {call _current}) then {
	if ([_heli, _current, _orderId, "move"] call MCCMK_fnc_evacSlingHere) then {_heli flyInHeight _height};
};
