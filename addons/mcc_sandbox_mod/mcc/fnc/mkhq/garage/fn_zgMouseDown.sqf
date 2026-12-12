/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["", "_button", "_mouseX", "_mouseY"];

if (_button > 1) exitWith {};
MCCMK_zgMouseButtons set [_button, [_mouseX, _mouseY]];
