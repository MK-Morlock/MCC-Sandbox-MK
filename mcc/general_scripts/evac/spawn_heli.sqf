private _type = "";
private _entry = configNull;
private _side = 0;
private _gunnersGroup = grpNull;
private _evac = objNull;
private _evac_p = objNull;
private _turretPath = "";
private _isCargo = [];
private _index = 0;

params ["_heliType", "_pos"];

evac_p_type = getText (configFile >> "CfgVehicles" >> _heliType >> "crew");
_side =  getNumber (configFile >> "CfgVehicles" >> _heliType >> "side");
switch (_side) do	{
	case 0:					//east
		{
			_side = east;
		};

	case 1:					//west
		{
			_side = west;
		};

	case 2:					//GUR
		{
			_side = resistance;
		};

	case 3:					//Civilian
		{
			_side = civilian;
		};
	};

_evac = _heliType createVehicle [_pos select 0, _pos select 1, 500]; 				//spawn heli
if (missionNamespace getVariable ["MCC_debug", false]) then {
	[_evac] spawn {
		params ["_v"];
		private _c = configFile >> "CfgVehicles" >> typeOf _v;
		["INFO", "evac colour", "%1 (%2) spawned: textures on it %3 | config: textureList %4, hiddenSelectionsTextures %5, texture sets %6", [typeOf _v, getText (_c >> "displayName"), getObjectTextures _v, getArray (_c >> "textureList"), getArray (_c >> "hiddenSelectionsTextures"), ("true" configClasses (_c >> "TextureSources")) apply {configName _x}]] call MCC_fnc_log;
		sleep 5;
		if (!isNull _v) then {["INFO", "evac colour", "%1 5 s later: textures on it %2", [typeOf _v, getObjectTextures _v]] call MCC_fnc_log};
	};
};
if (surfaceIsWater _pos) then
{
	_evac setposasl _pos;
}
else
{
	_evac setposatl _pos;
};

evac_group = creategroup _side; 											//Create side for the pilot's group
_evac_p = evac_group createUnit [evac_p_type, _pos, [], 0, "NONE"];			//spawn pilot
evac_group setbehaviour "stealth";
evac_group setcombatmode "yellow";
_evac_p assignAsDriver _evac; 												//Move the pilot in
_evac_p moveindriver _evac;
group _evac setBehaviour "CARELESS";

_gunnersGroup = creategroup _side;											 //Create gunners group
_gunnersGroup setbehaviour "combat";										//Make the gunners aggresive
_gunnersGroup setcombatmode "yellow";
_type = typeOf _evac;														//Find turrets
_entry = configFile >> "CfgVehicles" >> _type;
_turrets = [_entry >> "turrets"] call BIS_fnc_returnVehicleTurrets;			//All turrets were found, now spawn crew for them
_path = [];
private _i = 0;
_index = 0;

while {_i < (count _turrets)} do
{
	private _turretIndex = _turrets select _i;
	private _thisTurret = _path + [_turretIndex];
	_turretPath = configName ((configFile >> "CfgVehicles" >> _type >> "turrets") Select _index);

	_isCargo = ["cargo",tolower _turretPath] call BIS_fnc_inString;
	if (isNull (_evac turretUnit _thisTurret) && !_isCargo) then
	{
		_unit = _gunnersGroup createUnit [evac_p_type, _pos, [], 0, "NONE"]; //Spawn unit into this turret, if empty.
		_unit moveInTurret [_evac, _thisTurret];
	};
	_i = _i + 2;
	_index = _index + 1;
};

_evac setVariable ["MCC_evacStartPos", getposATL _evac, true];
MCC_evacVehicles set [count MCC_evacVehicles, _evac];
publicvariable "MCC_evacVehicles";

{_x addCuratorEditableObjects [[_evac],false]} forEach allCurators;