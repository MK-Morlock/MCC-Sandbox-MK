/*
	(MK) MCCMK_fnc_mwView3D - the Mission Generator's Shift + right-click on its map: the 3D view
	(fnc\mkhq\altView\MCCMK_altView.sqf) on the unit whose icon is nearest the click (within a few pixels) - the pilot /
	driver of the vehicle he is in. The Mission Generator and the MCC console under it close while the view is open, and
	both open again when it is left (right-click / Esc), the map where it was. Run scheduled.
	[map control clicked, click x, click y] -> nothing
*/
disableSerialization;
params [["_map", controlNull, [controlNull]], ["_sx", 0, [0]], ["_sy", 0, [0]]];
if (isNull _map || {missionNamespace getVariable ["MCCMK_av_on", false]}) exitWith {};
private _u = objNull;
private _best = 0.02;
{
	private _d = [_sx, _sy] distance2D (_map ctrlMapWorldToScreen (getPosATL (vehicle _x)));
	if (_d < _best) then {_best = _d; _u = _x};
} forEach (allUnits select {alive _x && {_x != player}});
if (isNull _u) exitWith {["Shift + right-click on a unit's icon for the 3D view."] call MCCMK_fnc_hint};
// the view's script, once
if (isNil "MCCMK_fnc_avOpen") then {
	[] execVM ((missionNamespace getVariable ["MCC_path", "\mcc_sandbox_mod\"]) + "mcc\fnc\mkhq\altView\MCCMK_altView.sqf");
	private _t = time + 10;
	waitUntil {!isNil "MCCMK_fnc_avOpen" || {time > _t}};
};
if (isNil "MCCMK_fnc_avOpen") exitWith {["3D View could not be started."] call MCCMK_fnc_hint};
if ((vehicle _u) != _u) then {_u = [group _u] call MCCMK_fnc_avTarget};
if (isNull _u || {!alive _u}) exitWith {};
if ((commandingMenu select [0, 5]) == "RscHC") then { showCommandingMenu ""; };
// the map - its centre and zoom - kept, to be put back
(ctrlPosition _map) params ["_mx", "_my", "_mw", "_mh"];
private _mapPos = _map ctrlMapScreenToWorld [_mx + _mw / 2, _my + _mh / 2];
private _mapScale = ctrlMapScale _map;
// the windows out of the way, the view on, and both back once it is left
while {dialog} do {closeDialog 0; uiSleep 0.05};
private _tg = time + 2;
waitUntil {uiSleep 0.05; (isNull (findDisplay 2989) && {isNull (findDisplay 2994)}) || {time > _tg}};
uiSleep 0.5;
MCCMK_av_reqView = cameraView;
[_u] spawn MCCMK_fnc_avOpen;
private _t = time + 5;
waitUntil {(missionNamespace getVariable ["MCCMK_av_on", false]) || {time > _t}};
["start", "3d", {missionNamespace getVariable ["MCCMK_av_unit", objNull]}] call MCCMK_fnc_vdFor;
waitUntil {uiSleep 0.25; !(missionNamespace getVariable ["MCCMK_av_on", false])};
["stop", "3d"] call MCCMK_fnc_vdFor;
uiSleep 0.3;
if (alive player && {!dialog}) then {
	[nil, nil, nil, nil, 0] execVM ((missionNamespace getVariable ["MCC_path", "\mcc_sandbox_mod\"]) + "mcc\Dialogs\mcc_PopupMenu.sqf");
	private _t2 = time + 5;
	waitUntil {uiSleep 0.1; !isNull ((uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]) displayCtrl 9000) || {time > _t2}};
	uiSleep 1;
	if (isNull (findDisplay 2994)) exitWith {};
	createDialog ("MCCMWDialog" call MCC_fnc_dialogName);
	_t2 = time + 5;
	waitUntil {uiSleep 0.1; !isNull ((findDisplay 2989) displayCtrl 9000) || {time > _t2}};
	uiSleep 0.5;
	if (_mapScale > 0) then {
		{
			private _m2 = (findDisplay 2989) displayCtrl _x;
			if (!isNull _m2) then {_m2 ctrlMapAnimAdd [0, _mapScale, _mapPos]; ctrlMapAnimCommit _m2};
		} forEach [9000, 9010];
	};
};
