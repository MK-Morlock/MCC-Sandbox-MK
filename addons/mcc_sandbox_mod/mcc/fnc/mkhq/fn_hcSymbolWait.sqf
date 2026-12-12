/*
	MCCMK_fnc_hcSymbolWait - (the commander's machine) waits until a new commandable group has its Military Symbols icon,
	then marks it ready for High Command - Arma's High Command tooltip reads that icon without checking (HC_GUI_stat.sqf).
*/
params [["_g", grpNull, [grpNull]]];
if (isNull _g || {!hasInterface}) exitWith {};
_g spawn {
	waitUntil {sleep 0.5; isNull _this || {!isNil {_this getVariable "BIS_MARTA_ICON_TYPE"}}};
	if (!isNull _this) then {_this setVariable ["MCCMK_hcSym", getPlayerUID player, true]};
};
