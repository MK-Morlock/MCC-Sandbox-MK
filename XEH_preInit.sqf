#include "mcc\settings\uiSettings.sqf"
#include "mcc\settings\generalSettings.sqf"
#include "mcc\settings\RSSettings.sqf"
#include "mcc\settings\mechanicsSettings.sqf"
#include "mcc\settings\medicalSettings.sqf"
#include "mcc\settings\radioSettings.sqf"
#include "mcc\settings\gaiaSettings.sqf"
#include "mcc\settings\MWSettings.sqf"
#include "mcc\settings\commanderConsoleSettings.sqf"
#include "mcc\settings\respawnSettings.sqf"
#include "mcc\settings\classesSettings.sqf"

//Medic system
#include "mcc\medic\XEH_preinit.sqf"

//(MK) 3D View: its keys, at game start - so they can be set from the main menu (Configure Addons > MCCMK) before any mission
call compile preprocessFileLineNumbers "\mcc_sandbox_mod\mcc\fnc\mkhq\altView\MCCMK_altViewKeys.sqf";
