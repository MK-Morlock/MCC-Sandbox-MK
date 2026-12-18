/*
	MCCMK_fnc_heliDoorSeats - (MK; server - a landed evac helicopter's GetIn / GetOut events, MCC_fnc_setEvac) its doors and
	ramp follow its passengers: [helicopter, someone got in?].
	Someone got out: 10 s later, shut if no passenger seat (cargo, or a seat men fire from) has a live man in it.
	Someone got in, a passenger aboard and them shut: opened - and shut again as it takes off (watched only while they are
	open; a landing order's own watch, MCCMK_fnc_heliDoorWatch, does that when it is running).
	Only on the ground (touching it, or under 1.2 m), flown by an AI, not on water (a water landing's ramp stays as its
	order left it) and not a Taru carrying a pod (the pod's doors are its own).
*/
params [["_h", objNull, [objNull]], ["_in", false, [false]]];
if (!isServer || {isNull _h}) exitWith {};
private _ok = {
	alive _h && {isTouchingGround _h || {((getPosATL _h) select 2) < 1.2}} && {!surfaceIsWater (getPosASL _h)}
	&& {alive (driver _h)} && {!isPlayer (driver _h)} && {isNull (_h getVariable ["MCC_attachedPod", objNull])}
};
private _aboard = {
	{alive (_x select 0) && {(toLower (_x select 1)) == "cargo" || {_x select 4}}} count (fullCrew [_h, "", false])
};
if !(call _ok) exitWith {};
if (_in) exitWith {
	if ((call _aboard) > 0 && {!(_h getVariable ["MCCMK_doorsOpen", false])}) then {
		[_h, true] call MCCMK_fnc_heliDoorsAll;
		if (!(_h getVariable ["MCCMK_doorWatch", false]) && {!(_h getVariable ["MCCMK_doorSeatsWait", false])}) then {
			_h setVariable ["MCCMK_doorSeatsWait", true];
			[_h] spawn {
				params ["_h"];
				waitUntil {sleep 0.5; !alive _h || {!(_h getVariable ["MCCMK_doorsOpen", false])} || {((getPosATL _h) select 2) > 3 && {!isTouchingGround _h}}};
				if (alive _h && {_h getVariable ["MCCMK_doorsOpen", false]}) then {[_h, false] call MCCMK_fnc_heliDoorsAll};
				_h setVariable ["MCCMK_doorSeatsWait", false];
			};
		};
	};
};
private _n = (_h getVariable ["MCCMK_doorSeatsN", 0]) + 1;
_h setVariable ["MCCMK_doorSeatsN", _n];
[_h, _n, _ok, _aboard] spawn {
	params ["_h", "_n", "_ok", "_aboard"];
	sleep 10;
	if ((_h getVariable ["MCCMK_doorSeatsN", 0]) == _n && {call _ok} && {(call _aboard) == 0} && {_h getVariable ["MCCMK_doorsOpen", false]}) then {
		[_h, false] call MCCMK_fnc_heliDoorsAll;
	};
};
