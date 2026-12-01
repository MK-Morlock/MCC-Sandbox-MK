params ["_load", "_heli", ["_smoke", false], ["_appr", false], ["_orderId", 0], ["_drop", []], ["_how", ""]];
sleep 3;
if (isNull _load) exitWith {};
private _away = (allPlayers findIf {alive _x && {!(_x isKindOf "HeadlessClient_F")} && {!(_x in _heli)}}) >= 0;
private _onLoad = _smoke && {!_appr || {_away}};
if (_onLoad) then {"SmokeShellGreen" createVehicle (getPos _load)};
if (missionNamespace getVariable ["MCC_debug", false]) then {
	["INFO", "MCC_fnc_evacMove", "order %1: sling load - %2 set down at %3 (%4)%5 | smoke ticked %6, at the drop point on approach %7, on the load %8 | marker %9", [
		_orderId, typeOf _load, mapGridPosition _load, _how,
		if (count _drop > 1) then {format [", %1 m from the point", round (_load distance2D _drop)]} else {""},
		_smoke, _appr, _onLoad, missionNamespace getVariable ["MCCMK_slingMark", false]
	]] call MCC_fnc_log;
};
if !(missionNamespace getVariable ["MCCMK_slingMark", false]) exitWith {};
private _p0 = getPosATL _load;
private _m = createMarker [format ["MCCMK_slDrop_%1_%2", round time, floor (random 100000)], _p0];
_m setMarkerShape "ICON";
_m setMarkerType "hd_dot";
_m setMarkerColor "ColorCIV";
waitUntil {sleep 5; isNull _load || {!alive _load} || {(_load distance2D _p0) > 100}};
sleep 300;
deleteMarker _m;
