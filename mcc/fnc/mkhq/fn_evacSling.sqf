params ["_heli", "_pos", "_height", "_landing", "_current", "_orderId", ["_sling", [], [[]]], ["_route", [], [[]]]];
_sling params [["_cargo", objNull], ["_smoke", false], ["_who", objNull]];
private _say = {
	params ["_t"];
	private _in = (crew _heli) select {isPlayer _x};
	if (_in isNotEqualTo []) then {[_heli, _t] remoteExec ["vehicleChat", _in]};
	if (!isNull _who && {!(_who in _heli)}) then {[_t] remoteExec ["MCCMK_fnc_hint", _who]};
	["INFO", "MCC_fnc_evacMove", "order %1: sling message '%2' | to %3 player(s) aboard, to the one who ordered it %4 | slung now: %5", [_orderId, _t, count _in, !isNull _who && {!(_who in _heli)}, getSlingLoad _heli]] call MCC_fnc_log;
};
private _grp = group (driver _heli);
for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
private _hFly = _height max 40;
private _via = if ((count _route) > 1) then {_route select [0, (count _route) - 1]} else {[]};
private _fnVia = {
	{
		private _wpV = _grp addWaypoint [_x, 0];
		_wpV setWaypointType "MOVE";
		_wpV setWaypointSpeed "FULL";
		_wpV setWaypointBehaviour "CARELESS";
		_wpV setWaypointCombatMode "BLUE";
		_wpV setWaypointCompletionRadius 100;
	} forEach _via;
};

if (_landing == 14) exitWith {
	if (isNull _cargo || {!alive _cargo}) exitWith {["Sling load: that vehicle can no longer be lifted"] call _say};
	if (!isNull (getSlingLoad _heli)) exitWith {["Sling load: this helicopter already carries a load"] call _say};
	_cargo setVariable ["MCCMK_slingSmoke", _smoke, true];
	private _name = getText (configOf _cargo >> "displayName");
	if (_name == "") then {_name = typeOf _cargo};
	call _fnVia;
	private _wp = _grp addWaypoint [getPosATL _cargo, 0];
	_wp setWaypointType "HOOK";
	_wp waypointAttachVehicle _cargo;
	_wp setWaypointSpeed "FULL";
	_wp setWaypointBehaviour "CARELESS";
	_wp setWaypointCombatMode "BLUE";
	_grp setCurrentWaypoint [_grp, 1];
	if (missionNamespace getVariable ["MCC_debug", false]) then {
		["INFO", "MCC_fnc_evacMove", "order %1: sling load - %2 to lift %3 at %4, %5 m away | the game's lift test %6, mass %7 of %8 | smoke on the drop %9 | by way of %10", [
			_orderId, typeOf _heli, typeOf _cargo, mapGridPosition _cargo, round (_heli distance2D _cargo), _heli canSlingLoad _cargo,
			round (getMass _cargo), getNumber (configOf _heli >> "slingLoadMaxCargoMass"), _smoke, _via apply {mapGridPosition _x}
		]] call MCC_fnc_log;
	};
	[format ["Sling load: on our way to pick up the %1", _name]] call _say;

	private _tNear = -1;
	private _tOut = time + 900;
	private _forced = 0;
	private _why = "";
	waitUntil {
		sleep 1;
		if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {!alive _cargo} || {(getSlingLoad _heli) == _cargo} || {time > _tOut}) exitWith {true};
		_why = if (isNil "ANC_fnc_slingBlock") then {""} else {[_cargo] call ANC_fnc_slingBlock};
		if (_why != "") exitWith {true};
		if ((_heli distance2D _cargo) < 40) then {
			if (_tNear < 0) then {_tNear = time; _heli flyInHeight 15};
			private _dz = ((getPosASL _heli) select 2) - ((getPosASL _cargo) select 2);
			private _boatOnLand = (_cargo isKindOf "Ship") && {!(surfaceIsWater (getPosATL _cargo))};
			private _wait = [120, 20] select _boatOnLand;
			if ((time - _tNear) > _wait && {(_heli distance2D _cargo) < 20} && {_dz < 30} && {(speed _heli) < 15}) then {
				if (_boatOnLand) then {
					private _lift = ((_cargo getVariable ["MCCMK_slingPop", 0]) + 0.3) min 1;
					_cargo setVariable ["MCCMK_slingPop", _lift];
					private _bp = getPosATL _cargo;
					[_cargo, [_bp select 0, _bp select 1, (_bp select 2) + _lift]] remoteExec ["setPosATL", _cargo];
					[_cargo, [0, 0, 1]] remoteExec ["setVectorUp", _cargo];
					[_cargo, [0, 0, 0]] remoteExec ["setVelocity", _cargo];
					sleep 0.2;
				};
				_heli setSlingLoad _cargo;
				_forced = _forced + 1;
				if (missionNamespace getVariable ["MCC_debug", false]) then {
					["INFO", "MCC_fnc_evacMove", "order %1: sling load - not hooked by the pilot after %2 s over the load, hooked for him (try %3): %4 m across, %5 m above, %6 km/h%7", [
						_orderId, _wait, _forced, round (_heli distance2D _cargo), round _dz, round (speed _heli),
						if (_boatOnLand) then {format [", boat on land lifted %1 m clear", _cargo getVariable ["MCCMK_slingPop", 0]]} else {""}
					]] call MCC_fnc_log;
				};
				_tNear = time - (_wait - 10);
			};
		} else {
			if (_tNear >= 0) then {_heli flyInHeight _hFly};
			_tNear = -1;
		};
		false
	};
	_cargo setVariable ["MCCMK_slingPop", nil];
	if !(call _current) exitWith {};
	if (!alive _heli || {!alive (driver _heli)}) exitWith {};
	_heli flyInHeight _hFly;
	if ((getSlingLoad _heli) != _cargo) exitWith {
		if (_why != "") then {
			[format ["Cannot sling load a boat when %1", _why]] call _say;
		} else {
			[format ["Sling load: could not lift the %1", _name]] call _say;
		};
		if (missionNamespace getVariable ["MCC_debug", false]) then {
			["INFO", "MCC_fnc_evacMove", "order %1: sling load - %2 not hooked (%3) | the game's lift test %4, mass %5 of %6, %7 m away, forced tries %8", [
				_orderId, typeOf _cargo, if (_why != "") then {_why} else {if (!alive _cargo) then {"the load is destroyed"} else {"timed out"}},
				_heli canSlingLoad _cargo, round (getMass _cargo), getNumber (configOf _heli >> "slingLoadMaxCargoMass"), round (_heli distance _cargo), _forced
			]] call MCC_fnc_log;
		};
	};
	if (missionNamespace getVariable ["MCC_debug", false]) then {
		["INFO", "MCC_fnc_evacMove", "order %1: sling load - %2 hooked at %3, %4 - holding at %5 m", [
			_orderId, typeOf _cargo, mapGridPosition _heli, ["by the pilot", format ["by the safety net (try %1)", _forced]] select (_forced > 0), _hFly
		]] call MCC_fnc_log;
	};
	[format ["%1 hooked up - holding for orders", _name]] call _say;
};

private _load = getSlingLoad _heli;
if (isNull _load) exitWith {["Sling load drop: nothing is slung under this helicopter"] call _say};
_smoke = _load getVariable ["MCCMK_slingSmoke", false];
private _name = getText (configOf _load >> "displayName");
if (_name == "") then {_name = typeOf _load};
private _drop = [_pos select 0, _pos select 1, 0];
_heli flyInHeight _hFly;
call _fnVia;
private _wp = _grp addWaypoint [_drop, 0];
_wp setWaypointType "UNHOOK";
_wp setWaypointSpeed "FULL";
_wp setWaypointBehaviour "CARELESS";
_wp setWaypointCombatMode "BLUE";
_grp setCurrentWaypoint [_grp, 1];
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "MCC_fnc_evacMove", "order %1: sling load drop - %2 carrying %3 to %4, %5 m away, flying at %6 m | smoke %7 | by way of %8", [
		_orderId, typeOf _heli, typeOf _load, mapGridPosition _drop, round (_heli distance2D _drop), _hFly, _smoke, _via apply {mapGridPosition _x}
	]] call MCC_fnc_log;
};
[format ["Sling load drop: taking the %1 there", _name]] call _say;

private _tSlow = -1;
private _tOut = time + 1500;
private _appr = false;
private _net = false;
private _stuck = false;
private _stuckT = [30, 10] select ((getMass _load) > (0.7 * ((getNumber (configOf _heli >> "slingLoadMaxCargoMass")) max 1)));
private _lastWp = -1;
private _dBest = 0;
private _tProg = time;
waitUntil {
	sleep 1;
	if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {time > _tOut}) exitWith {true};
	private _wpi = currentWaypoint _grp;
	private _dW = _heli distance2D (waypointPosition [_grp, _wpi]);
	if (_wpi != _lastWp) then {_lastWp = _wpi; _dBest = _dW; _tProg = time};
	if (_dW < (_dBest - 10)) then {_dBest = _dW; _tProg = time};
	if ((time - _tProg) > _stuckT && {_dW > 60}) exitWith {_stuck = true; true};
	if (_smoke && {!_appr} && {(_heli distance2D _drop) < 150} && {((crew _heli) findIf {isPlayer _x}) >= 0}) then {
		_appr = true;
		"SmokeShellGreen" createVehicle _drop;
		if (missionNamespace getVariable ["MCC_debug", false]) then {
			["INFO", "MCC_fnc_evacMove", "order %1: sling load drop - a player is aboard: smoke at the drop point %2, helicopter %3 m out at %4 km/h", [
				_orderId, mapGridPosition _drop, round (_heli distance2D _drop), round (speed _heli)
			]] call MCC_fnc_log;
		};
	};
	if ((_heli distance2D _drop) < 60 && {(speed _heli) < 10}) then {
		if (_tSlow < 0) then {_tSlow = time};
		if ((time - _tSlow) > 30) then {_heli setSlingLoad objNull; _net = true; _tSlow = time};
	} else {
		_tSlow = -1;
	};
	false
};
private _here = false;
if (_stuck && {call _current} && {alive _heli} && {alive (driver _heli)} && {!isNull (getSlingLoad _heli)}) then {_here = [_heli, _current, _orderId, "sling load drop"] call MCCMK_fnc_evacSlingHere};
if !(call _current) exitWith {};
if (!alive _heli || {!alive (driver _heli)}) exitWith {};
if (_stuck) exitWith {
	if (_here) then {
		_heli flyInHeight _height;
		[format ["%1 set down short of the drop point - holding for orders", _name]] call _say;
	};
};
if (!isNull (getSlingLoad _heli)) then {_heli setSlingLoad objNull; _net = true; sleep 2};
_heli flyInHeight _height;
[_load, _heli, _smoke, _appr, _orderId, _drop, ["by the pilot", "by the safety net"] select _net] spawn MCCMK_fnc_evacSlingDone;
[format ["%1 delivered - holding for orders", _name]] call _say;
