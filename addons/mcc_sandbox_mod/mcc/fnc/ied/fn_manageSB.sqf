//==================================================================MCC_fnc_manageSB==============================================================================
// Handle suicide bomber behavior
// Example: [_sb, _iedside, _trapvolume, _IEDExplosionType] spawn MCC_fnc_manageSB;
// <in>: 	_sb 			= position, center of the explosion.
//		_iedside 			= side, which side trigger the armed civilian
//		_trapvolume 		= String "small", "medium", "large"
//		_IEDExplosionType	= Integer, 0- deadly 	1- Disabling	2- Fake
// <out>	NOTHING
//==================================================================================================================================================================
#define	MCC_MANAGESB_IED "DemoCharge_Remote_Ammo"

private _sb = objNull;
private _iedside = west;
private _trapvolume = "";
private _IEDExplosionType = 0;
private _check = false;
private _close = [];
private _dummy = objNull;
private _init = "";
private _closeunit = [];
private _enemy = objNull;
private _sound = 0;
private _targ = [];
private _sbspeed = [];
private _IedExplosion = {};
_sb					= param [0,objNull];
_iedside			= param [1,west];
_trapvolume			= param [2,"medium"];
_IEDExplosionType	= param [3,1];
private _mkT0 = time;	//(MK) when he was made (for the log)

if !(_iedside isEqualType []) then {_iedside = [_iedside]};
_iedside = _iedside apply {
	if (_x isEqualType "") then {
		switch (toLower ((_x splitString " []") joinString "")) do {
			case "west": {west};
			case "east": {east};
			case "guer": {resistance};
			case "resistance": {resistance};
			case "independent": {resistance};
			case "civ": {civilian};
			case "civilian": {civilian};
			default {west};
		}
	} else {_x}
};
if (_iedside isEqualTo []) then {_iedside = [west]};


_sound		=1; //choose 0 for no sounds
_targ 		= ["Car","Tank","Man"];
_sbspeed 	= ["LIMITED","NORMAL","FULL"];

removeallweapons _sb;

_dummy = MCC_dummy createVehicle (getpos _sb); [_dummy] call MCCMK_fnc_genTag;
_init = '_this hideobject true;';
["MCC_fnc_setVehicleInit", [[netid _dummy,_dummy], _init], 0, true] call MCC_fnc_secRemote;

_dummy attachto [_sb,[0,0,0]];

_dummy setvariable ["armed", true, true];
_dummy setvariable ["iedMarkerName", "Suicide Bomber", true];

//Make him move around
if !(_sb getVariable ["static",false]) then {[group _sb, getPos _sb, 350] call bis_fnc_taskPatrol};

_check = true;

while {alive _sb && _check} do {
	sleep 1;
	_close = (getPos _sb) nearObjects (missionNamespace getVariable ["MCC_bomberReactDist", 100]);

	if({side _x in _iedside} count _close > 0) then {

		while {(alive _sb) && (_check)} do {
			sleep 1;
			_closeunit = [];
			{if(side _x in _iedside) then {_closeunit = _closeunit + [_x]}} forEach _close;

			{
				_enemy = _x;

				{
					if(_enemy isKindOf _x && ({alive _x} count (crew _enemy) > 0) && _check) then {

						//Revel demo charges
						private _exp = objNull;
						{
							_exp = MCC_MANAGESB_IED createVehicle position _sb; [_exp] call MCCMK_fnc_genTag;
							_exp attachTo [_sb, (_x select 0), "Pelvis"];
							_exp setVectorDirAndUp (_x select 1);
						} forEach [ [[-0.1, 0.1, 0.15],[ [0.5, 0.5, 0], [-0.5, 0.5, 0] ]],
									[[0, 0.15, 0.15],[ [1, 0, 0], [0, 1, 0] ]],
									[[0.1, 0.1, 0.15],[ [0.5, -0.5, 0], [0.5, 0.5, 0] ]]
								  ];

						_sb setSpeedMode (_sbspeed select (round (random 3)));
						_sb setskill 1;
						_sb setskill ["courage",1];
						_sb domove (getpos _enemy);
						sleep (5 + random 10);
						if ((_sb distance _enemy) < 40) then
						{
							_sb setspeedmode "FULL";
							_sb forceSpeed 10;
							_sb setBehaviour "CARELESS";
							_sb setunitpos "UP";
							_sb disableAI "TARGET";
							_sb disableAI "AUTOTARGET";
							(group _sb) setCombatMode "BLUE";
							(group _sb) allowFleeing 0;
							while {alive _sb} do
							{
								sleep 1;
								_sb setskill 1;
								_sb setskill ["courage",1];
								_sb domove (getpos _enemy);
								_sb domove (getpos _enemy);
								if (_sound == 1) then
								{
									[[netid _sb,_sb], format ["suicide%1", (floor random 4)+1]] remoteExec ["MCC_fnc_globalSay3D", 0, false];
									_sound = 0
								};
								if ((_sb distance _enemy) <=15) exitwith { _check= false;};
							};
						};
					}
				} forEach _targ;
			} foreach _closeunit;
		};
	};
};

switch (_IEDExplosionType) do
		{
		   case 0:
			{
				_IedExplosion = MCC_fnc_IedDeadlyExplosion;
			};

			case 1:
			{
			   _IedExplosion = MCC_fnc_IedDisablingExplosion;
			};

			case 2:
			{
			   _IedExplosion = MCC_fnc_IedFakeExplosion;
			};
		};

//(MK) debug: where this suicide bomber went off, and why (he also goes off when he dies or is deleted)
["INFO", "ied", "suicide bomber at grid %1 went off - %2 | kind %3 (0 deadly, 1 disabling, 2 fake), %4, %5 s after he was made | within 30 m: %6", [
	mapGridPosition (getPos _sb),
	switch (true) do {
		case (!_check): {format ["he reached his target (%1)", if (isNull _enemy) then {"gone"} else {typeOf _enemy}]};
		case (isNull _sb): {"he was deleted - the explosion is at the map corner [0,0]"};
		default {"he died before reaching a target"};
	},
	_IEDExplosionType, _trapvolume, round (time - _mkT0),
	((((getPos _sb) nearEntities [["CAManBase", "LandVehicle", "Air", "Ship"], 30]) - [_sb]) select [0, 5]) apply {format ["%1 (%2) %3 m", typeOf _x, side _x, round (_x distance2D _sb)]}
]] call MCC_fnc_log;
[getpos _sb,_trapvolume] spawn _IedExplosion;

_sb setdamage 1;

deleteVehicle _dummy;

//Delete ieds
{
	deleteVehicle _x
} forEach attachedObjects _sb;