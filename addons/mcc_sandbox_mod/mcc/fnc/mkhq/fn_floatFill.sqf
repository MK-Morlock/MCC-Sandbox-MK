/*
	MCCMK_fnc_floatFill - (where the boat is local) a scuttled boat flooded a little at a time: [boat, scuttled?]. The
	game's own leak only works on a boat under water, wrecked or capsized, so the water inside is raised step by step
	(setWaterFillPercentage, 1% at a time) over "Scuttle time" minutes; full and still afloat after 20 s: destroyed
	quietly (no explosion, no fire), so it goes down as a wreck. Plugged: the flooding stops and the water is pumped out
	(1% every 1.2 s).
*/
params [["_v", objNull], ["_on", true]];
if (isNull _v || {!local _v}) exitWith {};
if (!_on) exitWith {[_v, -1, true] call MCCMK_fnc_floatLeak};
[_v] spawn {
	params ["_v"];
	private _mins = (missionNamespace getVariable ["MCCMK_scuttleTime", 5]) max 0.5;
	private _gap = (_mins * 60) / 100;	// seconds per 1%
	while {alive _v && {local _v} && {_v getVariable ["MCCMK_scuttled", false]} && {(getWaterFillPercentage _v) < 1}} do {
		_v setWaterFillPercentage (((getWaterFillPercentage _v) + 0.01) min 1);
		sleep _gap;
	};
	if (alive _v && {_v getVariable ["MCCMK_scuttled", false]}) then {
		sleep 20;
		if (alive _v && {_v getVariable ["MCCMK_scuttled", false]}) then {
			if (((getPosASL _v) select 2) >= -1) then {_v setDamage [1, false]};
		};
	};
};
