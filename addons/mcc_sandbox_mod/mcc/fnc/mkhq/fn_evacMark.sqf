params [["_mode", "show", [""]], ["_heli", objNull, [objNull]], ["_pos", [], [[]]], ["_text", "", [""]], ["_names", [], [[]]], ["_tokVar", "", [""]], ["_tokVal", 0, [0]]];

if (!hasInterface || {isNull _heli} || {(count _pos) < 2}) exitWith {};

if (_mode == "show") then {
	private _mk = "MCCMK_evacMk_" + (netId _heli);
	deleteMarkerLocal _mk;
	createMarkerLocal [_mk, _pos];
	_mk setMarkerShapeLocal "ICON";
	private _mt = "hd_end";
	{ if (isClass (configFile >> "CfgMarkers" >> _x)) exitWith {_mt = _x}; } forEach ["move", "Move", "waypoint"];
	if (_text in ["Infil", "Exfil", "Sling Load", "Sling Load LZ"]) then {_mt = "hd_pickup"};
	_mk setMarkerTypeLocal _mt;
	_mk setMarkerSizeLocal [0.5, 0.5];	//(MK) half size - the text with it
	_mk setMarkerColorLocal "ColorBLUFOR";
	_mk setMarkerTextLocal format ["%1: %2", ["name", _heli] call MCCMK_fnc_evacGround, _text];	//(MK) with the helicopter's name
	_names = [_mk];
	_tokVar = _mk + "_tok";
	_tokVal = (missionNamespace getVariable [_tokVar, 0]) + 1;
	missionNamespace setVariable [_tokVar, _tokVal];
};

private _n0 = _heli getVariable ["MCCMK_evacOrderN", -1];
private _mine = _n0;
private _settled = false;
private _t0 = time;
private _why = "";
private _landT = -1;
//(MK) a car or boat: its marker goes once its driver has finished the route and it has stopped (it stops short of the
// point, so a Move marker stayed for good) - after it has moved, or it was within 30 m to begin with
private _fly = [_heli] call MCCMK_fnc_evacFlies;
private _moved = (_heli distance2D _pos) < 30;
private _stopT = -1;
while {_why == ""} do {
	uiSleep 1;
	if ((missionNamespace getVariable [_tokVar, 0]) != _tokVal) exitWith {_why = "replaced"};
	if (isNull _heli || {!alive _heli}) exitWith {_why = "helicopter lost"};
	private _n = _heli getVariable ["MCCMK_evacOrderN", -1];
	if (!_settled) then {
		if (_n != _n0) then {_mine = _n; _settled = true} else {if (time > _t0 + 10) then {_settled = true}};
	};
	if (_settled && {_n != _mine}) exitWith {_why = "a newer order"};
	private _d = _heli distance2D _pos;
	if (!_fly && {_settled}) then {
		if ((abs (speed _heli)) > 3) then {_moved = true};
		private _g = group (driver _heli);
		if (_moved && {!isNull _g} && {(currentWaypoint _g) >= (count (waypoints _g))} && {(abs (speed _heli)) < 1}) then {
			if (_stopT < 0) then {_stopT = time};
			if (time > _stopT + 4) then {
				_why = "arrived";
			};
		} else {_stopT = -1};
	};
	if (_why != "") exitWith {};
	switch (true) do {
		case (_text in ["Move", "Precise Move", "Hold", "Wave Off"]): {};
		case (_text == "Sling Load"): { if (!isNull (getSlingLoad _heli)) then {_why = "load hooked on"} };
		case (_text == "Sling Load LZ"): { if (isNull (getSlingLoad _heli) && {_d < 150}) then {_why = "load set down"} };
		default {
			if (_d < 150 && {isTouchingGround _heli || {((getPosATL _heli) select 2) < 1}} && {(abs (speed _heli)) < 2}) then {
				if (_landT < 0) then {_landT = time};
				if (time > _landT + 4) then {_why = "landed"};
			} else {_landT = -1};
		};
	};
};
if (_why != "replaced") then {{deleteMarkerLocal _x} forEach _names};
