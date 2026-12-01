if (isNil "MCCMK_trgmModeVal") then {
    MCCMK_trgmModeVal = if ((allMissionObjects "TRGM2MK_ModuleMain") isEqualTo []) then {0} else {[1, 2] select ((allMissionObjects "MCC_Module_campaignInit") isNotEqualTo [])};
    if (MCCMK_trgmModeVal > 0) then {
        ["INFO", "TRGM2MK", "%1", [["", "TRGM2MK scenario: cleanup and squad rearm left to TRGM2MK", "TRGM2MK and MCC campaign modules: MCC MK takes precedence (TRGM2MK's kept bodies protected)"] select MCCMK_trgmModeVal]] call MCC_fnc_log;
    };
};
MCCMK_trgmModeVal
