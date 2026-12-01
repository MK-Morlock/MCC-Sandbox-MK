params [["_mode", "show", [""]], ["_heli", objNull, [objNull]], ["_pos", [], [[]]], ["_text", "", [""]], ["_names", [], [[]]], ["_tokVar", "", [""]], ["_tokVal", 0, [0]]];

if (!hasInterface || {isNull _heli} || {(count _pos) < 2}) exitWith {};

if (_mode == "show") then {
	private _mk = "MCCMK_evacMk_" + (netId _heli);
	deleteMarkerLocal _mk;
	createMarkerLocal [_mk, _pos];
	_mk setMarkerTypeLocal "mil_Dot";
	_mk setMarkerSizeLocal [0.5, 0.5];
	_mk setMarkerColorLocal "ColorBlue";
	_mk setMarkerTextLocal _text;
	_names = [_mk];
	_tokVar = _mk + "_tok";
	_tokVal = (missionNamespace getVariable [_tokVar, 0]) + 1;
	missionNamespace setVariable [_tokVar, _tokVal];
};

["INFO", "evac mark", "%1 at %2 for %3: shown to %4 | markers %5", [["order marker '" + _text + "'", "console dots"] select (_mode != "show"), mapGridPosition _pos, typeOf _heli, name player, _names]] call MCC_fnc_log;

private _n0 = _heli getVariable ["MCCMK_evacOrderN", -1];
private _mine = _n0;
private _settled = false;
private _t0 = time;
private _why = "";
private _start = getPosASL _heli;
private _moved = false;
private _ref = _start;
private _refT = time;
while {_why == ""} do {
	uiSleep 1;
	if ((missionNamespace getVariable [_tokVar, 0]) != _tokVal) exitWith {_why = "replaced"};
	if (isNull _heli || {!alive _heli}) exitWith {_why = "helicopter lost"};
	private _n = _heli getVariable ["MCCMK_evacOrderN", -1];
	if (!_settled) then {
		if (_n != _n0) then {_mine = _n; _settled = true} else {if (time > _t0 + 10) then {_settled = true}};
	};
	if (_settled && {_n != _mine}) exitWith {_why = "a newer order"};
	private _now = getPosASL _heli;
	if (!_moved && {(_now distance _start) > 20}) then {_moved = true; _ref = _now; _refT = time};
	if ((_now distance _ref) > 5) then {_ref = _now; _refT = time};
	if (time > _refT + ([120, 30] select _moved)) exitWith {_why = ["never set off", "stopped for 30 seconds"] select _moved};
	private _d = _heli distance2D _pos;
	if (_d < 50 || {_d < 150 && {(abs (speed _heli)) < 30}}) exitWith {_why = "arrived"};
};
if (_why != "replaced") then {{deleteMarkerLocal _x} forEach _names};
["INFO", "evac mark", "%1 at %2: %3 (%4) | helicopter %5 m away at %6 km/h", [["order marker '" + _text + "'", "console dots"] select (_mode != "show"), mapGridPosition _pos, ["removed", "left to the new ones"] select (_why == "replaced"), _why, if (isNull _heli) then {-1} else {round (_heli distance2D _pos)}, if (isNull _heli) then {-1} else {round (speed _heli)}]] call MCC_fnc_log;
