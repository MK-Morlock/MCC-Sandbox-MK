if (isNil "MCCMK_trgmModeVal") then {
    MCCMK_trgmModeVal = if ((allMissionObjects "TRGM2MK_ModuleMain") isEqualTo []) then {0} else {[1, 2] select ((allMissionObjects "MCC_Module_campaignInit") isNotEqualTo [])};
};
MCCMK_trgmModeVal
