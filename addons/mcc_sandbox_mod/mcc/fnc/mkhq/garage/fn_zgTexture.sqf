/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["_ctrlListTextures", "_selectedIndex"];

for "_i" from 0 to (lbSize _ctrlListTextures - 1) do {
	_ctrlListTextures lbSetPicture [_i, "\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_unchecked_ca.paa"];
};

_ctrlListTextures lbSetPicture [_selectedIndex, "\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_checked_ca.paa"];

[MCCMK_zgCenter, [_ctrlListTextures lbData _selectedIndex, 1], false] call MCCMK_fnc_zgApply;
