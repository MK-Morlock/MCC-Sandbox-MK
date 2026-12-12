/*
	MCCMK_fnc_garageSync - (server) garage choices from a mission maker's profile: [[[class, [textures, animations]], ...]]
	- an empty choice drops that class's. Kept in MCCMK_garageLooks for MCCMK_fnc_garageApply.
*/
params [["_pairs", []], ["_mode", ""]];
if (!isServer) exitWith {};
if (isNil "MCCMK_garageLooks") then {MCCMK_garageLooks = createHashMap};
if (isNil "MCCMK_garageNext") then {MCCMK_garageNext = createHashMap};
{
	_x params [["_c", ""], ["_look", []]];
	if (_c != "") then {
		private _map = [MCCMK_garageLooks, MCCMK_garageNext] select (_mode == "next");
		if (_look isEqualTo []) then {_map deleteAt (toLower _c)} else {_map set [toLower _c, _look]};
		if (_mode == "all" && {_look isNotEqualTo []}) then {
			private _n = 0;
			{
				if ((_x getVariable ["MCCMK_mccSpawned", false]) && {alive _x} && {(toLower (typeOf _x)) == (toLower _c)}) then {
					[_x, _look select 0, _look select 1, true] remoteExec ["BIS_fnc_initVehicle", _x];
					_n = _n + 1;
				};
			} forEach vehicles;
			private _msg = format ["Garage: %1 - %2 already spawned repainted, and future spawns", getText (configFile >> "CfgVehicles" >> _c >> "displayName"), _n];
			if (isRemoteExecuted) then {[_msg] remoteExec ["MCCMK_fnc_hint", remoteExecutedOwner]} else {[_msg] call MCCMK_fnc_hint};
		};
	};
} forEach _pairs;
