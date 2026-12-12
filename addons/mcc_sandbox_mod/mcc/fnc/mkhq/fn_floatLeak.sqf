/*
	MCCMK_fnc_floatLeak - (where the vehicle is local) its water leakiness: [vehicle, leak (-1: the game's own again),
	pump it out?]. The game's own value is kept the first time.
	Pumping (after "Plug the leak"): the water taken in goes down 1% every 1.2 s (about 2 minutes from full).
*/
params [["_v", objNull], ["_leak", 0], ["_pump", false]];
if (isNull _v || {!local _v}) exitWith {};
if (isNil {_v getVariable "MCCMK_fltOrig"}) then {_v setVariable ["MCCMK_fltOrig", getWaterLeakiness _v]};
private _set = if (_leak < 0) then {_v getVariable ["MCCMK_fltOrig", getWaterLeakiness _v]} else {_leak};
_v setWaterLeakiness _set;
if (_pump) then {
	[_v] spawn {
		params ["_v"];
		while {alive _v && {local _v} && {(getWaterFillPercentage _v) > 0} && {!(_v getVariable ["MCCMK_scuttled", false])}} do {
			_v setWaterFillPercentage (((getWaterFillPercentage _v) - 0.01) max 0);
			sleep 1.2;
		};
	};
};
