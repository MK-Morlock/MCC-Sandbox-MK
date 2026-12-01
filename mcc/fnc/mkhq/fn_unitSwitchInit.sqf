if !(call MCCMK_fnc_mccActive) exitWith {_this spawn {waitUntil {sleep 2; call MCCMK_fnc_mccActive}; _this call MCCMK_fnc_unitSwitchInit}};
if (!hasInterface) exitWith {};
[] spawn {
    waitUntil {sleep 1; !isNull player};
    MCCMK_switchPrev = player;
    addMissionEventHandler ["PlayerViewChanged", {
        params ["_oldUnit", "_newUnit"];
        if (_oldUnit != _newUnit) then {[] spawn MCCMK_fnc_unitSwitched};
    }];
};
