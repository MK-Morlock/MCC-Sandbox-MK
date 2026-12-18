/*===========================================MCC_fnc_MWattackBase============================================
/	Spawn random AI to attack the base
/	IN	<>
/		0: SIDE 	Base under attack side - must be MCC start location
/		1: STRING	Enemy faction
/		2: ARRAY	(MK) the position attacked instead of the side's start location (an F.O.B. - MCCMK_fnc_baseAttack)
/
/	OUT <NOTHING>
/=========================================================================================================*/
private "_side";
private _factionEnemy = "";
private _enemySide = configNull;
private "_startLocation";
private "_strength";
private _fronts = [];
private _d = 0;
private "_spawnPos";
private _simu = [];
private "_roads";
private "_unitsArray";
private _grp = [];
private "_vehicle";
private _pos = [];
_side = param [0, sideLogic, [sideLogic]];
_factionEnemy = param [1,"OPF_F",[""]];
_enemySide = if ((toLower _factionEnemy) == toLower (missionNamespace getVariable ["MCC_campaignEnemyFaction", ""]) && {!isNil "MCC_campaignEnemySide"}) then {MCC_campaignEnemySide} else {([_factionEnemy] call MCC_fnc_factionSide) call BIS_fnc_sideType};

_startLocation = param [2, [], [[]]];
if (count _startLocation < 2) then {_startLocation = missionNamespace getVariable [format ["MCC_START_%1",_side],[0,0,0]]};

if (str _startLocation == "[0,0,0]") exitWith {if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log "MCC: MCC_fnc_attackBase error - base not found"}};
if (_factionEnemy isEqualTo "") exitWith {if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log "MCC: MCC_fnc_MWattackBase - error No enemy faction found "}};

//Lets calculate strength
_strength = (_side countSide allUnits) max 10;

//Find at least one front
_fronts = [];
for "_i" from 0 to 360 step 30 do {

	//find land
	_d = 1000;
	while {surfaceIsWater ([_startLocation, _d,_i] call BIS_fnc_relPos) && _d < 1500} do {
		_d = _d + 100;
	};

	_fronts pushBack ([_startLocation, _d,_i] call BIS_fnc_relPos);
};

if (count _fronts <=0) exitWith {if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log "MCC: MCC_fnc_attackBase error - no fronts found"}};

//spawn units acoording to the strength of the base
for "_i" from 0 to _strength step 5 do {
	_spawnPos = _fronts call BIS_fnc_selectRandom;

	_simu = [["soldier", "car", "tank"],[1,0.4,0.01]] call BIS_fnc_selectRandomWeighted;

	//Try to spawn them on roads
	if (!(isOnRoad _spawnPos) and (_simu in ["soldier", "car","motorcycle","tank"])) then {
		_roads = _spawnPos nearRoads 300;

		if (count(_roads)>0) then {
			_spawnPos = position(_roads call BIS_fnc_selectRandom);
		};
	};

	//Let's build the faction unit's array
	_unitsArray = missionNamespace getVariable [format ["MCC_campaignSpawnAIInit_%1",_simu],[]];
	if (count _unitsArray <= 0) then {
		if (_simu == "soldier") then {
			// Love the x simulation
			_unitsArray= [_factionEnemy ,_simu,"men"] call MCC_fnc_makeUnitsArray;
			_unitsArray = _unitsArray + ( [_factionEnemy ,_simu+"x","men"] call MCC_fnc_makeUnitsArray);
		} else {
			// Love the x simulation
			_unitsArray= [_factionEnemy ,_simu] call MCC_fnc_makeUnitsArray;
			_unitsArray = _unitsArray + ( [_factionEnemy ,_simu+"x"] call MCC_fnc_makeUnitsArray);
		};
	};

	if (count _unitsArray > 0) then {

		//Spawn units
		if (_simu == "soldier") then {
			_units = [_unitsArray, 4 + floor random 7] call MCCMK_fnc_buildSquad;
			_spawnPos = [_spawnPos] call MCC_fnc_safeSpawnPos;
			_grp = [_spawnPos, _enemySide, _units] call MCC_fnc_spawnGroup;
		} else {
			private _cls = ([[_unitsArray, "patrol"] call MCCMK_fnc_pickVehicle] apply {if (_x == "") then {(_unitsArray call BIS_fnc_selectRandom) select 0} else {_x}}) select 0;
			_spawnPos = [_spawnPos, _cls] call MCC_fnc_safeSpawnPos;
			private _sv = [_spawnPos, 200, _cls, _enemySide, true, true, _factionEnemy] call MCC_fnc_spawnVehicle;	//(MK) the enemy faction's crew
			private _vehicle = _sv param [0, objNull];
			// (MK) the vehicle's group into the outer _grp (params made a separate private one here, so the attack order
			// below went to the previous wave's group - vehicles in a base attack never got it)
			_grp = _sv param [2, grpNull];

			//Populate vehicle
			[_vehicle] call MCC_fnc_populateVehicle;
		};

		//order attack
		//TODO change to attack WP and use reinforcments
		_pos = [[[_startLocation, 250]],[]] call BIS_fnc_randomPos;
		[1,_pos,[3,"NO CHANGE","NO CHANGE","FULL","AWARE","true", "",0],[_grp]] spawn MCC_fnc_manageWp;
	};
};

//Add some reinforcments
if (count _unitsArray > 0) then {
	_pos = [[[_startLocation, 250]],[]] call BIS_fnc_randomPos;
	[_pos,_enemySide,(floor random 9),"","bisp","AWARE",_factionEnemy,nil] spawn MCC_fnc_paratroops;
};