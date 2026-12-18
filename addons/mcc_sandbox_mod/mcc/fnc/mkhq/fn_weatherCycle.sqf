/*
	(MK) MCCMK_fnc_weatherCycle - (server) the Weather panel's "Changing weather": [0 off / 1 every 15 min / 2 every 30 min /
	3 every hour (real time), seconds each change takes]. At each interval the weather gets a step (0.2) better or worse for
	everyone - worse more often from November to April - as the campaign's day cycle does once a day. One loop while it is
	on, checked once a minute; no step while a weather effect runs (sandstorm, blizzard...) or the campaign / RTS day cycle
	does (that changes the weather itself).
*/
if (!isServer) exitWith {};
params [["_idx", 0, [0]], ["_ease", 60, [0]]];
missionNamespace setVariable ["MCCMK_wxChange", (_idx max 0) min 3, true];
missionNamespace setVariable ["MCCMK_wxEase", _ease max 1];
if (_idx <= 0 || {missionNamespace getVariable ["MCCMK_wxCycleOn", false]}) exitWith {};
missionNamespace setVariable ["MCCMK_wxCycleOn", true];
[] spawn {
	private _last = time;
	while {(missionNamespace getVariable ["MCCMK_wxChange", 0]) > 0} do {
		sleep 60;
		private _int = [0, 900, 1800, 3600] select (missionNamespace getVariable ["MCCMK_wxChange", 0]);
		if (_int > 0 && {(time - _last) >= _int}) then {
			_last = time;
			if (!(missionNamespace getVariable ["MCC_fnc_dayCycle_isRunning", false]) && {(missionNamespace getVariable ["MCC_ppEffect", "clear"]) in ["", "clear"]}) then {
				private _up = if ((date select 1) in [11, 12, 1, 2, 3, 4]) then {random 1 > 0.3} else {random 1 > 0.7};
				private _s = [-0.2, 0.2] select _up;
				private _oc = ((overcast + _s) max 0) min 1;
				private _w = [_oc, ((windStr + _s) max 0) min 1, ((waves + _s) max 0) min 1, ((rain + _s) max 0) min 1, ((lightnings + _s) max 0) min 1, ((fog + _s) max 0) min 0.6, missionNamespace getVariable ["MCCMK_wxEase", 60]];
				MCC_Overcast = _w select 0; MCC_WindForce = _w select 1; MCC_Waves = _w select 2; MCC_Rain = _w select 3; MCC_Lightnings = _w select 4; MCC_Fog = _w select 5;
				{publicVariable _x} forEach ["MCC_Overcast", "MCC_WindForce", "MCC_Waves", "MCC_Rain", "MCC_Lightnings", "MCC_Fog"];
				[_w] remoteExec ["MCC_fnc_setWeather", 0, false];
			};
		};
	};
	missionNamespace setVariable ["MCCMK_wxCycleOn", false];
};
