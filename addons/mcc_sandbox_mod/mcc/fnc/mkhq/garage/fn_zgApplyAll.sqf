/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params [["_refresh", false]];

if (MCCMK_zgMode != "zeus") exitWith {
	private _modes = ["This spawn only", "Future spawns", "Existing and future"];
	private _m = profileNamespace getVariable ["MCCMK_garageSpawnMode", 1];
	if !(_m isEqualType 0) then {_m = 1};
	if (!_refresh) then {
		_m = (_m + 1) % 3;
		profileNamespace setVariable ["MCCMK_garageSpawnMode", _m];
		saveProfileNamespace;
	};
	private _ctrl = findDisplay 10511 displayCtrl 341;
	_ctrl ctrlSetText (_modes select _m);
	_ctrl ctrlSetTooltip "Click to change who gets this paint and these parts:\nThis spawn only - the next one spawned from the MCC console or 3D Editor.\nFuture spawns - every one spawned from the MCC console or 3D Editor, kept between missions.\nExisting and future - also those the MCC console or 3D Editor has already spawned.";
};

(MCCMK_zgCenter call BIS_fnc_getVehicleCustomization) params ["_texture", "_animations"];

private _vehicleType = typeOf MCCMK_zgCenter;

{
	if (typeOf _x isEqualTo _vehicleType) then {
		[_x, _texture, _animations, true] remoteExec ["BIS_fnc_initVehicle", _x];
	};
} forEach (curatorSelected select 0);
