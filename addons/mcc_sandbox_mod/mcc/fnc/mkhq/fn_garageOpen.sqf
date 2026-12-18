/*
	MCCMK_fnc_garageOpen - (client, spawned) the Virtual Garage for ONE class, from the MCC console's Spawn or Evac panel:
	[class]. MCC MK's garage (MCCMK_fnc_zgOpen, based on the Zeus Enhanced garage), opened on a
	local copy of that vehicle stood nearby - only its paint and parts can be changed. Its button chooses who gets them:
	this spawn only, future spawns, or existing and future. The MCC
	console is closed while it is open and opened again after (it reopens on the panel that was open).
	It opens showing the look already saved for that class.
	What it is left with is kept in the profile for that class (MCCMK_garage - between missions) and sent to the server
	(MCCMK_fnc_garageSync): every time that class is spawned from these panels it has that paint and those parts
	(MCCMK_fnc_garageApply).
*/
params [["_cls", "", [""]], ["_panel", -1], ["_from", ""]];
// (MK) nothing to change: no paint choice and no parts - not opened at all
private _cfgV = configFile >> "CfgVehicles" >> _cls;
private _fac = getText (_cfgV >> "faction");
private _fnCount = {params ["_c"]; {getText (_x >> "displayName") != "" && {getNumber (_x >> "scope") == 2 || {!isNumber (_x >> "scope")}} && {private _f = getArray (_x >> "factions"); _f isEqualTo [] || {_fac in _f}}} count configProperties [_c, "isClass _x", true]};
private _nTex = [_cfgV >> "TextureSources"] call _fnCount;
private _nAnim = [_cfgV >> "AnimationSources"] call _fnCount;
if (_nTex < 2 && {_nAnim == 0}) exitWith {[format ["%1 is not customisable in the garage", getText (_cfgV >> "displayName")]] call MCCMK_fnc_hint};
if (_cls == "" || {!isClass (configFile >> "CfgVehicles" >> _cls)} || {!(_cls isKindOf "AllVehicles")} || {_cls isKindOf "CAManBase"}) exitWith {["Garage: no vehicle chosen"] call MCCMK_fnc_hint};
if (!isNil "MCCMK_garageBusy") exitWith {};
MCCMK_garageBusy = true;
private _name = getText (configFile >> "CfgVehicles" >> _cls >> "displayName");
// the console closed (reopened after)
private _hadConsole = !isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]);
while {dialog} do {closeDialog 0};
uiSleep 0.2;
// (MK) where the garage stands its vehicle (local to this machine only); the view distance 150 m while it is open, put back after
private _vdOld = [viewDistance, getObjectViewDistance select 0];
setViewDistance 150;
setObjectViewDistance 150;
// (the garage puts its vehicle on the surface under its spot, whatever height is given, so: flat open LAND as far as
// possible from every unit, found as it opens; local to this machine - nobody else
// sees it)
private _units = allUnits select {alive _x};
private _best = []; private _bd = -1;
for "_k" from 1 to 40 do {
	if (_bd > 1000) exitWith {};	// (good enough: over 1 km from every unit - no need to try all 40)
	private _q = [random worldSize, random worldSize, 0];
	if (!surfaceIsWater _q) then {
		private _f = [_q, 0, 300, 20, 0, 0.1, 0] call BIS_fnc_findSafePos;	// (gradient 0.1 - fairly flat, not on a hill)
		if ((count _f) >= 2 && {!surfaceIsWater _f} && {((ATLToASL [_f select 0, _f select 1, 0]) isFlatEmpty [-1, -1, 0.15, 12, 0, false]) isNotEqualTo []}) then {
			private _d = if (_units isEqualTo []) then {1e9} else {selectMin (_units apply {_x distance2D _f})};
			if (_d > _bd) then {_bd = _d; _best = _f};
		};
	};
};
if (_best isEqualTo []) then {_best = [getPos player, 0, 1500, 15, 0, 0.3, 0] call BIS_fnc_findSafePos};
private _v = _cls createVehicleLocal [_best select 0, _best select 1, 0];
_v setPos [_best select 0, _best select 1, 0];
_v allowDamage false;
_v lock 2;
//(MK) the look already saved for this class (paint and parts) is put on first, so the garage opens showing it - it
// opened on the default look and, closed again, saved that over the old one
private _saved = (profileNamespace getVariable ["MCCMK_garage", createHashMap]);
if (_saved isEqualType createHashMap) then {
	private _lk = _saved getOrDefault [toLower _cls, []];
	if (_lk isEqualType [] && {count _lk >= 2}) then {[_v, _lk select 0, _lk select 1] call BIS_fnc_initVehicle};
};
uiSleep 0.5;
MCCMK_garageOpen = true;
private _out = [];
if !([_v, "console", findDisplay 46] call MCCMK_fnc_zgOpen) then {
	["Garage: it did not open"] call MCCMK_fnc_hint;
} else {
	waitUntil {uiSleep 0.2; isNil "MCCMK_zgActive"};
	if (!isNull _v) then {
		private _cz = [_v] call BIS_fnc_getVehicleCustomization;
		_out = [_cz select 0, _cz select 1];
	};
};
MCCMK_zgCenter = nil;
if (!isNull _v) then {deleteVehicle _v};
[] spawn {uiSleep 1; MCCMK_garageOpen = false};
setViewDistance (_vdOld select 0);
setObjectViewDistance (_vdOld select 1);
// kept (profile, between missions) and sent to the server
if (_out isNotEqualTo []) then {
	private _mode = profileNamespace getVariable ["MCCMK_garageSpawnMode", 1];
	if !(_mode isEqualType 0) then {_mode = 1};
	if (_mode == 0) then {
		[[[toLower _cls, _out]], "next"] remoteExec ["MCCMK_fnc_garageSync", 2];
		//(MK) a copy here too, for the 3D editor's preview (used up when that class is next spawned from here - MCCMK_fnc_garageNextUsed)
		if (isNil "MCCMK_garageNextLocal") then {MCCMK_garageNextLocal = createHashMap};
		MCCMK_garageNextLocal set [toLower _cls, _out];
		[format ["Garage: %1 - this spawn only", _name]] call MCCMK_fnc_hint;
	} else {
		private _store = profileNamespace getVariable ["MCCMK_garage", createHashMap];
		if !(_store isEqualType createHashMap) then {_store = createHashMap};
		_store set [toLower _cls, _out];
		profileNamespace setVariable ["MCCMK_garage", _store];
		saveProfileNamespace;
		[[[toLower _cls, _out]], ["", "all"] select (_mode == 2)] remoteExec ["MCCMK_fnc_garageSync", 2];
		if (_mode == 1) then {[format ["Garage: %1 - future spawns", _name]] call MCCMK_fnc_hint};
	};
};
MCCMK_garageBusy = nil;
if (_hadConsole) then {
	uiSleep 0.2;
	createDialog (["mcc_groupGen", "mcc_groupGenButtons"] select (profileNamespace getVariable ["MCC_consoleButtons", false]));
	// (MK) back to the panel it was opened from, with the class chosen again in it
	if (_panel >= 0) then {
		waitUntil {uiSleep 0.1; !isNull (uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull])};
		uiSleep 0.3;
		[_panel, true] execVM ((missionNamespace getVariable ["MCC_path", "\mcc_sandbox_mod\"]) + "mcc\general_scripts\groupGen\controlsHandle.sqf");
		uiSleep 0.6;
		[_from, _cls] call MCCMK_fnc_garageReselect;
	};
};
