/*
	MCCMK_fnc_boatDmgGuard - (every computer - the damage handler fires where the aircraft is local, which can change) a boat
	carrier SITTING ON THE WATER takes no damage from boats (as Helocast does for its helicopters): a boat that misses the ramp
	bumps it but doesn't wreck it. Any other damage counts as normal. [aircraft]
*/
params [["_v", objNull]];
if (isNull _v || {_v getVariable ["MCCMK_boatDmgEH", false]}) exitWith {};
_v setVariable ["MCCMK_boatDmgEH", true];
_v addEventHandler ["HandleDamage", {
	params ["_v", "_sel", "_dmg", "_src", "_proj", "_idx"];
	// (MK) from a boat - or COLLISION damage (no weapon) with a boat near it or in its bay: Arma often credits a
	// collision to the helicopter's own pilot
	// (MK) "near": within 5 m EDGE TO EDGE (half of each one's size off the distance between them) - by centres, a big boat
	// can touch a Huron while its centre is over 20 m away
	private _near = {
		private _r = (sizeOf (typeOf _v)) / 2;
		((nearestObjects [_v, ["Ship"], 60]) findIf {((_v distance _x) - _r - ((sizeOf (typeOf _x)) / 2)) < 5}) >= 0
	};
	private _boatHit = (!isNull _src && {_src isKindOf "Ship"}) || {(_proj isEqualTo "" || {_proj isEqualType objNull && {isNull _proj}}) && {(((attachedObjects _v) findIf {_x isKindOf "Ship"}) >= 0) || {call _near}}};
	if (_boatHit && {!isNil "MCCMK_fltAfloat"} && {[_v] call MCCMK_fltAfloat}) exitWith {
		if (_sel == "") then {damage _v} else {_v getHitIndex _idx}
	};
	nil
}];
