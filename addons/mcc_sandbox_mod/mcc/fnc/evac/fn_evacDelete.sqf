//===================================================================MCC_fnc_evacDelete======================================================================================
// Delete the given vehicle or it's driver
// Example:[option, evac] remoteExec ["MCC_fnc_evacDelete", true, false];
// Params:
// 	option number, 0- delete driver, 1 - revive the crew (MK: every dead driver, co-pilot and gunner - the seats MCC crewed, MCCMK_evacCrewSeats), 2- delete vehicle, driver and gunners.
// 	evac: object, the evac vehicle
//==============================================================================================================================================================================
private _option = _this param [0, 0, [0]];
private _evac = _this param [1, objNull, [objNull]];
if (isNull _evac || {!isServer}) exitWith {};
private _crewClass = getText (configFile >> "CfgVehicles" >> typeOf _evac >> "crew");
switch (_option) do {
	case 0: {
		private _p = driver _evac;
		if (isNull _p || {isPlayer _p}) exitWith {};
		private _g = group _p;
		moveOut _p;
		deleteVehicle _p;
		if (count (units _g) == 0) then {deleteGroup _g};
	};
	case 1: {
		private _side = _evac getVariable ["MCC_evacSide", (getNumber (configFile >> "CfgVehicles" >> typeOf _evac >> "side")) call BIS_fnc_sideType];
		if (!alive (driver _evac)) then {
			if (!isNull (driver _evac)) then {private _dp = driver _evac; moveOut _dp; deleteVehicle _dp};
			private _g = createGroup _side;
			private _p = _g createUnit [_crewClass, getPos _evac, [], 0, "NONE"];
			_p assignAsDriver _evac;
			_p moveInDriver _evac;
			_g setBehaviour "CARELESS";
			_g setCombatMode "YELLOW";
			_p setSkill 1;
		};
		// (MK) and the co-pilot and gunners: a new man in each seat MCC crewed whose man is dead or gone (a player's seat
		// is left alone). They join the live gunners' group, or a new one set as the gunners' group is at spawn.
		private _seats = (_evac getVariable ["MCCMK_evacCrewSeats", []]) select {private _tu = _evac turretUnit _x; !alive _tu && {!isPlayer _tu}};
		if (_seats isNotEqualTo []) then {
			private _live = ((_evac getVariable ["MCCMK_evacCrewSeats", []]) apply {_evac turretUnit _x}) select {alive _x && {!isPlayer _x} && {!((group _x) isEqualTo (group (driver _evac)))}};
			private _gg = if (_live isEqualTo []) then {
				private _n = createGroup _side;
				_n setBehaviour "AWARE";
				_n setCombatMode "RED";
				_n
			} else {group (_live select 0)};
			{
				private _old = _evac turretUnit _x;
				if (!isNull _old) then {moveOut _old; deleteVehicle _old};
				private _u = _gg createUnit [_crewClass, getPos _evac, [], 0, "NONE"];
				_u assignAsGunner _evac;
				_u moveInTurret [_evac, _x];
				_u setSkill 1;
			} forEach _seats;
			[_evac, _gg] call MCC_fnc_evacGunners;
		};
		//(MK) the new men from the faction pools and on the evac's side, as at spawn (MCC_fnc_setEvac)
		[_evac, _side] call MCCMK_fnc_crewFix;
		{if (!isPlayer _x) then {[_x] joinSilent (group _x)}} forEach (crew _evac);
	};
	case 2: {
		{if (isPlayer _x) then {moveOut _x} else {private _g = group _x; deleteVehicle _x; if (count (units _g) == 0) then {deleteGroup _g}}} forEach (crew _evac);
		deleteVehicle _evac;
		["refresh"] remoteExec ["MCCMK_fnc_evacGround", 0];	//(MK) out of the players' ground menus
	};
};
