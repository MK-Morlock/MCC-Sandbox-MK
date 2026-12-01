if (!isServer) exitWith {};
MCCMK_mccWatchIsMod = {
    params ["_o"];
    (_o isKindOf "Module_F") && {((toLower (typeOf _o)) select [0, 4]) isEqualTo "mcc_"}
};
MCCMK_mccWatchFound = ((allMissionObjects "Module_F") findIf {[_x] call MCCMK_mccWatchIsMod}) != -1;
if (!MCCMK_mccWatchFound) then {
    MCCMK_mccWatchEH = addMissionEventHandler ["EntityCreated", {
        params ["_e"];
        if ([_e] call MCCMK_mccWatchIsMod) then {MCCMK_mccWatchFound = true};
    }];
};
if (!MCCMK_mccWatchFound && {!(missionNamespace getVariable ["MCCMK_outsideMCC", false])}) then {
    ["INFO", "mccWatch", "waiting for MCC to be used (MCC MK extras outside MCC missions: off)"] call MCC_fnc_log;
};
[] spawn {
    waitUntil {
        MCCMK_mccWatchFound
        || {(missionNamespace getVariable ["mcc_missionmaker", ""]) != ""}
        || {([west, east, resistance, civilian] findIf {((missionNamespace getVariable ["MCC_server", objNull]) getVariable [format ["CP_commander%1", _x], ""]) != ""}) != -1}
        || {sleep 5; false}
    };
    if (!isNil "MCCMK_mccWatchEH") then {
        removeMissionEventHandler ["EntityCreated", MCCMK_mccWatchEH];
        MCCMK_mccWatchEH = nil;
    };
    MCCMK_mccUsed = true;
    publicVariable "MCCMK_mccUsed";
    ["INFO", "mccWatch", "MCC in use - features starting (found by: %1)", [["console login or side commander", "MCC module"] select MCCMK_mccWatchFound]] call MCC_fnc_log;
};
