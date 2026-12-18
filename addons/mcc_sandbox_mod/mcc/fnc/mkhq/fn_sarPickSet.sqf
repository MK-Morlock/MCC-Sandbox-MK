/*
	MCCMK_fnc_sarPickSet - (server) (MK) the drop-off point a player clicked for his rescue (MCCMK_fnc_sarPickLocal):
	[player, position]. Kept on him for MCCMK_fnc_sarRun to read when it heads for land; only from his own computer, and
	only a point on land.
*/
params [["_u", objNull], ["_p", []]];
if (!isServer || {isNull _u}) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != (owner _u)}) exitWith {};
if !(_p isEqualType [] && {(count _p) >= 2} && {(_p select 0) isEqualType 0} && {(_p select 1) isEqualType 0}) exitWith {};
private _c = [_p select 0, _p select 1, 0];
if (surfaceIsWater _c) exitWith {};
_u setVariable ["MCCMK_sarDrop", _c];
if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK rescue: %1 chose the drop-off at grid %2", name _u, mapGridPosition _c]};
