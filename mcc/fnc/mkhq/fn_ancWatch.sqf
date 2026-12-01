if (isClass (configFile >> "CfgPatches" >> "Anchors_main") || {(missionNamespace getVariable ["MCCMK_anchorsMode", 1]) != 1}) exitWith {};
["MCCMK_ancStart", {call MCCMK_fnc_ancStart}] call CBA_fnc_addEventHandler;
if (!isServer) exitWith {};
[] spawn {
    waitUntil {
        sleep 5;
        ((missionNamespace getVariable ["mcc_missionmaker", ""]) != "")
        || {([west, east, resistance, civilian] findIf {((missionNamespace getVariable ["MCC_server", objNull]) getVariable [format ["CP_commander%1", _x], ""]) != ""}) != -1}
        || {((allMissionObjects "Module_F") findIf {((toLower (typeOf _x)) select [0, 4]) isEqualTo "mcc_"}) != -1}
    };
    MCCMK_ancRun = true;
    publicVariable "MCCMK_ancRun";
    ["MCCMK_ancStart", []] call CBA_fnc_globalEventJIP;
};
