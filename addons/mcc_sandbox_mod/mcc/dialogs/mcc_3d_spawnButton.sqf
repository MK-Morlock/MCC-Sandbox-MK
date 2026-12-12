private _h = [1] execVM format ["%1mcc\pop_menu\spawn_group3d.sqf", MCC_path];
waitUntil {scriptDone _h};
if (!(missionNamespace getVariable ["MCC_3D_menu", false])) then {closeDialog 0};
