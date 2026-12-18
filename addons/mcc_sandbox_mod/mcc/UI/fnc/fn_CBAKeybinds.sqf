//===============================================================MCC_fnc_CBAKeybinds===================================================================================
// Handle CBA keybinds
//=====================================================================================================================================================================
//MCC
["MCCMK", "openMCC", ["Open MCC", "Open MCC main console"], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (isNull (findDisplay 312))) then {[nil,nil,nil,nil,0] execVM format ["%1mcc\dialogs\mcc_PopupMenu.sqf",MCC_path];true}}, {}, [211, [false,true,false]],false] call cba_fnc_addKeybind;

//Commander console
["MCCMK", "commanderConsole", ["Commander Console", "Player must be its side's commander"], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (isNull (findDisplay 312))) then {[nil,nil,nil,nil,1] execVM format ["%1mcc\dialogs\mcc_PopupMenu.sqf",MCC_path];true}}, {}, [207, [false,true,false]],false] call cba_fnc_addKeybind;

//T2T
["MCCMK", "t2t", ["Teleport to Team", ""], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (isNull (findDisplay 312)) && {call MCCMK_fnc_mccActive}) then {[objNull] execVM format["%1mcc\general_scripts\mcc_SpawnToPosition.sqf",MCC_path];true}}, {}, [20, [false,false,true]],false] call cba_fnc_addKeybind;

["MCCMK", "switchUnit", ["Switch to selected squad member", "Select one AI squad member with an F key, then press this to take control of him. Press it again in him to switch back."], {if !(["MCCMK_unitSwitchMode", 1] call MCCMK_fnc_featureOn) exitWith {false}; private _sel = (groupSelectedUnits player) - [player]; [if ((count _sel) == 1) then {_sel select 0} else {objNull}] call MCCMK_fnc_switchToUnit; true}, {}, [22, [false,true,false]],false] call cba_fnc_addKeybind;

//Squad dialog
["MCCMK", "squadDialog", ["Squad Management", ""], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (isNull (findDisplay 312))) then {[nil,nil,nil,nil,2] execVM format ["%1mcc\dialogs\mcc_PopupMenu.sqf",MCC_path];true}}, {}, [25, [false,false,false]],false] call cba_fnc_addKeybind;

//SQL PDA
["MCCMK", "sqlPDA", ["Squad Leader PDA", "Player must be team leader"], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (isNull (findDisplay 312))) then {[nil,nil,nil,nil,3] execVM format ["%1mcc\dialogs\mcc_PopupMenu.sqf",MCC_path];true}}, {}, [209, [false,true,false]],false] call cba_fnc_addKeybind;

//Interaction
["MCCMK", "interactionKey", ["Interaction", "Interact with objects/units in MCC"], {if (missionNameSpace getVariable ["MCC_interaction",false] && (isNull (findDisplay 312)) && {call MCCMK_fnc_mccActive}) then {[false] call MCC_fnc_CBAInteractionKeybind}}, {[true] call MCC_fnc_CBAInteractionKeybind}, [219, [false,false,false]],false] call cba_fnc_addKeybind;

//Self Interaction
["MCCMK", "selfInteraction", ["Interaction Self", ""], {if ((missionNameSpace getVariable ["MCC_interaction",false]) && (player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (isNull (findDisplay 312)) && {call MCCMK_fnc_mccActive}) then {[player] spawn MCC_fnc_interactSelf;true}}, {(uiNamespace getVariable ["MCC_INTERACTION_MENU",displayNull]) closeDisplay 1;MCC_interactionKey_down = false;true}, [219, [false,true,false]],false] call cba_fnc_addKeybind;

//Vault
["MCCMK", "vaultOver", ["Climb Over", "Climb over obstacles"], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (missionNameSpace getVariable ["MCC_coverVault",true]) && !(player getVariable ["MCC_vaultOver",false]) && (player getVariable ["MCC_wallAhead",""]) != "" && (isNull (findDisplay 312))) then {[] spawn MCC_fnc_vault;true}}, {}, [47, [false,false,true]],false] call cba_fnc_addKeybind;

//Switch weapon 1 - Primary/handgun
["MCCMK", "switchWeapon1", ["Switch Weapons 1: Primary/handgun", ""], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (missionNamespace getvariable ["MCC_quickWeaponChange",false])) then {[2] spawn MCC_fnc_weaponSelect;true}}, {}, [2, [true,false,false]],false] call cba_fnc_addKeybind;

//Switch weapon 2 - Launcher
["MCCMK", "switchWeapon2", ["Switch Weapons 2: Launcher", ""], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (missionNamespace getvariable ["MCC_quickWeaponChange",false])) then {[3] spawn MCC_fnc_weaponSelect;true}}, {}, [3, [true,false,false]],false] call cba_fnc_addKeybind;

//Switch weapon 3 - Grenade
["MCCMK", "switchWeapon3", ["Switch Weapons 3: Grenades", ""], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (missionNamespace getvariable ["MCC_quickWeaponChange",false])) then {[4] spawn MCC_fnc_weaponSelect;true}}, {}, [4, [true,false,false]],false] call cba_fnc_addKeybind;

//Switch weapon 4 - Primary/handgun
["MCCMK", "switchWeapon4", ["Switch Weapons 4: Utility", ""], {if ((player getVariable ["cpReady",true]) && !(player getvariable ["MCC_medicUnconscious",false]) && (missionNamespace getvariable ["MCC_quickWeaponChange",false])) then {[5] spawn MCC_fnc_weaponSelect;true}}, {}, [5, [true,false,false]],false] call cba_fnc_addKeybind;
