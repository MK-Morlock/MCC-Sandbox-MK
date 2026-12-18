/*
	MCCMK_fnc_mapMarks - (client) (MK) what the map ruler and the off-map batteries draw on the Commander console map (F1)
	and the artillery map (F4).
	- The ruler line MCCMK_rulerLine [start, end] stays after the drag, with a red cross on the end that can be dragged.
	- A red cross on each off-map battery's target, with the time to the next impact (times sent by bon_arti_fire.sqf).
	["button"]                    the Ruler button: clears the line; the next drag on the map draws a new one
	["texts"]                     the Direction and Distance numbers from the line (and, on the artillery screen, the
	                              observer X-ray / Yankee at its start, so the target is the cross)
	["rulerAim"]                  the cross [x, y, 0] - the fire mission's target while a line is drawn - else []
	["myPos"]                     "My position" on the artillery screen: the line's start moves to the player, the cross stays
	["boxes"]                     the artillery screen's Observer / Direction / Distance boxes typed in: the line follows them
	["hit", map, [x, y]]          true if that screen point is on the line's end cross
	["drag"]                      moves the end cross with the mouse while the left button is held (mouseDown.sqf)
	["draw", map]                 the console maps' Draw event handler (F1, F4): the ruler line and the batteries' crosses
	["main", map]                 the main map's Draw event handler: the batteries' and the side's guns' crosses (no ruler),
	                              only for a player with a GPS or UAV terminal (MCC's own check for map information)
	["gmark", [pos, landAt, gun name]]  one of the side's guns' shots (sent by MCCMK_fnc_artyView when it is fired)
	["vmark", [id, pos, landAt, left, kind, name]]  a battery's mark (landAt -1: mission sent, no time yet)
	["vdone", id]                 no more shells coming from that battery
	Times are serverTime in multiplayer, time in singleplayer.
*/
params [["_mode", ""], ["_a", objNull], ["_b", []]];
private _now = if (isMultiplayer) then {serverTime} else {time};
switch (_mode) do {
	case "button": {
		MCCMK_rulerLine = nil;
		MCC_ConsoleRuler = true;
		["texts"] call MCCMK_fnc_mapMarks;
	};
	case "texts": {
		private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
		if (_l isEqualTo []) exitWith {ctrlSetText [9164, ""]; ctrlSetText [9165, ""]};
		_l params ["_s", "_e"];
		private _dir = floor (_s getDir _e);
		private _dis = floor (_s distance2D _e);
		MCC_ConsoleRulerData = [_dir, _dis];
		MCCMK_rulerSetting = true;	// so the boxes' own handler ("boxes") leaves the line alone
		ctrlSetText [9164, str _dir];
		ctrlSetText [9165, str _dis];
		//(MK) the artillery screen's target: observer at the line's start, so the fire mission aims at the cross
		ctrlSetText [999905, str (round (_s select 0))];
		ctrlSetText [999906, str (round (_s select 1))];
		ctrlSetText [999907, str _dir];
		ctrlSetText [999908, str _dis];
		MCCMK_rulerSetting = false;
	};
	case "rulerAim": {
		// the line runs from the observer to the target, and the boxes and the line always agree (texts, myPos, boxes):
		// the target is the cross itself, not the boxes' whole degrees and metres
		private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
		if (_l isEqualTo []) exitWith {[]};
		[(_l select 1) select 0, (_l select 1) select 1, 0]
	};
	case "myPos": {
		private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
		if (_l isEqualTo []) exitWith {};
		_l set [0, [(getPos player) select 0, (getPos player) select 1]];
		["texts"] call MCCMK_fnc_mapMarks;
	};
	case "boxes": {
		if (missionNamespace getVariable ["MCCMK_rulerSetting", false]) exitWith {};
		private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
		private _d = findDisplay 999900;
		if (_l isEqualTo [] || {isNull _d}) exitWith {};
		private _n = [999905, 999906, 999907, 999908] apply {parseNumber ctrlText (_d displayCtrl _x)};
		_n params ["_ox", "_oy", "_dg", "_ds"];
		_l set [0, [_ox, _oy]];
		_l set [1, [_ox + _ds * (sin _dg), _oy + _ds * (cos _dg)]];
		MCC_ConsoleRulerData = [floor _dg, floor _ds];
	};
	case "hit": {
		private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
		if (_l isEqualTo [] || {isNull _a}) exitWith {false};
		((_a ctrlMapWorldToScreen (_l select 1)) distance2D _b) < 0.015
	};
	case "drag": {
		while {dialog && {missionNamespace getVariable ["MCC_ConsoleMouseButtonDown", false]}} do {
			private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
			if (_l isEqualTo []) exitWith {};
			private _p = missionNamespace getVariable ["MCCConsoleDispPosXY", _l select 1];
			_l set [1, [_p select 0, _p select 1]];
			["texts"] call MCCMK_fnc_mapMarks;
			uiSleep 0.03;
		};
	};
	case "draw": {
		private _m = _a;
		private _red = [0.9, 0.1, 0.1, 1];
		private _icon = "\A3\ui_f\data\map\markers\military\destroy_CA.paa";
		private _l = missionNamespace getVariable ["MCCMK_rulerLine", []];
		if (_l isNotEqualTo []) then {
			_l params ["_s", "_e"];
			_m drawLine [_s, _e, _red];
			_m drawIcon [_icon, _red, _e, 24, 24, 0, format ["Dir %1, %2 m", floor (_s getDir _e), floor (_s distance2D _e)], 1, 0.045, "RobotoCondensed", "right"];
		};
		["marks", _m] call MCCMK_fnc_mapMarks;
	};
	case "main": {
		if (((assignedItems player) findIf {(_x isKindOf ["ItemGPS", configFile >> "CfgWeapons"]) || {_x isKindOf ["UavTerminal_base", configFile >> "CfgWeapons"]}}) < 0) exitWith {};
		["marks", _a, true] call MCCMK_fnc_mapMarks;
	};
	case "marks": {
		private _m = _a;
		private _red = [0.9, 0.1, 0.1, 1];
		private _icon = "\A3\ui_f\data\map\markers\military\destroy_CA.paa";
		if (_b isEqualTo true) then {
			private _gm = (missionNamespace getVariable ["MCCMK_artyGMarks", []]) select {_now <= (_x select 1) + 3};
			MCCMK_artyGMarks = _gm;
			{
				_x params ["_pos", "_t", "_name"];
				_m drawIcon [_icon, _red, _pos, 24, 24, 0, if (_now <= _t) then {format ["%1: impact %2s", _name, ceil (_t - _now)]} else {format ["%1: impact", _name]}, 1, 0.045, "RobotoCondensed", "right"];
			} forEach _gm;
		};
		private _vm = missionNamespace getVariable ["MCCMK_artyVMarks", []];
		if (_vm isNotEqualTo []) then {
			_vm = _vm select {_x params ["", "", "_t", "_left"]; !(_left <= 0 && {_t >= 0} && {_now > _t + 3})};
			MCCMK_artyVMarks = _vm;
			{
				_x params ["", "_pos", "_t", "_left", "_kind", "_name"];
				private _txt = call {
					if (_t < 0) exitWith {format ["%1: fire mission sent", _name]};
					if (_now <= _t) exitWith {format ["%1: %2 %3s%4", _name, _kind, ceil (_t - _now), if (_left > 0) then {format [", %1 more", _left]} else {""}]};
					if (_left > 0) exitWith {format ["%1: %2 about %3s%4", _name, _kind, (ceil (_t + 15 - _now)) max 0, if (_left > 1) then {format [", %1 more", _left - 1]} else {""}]};
					format ["%1: %2", _name, _kind]
				};
				_m drawIcon [_icon, _red, _pos, 24, 24, 0, _txt, 1, 0.045, "RobotoCondensed", "right"];
			} forEach _vm;
		};
	};
	case "gmark": {
		MCCMK_artyGMarks = (missionNamespace getVariable ["MCCMK_artyGMarks", []]) + [_a];
	};
	case "vmark": {
		private _vm = missionNamespace getVariable ["MCCMK_artyVMarks", []];
		private _i = _vm findIf {(_x select 0) == (_a select 0)};
		if (_i < 0) then {_vm pushBack _a} else {_vm set [_i, _a]};
		MCCMK_artyVMarks = _vm;
	};
	case "vdone": {
		private _vm = missionNamespace getVariable ["MCCMK_artyVMarks", []];
		private _i = _vm findIf {(_x select 0) == _a};
		if (_i >= 0) then {
			private _e = _vm select _i;
			if ((_e select 2) < 0) then {_vm deleteAt _i} else {_e set [3, 0]};
		};
		MCCMK_artyVMarks = _vm;
	};
};
