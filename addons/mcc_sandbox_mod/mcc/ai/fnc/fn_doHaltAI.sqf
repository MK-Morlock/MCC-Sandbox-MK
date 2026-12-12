//==================================================================MCC_fnc_doHaltAI===========================================================================================
// Trying to halt an AI
// Example:[_target] call MCC_fnc_doHaltAI;
// <IN>
//	_target:					Object- unit.
//	_unit						OBJECT - unit enforcing the target
//	_shout						BOOLEAN, true the _unit will call the _target to surrender
//
// <OUT>
//		Nothing
//===========================================================================================================================================================================
private _target = objNull;
private _targetCorage = false;
private _shout = false;
private "_unit";

_target	= param [0,objNull,[objNull]];
_unit	= param [1,player,[objNull]];
_shout	= param [2,true,[true]];

//shout
if (_shout) then {
	[[netid _unit,_unit], format ["dontmove%1",floor (random 20)]] remoteExec ["MCC_fnc_globalSay3D", 0, false];
	sleep 1;
};

//if no unit or already disarmed
if (!alive _target || !alive _unit || (_unit getVariable ["MCC_disarmed",false])) exitWith {};

/*---------------------------------------------------------------------------------------
/
/						Set courage factor. Courage is in scale 0 - 100-
/
----------------------------------------------------------------------------------------*/

//If is civ base courage is 20 soldier base courage is 40
_targetCorage = _target getVariable ["MCC_courage",if (side _target == civilian) then {20 + (random 20)} else {60 + (random 30)}];

//if the threating unit has weapon +10 courage, Max 50
if (primaryWeapon _unit == "") then {_targetCorage = _targetCorage + 10};

//Unit rank effects courage
_targetCorage = _targetCorage + ((rankId _target)*3);

//number of units in group
_targetCorage = _targetCorage + ({alive _x} count (units _target));

//Damage effect courage
_targetCorage = _targetCorage * (1-(getdammage _target));

_targetCorage = _targetCorage min 98;

//Halt the AI
if (_shout) then {
	[2,getpos _target,[0,"NO CHANGE","NO CHANGE","UNCHANGED","UNCHANGED","", {},0],[(group _target)]] remoteExec ["MCC_fnc_manageWp", 2, false];

	//Stop and look at the player
	["haltAI", [_target, _unit]] remoteExec ["MCC_fnc_secAction", _target, false];
};

//If comply
if (random 100 >= _targetCorage || (_target getVariable ["MCC_Stunned", false])) then {
	[[netid _target,_target], format ["enough%1",floor random 14]] remoteExec ["MCC_fnc_globalSay3D", 0, false];
	[_target,"amovpercmstpsnonwnondnon_amovpercmstpssurwnondnon"] remoteExec ["MCC_fnc_disarmUnit", _target, false];

	//if is armed civilian
	if ((_target getVariable ["MCC_IEDtype",""]) == "ac") then
	{
		_target setvariable ["armed",false,true];
		sleep 1;
		{
		  deleteVehicle _x;
		} forEach attachedObjects _target;
	};

	//If left unintended for long will break free
	if !(missionNamespace getVariable ["MCC_isACE", false]) then {
	_target spawn
	{
		private _escapeChance = 0;
		private "_target";
		_target		= _this;
		_escapeChance 	= 0;
		private _t0 = time + 10;
		waitUntil {sleep 1; !alive _target || {_target getVariable ["MCC_disarmed",false]} || {time > _t0}};

		while {alive _target && !(_target getVariable ["MCC_neutralize",false]) && (_target getVariable ["MCC_disarmed",false])} do {
			sleep 10;
			if (({alive _x && {(_x distance _target) < 30}} count allPlayers) == 0) then {
				_escapeChance = _escapeChance + 0.01;
				if (random 1 < _escapeChance) exitWith {_target setVariable ["MCC_disarmed",false,true]};
			};
		};

		if (alive _target && !(_target getVariable ["MCC_neutralize",false])) then {
			_target setVariable ["MCC_disarmed",false,true];
		};
		[_target] spawn MCC_fnc_deleteHelper;
	};
	};
} else {
	if !(_target getVariable ["MCC_animRunning",false]) then {

		//Says he surrender
		if (_shout)  then {
			[[netid _target,_target], format ["alone%1",floor random 10]] remoteExec ["MCC_fnc_globalSay3D", 0, false];
		};

		if ((stance _target == "STAND") && (side _target == civilian)) then	{
			[_target,"Acts_Kore_Introducing",true,4] remoteExec ["MCC_fnc_setUnitAnim",0];
		};
	};
};

["enableMove", [_target]] remoteExec ["MCC_fnc_secAction", _target, false];