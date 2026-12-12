params ["_u", ["_old", objNull]];
private _types = [
    ["GetInMan", "MCC_rsEnableDriversPilotsEH"],
    ["killed", "MCC_EH_Killed"],
    ["HandleHeal", "MCC_EH_HandleHeal"],
    ["InventoryOpened", "MCC_EH_InventoryOpened"],
    ["Respawn", "MCC_EH_Respawn"],
    ["HandleRating", "MCC_EH_HandleRating"],
    ["firedMan", "MCC_EH_firedMan"]
];
{
    private _w = _x;
    if (!isNull _w) then {
        {
            _x params ["_t", "_v"];
            private _i = _w getVariable [_v, -1];
            if (_i >= 0) then {_w removeEventHandler [_t, _i]};
            _w setVariable [_v, nil];
        } forEach _types;
    };
} forEach [_old, _u];
if (isNull _u) exitWith {};

_u setVariable ["MCC_rsEnableDriversPilotsEH", _u addEventHandler ["GetInMan", {_this spawn MCC_fnc_allowedDrivers}]];

_u setVariable ["MCC_EH_Killed", _u addEventHandler ["killed", {[player] execVM MCC_path + "mcc\general_scripts\save_gear.sqf";}]];

_u setVariable ["MCC_EH_HandleHeal", _u addEventHandler ["HandleHeal", {
    _this spawn {
        params ["_unit", "_healer"];
        if ((_unit != _healer) && (missionNamespace getVariable ["CP_activated", false])) then {
            [getPlayerUID _healer, 200, "For Healing"] remoteExec ["MCC_fnc_addRating", _healer, false];
        };
        if (missionNamespace getVariable ["MCC_medicSystemEnabled", false]) then {
            _unit setVariable ["MCC_medicBleeding", 0, true];
            if (!isplayer _healer) then {
                _unit setVariable ["MCC_medicUnconscious", false, true];
            };
        };
    };
    if (missionNamespace getVariable ["MCC_medicSystemEnabled", false]) then {0} else {false};
}]];

_u setVariable ["MCC_EH_InventoryOpened", _u addEventHandler ["InventoryOpened", {
    params ["", ["_container", objNull], ["_container2", objNull]];
    private _blocked = ({!isNull _x && {_x getVariable ["MCC_vaultNoInventory", false]}} count [_container, _container2]) > 0;
    if (_blocked) then {systemChat "This is a vault/shop - trade through the MCC menu."};
    _blocked
}]];

_u setVariable ["MCC_EH_Respawn", _u addEventHandler ["Respawn", {
    params ["_unit", "_corpse"];
    if (!isNull _corpse) then {
        {_unit setVariable [_x, _corpse getVariable [_x, -1]]} forEach ["MCC_rsEnableDriversPilotsEH", "MCC_EH_Killed", "MCC_EH_HandleHeal", "MCC_EH_InventoryOpened", "MCC_EH_Respawn", "MCC_EH_HandleRating", "MCC_EH_firedMan"];
    };
    if (missionNameSpace getVariable ["MCC_TRAINING", true]) then {
        [] spawn MCC_fnc_startLocations;
    } else {
        cutText ["You Died...", "BLACK OUT", 2];
        player setCaptive true;
        if (isnil "MCC_deadGroup") then {MCC_deadGroup = createGroup civilian; publicVariable "MCC_deadGroup"};
        [player] join MCC_deadGroup;
        player attachto [MCC_respawnAnchor, [2,2,2]];
        [] execVM MCC_path + "spectator\specta.sqf";
    };
}]];

_u setVariable ["MCC_EH_HandleRating", _u addEventHandler ["HandleRating", {_this spawn MCC_fnc_handleRating}]];

_u setVariable ["MCC_EH_firedMan", _u addEventHandler ["firedMan", {
    if !(call MCCMK_fnc_mccActive) exitWith {};
    if (_this select 5 in (missionNamespace getvariable ["MCC_breacingAmmo", []])) then {
        private _object = cursorTarget;
        private _tempArray = [_object] call MCC_fnc_isDoor;
        private _animation = _tempArray select 1;
        private _phase = _tempArray select 2;
        private _closed = _tempArray select 3;
        if (_closed) then {
            _object animate [_animation, _phase];
        };
    };
    if ((_this select 5) in (missionNamespace getvariable ["MCC_nonLeathalAmmo", []])) then {
        private _unit = cursorTarget;
        if (_unit isKindof "CAManBase" && ((_this select 0) distance _unit < 30)) then {
            deleteVehicle (_this select 6);
            [_unit, 5] remoteExec ["MCC_fnc_stunBehav", _unit];
        };
    };
}]];
