params [["_units", [], [[]]], ["_mode", "auto", [""]], ["_note", "", [""]]];

if (isNil "MCCMK_srQueue") then {MCCMK_srQueue = []};
if (isNil "MCCMK_srNotes") then {MCCMK_srNotes = []};
if (_note != "") then {MCCMK_srNotes pushBackUnique _note};

{
	private _u = _x;
	if (!isNull _u) then {
		MCCMK_srQueue = MCCMK_srQueue select {(_x select 0) != _u};
		MCCMK_srQueue pushBack [_u, _mode];
	};
} forEach _units;

if (missionNamespace getVariable ["MCCMK_srWorker", false]) exitWith {};
MCCMK_srWorker = true;

[] spawn {
	sleep 0.4;
	waitUntil {sleep 0.1; !(missionNamespace getVariable ["MCCMK_srRefreshBusy", false])};

	private _batch = +MCCMK_srQueue;
	MCCMK_srQueue = [];
	private _notes = +(missionNamespace getVariable ["MCCMK_srNotes", []]);
	MCCMK_srNotes = [];
	MCCMK_srWorker = false;

	private _nvWas = (currentVisionMode player) == 1;
	MCCMK_srNVG = _nvWas;
	private _fnKeepNV = {
		if (_nvWas && {alive player} && {(currentVisionMode player) != 1}) then {player action ["nvGoggles", player]};
	};

	private _done = [];
	private _missing = [];
	private _logDone = [];
	{
		_x params ["_unit", "_mode"];
		if (alive _unit && {_unit != player || {_mode in ["auto", "default_p", "va_p"]}}) then {
			private _default = _unit getVariable ["MCCMK_defaultLoadout", []];
			private _va = _unit getVariable ["MCCMK_lastVALoadout", []];
			private _useVA = switch (_mode) do {
				case "default": {false};
				case "default_p": {false};
				case "va": {true};
				case "va_p": {true};
				default {count _va > 0};
			};
			private _loadout = [_default, _va] select _useVA;
			if (count _loadout > 0) then {
				_unit setUnitLoadout _loadout;
				_done pushBack _unit;
				_logDone pushBack format ["%1 (%2)", name _unit, ["default", "last VA"] select _useVA];
			} else {
				_missing pushBack (format [
					(if (_mode in ["va", "va_p"]) then {"No VA Loadout is stored for %1"} else {"No default loadout on record for %1"}),
					name _unit
				]);
			};
		};
	} forEach _batch;
	call _fnKeepNV;

	["INFO", "squad rearm", "rearmed %1 | not rearmed %2", [_logDone, _missing + _notes]] call MCC_fnc_log;

	private _lines = [];
	if (count _done > 0) then {_lines pushBack (format ["Rearmed: %1", (_done apply {name _x}) joinString ", "])};
	_lines append _missing;
	_lines append _notes;
	if (count _lines > 0) then {[_lines joinString "\n"] call MCCMK_fnc_hint};

	private _me = player;
	if (_me in _done && {alive _me} && {(vehicle _me) == _me}) then {
		sleep 0.2;
		_me setVariable ["MCCMK_srGestureDone", false];
		private _ehId = _me addEventHandler ["GestureDone", {
			params ["_unit"];
			_unit setVariable ["MCCMK_srGestureDone", true];
		}];
		call _fnKeepNV;
		[_me] call MCCMK_fnc_squadForceReload;
		private _waited = 0;
		while {
			(_waited < 0.85)
			|| {!(_me getVariable ["MCCMK_srGestureDone", false]) && {_waited < 4}}
		} do {
			sleep 0.1;
			_waited = _waited + 0.1;
		};
		_me removeEventHandler ["GestureDone", _ehId];
	};

	if (count _done > 0) then {
		[_done] call MCCMK_fnc_squadRearmRefresh;
	} else {
		MCCMK_srNVG = nil;
	};
};
