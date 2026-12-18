if !(["MCCMK_unitSwitchMode", 1] call MCCMK_fnc_featureOn) exitWith {[_this, "MCCMK_unitSwitchMode", 1, "MCCMK_fnc_unitSwitchInit"] spawn MCCMK_fnc_featureWait};
if (!hasInterface) exitWith {};
if (!isNil "MCCMK_usStarted") exitWith {};
MCCMK_usStarted = true;
[] spawn {
    waitUntil {sleep 1; !isNull player};
    MCCMK_switchPrev = player;
    addMissionEventHandler ["PlayerViewChanged", {
        params ["_oldUnit", "_newUnit"];
        if (_oldUnit != _newUnit) then {[] spawn MCCMK_fnc_unitSwitched};
    }];
};
