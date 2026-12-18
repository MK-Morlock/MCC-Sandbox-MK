/*
    ANC_fnc_boardSquad  (client)
    "Board Boat: my squad": the leader's AI across into a boat in range - or into his own boat, from another one
    alongside. The men in reach of a boat (the leader's own squad only): those in the leader's boat, in a boat within 10 m
    of it hull to hull, or on foot within 50 m of its hull. With several boats to choose from, a list of them first. Then "Everyone" or one man at
    a time (the list comes back until nobody is left). Seats in this order: commander, gunners, passengers - never the
    driver's seat. A man with no seat left stays where he is.
    [boat, true when the list is coming back] - or nothing, to choose the boat
*/
params [["_b", objNull, [objNull]], ["_again", false, [false]]];
if (!hasInterface) exitWith {};
ANC_squadReach = {
    params ["_b"];
    private _mine = objectParent player;
    (units group player) select {
        private _v = objectParent _x;
        !isPlayer _x && {alive _x} && {!(_v isEqualTo _b)}
        && {(!isNull _mine && {_v isEqualTo _mine}) || {!isNull _v && {_v isKindOf "Ship"} && {(([_v, _b] call ANC_fnc_hullGap) select 0) <= 10}} || {isNull _v && {([_x, _b] call ANC_fnc_hullDist) <= 50}}}
    }
};
if (isNull _b) exitWith {
    private _mine = objectParent player;
    private _l = if (isNull _mine) then {+ANC_footBoats} else {+(missionNamespace getVariable ["ANC_nearBoardBoats", []])};
    if (!isNull _mine && {_mine isKindOf "Ship"}) then {_l = [_mine] + _l};
    ANC_squadBoats = _l select {alive _x && {(count ([_x] call ANC_squadReach)) > 0}};
    if (count ANC_squadBoats == 0) exitWith {["None of your squad is in reach of a boat."] call ANC_fnc_notice};
    if (count ANC_squadBoats == 1) exitWith {[ANC_squadBoats select 0] call ANC_fnc_boardSquad};
    private _labels = ANC_squadBoats apply {
        if (_x isEqualTo _mine) then {format ["This boat  -  %1", getText (configOf _x >> "displayName")]} else {
            if (isNull _mine) then {format ["%1  -  %2 m", getText (configOf _x >> "displayName"), round (([player, _x] call ANC_fnc_hullDist) max 0)]} else {[_mine, _x] call ANC_fnc_boatLabel}
        }
    };
    ["Board which boat?", _labels, {
        params ["_i"];
        private _b = ANC_squadBoats param [_i, objNull];
        if (!isNull _b) then {[_b] call ANC_fnc_boardSquad};
    }] call ANC_fnc_listMenu;
};
if (!alive _b) exitWith {};
if ((locked _b) >= 2) exitWith {["That boat is locked."] call ANC_fnc_notice};
private _ai = [_b] call ANC_squadReach;
if (count _ai == 0) exitWith {if (!_again) then {["None of your squad is in reach of that boat."] call ANC_fnc_notice}};
ANC_squadBoat = _b;
ANC_squadList = _ai;	// (MK) the whole squad in reach - the menu pages past 8 (it stopped at 8, and Everyone sent only those)
ANC_squadGo = {
    params ["_b", "_men"];
    if (isNull _b || {!alive _b}) exitWith {};
    private _free = (fullCrew [_b, "", true]) select {isNull (_x select 0)};
    private _seats = (_free select {(toLower (_x select 1)) == "commander" && {(_x select 3) isEqualTo [] || {!(_b lockedTurret (_x select 3))}}})
        + (_free select {(toLower (_x select 1)) in ["gunner", "turret"] && {!(_x param [4, false])} && {!(_b lockedTurret (_x select 3))}})
        + (_free select {((toLower (_x select 1)) == "cargo" && {!(_b lockedCargo (_x select 2))}) || {(toLower (_x select 1)) == "turret" && {_x param [4, false]} && {!(_b lockedTurret (_x select 3))}}});
    private _left = [];
    {
        private _u = _x;
        if (alive _u && {!((vehicle _u) isEqualTo _b)}) then {
            if (_seats isEqualTo []) then {_left pushBack (name _u)} else {
                private _s = _seats deleteAt 0;
                [_u] orderGetIn false;
                moveOut _u;
                [{(vehicle (_this select 0)) isEqualTo (_this select 0)}, {
                    params ["_u", "_b", "_s"];
                    _s params ["", "_role", "_ci", "_tp"];
                    switch (toLower _role) do {
                        case "cargo": {_u assignAsCargoIndex [_b, _ci]; _u moveInCargo [_b, _ci]};
                        default {if (_tp isEqualTo []) then {_u assignAsCommander _b; _u moveInCommander _b} else {_u assignAsTurret [_b, _tp]; _u moveInTurret [_b, _tp]}};
                    };
                    [_u] orderGetIn true;
                }, [_u, _b, _s], 2] call CBA_fnc_waitUntilAndExecute;
            };
        };
    } forEach _men;
    if (_left isNotEqualTo []) then {[format ["No seat left on that boat for: %1.", _left joinString ", "]] call ANC_fnc_notice};
};
[getText (configOf _b >> "displayName"), ["Everyone"] + (ANC_squadList apply {name _x}), {
    params ["_i"];
    private _b = ANC_squadBoat;
    if (isNull _b) exitWith {};
    if (_i == 0) exitWith {[_b, ANC_squadList] call ANC_squadGo};
    private _u = ANC_squadList param [_i - 1, objNull];
    if (isNull _u) exitWith {};
    [_b, [_u]] call ANC_squadGo;
    [{_this call ANC_fnc_boardSquad}, [_b, true], 1] call CBA_fnc_waitAndExecute;
}, "Board - who goes across?", 1] call ANC_fnc_listMenu;
