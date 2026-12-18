/*
	(MK) MCCMK_fnc_baseAttack - (server) the campaign's attack on a side's base, when its Infamous Level reaches 90%
	(MCC_fnc_dayCycle): decides what is attacked, starts it, and gives the line for the warning.
	  HQ on land              - the HQ, even with nobody there (MCC_fnc_MWattackBase, as always).
	  HQ a ship               - an F.O.B. on land with the side's soldiers at it (the one with the most), attacked the same way;
	                            none: the ship itself from the sea or the air (MCCMK_fnc_shipAttack - armed boats, else attack
	                            helicopters, else attack planes; ground troops can't reach a ship); the enemy faction has
	                            none of those: no attack.
	[side attacked, enemy faction] -> the warning's text
*/
params [["_side", sideUnknown, [west]], ["_faction", "", [""]]];
private _land = "Warning, enemy forces are moving to attack your base.";
private _start = missionNamespace getVariable [format ["MCC_START_%1", _side], []];
if (!(_start isEqualType []) || {count _start < 2}) exitWith {[_side, _faction] spawn MCC_fnc_MWattackBase; _land};
private _points = [_side] call MCCMK_fnc_spawnPoints;
private _isShip = ((_points select {[_x] call MCCMK_fnc_isHQ}) findIf {_x getVariable ["MCC_isLHD", false]}) >= 0 || {surfaceIsWater _start};
if (!_isShip) exitWith {[_side, _faction] spawn MCC_fnc_MWattackBase; _land};
// an F.O.B. on land with the side's soldiers at it: the one with the most
private _best = objNull;
private _most = 0;
{
	private _n = {alive _x && {(side group _x) isEqualTo _side}} count ((getPosATL _x) nearEntities ["CAManBase", 150]);
	if (_n > _most) then {_most = _n; _best = _x};
} forEach (_points select {(toLower (_x getVariable ["type", ""])) == "fob" && {!(_x getVariable ["MCC_isLHD", false])} && {!surfaceIsWater (getPosATL _x)}});
if (!isNull _best) exitWith {
	[_side, _faction, getPosATL _best] spawn MCC_fnc_MWattackBase;
	format ["Warning, enemy forces are moving to attack %1.", _best getVariable ["mcc_fob_name", "your F.O.B."]]
};
private _plan = [_side, _faction, _start] call MCCMK_fnc_shipAttack;
if (_plan isEqualTo []) exitWith {"The enemy has no way to reach your ship - no attack."};
[_side, _faction, _start, _plan] spawn MCCMK_fnc_shipAttack;
format ["Warning, enemy %1 are moving to attack your ship.", ["armed boats", "attack helicopters", "attack planes"] select (["boats", "helicopters", "planes"] find (_plan select 0))]
