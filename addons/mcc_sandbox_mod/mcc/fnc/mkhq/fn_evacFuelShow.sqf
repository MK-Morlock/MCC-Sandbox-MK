params [["_where", "mcc", [""]]];
if (!hasInterface) exitWith {};
disableSerialization;
private _cc = _where == "cc";
private _d = if (_cc) then {findDisplay 2993} else {uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull]};
if (isNull _d) exitWith {};
private _list = missionNamespace getVariable [format ["MCC_evacVehicles_%1", if (_cc) then {playerSide} else {call MCC_fnc_evacSide}], []];
private _evac = _list param [lbCurSel (_d displayCtrl ([42, 9103] select _cc)), objNull];
private _fuel = "-";
private _ammo = "-";
if (!isNull _evac && {alive _evac}) then {
	_fuel = format ["%1%2", round (100 * (fuel _evac)), "%"];
	private _have = 0;
	private _max = 0;
	{
		_x params ["_mag", "", "_cnt"];
		private _m = getNumber (configFile >> "CfgMagazines" >> _mag >> "count");
		if (_m > 0) then {_have = _have + _cnt; _max = _max + _m};
	} forEach (magazinesAllTurrets _evac);
	private _armed = false;
	{
		{
			private _sim = toLower getText (configFile >> "CfgWeapons" >> _x >> "simulation");
			private _w = toLower _x;
			if (!(_sim in ["cmlauncher"]) && {(_w find "horn") < 0} && {(_w find "smokelauncher") < 0} && {(_w find "cmflare") < 0}) exitWith {_armed = true};
		} forEach (_evac weaponsTurret _x);
		if (_armed) exitWith {};
	} forEach ((allTurrets [_evac, true]) + [[-1]]);
	_ammo = if (!_armed) then {"Unarmed"} else {format ["%1%2", if (_max <= 0) then {0} else {round (100 * _have / _max)}, "%"]};
};
if (_cc) then {
	(_d displayCtrl 94814) ctrlSetText format ["Fuel %1     Ammo %2", _fuel, _ammo];
} else {
	(_d displayCtrl 94812) ctrlSetText _fuel;
	(_d displayCtrl 94813) ctrlSetText _ammo;
};
