params [["_u", objNull], ["_heli", objNull]];
if !(missionNamespace getVariable ["MCCMK_evacMenu", true]) exitWith {false};
if (isNull _heli || {!alive _heli} || {!(_u in (crew _heli))}) exitWith {false};
private _d = driver _heli;
if (isNull _d || {!alive _d} || {isPlayer _d}) exitWith {false};
if !(_heli in (missionNamespace getVariable [format ["MCC_evacVehicles_%1", _heli getVariable ["MCC_evacSide", side (group _u)]], []])) exitWith {false};
//(MK) "Evac vehicle menu - who can use it" (the setting's values: 0 squad leaders, 2 squad leaders carrying a Commander
// console, 3 everyone with a Commander console, 1 everyone aboard - 1 kept from when there were two choices); the side's
// commander always; nobody aboard who may: everyone aboard
private _rule = ["sl", "ev", "slc", "evc"] param [missionNamespace getVariable ["MCCMK_evacMenuWho", 0], "sl"];
if ([_u, _rule] call MCCMK_fnc_evacWho) exitWith {true};
((crew _heli) findIf {isPlayer _x && {[_x, _rule] call MCCMK_fnc_evacWho}}) < 0
