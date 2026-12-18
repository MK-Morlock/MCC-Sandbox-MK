/*
	(MK) MCCMK_fnc_weatherPanel - (client) the MCC console Weather panel's two drop-downs.
	["open"]         - fills them as the panel opens: Changing weather (the server's setting, else the one remembered in the
	                   profile; greyed while a campaign / RTS day cycle runs - that changes the weather itself) and Presets.
	["preset", row]  - a preset chosen: the Overcast, Rain and Fog sliders moved to it (Confirm applies it, over the Time
	                   slider's time).
	["change", row]  - Changing weather chosen: remembered in the profile and sent to the server (MCCMK_fnc_weatherCycle)
	                   with the Time slider's time (60 s when that is 0).
*/
disableSerialization;
params [["_mode", "open", [""]], ["_row", 0, [0]]];
private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];
if (isNull _d) exitWith {};
// [name, overcast, rain, fog]
private _presets = [
	["Clear Sky", 0, 0, 0],
	["Partly Cloudy", 0.3, 0, 0],
	["Overcast", 0.8, 0, 0],
	["Light Rain", 0.75, 0.4, 0.05],
	["Heavy Storm", 1, 1, 0.2],
	["Thick Fog", 0.5, 0, 0.7]
];
switch (_mode) do {
	case "open": {
		uiNamespace setVariable ["MCCMK_wxFilling", true];
		(_d displayCtrl 11225) sliderSetRange [0, 10];
		private _c = _d displayCtrl 11226;
		lbClear _c;
		{_c lbAdd _x} forEach ["Changing weather: off", "Changes every 15 min", "Changes every 30 min", "Changes every hour"];
		_c lbSetCurSel (((missionNamespace getVariable ["MCCMK_wxChange", profileNamespace getVariable ["MCCMK_wxChange", 0]]) max 0) min 3);
		private _day = missionNamespace getVariable ["MCC_fnc_dayCycle_isRunning", false];
		_c ctrlEnable !_day;
		_c ctrlSetTooltip (if (_day) then {
			"The campaign / RTS day cycle is running: it changes the weather itself"
		} else {
			"Changing weather: every so often the weather gets a step better or worse for everyone (worse more often\nin the winter months), over the Time slider's time. Remembered for your next sessions."
		});
		private _p = _d displayCtrl 11227;
		lbClear _p;
		_p lbAdd "Presets";
		{_p lbAdd (_x select 0)} forEach _presets;
		_p lbSetCurSel 0;
		uiNamespace setVariable ["MCCMK_wxFilling", false];
	};
	case "preset": {
		if (uiNamespace getVariable ["MCCMK_wxFilling", false] || {_row < 1}) exitWith {};
		(_presets select (_row - 1)) params ["", "_oc", "_rain", "_fog"];
		(_d displayCtrl 12) sliderSetPosition _oc;
		(_d displayCtrl 11) sliderSetPosition _rain;
		(_d displayCtrl 10) sliderSetPosition _fog;
	};
	case "change": {
		if (uiNamespace getVariable ["MCCMK_wxFilling", false]) exitWith {};
		profileNamespace setVariable ["MCCMK_wxChange", _row];
		private _ease = (sliderPosition (_d displayCtrl 11225)) * 360;
		[_row, [_ease, 60] select (_ease <= 0)] remoteExec ["MCCMK_fnc_weatherCycle", 2];
	};
};
