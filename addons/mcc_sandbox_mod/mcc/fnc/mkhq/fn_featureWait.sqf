params ["_args", "_var", "_def", "_fn"];
if ((missionNamespace getVariable [_var, _def]) == 1) then {
	waitUntil {sleep 2; ((missionNamespace getVariable [_var, _def]) != 1) || {call MCCMK_fnc_mccActive}};
};
if ([_var, _def] call MCCMK_fnc_featureOn) then {_args call (missionNamespace getVariable _fn)};
