params [["_vehicle", objNull, [objNull]], ["_level", 1, [0]], ["_pylonsOnly", false, [false]], ["_pylonMags", [], [[]]]];
if (isNull _vehicle) exitWith {};

private _cfgMags = configFile >> "CfgMagazines";
if (_pylonMags isEqualTo []) then {_pylonMags = getPylonMagazines _vehicle;};

{
	private _mag = _x;
	if (_mag != "") then {
		private _full = getNumber (_cfgMags >> _mag >> "count");
		private _total = round (({_x == _mag} count _pylonMags) * _full * _level);
		{
			if (_x == _mag) then {
				private _rounds = 0 max _total min _full;
				_total = _total - _rounds;
				[_vehicle, [_forEachIndex + 1, _rounds]] remoteExec ["setAmmoOnPylon", _vehicle];
			};
		} forEach _pylonMags;
	};
} forEach (_pylonMags arrayIntersect _pylonMags);

if (_pylonsOnly) exitWith {};

{
	private _path = _x;
	private _gunner = if (_path isEqualTo [-1]) then {driver _vehicle} else {_vehicle turretUnit _path};
	private _target = if (isNull _gunner) then {_vehicle} else {_gunner};
	private _mags = _vehicle magazinesTurret _path;
	{
		private _mag = _x;
		if !(_mag in _pylonMags || {_mag == "Laserbatteries"}) then {
			private _full = getNumber (_cfgMags >> _mag >> "count");
			private _n = {_x == _mag} count _mags;
			private _total = round (_n * _full * _level);
			[_vehicle, [_mag, _path]] remoteExec ["removeMagazinesTurret", _target];
			for "_i" from 1 to _n do {
				[_vehicle, [_mag, _path, 0 max _total min _full]] remoteExec ["addMagazineTurret", _target];
				_total = _total - _full;
			};
		};
	} forEach (_mags arrayIntersect _mags);
} forEach ((allTurrets _vehicle) + [[-1]]);
