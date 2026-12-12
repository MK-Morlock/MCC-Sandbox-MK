params [["_b", objNull], ["_c", objNull], ["_cond", {true}], ["_owner", -1]];
if (!isServer || {isNull _b} || {isNull _c} || {!alive _b} || {!alive _c}) exitWith {false};
private _mkSay = {
	params ["_m"];
	if (_owner >= 0) then {[_m] remoteExec ["MCCMK_fnc_hint", _owner]};
};
private _mkBn = getText (configOf _b >> "displayName");
private _mkCn = getText (configOf _c >> "displayName");
if (!isNull ([_c] call MCCMK_fltAttached)) exitWith {["Boat load: the helicopter already has a boat aboard"] call _mkSay; false};
if ((sizeOf (typeOf _b)) > ([10, 15] select (_c isKindOf "Plane"))) exitWith {[format ["Boat load: %1 is too big for the %2's bay", _mkBn, _mkCn]] call _mkSay; false};
private _mkCrewG = group (driver _c);
if (((crew _c) select {!((group _x) isEqualTo _mkCrewG)}) isNotEqualTo []) exitWith {["Boat load: the helicopter has men in its seats"] call _mkSay; false};
private _mkBg = group (driver _b);
private _mkRamp = _c modelToWorld [0, -15, 0];
_mkBg setVariable ["MCCMK_wpNow", [[_mkRamp select 0, _mkRamp select 1, 0], "LOAD BOAT"]];
[_mkBg] call MCCMK_fnc_wpPlan;
private _mkOk = false;
private _mkWhy = "";
private _mkStillT = -1;
private _mkStillSaid = false;
_b doMove (_c getPos [15, (getDir _c) + 180]);
while {_mkWhy == ""} do {
	if !(call _cond) exitWith {_mkWhy = "cancel"};
	if (!alive _b || {isNull (driver _b)} || {!alive (driver _b)}) exitWith {_mkWhy = "boat"};
	if (isNull _c || {!alive _c} || {(_c getVariable ["MCCMK_waterState", ""]) != "afloat"}) exitWith {_mkWhy = "left"};
	if (!isNull ([_c] call MCCMK_fltAttached)) exitWith {_mkWhy = "full"};
	private _mkRd = _c getRelDir _b;
	if ((_b distance _c) < 25 && {_mkRd > 150} && {_mkRd < 210}) exitWith {
		[_b, _c, true] call MCCMK_fnc_floatLoad;
		_mkOk = !isNull ([_c] call MCCMK_fltAttached);
		_mkWhy = ["fail", "loaded"] select _mkOk;
	};
	if ((abs (speed _b)) < 2) then {
		if (_mkStillT < 0) then {_mkStillT = time};
		if (!_mkStillSaid && {(time - _mkStillT) > 3}) then {
			_mkStillSaid = true;
		};
	} else {
		_mkStillT = -1;
		_mkStillSaid = false;
	};
	sleep ([1, 0.25] select ((_b distance _c) < 80));
};
if (_mkWhy != "cancel") then {
	_mkBg setVariable ["MCCMK_wpNow", nil];
	[_mkBg] call MCCMK_fnc_wpPlan;
};
switch (_mkWhy) do {
	case "loaded": {["Boat loaded"] call _mkSay};
	case "left": {["Boat load: the helicopter has left"] call _mkSay};
	case "full": {["Boat load: the helicopter already has a boat aboard"] call _mkSay};
	default {};
};
_mkOk
