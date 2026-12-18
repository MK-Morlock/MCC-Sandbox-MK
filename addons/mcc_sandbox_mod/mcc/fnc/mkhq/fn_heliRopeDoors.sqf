/*
	MCCMK_fnc_heliRopeDoors - (MK) a helicopter opened or shut for ropes (rappelling, Fast-Rope, Rope extraction, pickup
	and rescue ropes): [helicopter, open?]. One with a ramp (a Huron) opens its ramp only (MCCMK_fnc_aircraftRamp); one
	without (a Ghost Hawk) its doors and the rest as before (MCCMK_fnc_heliDoorsAll). Shutting shuts everything.
*/
params [["_h", objNull, [objNull]], ["_open", true, [true]]];
if (isNull _h || {!alive _h}) exitWith {};
if (!_open) exitWith {[_h, false] call MCCMK_fnc_heliDoorsAll};
if ([_h, true] call MCCMK_fnc_aircraftRamp) then {
	_h setVariable ["MCCMK_doorsOpen", true, true];
} else {
	[_h, true] call MCCMK_fnc_heliDoorsAll;
};
