/*
	MCCMK_fnc_sarPickLocal - (the caller's computer) (MK) where his rescue helicopter drops him off: [suggested position,
	what it is ("ship", "base" or "land")]. The map opens with the suggested spot marked; a click on land sets the drop-off
	point (MCCMK_fnc_sarPickSet), and closing the map without one keeps the suggestion. Nothing waits on him.
*/
params [["_sug", [0, 0, 0]], ["_kind", "land"]];
if (!hasInterface) exitWith {};
deleteMarkerLocal "MCCMK_sarDropSug";
private _mk = createMarkerLocal ["MCCMK_sarDropSug", _sug];
_mk setMarkerTypeLocal "mil_pickup";
_mk setMarkerColorLocal "ColorGreen";
_mk setMarkerTextLocal format ["Rescue drop-off (suggested: %1)", ["the ship", "your nearest base", "the nearest safe landing spot"] select ((["ship", "base", "land"] find _kind) max 0)];
if (!isNil "MCCMK_sarPickEH") then {removeMissionEventHandler ["MapSingleClick", MCCMK_sarPickEH]};
if (!isNil "MCCMK_sarMapEH") then {removeMissionEventHandler ["Map", MCCMK_sarMapEH]};
MCCMK_sarPickEH = addMissionEventHandler ["MapSingleClick", {
	params ["", "_pos"];
	if (surfaceIsWater _pos) exitWith {["Pick a point on land."] call MCCMK_fnc_hint};
	[player, _pos] remoteExec ["MCCMK_fnc_sarPickSet", 2];
	["Drop-off point set."] call MCCMK_fnc_hint;
	openMap false;
}];
// (MK) the map closed (after a click, or without one): both handlers and the marker gone
MCCMK_sarMapEH = addMissionEventHandler ["Map", {
	params ["_open"];
	if (_open) exitWith {};
	if (!isNil "MCCMK_sarPickEH") then {removeMissionEventHandler ["MapSingleClick", MCCMK_sarPickEH]};
	MCCMK_sarPickEH = nil;
	removeMissionEventHandler ["Map", _thisEventHandler];
	MCCMK_sarMapEH = nil;
	deleteMarkerLocal "MCCMK_sarDropSug";
}];
openMap true;
[_sug] spawn {
	params ["_s"];
	sleep 0.2;
	if (visibleMap) then {mapAnimAdd [0.5, 0.15, _s]; mapAnimCommit};
	if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK rescue: drop-off map for %1 - open %2, suggested spot at grid %3", name player, visibleMap, mapGridPosition _s]};
};
["Rescue: click on the map where it should drop you off - or close the map to use the suggested spot (green)."] call MCCMK_fnc_hint;
