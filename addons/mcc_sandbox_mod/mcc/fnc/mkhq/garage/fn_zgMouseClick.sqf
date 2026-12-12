/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["", "_button"];

if (_button == 1 || {!MCCMK_zgInterfaceShown}) exitWith {
	[] call MCCMK_fnc_zgToggleUI;
};

if (_button == 0 && {MCCMK_zgInterfaceShown} && {MCCMK_zgTab != -1} && {MCCMK_zgMouseButtons isEqualTo [[], []]}) exitWith {
	[-1] call MCCMK_fnc_zgTab;
};
