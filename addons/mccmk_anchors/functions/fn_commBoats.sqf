/*
    ANC_fnc_commBoats  (client)
    The boats a player can order from the 0-8 menu right now: boats holding units they've selected (F-keys), and boats
    of High Command groups they've selected. Not just their own boat (they have Shift+R for that).
*/
params ["_player"];
private _boats = [];
if (!isNull (findDisplay 2994) || {!isNull (findDisplay 2993)} || {missionNamespace getVariable ["MCCMK_av_on", false]} || {missionNamespace getVariable ["TRGM2_av_on", false]}) exitWith {_boats};
private _isBoat = {params ["_v"]; _v isKindOf "Ship" || {_v call ANC_fnc_isSubmersible}};
{
    private _v = vehicle _x;
    if (_x != _player && {_v != _x} && {[_v] call _isBoat}) then {_boats pushBackUnique _v};
} forEach (groupSelectedUnits _player);
if (hcShownBar || {visibleMap}) then {
    {
        private _v = vehicle (leader _x);
        if (_v != (leader _x) && {[_v] call _isBoat}) then {_boats pushBackUnique _v};
    } forEach (hcSelected _player);
};
private _own = vehicle _player;
if (_own != _player && {[_own] call _isBoat} && {!isNull (driver _own)} && {alive (driver _own)} && {!isPlayer (driver _own)}) then {_boats pushBackUnique _own};
_boats
