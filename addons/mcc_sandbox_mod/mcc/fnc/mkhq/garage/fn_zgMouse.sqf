/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["", "_mouseX", "_mouseY"];
MCCMK_zgMouseButtons params ["_mouseLMB", "_mouseRMB"];

if (_mouseLMB isNotEqualTo []) then {
	_mouseLMB params ["_mouseLMBX", "_mouseLMBY"];

	private _deltaX = _mouseLMBX - _mouseX;
	private _deltaY = _mouseLMBY - _mouseY;
	MCCMK_zgMouseButtons set [0, [_mouseX, _mouseY]];

	boundingBoxReal MCCMK_zgCenter params ["_vehicleP1", "_vehicleP2"];
	_vehicleP1 params ["_vehicleX1", "_vehicleY1", "_vehicleZ1"];
	_vehicleP2 params ["_vehicleX2", "_vehicleY2", "_vehicleZ2"];
	private _vehicleSize = sqrt ([_vehicleX1, _vehicleY1] distance [_vehicleX2, _vehicleY2]);

	MCCMK_zgHelperPos = [MCCMK_zgHelperPos, _deltaX * _vehicleSize, MCCMK_zgCamYaw - 90] call BIS_fnc_relPos;
	MCCMK_zgHelperPos = [
		[0, 0, ((MCCMK_zgHelperPos select 2) - _deltaY * _vehicleSize) max _vehicleZ1 min _vehicleZ2],
		([0,0,0] distance2D MCCMK_zgHelperPos) min _vehicleSize,
		[0,0,0] getDir MCCMK_zgHelperPos
	] call BIS_fnc_relPos;

	MCCMK_zgHelperPos set [2, (MCCMK_zgHelperPos select 2) max (_vehicleZ1 + 0.2)];
};

if (_mouseRMB isNotEqualTo []) then {
	_mouseRMB params ["_mouseRMBX", "_mouseRMBY"];

	private _deltaX = (_mouseRMBX - _mouseX) * 0.75;
	private _deltaY = (_mouseRMBY - _mouseY) * 0.75;
	MCCMK_zgMouseButtons set [1, [_mouseX, _mouseY]];

	MCCMK_zgHelperPos = [
		[0, 0, MCCMK_zgHelperPos select 2],
		[0,0,0] distance2D MCCMK_zgHelperPos,
		([0,0,0] getDir MCCMK_zgHelperPos) - _deltaX * 360
	] call BIS_fnc_relPos;
	MCCMK_zgCamYaw = MCCMK_zgCamYaw - _deltaX * 360;
	MCCMK_zgCamPitch = (MCCMK_zgCamPitch - _deltaY * 100) max -89 min 89;
};
