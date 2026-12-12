params [["_h", objNull, [objNull]]];
if (isNull _h || {!local _h} || {_h getVariable ["MCCMK_fuelWatch", false]}) exitWith {};
_h setVariable ["MCCMK_fuelWatch", true];
private _say = {
	params ["_txt"];
	private _to = allPlayers select {(vehicle _x) isEqualTo _h};
	private _uid = (missionNamespace getVariable ["MCC_server", objNull]) getVariable [format ["CP_commander%1", _h getVariable ["MCC_evacSide", side (group (driver _h))]], ""];
	{if (_uid != "" && {(getPlayerUID _x) == _uid}) then {_to pushBackUnique _x}} forEach allPlayers;
	if (_to isNotEqualTo []) then {[format ["%1: %2", [_h] call MCCMK_fnc_evacLabel, _txt]] remoteExec ["MCCMK_fnc_hint", _to]};
	["INFO", "evac", "%1 - %2 (fuel %3 percent)", [typeOf _h, _txt, round (100 * (fuel _h))]] call MCC_fnc_log;
};
sleep 30;
while {alive _h && {isEngineOn _h}} do {
	private _f = fuel _h;
	private _lvl = _h getVariable ["MCCMK_fuelSaid", 0];
	if (_f > 0.3) then {_h setVariable ["MCCMK_fuelSaid", 0]} else {
		if (_f <= 0.1 && {_lvl < 2}) then {_h setVariable ["MCCMK_fuelSaid", 2]; ["Fuel critical"] call _say} else {
			if (_f <= 0.25 && {_lvl < 1}) then {_h setVariable ["MCCMK_fuelSaid", 1]; ["Fuel low"] call _say};
		};
	};
	sleep 30;
};
_h setVariable ["MCCMK_fuelWatch", false];
