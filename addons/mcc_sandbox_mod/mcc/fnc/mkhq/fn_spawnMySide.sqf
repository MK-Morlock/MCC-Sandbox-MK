/*
	MCCMK_fnc_spawnMySide - (MK; client) the Spawn panel's "Spawn on my side" tick: what a map click is about to spawn, turned
	into the player's side's: [the units - an array of classes, or a group's config (or its path as text)]
	-> [classes, side name ("west" / "east" / "guer" / "civ"), the player's faction, spots, ranks].
	A soldier becomes the faction's soldier for the same job (the jobs table - MCCMK_fnc_poolJob; one it has nobody for stays
	as picked); a vehicle stays as picked - the server crews it from the faction (MCC_fnc_groupSpawn). A group's config
	becomes the list of its members' classes, with each member's own spot (position[]) and rank beside it (else both empty).
*/
params [["_u", [], [[], "", configNull]]];
private _fac = faction player;
private _side = ["west", "east", "guer", "civ"] param [[west, east, resistance, civilian] find (side (group player)), "west"];
if (_u isEqualType "") then {_u = call compile _u};
private _spots = [];
private _ranks = [];
if (_u isEqualType configNull) then {
	private _m = ("isClass _x" configClasses _u) select {getText (_x >> "vehicle") != ""};
	_spots = _m apply {getArray (_x >> "position")};
	_ranks = _m apply {getText (_x >> "rank")};
	_u = _m apply {getText (_x >> "vehicle")};
};
if !(_u isEqualType []) exitWith {[_u, _side, _fac, [], []]};
private _jobs = createHashMapFromArray [
	["SquadLeader", "Team Leader"], ["TeamLeader", "Team Leader"], ["Grenadier", "Grenadier"], ["Medic", "Medic"],
	["ATSpecialist", "AT"], ["RiflemanAT", "AT"], ["AASpecialist", "AA"], ["Sniper", "Sniper"], ["Marksman", "Sniper"],
	["Spotter", "Sniper"], ["Autorifleman", "Autorifleman"], ["MachineGunner", "Autorifleman"], ["Engineer", "Engineer"],
	["RepairSpecialist", "Engineer"], ["ExplosiveSpecialist", "Explosive Specialist"], ["UAVOperator", "UAV Operator"],
	["Officer", "Officer"], ["Crewman", "Crew"], ["HeliPilot", "Pilot"], ["HeliCrew", "Pilot"], ["Pilot", "Jet Pilot"]
];
_u = _u apply {
	private _cl = _x;
	if (_cl isEqualType "" && {(toLower (getText (configFile >> "CfgVehicles" >> _cl >> "simulation"))) == "soldier"} && {(getText (configFile >> "CfgVehicles" >> _cl >> "faction")) != _fac}) then {
		private _c = [_fac, _jobs getOrDefault [[_cl] call MCCMK_fnc_unitJob, "Rifleman"]] call MCCMK_fnc_poolJob;
		if (_c == "") then {_c = [_fac, "Rifleman"] call MCCMK_fnc_poolJob};
		[_c, _cl] select (_c == "")
	} else {_cl}
};
[_u, _side, _fac, _spots, _ranks]
