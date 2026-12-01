params [["_p", [0, 0, 0], [[]]], ["_src", "", [""]], ["_type", "", [""]], ["_wasAlive", false, [false]]];
if ((count _p) < 2) exitWith {};
private _c = [_p select 0, _p select 1, 0];
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "wreck mark", "%1 removed a %2 (alive %3) at %4 - its scorch mark (nearest within 5 m) goes in 5 minutes", [_src, _type, _wasAlive, mapGridPosition _c]] call MCC_fnc_log;
};
[_c, _src] spawn {
	params ["_c", "_src"];
	sleep 300;
	private _m = ((nearestObjects [_c, [], 5, true]) select {(toLower (typeOf _x)) in ["craterlong", "craterlong_small"]}) param [0, objNull];
	if (missionNamespace getVariable ["MCC_debug", false]) then {
		["INFO", "wreck mark", "%1 at %2: %3", [_src, mapGridPosition _c, if (isNull _m) then {"no scorch mark within 5 m (already gone)"} else {format ["scorch mark %1 removed, %2 m away", typeOf _m, round (_m distance2D _c)]}]] call MCC_fnc_log;
	};
	if (!isNull _m) then {deleteVehicle _m};
};
