/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["_vehicle"];

if (isNil "MCCMK_zgDataCache") then {
	MCCMK_zgDataCache = createHashMap;
};

private _vehicleType = typeOf _vehicle;
private _vehicleData = MCCMK_zgDataCache getOrDefault [_vehicleType, []];

if (_vehicleData isEqualTo []) then {
	private _vehicleConfig = configFile >> "CfgVehicles" >> _vehicleType;
	private _vehicleFaction = faction _vehicle;

	{
		private _entries = [];

		{
			private _displayName = getText (_x >> "displayName");
			private _factions = getArray (_x >> "factions");

			if (
				_displayName != ""
				&& {getNumber (_x >> "scope") == 2 || {!isNumber (_x >> "scope")}}
				&& {_factions isEqualTo [] || {_factions findIf {_x == _vehicleFaction} > -1}}
			) then {
				_entries pushBack [configName _x, _displayName];
			};
		} forEach configProperties [_x, "isClass _x", true];

		_vehicleData pushBack _entries;
	} forEach [_vehicleConfig >> "animationSources", _vehicleConfig >> "textureSources"];

	MCCMK_zgDataCache set [_vehicleType, _vehicleData];
};

+_vehicleData
