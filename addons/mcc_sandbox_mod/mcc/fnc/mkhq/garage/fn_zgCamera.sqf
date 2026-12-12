/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

if (isNil "MCCMK_zgCenter" || {isNull MCCMK_zgCenter} || {isNil "MCCMK_zgCamHelper"}) exitWith {};

[MCCMK_zgCamHelper, [MCCMK_zgCamYaw + 180, -MCCMK_zgCamPitch, 0]] call BIS_fnc_setObjectRotation;
MCCMK_zgCamHelper attachTo [MCCMK_zgCenter, MCCMK_zgHelperPos];

MCCMK_zgCamera setPos (MCCMK_zgCamHelper modelToWorld [0, -MCCMK_zgCamDistance, 0]);
MCCMK_zgCamera setVectorDirAndUp [vectorDir MCCMK_zgCamHelper, vectorUp MCCMK_zgCamHelper];
