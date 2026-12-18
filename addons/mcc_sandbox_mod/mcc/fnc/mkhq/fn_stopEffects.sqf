/*
	(MK) MCCMK_fnc_stopEffects - (every machine, remoteExec'd by the weather panel's Stop Effects) stops the running weather
	effect (sandstorm, blizzard, snow, heatwave, warzone, custom). At once: its wind recordings stop and no more are
	played. Over 30 s: its screen colouring fades out and the weather goes back to what it was before the effect (kept by
	MCC_fnc_ppEffects - the game sets the wind from the overcast, so the wind and its sound come down with it). At 30 s its
	dust / snow stops and the effect is cleared (as with MCC_fnc_ppEffects "clear"). Nothing is cleared or restored at 30 s
	if another effect was started meanwhile; the weather isn't restored if it was set by hand meanwhile (Confirm).
*/
if (isServer) then {
	missionNamespace setVariable ["MCC_ppEffect", "clear", true];	// joining players get no effect
	private _saved = missionNamespace getVariable "MCCMK_wxSaved";
	if (!isNil "_saved") then {
		missionNamespace setVariable ["MCCMK_wxSaved", nil, true];
		_saved spawn {
			params ["_oc", "_rain", "_fog", "_waves", "_light"];
			private _touched = missionNamespace getVariable ["MCCMK_wxTouched", 0];
			30 setOvercast _oc;
			30 setRain _rain;
			30 setFog _fog;
			30 setWaves _waves;
			30 setLightnings _light;
			private _t = time + 30;
			waitUntil {sleep 1; time >= _t || {(missionNamespace getVariable ["MCC_ppEffect", "clear"]) != "clear"}};
			// set for good at the end (the game changes the overcast very slowly on its own)
			if ((missionNamespace getVariable ["MCC_ppEffect", "clear"]) == "clear" && {(missionNamespace getVariable ["MCCMK_wxTouched", 0]) isEqualTo _touched}) then {
				MCC_Overcast = _oc; MCC_WindForce = _oc; MCC_Waves = _waves; MCC_Rain = _rain; MCC_Lightnings = _light; MCC_Fog = _fog;
				{publicVariable _x} forEach ["MCC_Overcast", "MCC_WindForce", "MCC_Waves", "MCC_Rain", "MCC_Lightnings", "MCC_Fog"];
				[[_oc, _oc, _waves, _rain, _light, _fog, 0]] remoteExec ["MCC_fnc_setWeather", 0, false];
			};
		};
	};
};
if (!hasInterface) exitWith {};
// its wind recordings stopped now, and no more played
missionNamespace setVariable ["MCCMK_ppQuiet", true];
{deleteVehicle _x} forEach ((missionNamespace getVariable ["MCCMK_ppSounds", []]) select {!isNull _x});
missionNamespace setVariable ["MCCMK_ppSounds", []];
[] spawn {
	private _running = player getVariable ["MCC_ppEffectRuning", "clear"];
	private _gen = missionNamespace getVariable ["MCCMK_ppGen", 0];
	// each kind faded to its "no effect" values
	private _kinds = missionNamespace getVariable ["MCCMK_ppKinds", []];
	{
		private _neutral = switch (_kinds param [_forEachIndex, ""]) do {
			case "RadialBlur": {[0, 0, 0, 0]};
			case "colorCorrections": {[1, 1, 0, [0, 0, 0, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]]};
			case "FilmGrain": {[0, 1, 1, 0, 0, true]};
			default {[]};
		};
		if (_neutral isNotEqualTo [] && {_x >= 0}) then {_x ppEffectAdjust _neutral; _x ppEffectCommit 30};
	} forEach (missionNamespace getVariable ["MCCMK_ppHandles", []]);
	sleep 30;
	if ((player getVariable ["MCC_ppEffectRuning", "clear"]) isEqualTo _running && {_gen == (missionNamespace getVariable ["MCCMK_ppGen", 0])}) then {
		{deleteVehicle _x} forEach ((missionNamespace getVariable ["MCCMK_ppSounds", []]) select {!isNull _x});
		missionNamespace setVariable ["MCCMK_ppSounds", []];
		["clear", true] spawn MCC_fnc_ppEffects;
	};
};
