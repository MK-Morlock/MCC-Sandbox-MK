/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

if (isNil "MCCMK_zgActive") exitWith {};
MCCMK_zgActive = nil;

private _display = findDisplay 10511;
_display closeDisplay 2;

MCCMK_zgMouseButtons = nil;
MCCMK_zgInterfaceShown = nil;
MCCMK_zgVisionMode = nil;

removeMissionEventHandler ["Draw3D", MCCMK_zgCamDraw3D];
MCCMK_zgCamDraw3D = nil;

deleteVehicle MCCMK_zgCamHelper;
MCCMK_zgCamHelper = nil;

MCCMK_zgCamera cameraEffect ["terminate", "back"];
camDestroy MCCMK_zgCamera;
MCCMK_zgCamera = nil;

if (MCCMK_zgCuratorCam isNotEqualTo [] && {!isNull curatorCamera}) then {
	MCCMK_zgCuratorCam params ["_position", "_dirAndUp"];
	curatorCamera cameraEffect ["internal", "back"];
	curatorCamera setPosASL _position;
	curatorCamera setVectorDirAndUp _dirAndUp;
	cameraEffectEnableHUD true;
};

{if (!isNull _x) then {_x ctrlShow true}} forEach MCCMK_zgHidden;
MCCMK_zgHidden = [];

if (MCCMK_zgMode == "zeus") then {
	MCCMK_zgCenter = nil;
};
