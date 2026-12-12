params [["_p", [0, 0, 0], [[]]], ["_src", "", [""]], ["_type", "", [""]], ["_wasAlive", false, [false]]];
if ((count _p) < 2) exitWith {};
private _c = [_p select 0, _p select 1, 0];
[_c, _src] spawn {
	params ["_c", "_src"];
	sleep 300;
	private _m = ((nearestObjects [_c, [], 5, true]) select {(toLower (typeOf _x)) in ["craterlong", "craterlong_small"]}) param [0, objNull];
	if (!isNull _m) then {deleteVehicle _m};
};
