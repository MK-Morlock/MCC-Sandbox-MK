//===================================================================MCC_fnc_setEvac======================================================================================
//	Sets an empty ot AI vehicle into an ecav for a specific side
// Example:[_object, _side, _addGunners,_campaignEvac] remoteExec ["MCC_fnc_setEvac", false, false];
// Params:
//	_object:		OBJECT the evac vehicle can be empty
// 	_side: 			SIDE, Evac Side
// 	_addGunners: 	BOOLEAN, if true will spawn gunners to available vehicle's turrets
//	_campaignEvac: 	BOOLEAN if set to true the evac will respawn every day while the MCC campaign is running
//==============================================================================================================================================================================
private _gunnersGroup = grpNull;
private _side = west;
private _type = "";
private _entry = configNull;
private _turrets = [];
private _path = [];
private _pilotClass = "";
private _evacVehicles = [];
private _addGunners = false;
private _object = objNull;
private _pos = [];
_object =  _this param [0, objNull, [objNull]];
_side =  _this param [1, west];
_addGunners =  _this param [2, true, [true]];
_campaignEvac = _this param [3, false, [false]];

_pos = getpos _object;
_gunnersGroup = creategroup _side;											 //Create gunners group
_gunnersGroup setbehaviour "AWARE";										//Make the gunners aggresive
_gunnersGroup setcombatmode "red";
_type = typeOf _object;														//Find turrets
_entry = configFile >> "CfgVehicles" >> _type;
_pilotClass = getText (configFile >> "CfgVehicles" >> _type >> "crew");
// A Taru (a CSAT design): flown by the faction's own helicopter pilots, the side's vanilla pilot as a last resort.
// (MK) A spawned evac's whole crew is then set from the faction of a player on its side, further down.
if (((toLower _type) find "heli_transport_04") >= 0) then {_pilotClass = [_object getVariable ["MCCMK_evacFaction", ""], _side] call MCCMK_fnc_factionPilot};
_turrets = [_entry >> "turrets"] call BIS_fnc_returnVehicleTurrets;			//All turrets were found, now spawn crew for them
_path = [];

private _i = 0;
private _index = 0;
private _turretIndex = 0;
private _thisTurret = [];
private _isCargo = [];
private _turretPath = "";
private _unit = objNull;
_i = 0;
_index = 0;

//spawn driver if needed
if (isnull (driver _object)) then {
	_unit = (creategroup _side) createUnit [_pilotClass, _pos, [], 0, "NONE"];
	_unit assignAsDriver _object;
	_unit moveInDriver _object;
	(group _unit) setbehaviour "CARELESS";
	(group _unit) setcombatmode "yellow";
	_unit setSkill 1;
};

if (_addGunners) then {
	while {_i < (count _turrets)} do {
		_turretIndex = _turrets select _i;
		_thisTurret = _path + [_turretIndex];
		_turretPath = configName ((configFile >> "CfgVehicles" >> _type >> "turrets") Select _index);

		_isCargo = ["cargo",tolower _turretPath] call BIS_fnc_inString;
		if (isNull (_object turretUnit _thisTurret) && !_isCargo) then
		{
			_unit = _gunnersGroup createUnit [_pilotClass, _pos, [], 0, "NONE"]; //Spawn unit into this turret, if empty.
			_unit assignAsGunner _object;
			_unit moveInTurret [_object, _thisTurret];
			_unit setSkill 1;
		};
		_i = _i + 2;
		_index = _index + 1;
	};
};

[_object, _gunnersGroup] call MCC_fnc_evacGunners;
//(MK) a spawned evac is crewed from the faction pools, by the faction of a player on its side (MCCMK_fnc_crewFix) - as
// the Spawn panel's vehicles and the supports are; it kept the crew its class names (a CSAT aircraft: CSAT pilots).
// Each man then joins his own group again: a soldier made in another side's group keeps his own side until he does -
// the aircraft counted as an enemy's and could not be boarded.
if (_object getVariable ["MCCMK_evacSpawned", false]) then {[_object, _side] call MCCMK_fnc_crewFix};
{if (!isPlayer _x) then {[_x] joinSilent (group _x)}} forEach (crew _object);
//(MK) the co-pilot and gunner seats that have an AI in them now - the seats Res. Crew refills (MCC_fnc_evacDelete)
_object setVariable ["MCCMK_evacCrewSeats", (allTurrets [_object, false]) select {private _tu = _object turretUnit _x; alive _tu && {!isPlayer _tu}}, true];
//(MK) a landed evac helicopter's doors follow its passengers (MCCMK_fnc_heliDoorSeats)
if (isServer && {[_object] call MCCMK_fnc_evacFlies}) then {
	_object addEventHandler ["GetOut", {[_this select 0, false] call MCCMK_fnc_heliDoorSeats}];
	_object addEventHandler ["GetIn", {[_this select 0, true] call MCCMK_fnc_heliDoorSeats}];
};
_object setVariable ["MCC_evacStartPos", getposATL _object, true];
_object setVariable ["MCC_evacSide", _side, true];
//(MK) its name and ground control (MCCMK_fnc_evacGround) - from the MCC evac panel's Name box and tick if they came with it
// (every evac vehicle: cars and boats have a ground menu too)
["init", _object, _side] call MCCMK_fnc_evacGround;
if ([_object] call MCCMK_fnc_evacFlies) then {["add", _object] remoteExec ["MCCMK_fnc_evacMenu", 0, _object]} else {["refresh"] remoteExec ["MCCMK_fnc_evacGround", 0, _object]};	//(MK) a car's or boat's ground menu

_evacVehicles = missionNamespace getvariable [format ["MCC_evacVehicles_%1",_side],[]];
_evacVehicles pushBack _object;

missionNamespace setvariable ([format ["MCC_evacVehicles_%1",_side],_evacVehicles]);
publicvariable (format ["MCC_evacVehicles_%1",_side]);

{_x addCuratorEditableObjects [[_object],true]} forEach allCurators;

//If campaignEvac
if (_campaignEvac) then {
	private _varName = format ["MCC_campaignEvac_%1", _side];
	missionNamespace setVariable [_varName,[_object,_type,(if (surfaceIsWater _pos) then {getPosASL _object} else { getposATL _object}), direction _object]];
	publicvariable _varName;
};

//Wait until the evac is dead
[_object, _side, _gunnersGroup] spawn {
	params [["_object", objNull, [objNull]], ["_side", sideLogic, [sideLogic]], ["_gg", grpNull, [grpNull]]];
	private _displayName = getText (configFile >> "CfgVehicles" >> typeOf _object >> "displayname");
	private _crewU = (units _gg) select {!isPlayer _x};
	//(MK) and out of the list once it has had no live pilot for 30 s (a crewless one stayed listed and answered nothing)
	private _noPilot = -1;
	while {alive _object && {_noPilot < 0 || {(time - _noPilot) < 30}}} do {
		{
			if ((_x select 1) != "cargo" && {!(_x select 4)} && {!isPlayer (_x select 0)}) then {_crewU pushBackUnique (_x select 0)};
		} forEach (fullCrew _object);
		if (alive (driver _object)) then {_noPilot = -1} else {if (_noPilot < 0) then {_noPilot = time}};
		[_object] call MCCMK_fnc_evacCommander;
		sleep 2;
	};
	private _evacVehicles = (missionNamespace getVariable [format ["MCC_evacVehicles_%1", _side], []]) select {alive _x && {!(_x isEqualTo _object)}};
	missionNamespace setVariable [format ["MCC_evacVehicles_%1", _side], _evacVehicles];
	publicVariable (format ["MCC_evacVehicles_%1", _side]);
	if (!isNull _object) then {["MCCNotificationBad", ["Evac", format [["%1 Evac is down", "%1 Evac has lost its pilot"] select (alive _object), _displayName], ""]] remoteExec ["bis_fnc_showNotification", _side]};
	private _gone = [];
	private _kept = [];
	private _grps = [_gg];
	{
		private _u = _x;
		private _g = group _u;
		private _who = format ["%1 (%2)", name _u, typeOf _u];
		if (isPlayer _u || {((units _g) findIf {isPlayer _x}) >= 0}) then {
			_kept pushBack _who;
		} else {
			_gone pushBack _who;
			_grps pushBackUnique _g;
			if (vehicle _u != _u) then {moveOut _u};
			deleteVehicle _u;
		};
	} forEach (_crewU select {alive _x});
	sleep 1;
	{if ((count (units _x)) == 0) then {deleteGroup _x}} forEach (_grps select {!isNull _x});
};
