params [["_t", objNull, [objNull, grpNull]]];
if (isNull _t) exitWith {};
_t setVariable ["MCC_canbecontrolled", true, true];
if ((missionNamespace getVariable ["MCCMK_allowNoUpkeep", false]) && {missionNamespace getVariable ["MCCMK_spawnNoUpkeep", false]}) then {
	private _g = if (_t isEqualType grpNull) then {_t} else {group _t};
	_g setVariable ["MCCMK_noUpkeep", true, true];
};
