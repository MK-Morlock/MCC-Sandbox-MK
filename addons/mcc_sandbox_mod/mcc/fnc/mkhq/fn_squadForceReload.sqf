params ["_unit"];

if (isNull _unit) exitWith {};

private _muzzle = currentMuzzle _unit;
private _magazine = currentMagazine _unit;

if (_muzzle != "" && {_magazine != ""}) then {
	_unit reload [_muzzle, _magazine];
} else {
	_unit playAction "reloadMagazine";
};
