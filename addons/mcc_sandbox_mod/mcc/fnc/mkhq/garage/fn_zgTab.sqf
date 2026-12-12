/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["_selectedTab", ["_forced", false]];

if (!_forced && {_selectedTab == MCCMK_zgTab}) then {
	_selectedTab = -1;
};

private _display = findDisplay 10511;

{
	private _ctrl = _display displayCtrl _x;
	_ctrl ctrlSetFade parseNumber (_selectedTab == -1);
	_ctrl ctrlCommit 0;
} forEach [330, 331];

private _ctrlEmpty = _display displayCtrl 332;
_ctrlEmpty ctrlSetFade 1;
_ctrlEmpty ctrlCommit 0;

{
	private _active = _selectedTab == _forEachIndex;
	private _fade = parseNumber !_active;
	private _fadeTime = [0, 0.15] select (_active && {!_forced});

	private _ctrlBackground = _display displayCtrl (_x - 1);
	_ctrlBackground ctrlSetFade _fade;
	_ctrlBackground ctrlCommit _fadeTime;

	private _ctrlList = _display displayCtrl (_x + 1);
	_ctrlList ctrlEnable _active;
	_ctrlList ctrlSetFade _fade;
	_ctrlList ctrlCommit _fadeTime;

	if (_active) then {
		_ctrlEmpty ctrlSetFade (lbSize _ctrlList min 1);
		_ctrlEmpty ctrlCommit _fadeTime;
	};
} forEach [311, 321];

MCCMK_zgTab = _selectedTab;
