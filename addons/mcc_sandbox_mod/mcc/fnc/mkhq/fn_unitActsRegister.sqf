params ["_key", "_code"];
if (isNil "MCCMK_unitActs") then {MCCMK_unitActs = createHashMap};
MCCMK_unitActs set [_key, _code];
[_key] spawn {
    params ["_key"];
    waitUntil {sleep 1; !isNull player};
    [player, _key] call MCCMK_fnc_unitActsAdd;
};
