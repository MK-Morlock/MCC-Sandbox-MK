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
};
{_x setVariable ["MCCMK_dropNow", true, true]} forEach _air;
