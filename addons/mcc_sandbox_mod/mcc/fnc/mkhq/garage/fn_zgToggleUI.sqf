/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

private _display = findDisplay 10511;
private _visible = !MCCMK_zgInterfaceShown;

{
	private _ctrl = _display displayCtrl _x;
	_ctrl ctrlShow _visible;
} forEach [340, 350, 310, 311, 320, 321, 330, 331, 312, 322, 332];

MCCMK_zgInterfaceShown = _visible;
