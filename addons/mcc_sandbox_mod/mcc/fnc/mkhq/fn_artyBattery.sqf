params [["_mode", "list", [""]], ["_side", sideUnknown], ["_a", ""], ["_b", ""], ["_c", 0]];
private _srv = missionNamespace getVariable ["MCC_server", objNull];
if (isNull _srv) exitWith {[]};
if (_side isEqualType "") then {
	_side = switch (toLower _side) do {case "west": {west}; case "east": {east}; case "guer": {resistance}; case "resistance": {resistance}; default {civilian}};
};
private _key = format ["MCCMK_batteries_%1", _side];
private _list = +(_srv getVariable [_key, []]);
switch (_mode) do {
	case "list": {_list};
	case "add": {
		_list pushBack [_a, _b, _c, _c];
		_srv setVariable [_key, _list, true];
		["INFO", "artillery", "battery %1 added for %2: %3 (%4), %5 shells", [count _list, _side, _a, _b, _c]] call MCC_fnc_log;
		count _list
	};
	case "addShells": {
		if (_list isEqualTo []) then {
			_list pushBack ["HE 82mm", "Sh_82mm_AMOS", _a, _a];
		} else {
			private _e = _list select 0;
			_e set [2, (_e select 2) + _a];
			_e set [3, (_e select 3) + _a];
		};
		_srv setVariable [_key, _list, true];
		["INFO", "artillery", "%1 shells added to battery 1 of %2", [_a, _side]] call MCC_fnc_log;
	};
	case "use": {
		private _e = _list param [_a - 1, []];
		if (_e isNotEqualTo []) then {
			_e set [2, ((_e select 2) - _b) max 0];
			_srv setVariable [_key, _list, true];
		};
	};
	case "set": {
		_srv setVariable [_key, _a, true];
	};
};
