params ["_load", "_heli", ["_smoke", false], ["_appr", false], ["_orderId", 0], ["_drop", []], ["_how", ""]];
sleep 3;
if (isNull _load) exitWith {};
private _away = (allPlayers findIf {alive _x && {!(_x isKindOf "HeadlessClient_F")} && {!(_x in _heli)}}) >= 0;
private _onLoad = _smoke && {!_appr || {_away}};
if (_onLoad) then {(_load getVariable ["MCCMK_slingSmokeCol", "SmokeShellGreen"]) createVehicle (getPos _load)};	//(MK) in its chosen colour
if !(missionNamespace getVariable ["MCCMK_slingMark", false]) exitWith {};
private _p0 = getPosATL _load;
private _m = createMarker [format ["MCCMK_slDrop_%1_%2", round time, floor (random 100000)], _p0];
_m setMarkerShape "ICON";
_m setMarkerType "hd_dot";
_m setMarkerColor "ColorCIV";
waitUntil {sleep 5; isNull _load || {!alive _load} || {(_load distance2D _p0) > 100}};
sleep 300;
deleteMarker _m;
