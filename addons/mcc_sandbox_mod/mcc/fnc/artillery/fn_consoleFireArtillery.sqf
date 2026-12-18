//==================================================================MCC_fnc_consoleFireArtillery===============================================================================================
// Order AI or players to fire artillery
// Example: [_requestor,_x_correction,_y_correction,_missiontype] spawn MCC_fnc_consoleFireArtillery;
// _requestor: 			Object, Who called the artillery
// _x_correction: 		Integer
// _y_correction: 		Integer
//===========================================================================================================================================================================

private _cannons_to_fireReal = [];
private _cannonsObjects = [];
private "_cannonsetup";
private "_cannon";
private "_splashpos";
private "_firedelay";
private "_artitype";
private "_nrshells";
private "_spread";
private "_modelpos";

params ["_requestor", "_x_correction", "_y_correction"];

_cannons_to_fireReal 	= _requestor getVariable ["requesting_cannonsReal",[]];

//Find the real cannons
_cannonsObjects = [];
{
	_cannonsetup = _requestor getVariable format["Arti_%2_Cannon%1",_x, playerside];
	_cannonsObjects set [count _cannonsObjects, [MCCMK_artyList select (_x-101), _cannonsetup]];
} foreach _cannons_to_fireReal;

//initate fire mission
{
	_cannon 	= _x select 0;
	_splashpos 	= (_x select 1) select 0;
	_firedelay 	= (_x select 1) select 1;
	_artitype 	= (_x select 1) select 2;
	_nrshells 	= (_x select 1) select 3;
	_spread 	= (_x select 1) select 4;

	//(MK) where this order aims, for the impact cross; and its shots seen by the artillery screen (MCCMK_fnc_artyView)
	(vehicle _cannon) setVariable ["MCCMK_artyAim", +_splashpos];
	//(MK) how many shots of which ammo get the impact cross (MCCMK_fnc_artyView "fired"), AI or player gunner
	(vehicle _cannon) setVariable ["MCCMK_artyAimLeft", [_artitype, _nrshells]];
	["hook", vehicle _cannon] call MCCMK_fnc_artyView;
	if (isPlayer _cannon) then
	{
		[_cannon,_splashpos,_firedelay,_artitype,_nrshells,_spread] remoteExec ["MCC_fnc_artyGetSolution", _cannon, false];
	}
	else
	{
		[_cannon,_splashpos,_firedelay,_artitype,_nrshells,_spread,side _requestor] spawn {
			_cannon 	= vehicle (_this select 0);
			_splashpos 	= _this select 1;
			_firedelay 	= _this select 2;
			_artitype 	= _this select 3;
			_nrshells 	= _this select 4;
			_spread 	= _this select 5;
			_side	 	= _this select 6;

			//(MK) the gun is aimed and fired by this script, round by round, on every kind of artillery: the barrel elevation
			// and charge worked out from the shell's speed, the gunner made to look along it, and once the barrel is lined
			// up (1 degree) the gun fired with the game's "fire" command - the game's own artillery fire order was ignored
			// by some guns (a Scorcher never fired). If it isn't lined up within 20 s it fires anyway. The next round only
			// once the gun has fired the last one (counted by its "fired" event) and reloaded. The rounds stop if the gun or
			// the man firing it is lost, it runs out of that ammo, or it is given a new fire mission.
			private _mission = (_cannon getVariable ["MCCMK_artyMission", 0]) + 1;
			_cannon setVariable ["MCCMK_artyMission", _mission];
			//(MK) only shots of the ammo ordered are counted (not a machine gun on the same vehicle)
			_cannon setVariable ["MCCMK_artyType", _artitype];
			if !(_cannon getVariable ["MCCMK_artyCountEH", false]) then {
				_cannon setVariable ["MCCMK_artyCountEH", true];
				_cannon addEventHandler ["Fired", {
					params ["_v", "", "", "", "", "_mag"];
					if (_mag == (_v getVariable ["MCCMK_artyType", ""])) then {_v setVariable ["MCCMK_artyFiredN", (_v getVariable ["MCCMK_artyFiredN", 0]) + 1]};
				}];
			};
			private _stop = {
				!alive _cannon || {!alive _shooter} || {!((vehicle _shooter) isEqualTo _cannon)} || {(_cannon getVariable ["MCCMK_artyMission", 0]) != _mission}
				|| {({(_x select 0) == _artitype && {(_x select 1) > 0}} count (magazinesAmmoFull _cannon)) == 0}	//(MK) Full: the loaded magazine counts too
			};
			//(MK) the chosen ammo loaded first (the gun may carry several kinds), and the crew kept from picking their own
			// targets while it fires (they're let go again at the end, unless a newer fire mission has them)
			//(MK) the order goes to the man in the turret that carries this ammo - any vehicle: given to the vehicle, the
			// game passed it to the commander, and on a Scorcher only his machine gun turned to the target. Its gunner
			// if no turret is found to carry it.
			private _tp = _cannon unitTurret (gunner _cannon);
			{
				if (_artitype in (_cannon magazinesTurret _x)) exitWith {_tp = _x};
			} forEach (allTurrets [_cannon, false]);
			private _shooter = _cannon turretUnit _tp;
			if (isNull _shooter) then {_shooter = gunner _cannon};
			private _tw = _cannon currentWeaponTurret _tp;
			{
				if (_artitype in (getArray (configFile >> "CfgWeapons" >> _x >> "magazines"))) exitWith {_tw = _x};
			} forEach (_cannon weaponsTurret _tp);
			if ((_cannon currentMagazineTurret _tp) != _artitype) then {_cannon loadMagazine [_tp, _tw, _artitype]};
			{_x disableAI "TARGET"; _x disableAI "AUTOTARGET"} forEach (crew _cannon);
			// the charges this gun has for this ammo: [speed m/s, fire mode], slowest first
			private _v0 = getNumber (configFile >> "CfgMagazines" >> _artitype >> "initSpeed");
			private _charges = [];
			{
				private _ac = getNumber (configFile >> "CfgWeapons" >> _tw >> _x >> "artilleryCharge");
				if (_ac > 0) then {_charges pushBack [_v0 * _ac, _x]};
			} forEach (getArray (configFile >> "CfgWeapons" >> _tw >> "modes"));
			if (_charges isEqualTo []) then {_charges = [[_v0, (getArray (configFile >> "CfgWeapons" >> _tw >> "modes")) param [0, _tw]]]};
			_charges sort true;
			// the barrel's elevation limits
			private _tc = [_cannon, _tp] call BIS_fnc_turretConfig;
			private _maxE = getNumber (_tc >> "maxElev");
			if (_maxE <= 0) then {_maxE = 85};
			private _minE = getNumber (_tc >> "minElev");
			// [elevation, fire mode] to hit a point (ASL): high angle if the barrel can, else low, with the slowest charge
			// that reaches (no air drag on artillery shells: the plain trajectory)
			private _fnSolve = {
				params ["_tgt"];
				private _from = _cannon modelToWorldWorld [0, 0, 0];
				private _d = (_from distance2D _tgt) max 1;
				private _h = (_tgt select 2) - (_from select 2);
				private _sol = [];
				{
					_x params ["_v", "_mode"];
					private _disc = (_v ^ 4) - 9.81 * (9.81 * (_d ^ 2) + 2 * _h * (_v ^ 2));
					if (_disc >= 0) then {
						private _hi = atan (((_v ^ 2) + sqrt _disc) / (9.81 * _d));
						private _lo = atan (((_v ^ 2) - sqrt _disc) / (9.81 * _d));
						if (_hi <= (_maxE - 1)) exitWith {_sol = [_hi, _mode, _from, _d]};
						if (_lo >= _minE && {_lo <= (_maxE - 1)}) exitWith {_sol = [_lo, _mode, _from, _d]};
					};
					if (_sol isNotEqualTo []) exitWith {};
				} forEach _charges;
				_sol
			};
			//(MK) each round's spread is taken from the original aim point (it was added to the last round's, so the aim
			// wandered further with every round)
			private _aimBase = +_splashpos;
			for [{_i= 0},{_i < _nrshells},{_i = _i + 1}]  do {
				_splashpos = +_aimBase;
				_splashpos set [0, (_aimBase select 0) + (random _spread) - (random _spread)];
				_splashpos set [1, (_aimBase select 1) + (random _spread) - (random _spread)];
				private _tgt = [_splashpos select 0, _splashpos select 1, (getTerrainHeightASL _splashpos) max 0];
				private _sol = [_tgt] call _fnSolve;
				if (_sol isEqualTo []) exitWith {};
				_sol params ["_ang", "_mode", "_from", "_d"];
				private _dir = _from getDir _tgt;
				// aimed at a point straight above the target at that elevation
				private _aim = [_tgt select 0, _tgt select 1, (_from select 2) + _d * (tan _ang)];
				_shooter lookAt (ASLToAGL _aim);
				_shooter doWatch (ASLToAGL _aim);
				private _until = time + 20;
				private _aimed = false;
				waitUntil {
					sleep 0.2;
					private _wd = _cannon weaponDirection _tw;
					private _az = ((_wd select 0) atan2 (_wd select 1) + 360) mod 360;
					private _el = asin (((_wd select 2) max -1) min 1);
					_aimed = (abs ((((_az - _dir) + 540) mod 360) - 180)) < 1 && {(abs (_el - _ang)) < 1}
						&& {(_cannon currentMagazineTurret _tp) == _artitype} && {((weaponState [_cannon, _tp, _tw]) param [5, 0]) == 0};
					_aimed || {call _stop} || {time > _until}
				};
				if (call _stop) exitWith {};
				private _n0 = _cannon getVariable ["MCCMK_artyFiredN", 0];
				if (_tp isEqualTo [0]) then {_cannon fire [_tw, _mode]} else {_shooter forceWeaponFire [_tw, _mode]};
				private _t3 = time + 3;
				waitUntil {sleep 0.1; ((_cannon getVariable ["MCCMK_artyFiredN", 0]) > _n0) || {call _stop} || {time > _t3}};
				if ((_cannon getVariable ["MCCMK_artyFiredN", 0]) <= _n0) then {
					// not fired that way: the other way once
					if (_tp isEqualTo [0]) then {_shooter forceWeaponFire [_tw, _mode]} else {_cannon fire [_tw, _mode]};
					_t3 = time + 3;
					waitUntil {sleep 0.1; ((_cannon getVariable ["MCCMK_artyFiredN", 0]) > _n0) || {call _stop} || {time > _t3}};
				};
				if ((_cannon getVariable ["MCCMK_artyFiredN", 0]) <= _n0) exitWith {};
				if (_i < (_nrshells - 1)) then {sleep _firedelay};
			};
			_shooter doWatch objNull;
			if (alive _cannon && {(_cannon getVariable ["MCCMK_artyMission", 0]) == _mission}) then {
				{_x enableAI "TARGET"; _x enableAI "AUTOTARGET"} forEach (crew _cannon);
			};
		};
	};
} foreach _cannonsObjects;