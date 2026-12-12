/*
	MCCMK_fnc_ropeSquadUp - (server) "Pickup rope: my squad" / "Pickup rope: choose who goes up" (and the console's Rope
	extraction): [units, helicopter].
	The AI among them on foot are ordered in under the helicopter; within 5 m (across) of it each gets a rope and is winched
	up (MCCMK_fnc_ropeUp) as rope points and seats come free. Those aboard a boat within 30 m of it: an evac helicopter is
	moved over the boat and follows it (MCCMK_ropeOverBoat), and once it is over it they get their ropes from their seats.
	Players climb their own (the "Request pickup rope" action). Until everyone is aboard, the helicopter flies off (over
	30 km/h) or 4 minutes.
*/
params [["_us", []], ["_h", objNull], ["_who", objNull]];
if (!isServer || {isNull _h}) exitWith {};
if (!isNull _who && {(vehicle _who) isEqualTo _h} && {(count (_h getVariable ["MCC_evacStartPos", []])) >= 2}) then {[_h, _who] remoteExec ["MCCMK_fnc_evacDeadWatch", _h]};
private _shared = !isNil "ARMK_Get_Heli_Rappel_Points" && {(_us findIf {(vehicle _x) isKindOf "Ship"}) < 0};
if (_shared) then {
	_h setVariable ["MCCMK_squadRopeN", (_h getVariable ["MCCMK_squadRopeN", 0]) + 1];
	if ((_h getVariable ["MCCMK_squadRopes", []]) isEqualTo []) then {
		private _pts = [_h] call ARMK_Get_Heli_Rappel_Points;
		private _ropes = _pts apply {
			private _top = _h modelToWorldWorld _x;
			private _hits = lineIntersectsSurfaces [_top, [_top select 0, _top select 1, -2], _h, objNull, true, 1, "GEOM", "NONE"];
			private _z = if (_hits isEqualTo []) then {0} else {(((_hits select 0) select 0) select 2) max 0};
			ropeCreate [_h, _x, ((((_top select 2) - _z) + 0.4) max 5) min 70]
		};
		_h setVariable ["MCCMK_squadRopes", _ropes];
		["INFO", "evac", "Pickup: %1 - %2 shared ropes hung from its rope points", [typeOf _h, count _ropes]] call MCC_fnc_log;
	};
};
while {alive _h && {(speed _h) < 30}} do {
	private _left = _us select {alive _x && {!((vehicle _x) isEqualTo _h)}};
	if (_left isEqualTo []) exitWith {};
	private _put = false;
	{
		if (!isPlayer _x && {!(_x getVariable ["ARMK_Is_Rappelling", false])} && {!(_x getVariable ["MCCMK_seating", false])}) then {
			private _v = vehicle _x;
			if (_v == _x) then {
				if ((_x distance2D _h) < 5) then {if (!_put) then {_put = [_x, _h] call MCCMK_fnc_ropeUp}} else {
					if (time > (_x getVariable ["MCCMK_ropeMoveT", 0])) then {_x setVariable ["MCCMK_ropeMoveT", time + 5]; _x doMove (getPos _h)};
				};
			} else {
				if (_v isKindOf "Ship" && {(_v distance2D _h) < 30}) then {
					private _fol = [_h, _v] call MCCMK_ropeOverBoat;
					if (!_put && {!_fol || {[_h, _v] call MCCMK_ropeBoatReady}}) then {_put = [_x, _h] call MCCMK_fnc_ropeUp};
				};
			};
		};
	} forEach _left;
	sleep 1;
};
if (_shared) then {
	waitUntil {sleep 1; !alive _h || {(_us findIf {alive _x && {_x getVariable ["ARMK_Is_Rappelling", false]} && {(_x getVariable ["MCCMK_ropeHeli", objNull]) isEqualTo _h}}) < 0}};
	_h setVariable ["MCCMK_squadRopeN", ((_h getVariable ["MCCMK_squadRopeN", 1]) - 1) max 0];
	if ((_h getVariable ["MCCMK_squadRopeN", 0]) == 0) then {
		{if (!isNull _x) then {ropeDestroy _x}} forEach (_h getVariable ["MCCMK_squadRopes", []]);
		_h setVariable ["MCCMK_squadRopes", []];
	};
};
