if (missionNamespace getVariable ["MCCMK_ancStarted", false]) exitWith {};
MCCMK_ancStarted = true;
MCCMK_ancRun = true;
call ANC_fnc_driftInit;
if (hasInterface) then {call ANC_fnc_postInit};
if (isServer) then {{[_x] call ANC_fnc_boatInitLine} forEach (vehicles select {_x isKindOf "Ship"})};
