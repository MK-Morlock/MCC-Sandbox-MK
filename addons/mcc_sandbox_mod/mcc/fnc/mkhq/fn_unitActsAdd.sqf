params ["_u", ["_only", ""]];
if (isNull _u || {isNil "MCCMK_unitActs"}) exitWith {};
{
    private _k = _x;
    if (_only == "" || {_k == _only}) then {
        [_u, _k] call MCCMK_fnc_unitActsRemove;
        _u setVariable ["MCCMK_ua_" + _k, [_u] call _y];
    };
} forEach MCCMK_unitActs;
if (isNil {_u getVariable "MCCMK_uaRespawnEH"}) then {
    _u setVariable ["MCCMK_uaRespawnEH", _u addEventHandler ["Respawn", {
        params ["_new", "_old"];
        _new setVariable ["MCCMK_uaRespawnEH", _thisEventHandler];
        if (!isNull _old) then {
            [_old] call MCCMK_fnc_unitActsRemove;
            {if (!isNil {_old getVariable _x}) then {_new setVariable [_x, _old getVariable _x, true]}} forEach ["MCC_valorPoints", "MCCMK_defaultLoadout", "MCCMK_lastVALoadout"];
        };
        [_new] call MCCMK_fnc_unitActsAdd;
    }]];
};
