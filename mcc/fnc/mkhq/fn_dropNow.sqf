params [["_grp", grpNull, [grpNull]], ["_caller", objNull, [objNull]]];
if (!isServer || {isNull _grp}) exitWith {};
private _fnc_tell = {params ["_t"]; if (!isNull _caller && {isPlayer _caller}) then {[_t] remoteExec ["MCCMK_fnc_hint", _caller]}};
private _air = ((_grp getVariable ["MCCMK_dropNowAir", []]) select {alive _x && {_x getVariable ["MCCMK_dropArmed", false]} && {!(_x getVariable ["MCCMK_dropNow", false])}});
if (_air isEqualTo []) exitWith {["Nothing to drop from just now."] call _fnc_tell};
private _wet = _air select {
	private _a = _x;
	((_a getVariable ["MCCMK_dropKind", ""]) == "lower") && {
		private _v = velocity _a;
		private _sp = vectorMagnitude [_v select 0, _v select 1, 0];
		private _p = _a getPos [((_sp * 4) max 30) min 400, if (_sp > 2) then {(_v select 0) atan2 (_v select 1)} else {getDir _a}];
		(surfaceIsWater (getPosASL _a)) || {surfaceIsWater _p}
	}
};
if (_wet isNotEqualTo []) exitWith {
	["Over water: the pod can't be lowered here."] call _fnc_tell;
	["INFO", "dropNow", "%1: refused - over water (pod lowered on its ropes)", [groupId _grp]] call MCC_fnc_log;
};
{_x setVariable ["MCCMK_dropNow", true, true]} forEach _air;
["INFO", "dropNow", "%1: drop now by %2 - %3", [groupId _grp, if (isNull _caller) then {"?"} else {name _caller}, _air apply {format ["%1 (%2) at %3, %4 m up", typeOf _x, _x getVariable ["MCCMK_dropKind", "?"], mapGridPosition _x, round ((getPosATL _x) select 2)]}]] call MCC_fnc_log;
