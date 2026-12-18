/*
	MCCMK_fnc_evacVtolList - (MK) an evac's insertion list, for a VTOL plane cut to the orders its pilot flies himself - none
	that need the aircraft held in a hover (Precise Move, the sling orders, Fast-Rope, Rope extraction, Helocasting, the
	water landings). [list of insertion names, vehicle or class] -> list
*/
params [["_list", [], [[]]], ["_v", objNull, [objNull, ""]]];
private _c = if (_v isEqualType "") then {_v} else {typeOf _v};
if (_c == "" || {!(_c isKindOf "Plane")}) exitWith {_list};
_list select {_x in ["Infil", "Exfil", "Move", "Land", "Land (engine on)", "Smoke Signal", "Paradrop", "RTB"]}
