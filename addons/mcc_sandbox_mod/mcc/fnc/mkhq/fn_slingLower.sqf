params ["_veh", "_nr", ["_spot", []]];
if (isNull _veh) exitWith {};
if (!local _veh) exitWith { _this remoteExec ["MCCMK_fnc_slingLower", _veh]; };
private _load = getSlingLoad _veh;
if (isNull _load || {_veh getVariable ["MCCMK_slLowering", false]}) exitWith {};
_veh setVariable ["MCCMK_slLowering", true];
if (_load isKindOf "Ship" && {isDamageAllowed _load}) then {
	[_load, false] remoteExec ["allowDamage", _load];
	[_veh, _load] spawn {
		params ["_h", "_l"];
		private _t = time + 100;
		waitUntil { sleep 0.5; isNull _l || {isNull _h} || {(getSlingLoad _h) != _l} || {time > _t} };
		if (isNull _l) exitWith {};
		_t = time + 5;
		waitUntil { sleep 0.25; isNull _l || {time > _t} || {(vectorMagnitude (velocity _l)) < 0.3 && {(time - (_t - 5)) > 1}} };
		if (isNull _l) exitWith {};
		[_l, true] remoteExec ["allowDamage", _l];
		if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac sling: boat %1 can be damaged again - damage %2", typeOf _l, (round ((damage _l) * 100)) / 100]};
	};
};
if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac sling: lowering %1 under %2 - helicopter %3 m up, load %4 m above the ground, %5", typeOf _load, typeOf _veh, round ((getPos _veh) select 2), round ((getPos _load) select 2), if (_spot isEqualTo []) then {"straight down"} else {format ["%1 m from the spot", round (_veh distance2D _spot)]}]};
{ _veh setVariable [_x select 0, _x select 1]; } forEach [["MCCMK_slStr", 6], ["MCCMK_slStrT", diag_tickTime + 0.5], ["MCCMK_slOk", -1], ["MCCMK_slLow", false], ["MCCMK_slSide", -1], ["MCCMK_slSideT", diag_tickTime + 0.5], ["MCCMK_slSideOk", -1]];
addMissionEventHandler ["EachFrame", {
	_thisArgs params ["_veh", "_nr", "_spot", "_load", "_t0"];
	if (!alive _veh || {isNull _load} || {(getSlingLoad _veh) != _load} || {(_veh getVariable ["MCCMK_evacOrderN", 0]) != _nr} || {isNull (driver _veh)} || {isPlayer (driver _veh)} || {(time - _t0) > 90}) exitWith {
		if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac sling lowering log: %1 - lowering ended after %2 s: %3 | helicopter %4 m up", typeOf _veh, round (time - _t0),
			switch (true) do {
				case (!alive _veh): {"helicopter lost"};
				case (isNull _load || {(getSlingLoad _veh) != _load}): {"load let go"};
				case ((_veh getVariable ["MCCMK_evacOrderN", 0]) != _nr): {"a new order"};
				case (isNull (driver _veh)): {"no pilot"};
				case (isPlayer (driver _veh)): {"a player took the controls"};
				default {"90 s limit"};
			}, round ((getPos _veh) select 2)]};
		_veh setVariable ["MCCMK_slLowering", false];
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
	};
	if (isGamePaused) exitWith {};
	private _dt = diag_deltaTime min 0.1;
	private _lz = (getPos _load) select 2;
	private _vel = velocity _veh;
	private _dist = 0;
	private _wx = 0;
	private _wy = 0;
	if (_spot isNotEqualTo []) then {
		private _pos = getPosASL _veh;
		private _dx = (_spot select 0) - (_pos select 0);
		private _dy = (_spot select 1) - (_pos select 1);
		_dist = sqrt ((_dx * _dx) + (_dy * _dy));
		if (_dist > 0.5) then {
			private _sp = (sqrt (2 * 0.8 * (_dist - 0.5))) min 5;
			_wx = (_dx / _dist) * _sp;
			_wy = (_dy / _dist) * _sp;
		};
	};
	private _floor = if (_dist > 3) then {3} else {0.1};
	private _wz = 0;
	if (_lz > _floor) then { _wz = -((((_lz - _floor) * 0.6) max 0.5) min 4); };
	if (_lz < (_floor - 0.5)) then { _wz = 1; };
	private _ax = _wx - (_vel select 0);
	private _ay = _wy - (_vel select 1);
	private _aLen = sqrt ((_ax * _ax) + (_ay * _ay));
	private _aMax = ([_veh, _wx, _wy, 3, "carry"] call MCCMK_fnc_slSide) * _dt;
	if (_aLen > _aMax) then { _ax = (_ax / _aLen) * _aMax; _ay = (_ay / _aLen) * _aMax; };
	private _az = _wz - (_vel select 2);
	private _azMax = ([_veh, _wz, "lowering"] call MCCMK_fnc_slStr) * _dt;
	_az = (_az max (-_azMax)) min _azMax;
	_veh setVelocity [(_vel select 0) + _ax, (_vel select 1) + _ay, (_vel select 2) + _az];
	if ((missionNamespace getVariable ["MCC_debug", false]) && {diag_tickTime > (_veh getVariable ["MCCMK_slLowLog", 0])}) then {
		_veh setVariable ["MCCMK_slLowLog", diag_tickTime + 2];
		diag_log format ["MCC MK evac sling lowering log: %1 +%2 s | helicopter %3 m up, load %4 m above the ground | climb %5 m/s (script asks %6) | %7 m from the spot | pilot's command '%8' | strength %9, sideways %10",
			typeOf _veh, round (time - _t0), round ((getPos _veh) select 2), (round (_lz * 10)) / 10, (round ((_vel select 2) * 10)) / 10, (round (_wz * 10)) / 10,
			(round (_dist * 10)) / 10, currentCommand (driver _veh), _veh getVariable ["MCCMK_slStr", 6], (_veh getVariable ["MCCMK_slSide", -1]) max 3];
	};
	if (_dist <= 3 && {_lz < 0.5 || {isTouchingGround _load}}) then {
		if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac sling: let go of %1 after %2 s - %3 m above the ground, helicopter %4 m up, %5", typeOf _load, round (time - _t0), (round (_lz * 10)) / 10, round ((getPos _veh) select 2), if (_spot isEqualTo []) then {"set down where it was"} else {format ["%1 m from the spot", (round ((_load distance2D _spot) * 10)) / 10]}]};
		if (missionNamespace getVariable ["MCC_debug", false]) then {
			[_load, damage _load] spawn {
				params ["_l", "_d0"];
				sleep 4;
				diag_log format ["MCC MK evac sling: %1 4 s after being let go - damage %2 (was %3 when let go), alive %4, %5 m above the ground", typeOf _l, (round ((damage _l) * 100)) / 100, (round (_d0 * 100)) / 100, alive _l, (round (((getPos _l) select 2) * 100)) / 100];
			};
		};
		_veh setSlingLoad objNull;
		if (_spot isNotEqualTo []) then { _veh flyInHeight ((((getPos _veh) select 2) + 2) max 10); } else {
			if (_veh getVariable ["MCCMK_slLow", false]) then { _veh flyInHeight 20; };
		};
	};
}, [_veh, _nr, _spot, _load, time]];
