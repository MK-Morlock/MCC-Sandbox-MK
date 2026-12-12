params [["_u", objNull, [objNull]]];
private _from = missionNamespace getVariable ["MCCMK_switchFrom", objNull];
if (isNull _u && {!isNull _from} && {_from != player} && {alive _from} && {!isPlayer _from} && {local _from}) exitWith {
	if (missionNamespace getVariable ["MCCMK_srRefreshBusy", false]) exitWith {["Wait until the rearm has finished."] call MCCMK_fnc_hint};
	private _old = player;
	selectPlayer _from;
	MCCMK_switchFrom = objNull;
	[format ["Back to %1.", name _from]] call MCCMK_fnc_hint;
	["INFO", "switch to unit", "%1 -> %2 (switched back)", [name _old, name _from]] call MCC_fnc_log;
};
private _why = call {
	if (isNull _u) exitWith {"Select one squad member with an F key first."};
	if (missionNamespace getVariable ["MCCMK_srRefreshBusy", false]) exitWith {"Wait until the rearm has finished."};
	if ((leader (group player)) != player) exitWith {"Only the squad leader can switch to a squad member."};
	if (_u == player || {!(_u in (units (group player)))}) exitWith {"That soldier is not in your squad."};
	if (!alive _u) exitWith {format ["%1 is dead.", name _u]};
	if (isPlayer _u) exitWith {format ["%1 is a player.", name _u]};
	if (!local _u) exitWith {format ["%1 can't be switched to from here.", name _u]};
	""
};
if (_why != "") exitWith {
	[_why] call MCCMK_fnc_hint;
	["INFO", "switch to unit", "refused: %1", [_why]] call MCC_fnc_log;
};
private _old = player;
selectPlayer _u;
MCCMK_switchFrom = _old;
if (isNil "MCCMK_switchWarned") then {
	MCCMK_switchWarned = true;
	[format ["You are now %1. Some mission scripts and mods follow your original soldier, not this one - switch back with Ctrl+U.", name _u]] call MCCMK_fnc_hint;
};
["INFO", "switch to unit", "%1 -> %2 (scripted switch)", [name _old, name _u]] call MCC_fnc_log;
