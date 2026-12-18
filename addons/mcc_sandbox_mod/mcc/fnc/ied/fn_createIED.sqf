/*===================================================================MCC_fnc_createIED=================================================================================
 Create an IED mechnic (should run on server only).
	Example:

	[_this,_trapvolume,_IEDExplosionType,_IEDDisarmTime,_IEDJammable,_IEDTriggerType,_trapdistance,_iedside] spawn MCC_fnc_createIED

 Params:
 	_this:				OBJECT - the object that serve as the visual IED
 	_trapvolume:		STRING - explosion radius - "small","medium","large"
 	_IEDExplosionType:	INTEGER - explosion type:
 										0-deadly
 										1 - disabling (will cripple vehicles and soldiers but will not kill) 2 - Fake, will not or lightly wound soldiers.
 	_IEDDisarmTime		INTEGER - Time in second it will take to disarm the IED
 	_IEDJammable		BOOLEAN - true - if jammer vheicle (defined in MCC_IEDJammerVehicles) can jame this IED false if not
 	_IEDTriggerType		INTEGER - 	0- Proximity, will explode if unit from the targer side will move faster then a slow crouch,
 									1- radio will explode if unit from the targer side will get close to it, if assigned to spotter the spotter must be alive,
 									2- manual detontion, only mission maker
 	_trapdistance		INTEGER - Distance were target unit have to get close to the IED to set it off
 	_iedside			ARRAY - Array contains all the sides that will activate the IED [west, east, resistance, civilian]
=================================================================================================================================================================*/

//Made by Shay_Gman (c) 06.14
private _pos = [];
private _IEDJammable = true;
private _IEDTriggerType = 0;
private _trapdistance = 0;
private _iedside = [];
private _dummy = objNull;
private _ok = [];
private _iedDir = 0;
private _fnc_iedHandle = {};
private _time = 0;
disableSerialization;

if (!isServer) exitWIth {};

params [
		["_fakeIed",objNull,[objNull]],
		["_trapvolume","medium",["",[]]],
		["_IEDExplosionType",0,[0]],
		["_IEDDisarmTime",10,[0]],
		["_IEDJammable",true,[true]],
		["_IEDTriggerType",0,[0]],
		["_trapdistance",10,[0]],
		["_iedside",[west],[sideLogic,"",[]]]
	];

if (isNull _fakeIed) exitWith {if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log "MCC Sandbox Error: MCC_fnc_createIED object null "}};

_fnc_iedHandle = {
	private _nearObjects = [];
	private _dummyMarker = nil;
	private _armed = false;
	private _triggered = false;
	private _pos = [];
	private _IedExplosion = {};
	private _explode = false;
	private _effect = "";
	private _hidden = [];
	private _fakeIed = objNull;
	private _arrayTargets = false;
	private _arrayECM = [];
	private _mkBy = [];	//(MK) who set it off by coming near (for the log)

	params [
		["_dummy",objNull,[objNull]],
		["_trapvolume","medium",["",[]]],
		["_IEDExplosionType",0,[0]],
		["_IEDJammable",true,[true]],
		["_IEDTriggerType",0,[0]],
		["_trapdistance",10,[0]],
		["_iedside",[west],[[]]]
	];


	// Target classes that will triger the IED
	_armed 			= _dummy getvariable ["armed",true];		//Did the IED armed?
	_triggered 		= _dummy getvariable ["iedTrigered",false];	//Did the IED triggered?
	_fakeIed 		= _dummy getvariable ["fakeIed",objNull]; 	//The name of the fake IED object
	_explode 		= false; 									//Did the IED explode?

	_hidden = ["IEDLandSmall_Remote_Ammo","IEDLandBig_Remote_Ammo","IEDUrbanSmall_Remote_Ammo","IEDUrbanBig_Remote_Ammo"];

	//Proximity or radio
	while {alive _fakeIed
		   && (_dummy getvariable ["armed",true])
		   && !(_dummy getvariable ["iedTrigered",false])} do {
		sleep 0.4;

		if !(_IEDTriggerType in [2,4]) then	{
			_pos = getPos _dummy;
			if (count (_pos nearEntities [["CAManBase","LandVehicle","Air","Ship"], 500]) == 0) then {
				sleep 2.6;
			} else {
				private _jamDist = missionNamespace getVariable ["MCC_iedJammeDistance",80];
				_nearObjects = _pos nearEntities [["CAManBase","LandVehicle","Air","Ship"], _trapdistance + 5];
				_arrayTargets = (_nearObjects inAreaArray [_pos,_trapdistance,_trapdistance,0,false,1]) select {(speed _x > 5) && (side _x in _iedside)};
				_arrayECM = [];
				if ((count _arrayTargets > 0) || {count (_pos nearEntities [["LandVehicle","Air","Ship"], _jamDist]) > 0}) then {
					_arrayECM = _pos nearObjects _jamDist;
					_arrayECM = _arrayECM select {(_x getvariable ["MCC_ECM",false])};
				};

				{
					if (isEngineOn _x) then {
						[["a3\missions_f_beta\data\sounds\firing_drills\drill_start.wss", _x]] remoteExec ["playSound3D", _x];
					};
				} forEach _arrayECM;

				if (count _arrayTargets > 0) then {
					if (!_IEDJammable) then {
						_mkBy = +_arrayTargets; _dummy setvariable ["iedTrigered",true,true]
					} else {
						if (count _arrayECM <= 0) then {
							_mkBy = +_arrayTargets; _dummy setvariable ["iedTrigered",true,true];
						};
					};
				};
			};
		};
	};


	//delete IED marker
	_dummyMarker = _dummy getvariable "iedMarkerName";
	if (!isnil "_dummyMarker") then {
		["MCC_fnc_globalExecute", [2,compile format ["deletemarkerlocal '%1';",_dummyMarker]], 0, false] call MCC_fnc_secRemote;
	};

	_armed 		= _dummy getvariable ["armed",false];
	_triggered 	= _dummy getvariable ["iedTrigered",false];

	//Broadcast to fakeIED
	_fakeIed setvariable ["armed",_armed,true];
	_fakeIed setvariable ["iedTrigered",_triggered,true];

	//position of the IED
	_pos=[((getposATL _fakeIed) select 0),(getposATL _fakeIed) select 1,((getPosATL _fakeIed) select 2)];

	switch (_IEDExplosionType) do {
		case 0:	{
			_IedExplosion = MCC_fnc_IedDeadlyExplosion;
		};

		case 1: {
		   _IedExplosion = MCC_fnc_IedDisablingExplosion;
		};

		case 2: {
		   _IedExplosion = MCC_fnc_IedFakeExplosion;
		};

		case 3: {
		   _IedExplosion = {};
		};
	};

	//If triger epxplosion or destroyed
	if ((_armed && _triggered) || (!alive _fakeIed && _armed )) then{
		//(MK) debug: where this IED went off, and why
		["INFO", "ied", "IED at grid %1 went off - %2 | kind %3 (0 deadly, 1 disabling, 2 fake), %4, hidden in %5, %6 s after it was placed | within 30 m: %7", [
			mapGridPosition _pos,
			switch (true) do {
				case (_triggered && {_mkBy isNotEqualTo []}): {format ["set off by someone near: %1", _mkBy apply {format ["%1 (%2, %3 km/h)", typeOf _x, side _x, round (speed _x)]}]};
				case (_triggered): {"set off, but not by someone near - it was hit or shot, or set off by hand"};
				case (isNull _fakeIed): {"its object was deleted while it was armed"};
				default {"its object was destroyed while it was armed"};
			},
			_IEDExplosionType, _trapvolume, typeOf _fakeIed, round (time - (_dummy getVariable ["MCCMK_iedMadeAt", time])),
			((_pos nearEntities [["CAManBase", "LandVehicle", "Air", "Ship"], 30]) select [0, 5]) apply {format ["%1 (%2) %3 m", typeOf _x, side _x, round (_x distance2D _pos)]}
		]] call MCC_fnc_log;
		[_pos,_trapvolume] spawn _IedExplosion;
		_explode = true;
	};

	if (!_armed ) then {
		//If IED critical fail while trying to disarm it
		if (_triggered) then {
			_time = time + 30 ;

			waituntil {(_dummy getvariable ["iedTrigered",false]) || time > _time};

			if (_dummy getvariable ["iedTrigered",false]) then {
				["INFO", "ied", "IED at grid %1 went off - a failed disarm | kind %2, %3, hidden in %4", [mapGridPosition _pos, _IEDExplosionType, _trapvolume, typeOf _fakeIed]] call MCC_fnc_log;	//(MK) debug
				[_pos,_trapvolume] spawn _IedExplosion;
				_explode = true;
			};
		} else {
			if (typeOf _fakeIed in _hidden) then {deleteVehicle _fakeIed};
		};
	};

	sleep 0.2;
	if (_explode) then {
		//If IED is a car lets make it burn
		if (_fakeIed isKindOf "Car" || _fakeIed isKindOf "Wreck_Base") then {
			_fakeIed setdamage 1;
			_effect = "test_EmptyObjectForFireBig" createVehicle (getpos _fakeIed); [_effect] call MCCMK_fnc_genTag;
			_effect attachto [_fakeIed,[0,0,0]];
			_effect spawn
			{
				sleep (180 + random 360);
				while {!isnull (attachedTo _this)} do {detach _this};
				_nearObjects =  (getpos _this) nearObjects 3;
				{
					if (typeOf _x in ["test_EmptyObjectForFireBig","#particlesource","#lightpoint"]) then {deletevehicle _x};
				} foreach _nearObjects;
			};
		} else {
			if (str _IedExplosion != str {}) then {deletevehicle _fakeIed};
		};
	};

	//Delete helper
	sleep 2;
	[_dummy] spawn MCC_fnc_deleteHelper;

	//fail safe give the game enough time to read the variable from it before deleting it.
	sleep 1;
	if (typeOf _fakeIed in _hidden) then {deletevehicle _fakeIed};

	//Delete the dummyIED
	deletevehicle _dummy;
};

if (typeName _iedside == "STRING") then {
	_iedside = switch (tolower _iedside) do
				{
				   case "west":	{[west]};
				   case "east":	{[east]};
				   case "guer":	{[resistance]};
				   case "civ":	{[civilian]};
				   default {[west]};
				};
};

if (typeName _iedside == typeName sideLogic) then {_iedside = [_iedside]};

_pos 	= getposatl _fakeIed;
_iedDir =  getdir _fakeIed;

_dummy = createVehicle [MCC_dummy, _pos, [], 0, "NONE"]; [_dummy] call MCCMK_fnc_genTag;
_dummy setVariable ["MCCMK_iedMadeAt", time];	//(MK) when it was placed (for the log)

//If it is a mini-game
if (_IEDTriggerType >=3) then {
	_dummy setVariable ["MCC_isIEDMiniGame",true,true];
} else {
	if (MCC_isACE) then {
		_dummy setVariable ["ACE_Explosives_Explosive",_fakeIed,true];
	};
};

hideObjectGlobal _dummy;
_dummy addEventHandler ["handleDamage",{_this call MCC_fnc_iedHit;0}];
_dummy attachto [_fakeIed,[0,0,0]];

[_fakeIed, _dummy] spawn
{
	private _fakeIedS = _this select 0;
	_dummy 		= _this select 1;
	waituntil {sleep 1; !alive _fakeIedS || isnull _fakeIedS};
	sleep 1;
	deletevehicle _dummy;
};

_dummy setvariable ["fakeIed", _fakeIed ,true];
_dummy setvariable ["armed", true, true];
_dummy setvariable ["MCC_disarmTime", _IEDDisarmTime  , true];
_dummy setvariable ["iedMarkerName", "IED", true];
_dummy setvariable ["iedTrigered", false, true];
_dummy setvariable ["iedAmbush", false, true];
_dummy setvariable ["MCC_IEDtype", "ied", true];

//Create helper
(if (isServer) then {[[_dummy,"Hold %1 to disarm"], (if (isNil "_MCCMK_gen") then {""} else {_MCCMK_gen}), "MCC_fnc_createHelper"] spawn MCCMK_fnc_genRun} else {[_dummy,"Hold %1 to disarm"] remoteExec ["MCC_fnc_createHelper", 2, false]});

//If it is radio IED
if (_IEDTriggerType == 1) then {
	_dummy setvariable ["iedTrigereRadio", true, true];
} else {
	_dummy setvariable ["iedTrigereRadio", false, true];
};

_fakeIed setvariable ["realIed", _dummy ,true];

//Sync it with pre-sync IED
if (str (_fakeIed getVariable ["syncedObject", [0,0,0]]) != "[0,0,0]") then
{
	[getpos _fakeIed , (_fakeIed getVariable ["syncedObject", [0,0,0]])] remoteExec ["MCC_fnc_iedSync", 2, false];
};

//Spawn the IED script
_ok = [_dummy,_trapvolume,_IEDExplosionType,_IEDJammable,_IEDTriggerType,_trapdistance,_iedside] spawn _fnc_iedHandle;

[_dummy,_fakeIed];