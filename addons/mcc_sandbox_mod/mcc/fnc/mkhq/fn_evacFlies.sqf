/*
	MCCMK_fnc_evacFlies - (MK) an evac that takes the helicopter orders and menus: a helicopter, or a plane that takes off
	and lands vertically (config "vtol" above 0 - a Blackfish). [vehicle or class] -> true / false
*/
params [["_v", objNull, [objNull, ""]]];
private _c = if (_v isEqualType "") then {_v} else {typeOf _v};
if (_c == "") exitWith {false};
(_c isKindOf "Helicopter") || {(_c isKindOf "Plane") && {getNumber (configFile >> "CfgVehicles" >> _c >> "vtol") > 0}}
