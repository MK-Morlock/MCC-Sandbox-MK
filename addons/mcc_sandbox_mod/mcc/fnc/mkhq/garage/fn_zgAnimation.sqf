/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["_ctrlListAnimations", "_selectedIndex"];

private _value = 1 - (_ctrlListAnimations lbValue _selectedIndex);
_ctrlListAnimations lbSetValue [_selectedIndex, _value];
_ctrlListAnimations lbSetPicture [_selectedIndex, ["\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_unchecked_ca.paa", "\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_checked_ca.paa"] select _value];

private _animations = [];
for "_i" from 0 to (lbSize _ctrlListAnimations - 1) do {
	_animations pushBack (_ctrlListAnimations lbData _i);
	_animations pushBack (_ctrlListAnimations lbValue _i);
};

[MCCMK_zgCenter, false, _animations] call MCCMK_fnc_zgApply;
