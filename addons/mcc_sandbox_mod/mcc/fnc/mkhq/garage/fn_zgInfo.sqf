/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

private _display = findDisplay 10511;
private _vehicleConfig = configOf MCCMK_zgCenter;

private _ctrlInfoName = _display displayCtrl 351;
private _displayName = getText (_vehicleConfig >> "displayName");
_ctrlInfoName ctrlSetText _displayName;

private _ctrlInfoAuthor = _display displayCtrl 352;
private _authorName = getText (_vehicleConfig >> "author");
_authorName = if (_authorName == "") then {localize "STR_Author_Unknown"} else {format [localize "STR_Format_Author_Scripted", _authorName]};
_ctrlInfoAuthor ctrlSetText _authorName;

private _ctrlDLC = _display displayCtrl 354;
private _ctrlDLCBackground = _display displayCtrl 353;
private _vehicleDLC = getText (_vehicleConfig >> "DLC");
private _dlcParams = if (_vehicleDLC != "") then {modParams [_vehicleDLC, ["name", "logo", "logoOver"]]} else {[]};

if ((_dlcParams param [1, ""]) != "") then {
	_dlcParams params ["_name", "_logo", "_logoOver"];

	_ctrlDLC ctrlSetText _logo;
	_ctrlDLC ctrlSetTooltip _name;

	_ctrlDLC ctrlAddEventHandler ["MouseExit", format ["(_this select 0) ctrlSetText '%1'", _logo]];
	_ctrlDLC ctrlAddEventHandler ["MouseEnter", format ["(_this select 0) ctrlSetText '%1'", _logoOver]];
} else {
	_ctrlDLC ctrlSetFade 1;
	_ctrlDLC ctrlCommit 0;

	_ctrlDLCBackground ctrlSetFade 1;
	_ctrlDLCBackground ctrlCommit 0;
};
