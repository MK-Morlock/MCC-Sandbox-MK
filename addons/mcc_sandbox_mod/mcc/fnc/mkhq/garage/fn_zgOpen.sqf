/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params [["_vehicle", objNull, [objNull]], ["_mode", "zeus", [""]], ["_parent", displayNull, [displayNull]]];

if (isNull _vehicle || {isNull _parent} || {!isNil "MCCMK_zgActive"}) exitWith {false};
MCCMK_zgActive = true;

MCCMK_zgCenter = _vehicle;
MCCMK_zgMode = _mode;
MCCMK_zgHidden = [];
if (_mode == "zeus") then {
	{if (!isNull _x) then {MCCMK_zgHidden append ((allControls _x) select {ctrlShown _x})}} forEach [_parent, findDisplay 312];
	{_x ctrlShow false} forEach MCCMK_zgHidden;
};

if (isNil "MCCMK_zgTab") then {MCCMK_zgTab = -1};
if (isNil "MCCMK_zgHelperPos") then {MCCMK_zgHelperPos = [0, 0, -1]};
if (isNil "MCCMK_zgCamDistance") then {MCCMK_zgCamDistance = 100};
if (isNil "MCCMK_zgCamPitch") then {MCCMK_zgCamPitch = 15};
if (isNil "MCCMK_zgCamYaw") then {MCCMK_zgCamYaw = -45};

_parent createDisplay "MCCMK_RscGarage";

MCCMK_zgCuratorCam = if (isNull curatorCamera) then {[]} else {[getPosASL curatorCamera, [vectorDir curatorCamera, vectorUp curatorCamera]]};

MCCMK_zgMouseButtons = [[], []];
MCCMK_zgInterfaceShown = true;
MCCMK_zgVisionMode = 0;

[] call MCCMK_fnc_zgInfo;
[] call MCCMK_fnc_zgPopulate;

[MCCMK_zgTab, true] call MCCMK_fnc_zgTab;

if (_mode == "zeus") then {
	private _vehicleType = typeOf _vehicle;
	if (((curatorSelected select 0) findIf {_x != _vehicle && {typeOf _x == _vehicleType}}) == -1) then {
		private _ctrlButtonApply = findDisplay 10511 displayCtrl 341;
		_ctrlButtonApply ctrlSetTooltip "No other vehicles of the same type selected.";
		_ctrlButtonApply ctrlEnable false;
	};
} else {
	[true] call MCCMK_fnc_zgApplyAll;
};

MCCMK_zgCamHelper = "Logic" createVehicleLocal [0, 0, 0];
MCCMK_zgCamHelper attachTo [_vehicle, MCCMK_zgHelperPos];

MCCMK_zgCamera = "camera" camCreate ASLtoAGL getPosASL _vehicle;
MCCMK_zgCamera cameraEffect ["internal", "back"];
MCCMK_zgCamera camPrepareFocus [-1, -1];
MCCMK_zgCamera camPrepareFov 0.35;
MCCMK_zgCamera camCommitPrepared 0;

showCinemaBorder false;

[nil, 0] call MCCMK_fnc_zgMouseZ;

MCCMK_zgCamDraw3D = addMissionEventHandler ["Draw3D", {call MCCMK_fnc_zgCamera}];
true
