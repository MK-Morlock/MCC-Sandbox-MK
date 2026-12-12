/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["", "_scroll"];

boundingBoxReal MCCMK_zgCenter params ["_vehicleP1", "_vehicleP2"];
private _distanceMax = (_vehicleP1 vectorDistance _vehicleP2) * 1.5;
private _distanceMin = _distanceMax * 0.15;

MCCMK_zgCamDistance = _distanceMin max (MCCMK_zgCamDistance - _scroll / 10) min _distanceMax;
