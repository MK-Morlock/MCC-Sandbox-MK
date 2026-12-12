params ["_heli", "_pos", "_height", "_landing", "_current", "_orderId", ["_sling", [], [[]]], ["_route", [], [[]]]];
_sling params [["_cargo", objNull], ["_smoke", false], ["_who", objNull]];
private _say = {
	params ["_t"];
	_t = (_t splitString "()") joinString "";
	private _in = (crew _heli) select {isPlayer _x};
	if (_in isNotEqualTo []) then {[_heli, _t] remoteExec ["vehicleChat", _in]};
	if (!isNull _who && {!(_who in _heli)}) then {[_t] remoteExec ["MCCMK_fnc_hint", _who]};
};
private _grp = group (driver _heli);
for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
private _hFly = _height max 50;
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
private _fnHold = {
	params ["_fly"];
	private _gH = group (driver _heli);
	for "_i" from (count (waypoints _gH)) - 1 to 0 step -1 do {deleteWaypoint [_gH, _i]};
	private _hp = getPos _heli;
	private _hw = _gH addWaypoint [[_hp select 0, _hp select 1, 0], 0];
	_hw setWaypointType "MOVE";
	_hw setWaypointBehaviour "CARELESS";
	_hw setWaypointCombatMode "BLUE";
	_hw setWaypointCompletionRadius 100;
	_gH setCurrentWaypoint _hw;
	_heli flyInHeight _fly;
};

if (_landing == 14) exitWith {
	if (isNull _cargo || {!alive _cargo}) exitWith {["Sling load, that vehicle can no longer be lifted"] call _say};
	if (!isNull (getSlingLoad _heli)) exitWith {["Sling load, this helicopter already carries a load"] call _say};
	_cargo setVariable ["MCCMK_slingSmoke", _smoke, true];
	_cargo setVariable ["MCCMK_slingFrom", getPosATL _cargo, true];
	private _name = getText (configOf _cargo >> "displayName");
	if (_name == "") then {_name = typeOf _cargo};
	private _over = (lineIntersectsSurfaces [(_cargo modelToWorldWorld [0, 0, ((boundingBoxReal _cargo) select 1) select 2]) vectorAdd [0, 0, 0.3], (_cargo modelToWorldWorld [0, 0, ((boundingBoxReal _cargo) select 1) select 2]) vectorAdd [0, 0, 50], _cargo, _heli, true, -1, "GEOM", "VIEW"]) select {!((_x select 2) isKindOf "Man")};
	if (_over isNotEqualTo []) exitWith {
		[format ["Cannot sling load the %1 - something above it is blocking the ropes.", _name]] call _say;
		["INFO", "evac", "sling load: %1 not lifted - something above it", [typeOf _cargo]] call MCC_fnc_log;
	};
	if (!simulationEnabled _cargo) then {
		[_cargo, true] remoteExec ["enableSimulationGlobal", 2];
		["INFO", "evac", "sling load: %1 had its physics off - switched on for the lift", [typeOf _cargo]] call MCC_fnc_log;
	};
	_heli land "NONE";
	_heli engineOn true;
	[format ["Sling load, on our way to pick up the %1", _name]] call _say;
	if (_via isNotEqualTo [] && {(_heli distance2D _cargo) > 300}) then {
		call _fnVia;
		_grp setCurrentWaypoint [_grp, 1];
		private _tVia = time + 900;
		waitUntil {sleep 1; !(call _current) || {!alive _heli} || {!alive (driver _heli)} || {!alive _cargo} || {(currentWaypoint _grp) > (count _via)} || {time > _tVia}};
	};
	if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {!alive _cargo}) exitWith {};
	private _rpId = (_heli getVariable ["MCCMK_ropePosId", 0]) + 1;
	[_heli, getPosATL _cargo, 20] spawn MCCMK_fnc_slingFly;
	private _fnRpStop = {
		if ((_heli getVariable ["MCCMK_ropePosId", 0]) == _rpId) then {
			_heli setVariable ["MCCMK_ropePosId", _rpId + 1, true];
			[_heli] remoteExec ["MCCMK_fnc_heliRopeHold", _heli];
		};
	};

	private _tStart = time;
	private _tUp = time + 30;
	private _tOut = time + 900;
	private _taken = -1;
	private _tTry = 0;
	private _fails = 0;
	private _noHook = false;
	private _why = "";
	private _ups = 0;
	private _noFly = "";
	waitUntil {
		sleep 0.25;
		if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {!alive _cargo} || {(getSlingLoad _heli) == _cargo} || {time > _tOut} || {_noHook}) exitWith {true};
		if (_taken < 0 && {((getPos _heli) select 2) <= 5}) then {
			if (!canMove _heli || {(fuel _heli) <= 0}) then {_noFly = "Sling load, this helicopter cannot fly."} else {
				if (time > _tUp) then {
					if (_ups >= 2) then {_noFly = "Sling load, the helicopter did not take off."} else {
						_ups = _ups + 1;
						_tUp = time + 30;
						_heli land "NONE";
						_heli engineOn true;
						(driver _heli) doMove (_heli getPos [200, _heli getDir _cargo]);
						["INFO", "evac", "sling load: %1 still on the ground %2 s after the order - told to take off again (%3)", [typeOf _heli, round (time - _tStart), _ups]] call MCC_fnc_log;
					};
				};
			};
		};
		if (_noFly != "") exitWith {true};
		_why = if (isNil "ANC_fnc_slingBlock") then {""} else {[_cargo] call ANC_fnc_slingBlock};
		if (_why != "") exitWith {true};
		private _d2 = _heli distance2D _cargo;
		if (_taken < 0) then {
			if (_d2 < 150 && {((getPos _heli) select 2) > 5} && {!isTouchingGround _heli}) then {
				call _fnRpStop;
				for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
				[_heli, _orderId, _cargo, false, 11, 180, "LAND", true] call MCCMK_fnc_slingApproach;
				_taken = time;
			};
		} else {
			private _dzTop = ((getPosASL _heli) select 2) - ((_cargo modelToWorldWorld [0, 0, ((boundingBoxReal _cargo) select 1) select 2]) select 2);
			private _dz = ((getPosASL _heli) select 2) - ((getPosASL _cargo) select 2);
			private _gap = _heli getVariable ["MCCMK_slGap", -1];
			private _ready = (_dzTop > 5) && {!isTouchingGround _heli} && {(_d2 < 3 && {(abs (speed _heli)) < 5} && {(if (_gap >= 0) then {_gap <= 11.5} else {_dzTop <= 12.5}) || {(abs ((velocity _heli) select 2)) < 0.3}})
				|| {(time - _taken) > 60 && {_d2 < 20} && {_dz < 45} && {(abs (speed _heli)) < 15}}};
			if (_ready && {time > _tTry}) then {
				if ((_cargo isKindOf "Ship") && {!(surfaceIsWater (getPosATL _cargo))}) then {
					private _lift = ((_cargo getVariable ["MCCMK_slingPop", 0]) + 0.3) min 1;
					_cargo setVariable ["MCCMK_slingPop", _lift];
					private _bp = getPosATL _cargo;
					[_cargo, [_bp select 0, _bp select 1, (_bp select 2) + _lift]] remoteExec ["setPosATL", _cargo];
					[_cargo, [0, 0, 1]] remoteExec ["setVectorUp", _cargo];
					[_cargo, [0, 0, 0]] remoteExec ["setVelocity", _cargo];
					sleep 0.2;
				};
				private _hooked = _heli setSlingLoad _cargo;
				["INFO", "evac", "sling load: %1 hooked on by script: %2 | %3 m across, %4 m above its top, %5 km/h, %6 s after the script took over", [typeOf _cargo, _hooked, (round (_d2 * 10)) / 10, (round (_dzTop * 10)) / 10, round (speed _heli), round (time - _taken)]] call MCC_fnc_log;
				if (!_hooked) then {
					_fails = _fails + 1;
					_tTry = time + 3;
					if (_fails >= 3) then {_noHook = true};
				};
			};
		};
		false
	};
	call _fnRpStop;
	_cargo setVariable ["MCCMK_slingPop", nil];
	if !(call _current) exitWith {};
	if (!alive _heli || {!alive (driver _heli)}) exitWith {};
	if (_noFly != "" && {(getSlingLoad _heli) != _cargo}) exitWith {
		for "_i" from (count (waypoints _grp)) - 1 to 1 step -1 do {deleteWaypoint [_grp, _i]};
		[_noFly] call _say;
		["INFO", "evac", "sling load: %1 - %2 (can move %3, fuel %4, damage %5)", [typeOf _heli, _noFly, canMove _heli, (round ((fuel _heli) * 100)) / 100, (round ((damage _heli) * 100)) / 100]] call MCC_fnc_log;
	};
	_heli flyInHeight ([20, 40] select ((getSlingLoad _heli) == _cargo));
	if ((getSlingLoad _heli) != _cargo) exitWith {
		if (_why != "") then {
			[format ["Cannot sling load a boat when %1", _why]] call _say;
		} else {
			[([format ["Sling load, could not lift the %1", _name], format ["Cannot hook the %1.", _name]] select _noHook)] call _say;
		};
	};
	if (!isPlayer (driver _heli) && {_heli isKindOf "Heli_Transport_01_base_F"} && {_cargo isKindOf "LSV_01_base_F"}) then {
		private _lim = 0.7 * getNumber (configOf _heli >> "slingLoadMaxCargoMass");
		if (_lim > 0 && {(getMass _cargo) > _lim}) then {
			_cargo setVariable ["MCCMK_origMass", getMass _cargo, true];
			if (local _cargo) then {_cargo setMass _lim} else {[_cargo, _lim] remoteExec ["setMass", _cargo]};
			["INFO", "evac", "sling load: %1 lightened from %2 kg to %3 kg while %4 carries it", [typeOf _cargo, round (_cargo getVariable ["MCCMK_origMass", 0]), round _lim, typeOf _heli]] call MCC_fnc_log;
			[_cargo, _heli] spawn {
				params ["_c", "_h"];
				waitUntil {sleep 1; isNull _c || {isNull _h} || {(getSlingLoad _h) != _c}};
				if (isNull _c) exitWith {};
				private _t = time + 20;
				waitUntil {sleep 0.5; isNull _c || {isTouchingGround _c} || {((getPos _c) select 2) < 1} || {time > _t}};
				if (isNull _c) exitWith {};
				private _m = _c getVariable ["MCCMK_origMass", -1];
				if (_m > 0) then {
					if (local _c) then {_c setMass _m} else {[_c, _m] remoteExec ["setMass", _c]};
					_c setVariable ["MCCMK_origMass", nil, true];
					["INFO", "evac", "sling load: %1 back to its own weight, %2 kg", [typeOf _c, round _m]] call MCC_fnc_log;
				};
			};
		};
	};
	[40] call _fnHold;
	[format ["%1 hooked up - holding for orders", _name]] call _say;
};

private _load = getSlingLoad _heli;
if (isNull _load) exitWith {["Sling load drop, nothing is slung under this helicopter"] call _say};
_smoke = _load getVariable ["MCCMK_slingSmoke", false];
private _name = getText (configOf _load >> "displayName");
if (_name == "") then {_name = typeOf _load};
private _drop = [_pos select 0, _pos select 1, 0];
_heli flyInHeight _hFly;
[format ["Sling load drop, taking the %1 there", _name]] call _say;
if (_via isNotEqualTo [] && {(_heli distance2D _drop) > 300}) then {
	call _fnVia;
	_grp setCurrentWaypoint [_grp, 1];
	private _tVia = time + 1500;
	waitUntil {sleep 1; !(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {(currentWaypoint _grp) > (count _via)} || {time > _tVia}};
};
if !(call _current) exitWith {};
if (!alive _heli || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)}) exitWith {};
private _rpId = (_heli getVariable ["MCCMK_ropePosId", 0]) + 1;
[_heli, _drop, 40] spawn MCCMK_fnc_slingFly;
private _fnRpStop = {
	if ((_heli getVariable ["MCCMK_ropePosId", 0]) == _rpId) then {
		_heli setVariable ["MCCMK_ropePosId", _rpId + 1, true];
		[_heli] remoteExec ["MCCMK_fnc_heliRopeHold", _heli];
	};
};
private _tRest = -1;
private _tNear = -1;
private _tMax = time + 1500;
private _held = false;
waitUntil {
	sleep 0.25;
	if (!(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {time > _tMax}) exitWith {true};
	private _dd = _heli distance2D _drop;
	private _sp = abs (speed _heli);
	if (_dd < 3 && {_sp < 3}) then {if (_tRest < 0) then {_tRest = time}} else {_tRest = -1};
	if (_dd < 150 && {_sp < 10}) then {if (_tNear < 0) then {_tNear = time}} else {_tNear = -1};
	_held = (_tRest > 0 && {(time - _tRest) > 2}) || {_tNear > 0 && {(time - _tNear) > 25}};
	_held
};
call _fnRpStop;
if !(call _current) exitWith {};
if (!alive _heli || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)}) exitWith {};
private _appr = false;
if (_smoke && {((crew _heli) findIf {isPlayer _x}) >= 0}) then {
	_appr = true;
	"SmokeShellGreen" createVehicle _drop;
};
private _down = false;
if (_held) then {
	[40] call _fnHold;
	sleep 1;
	["INFO", "evac", "sling load: setting %1 down - helicopter %2 m from the drop point, %3 m up", [typeOf _load, round (_heli distance2D _drop), round ((getPos _heli) select 2)]] call MCC_fnc_log;
	[_heli, _orderId, _drop] call MCCMK_fnc_slingLower;
	private _t3 = time + 95;
	waitUntil {sleep 0.5; !(call _current) || {!alive _heli} || {!alive (driver _heli)} || {isNull (getSlingLoad _heli)} || {time > _t3}};
	_down = isNull (getSlingLoad _heli);
};
if !(call _current) exitWith {};
if (!alive _heli || {!alive (driver _heli)}) exitWith {};
if (!_down) exitWith {
	[format ["Could not set the %1 down - holding with it.", _name]] call _say;
	["INFO", "evac", "sling load: %1 not set down (%2 m from the drop point) - holding with it", [typeOf _load, round (_heli distance2D _drop)]] call MCC_fnc_log;
};
[20] call _fnHold;
[_load, _heli, _smoke, _appr, _orderId, _drop, "by the script"] spawn MCCMK_fnc_evacSlingDone;
[format ["%1 delivered - holding for orders", _name]] call _say;
