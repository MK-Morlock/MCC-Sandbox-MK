if ((missionNamespace getVariable ["MCCMK_srRefreshBusy", false]) || {missionNamespace getVariable ["TRGM2_AmmoRefreshBusy", false]}) exitWith {
    if (isNil "MCCMK_switchWait") then {
        MCCMK_switchWait = [] spawn {
            waitUntil {sleep 0.1; !(missionNamespace getVariable ["MCCMK_srRefreshBusy", false]) && {!(missionNamespace getVariable ["TRGM2_AmmoRefreshBusy", false])}};
            sleep 0.5;
            MCCMK_switchWait = nil;
            [] call MCCMK_fnc_unitSwitched;
        };
    };
};
private _old = missionNamespace getVariable ["MCCMK_switchPrev", objNull];
private _new = player;
if (isNull _new || {_old isEqualTo _new}) exitWith {};
MCCMK_switchPrev = _new;
if (isNull _old || {!alive _old} || {(group _old) != (group _new)}) exitWith {
    ["INFO", "team switch", "control moved from %1 to %2 - not a switch within the squad (respawn, or another group): nothing moved", [if (isNull _old) then {"nobody"} else {name _old}, name _new]] call MCC_fnc_log;
};

private _g = group _new;
if ((leader _g) != _new) then {
    if (local _g) then {_g selectLeader _new} else {[_g, _new] remoteExec ["selectLeader", 0, false]};
};

[_old] call MCCMK_fnc_unitActsRemove;
private _r = _old getVariable ["MCCMK_uaRespawnEH", -1];
if (_r isEqualType 0 && {_r >= 0}) then {_old removeEventHandler ["Respawn", _r]};
_old setVariable ["MCCMK_uaRespawnEH", nil];
[_new] call MCCMK_fnc_unitActsAdd;

{
    private _i = _old getVariable [_x, -1];
    if (_i isEqualType 0 && {_i >= 0}) then {_old removeAction _i};
    _old setVariable [_x, nil];
} forEach ["MCC_actionRespawnTent", "MCC_actionCommander", "MCC_actionMCCMain"];
{
    private _i = _old getVariable [_x, -1];
    if (_i isEqualType 0 && {_i >= 0}) then {_old removeAction _i};
    _old setVariable [_x, -1];
} forEach ["MCCMK_srActBox", "MCCMK_srActSelfDef", "MCCMK_srActSelfVA", "MCCMK_srActVABox"];
[] spawn MCC_fnc_handleAddaction;

[_new, _old] call MCCMK_fnc_playerHandlers;

if (!isNil {_old getVariable "MCC_valorPoints"}) then {_new setVariable ["MCC_valorPoints", _old getVariable "MCC_valorPoints", true]};

["INFO", "team switch", "%1 -> %2, now squad leader; actions moved: %3 MK groups, MCC menu actions and player handlers; Valor %4 carried over", [name _old, name _new, count (missionNamespace getVariable ["MCCMK_unitActs", createHashMap]), _new getVariable ["MCC_valorPoints", 50]]] call MCC_fnc_log;
