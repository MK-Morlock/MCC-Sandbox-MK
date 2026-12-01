params ["_u", ["_only", ""]];
if (isNull _u || {isNil "MCCMK_unitActs"}) exitWith {};
{
    private _k = _x;
    if (_only == "" || {_k == _only}) then {
        {
            if (_x isEqualType []) then {[_u, _x select 1] call BIS_fnc_holdActionRemove} else {_u removeAction _x};
        } forEach (_u getVariable ["MCCMK_ua_" + _k, []]);
        _u setVariable ["MCCMK_ua_" + _k, nil];
    };
} forEach MCCMK_unitActs;
