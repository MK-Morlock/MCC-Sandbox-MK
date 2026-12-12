disableSerialization;
params [["_mode", "init", [""]], ["_idd", 2993, [0]]];
private _d = findDisplay _idd;
private _maps = if (isNull _d) then {[]} else {[_d displayCtrl 9120, _d displayCtrl 9130] select {!isNull _x}};
private _fnc_stop = {
	private _was = (_maps findIf {private _t = _x getVariable ["MCC_followTarget", objNull]; !isNull _t && {alive _t}}) >= 0 && {!(missionNamespace getVariable ["MCC_mapFollowStopped", true])};
	MCC_mapFollowStopped = true;
	{_x setVariable ["MCC_followTarget", objNull]} forEach _maps;
	_was
};
if (_mode == "toggle") exitWith {
	private _hold = !(profileNamespace getVariable ["MCCMK_ccZoomHold", true]);
	profileNamespace setVariable ["MCCMK_ccZoomHold", _hold];
	if (isNull _d) exitWith {};
	(_d displayCtrl 9236) ctrlShow _hold;
	if (_idd != 2993) exitWith {};
	if (_hold) then {
		private _was = call _fnc_stop;
	} else {
		private _e = missionNamespace getVariable ["MCCMK_ccLastEvac", objNull];
		private _shown = _maps select {ctrlShown _x};
		if (!isNull _e && {alive _e} && {count _shown > 0}) then {[_shown select 0, _e] spawn MCC_fnc_consoleMapFollow};
	};
};
if (isNull _d) exitWith {};
if (_maps isEqualTo []) exitWith {};
if (_mode == "init" && {!isNil "MCCMK_creditQuiet"}) then {["Commander Console opened"] call MCCMK_creditQuiet};
if (_mode == "init" && {visibleMap}) then {
	missionNamespace setVariable ["MCCMK_ccMapWasOpen", true];
	openMap false;
};
private _fnc_set = {
	params ["_c", "_scale", "_pos"];
	_c ctrlMapAnimAdd [0, _scale, _pos];
	ctrlMapAnimCommit _c;
	[_c, _scale, _pos] spawn {
		disableSerialization;
		params ["_c", "_scale", "_pos"];
		uiSleep 0.1;
		if (isNull _c) exitWith {};
		(ctrlPosition _c) params ["_x", "_y", "_w", "_h"];
		private _got = _c ctrlMapScreenToWorld [_x + _w / 2, _y + _h / 2];
		private _miss = [(_pos select 0) - (_got select 0), (_pos select 1) - (_got select 1), 0];
		if ((vectorMagnitude _miss) > 1) then {
			_c ctrlMapAnimAdd [0, _scale, [(_pos select 0) + (_miss select 0), (_pos select 1) + (_miss select 1), 0]];
			ctrlMapAnimCommit _c;
		};
	};
};
if (_mode == "centre") exitWith {
	private _was = call _fnc_stop;
	private _p = getPosVisual player;
	{[_x, ctrlMapScale _x, [_p select 0, _p select 1, 0]] call _fnc_set} forEach _maps;
};
if (_mode == "init") then {
	private _v = uiNamespace getVariable ["MCCMK_ccMapView", []];
	private _hold = profileNamespace getVariable ["MCCMK_ccZoomHold", true];
	if (_hold && {count _v == 2}) then {
		{[_x, _v select 0, _v select 1] call _fnc_set} forEach _maps;
	};
	[_maps] spawn {
		disableSerialization;
		params ["_maps"];
		uiSleep 0.5;
		{
			if (!isNull _x && {!(_x getVariable ["MCCMK_ccViewEH", false])}) then {
				_x setVariable ["MCCMK_ccViewEH", true];
				_x ctrlAddEventHandler ["Draw", {
					params ["_m"];
					if (ctrlShown _m) then {
						(ctrlPosition _m) params ["_x", "_y", "_w", "_h"];
						private _c = _m ctrlMapScreenToWorld [_x + _w / 2, _y + _h / 2];
						uiNamespace setVariable ["MCCMK_ccMapView", [ctrlMapScale _m, [_c select 0, _c select 1, 0]]];
					};
				}];
			};
		} forEach _maps;
	};
};
