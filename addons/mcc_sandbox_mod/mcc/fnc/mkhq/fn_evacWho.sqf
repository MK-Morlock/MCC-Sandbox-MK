/*
	(MK) MCCMK_fnc_evacWho - may this player use an evac vehicle's orders under a "who can use it" rule (CBA: "Evac vehicle
	menu - who can use it" aboard, "Evac ground control - who can use it" from out of it). The side's commander always may.
	[unit, "sl" squad leaders / "slc" squad leaders carrying a Commander console / "evc" everyone with a Commander
	console / "ev" everyone] -> true / false
*/
params [["_u", objNull, [objNull]], ["_rule", "sl", [""]]];
if (isNull _u) exitWith {false};
if ((getPlayerUID _u) != "" && {((missionNamespace getVariable ["MCC_server", objNull]) getVariable [format ["CP_commander%1", side (group _u)], ""]) == (getPlayerUID _u)}) exitWith {true};
private _console = {"MCC_itemConsole" in (assignedItems _u)};
switch (_rule) do {
	case "ev": {true};
	case "evc": {call _console};
	case "slc": {_u == leader (group _u) && {call _console}};
	default {_u == leader (group _u)};
};
