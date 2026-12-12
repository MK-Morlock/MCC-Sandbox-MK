/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

private _display = findDisplay 10511;

private _vehicleData = [MCCMK_zgCenter] call MCCMK_fnc_zgVehData;
_vehicleData params ["_vehicleAnimations", "_vehicleTextures"];

private _fnc_addToList = {
	params ["_ctrlList", "_configName", "_displayName", "_isChecked"];

	if (_isChecked isEqualType false) then {_isChecked = parseNumber _isChecked};

	private _index = _ctrlList lbAdd _displayName;
	_ctrlList lbSetData [_index, _configName];
	_ctrlList lbSetValue [_index, _isChecked];
	_ctrlList lbSetTooltip [_index, _displayName];
	_ctrlList lbSetPicture [_index, ["\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_unchecked_ca.paa", "\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_checked_ca.paa"] select _isChecked];
};

private _ctrlListAnimations = _display displayCtrl 312;
{
	_x params ["_configName", "_displayName"];

	private _isChecked = round (MCCMK_zgCenter animationPhase _configName);
	[_ctrlListAnimations, _configName, _displayName, _isChecked] call _fnc_addToList;
} forEach _vehicleAnimations;

private _ctrlListTextures = _display displayCtrl 322;
private _sourcesConfig = configOf MCCMK_zgCenter >> "textureSources";
private _currentTextures = getObjectTextures MCCMK_zgCenter apply {toLower _x};
{
	_x params ["_configName", "_displayName"];

	private _configTextures = getArray (_sourcesConfig >> _configName >> "textures");
	private _isChecked = true;
	if (count _configTextures == count _currentTextures) then {
		{if !((_currentTextures select _forEachIndex) in toLower _x) exitWith {_isChecked = false}} forEach _configTextures;
	} else {
		_isChecked = false;
	};

	[_ctrlListTextures, _configName, _displayName, _isChecked] call _fnc_addToList;
} forEach _vehicleTextures;

{
	_x ctrlSetFontHeight (0.8 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25));
} forEach [_ctrlListAnimations, _ctrlListTextures];
