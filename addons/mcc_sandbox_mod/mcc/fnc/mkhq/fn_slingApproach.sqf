params ["_veh", "_nr", "_cargo", ["_landThere", false], ["_hAbove", 11], ["_tMax", 180], ["_landMode", "LAND"], ["_dyn", false]];
if (isNull _veh || {isNull _cargo}) exitWith {};
if (!local _veh) exitWith { _this remoteExec ["MCCMK_fnc_slingApproach", _veh]; };
_veh engineOn true;
private _hookRel = [];
private _ptZ = -1e9;
if (_dyn) then {
	{ _veh setVariable [_x select 0, _x select 1]; } forEach [["MCCMK_slStr", 6], ["MCCMK_slStrT", diag_tickTime + 0.5], ["MCCMK_slOk", -1], ["MCCMK_slLow", false]];
	private _hk = getText (configOf _veh >> "slingLoadMemoryPoint");
	if (_hk != "") then {
		private _hp = _veh selectionPosition [_hk, "Memory"];
		if (_hp isNotEqualTo [0, 0, 0]) then { _hookRel = _hp; };
	};
	{
		private _cp = _cargo selectionPosition [_x, "Memory"];
		if (_cp isNotEqualTo [0, 0, 0]) then { _ptZ = _ptZ max ((_cargo modelToWorldWorld _cp) select 2); };
	} forEach (getArray (configOf _cargo >> "slingLoadCargoMemoryPoints"));
	if (_hookRel isEqualTo [] || {_ptZ < -1e8}) then { _hookRel = []; _ptZ = -1e9; };
};
_veh setVariable ["MCCMK_slGap", -1];
if (_landThere) then { { _veh setVariable [_x select 0, _x select 1]; } forEach [["MCCMK_slSide", -1], ["MCCMK_slSideT", diag_tickTime + 0.5], ["MCCMK_slSideOk", -1], ["MCCMK_slStr", 6], ["MCCMK_slStrT", diag_tickTime + 0.5], ["MCCMK_slOk", -1], ["MCCMK_slLow", false]]; };
if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac sling: approach to %1 taken over by script - %2 m away, helicopter %3 m above the ground, %4 km/h", typeOf _cargo, round (_veh distance2D _cargo), round ((getPos _veh) select 2), round (speed _veh)]};
addMissionEventHandler ["EachFrame", {
	_thisArgs params ["_veh", "_nr", "_cargo", "_t0", "_landThere", "_hAbove", "_tMax", "_landMode", "_dyn", "_hookRel", "_ptZ"];
	if (!alive _veh || {isNull _cargo} || {(getSlingLoad _veh) isEqualTo _cargo} || {(_veh getVariable ["MCCMK_evacOrderN", 0]) != _nr} || {isNull (driver _veh)} || {isPlayer (driver _veh)} || {(time - _t0) > _tMax}) exitWith {
		_veh setVariable ["MCCMK_slAppFloor", nil];
		_veh setVariable ["MCCMK_slAppCheck", nil];
		_veh setVariable ["MCCMK_slAppArr", nil];
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
	};
	if (isGamePaused) exitWith {};
	private _dt = diag_deltaTime min 0.1;
	private _pos = getPosASL _veh;
	private _cp = getPosASL _cargo;
	private _dx = (_cp select 0) - (_pos select 0);
	private _dy = (_cp select 1) - (_pos select 1);
	private _dist = sqrt ((_dx * _dx) + (_dy * _dy));
	private _vel = velocity _veh;
	private _hTgt = ((_cargo modelToWorldWorld [0, 0, ((boundingBoxReal _cargo) select 1) select 2]) select 2) + _hAbove;
	if (_hookRel isNotEqualTo []) then {
		private _hookZ = (_veh modelToWorldWorld _hookRel) select 2;
		_veh setVariable ["MCCMK_slGap", _hookZ - _ptZ];
		_hTgt = _ptZ + 10 + ((_pos select 2) - _hookZ);
	};
	if (time > (_veh getVariable ["MCCMK_slAppCheck", 0])) then {
		_veh setVariable ["MCCMK_slAppCheck", time + 0.25];
		private _pts = [[0, 0], [9, 0], [-9, 0], [0, 9], [0, -9]];
		if (_dist > 1) then {
			{ if (_dist > _x) then { _pts pushBack [(_dx / _dist) * _x, (_dy / _dist) * _x]; }; } forEach [10, 20, 30];
		};
		private _floor = -1e9;
		{
			private _px = (_pos select 0) + (_x select 0);
			private _py = (_pos select 1) + (_x select 1);
			private _terr = (getTerrainHeightASL [_px, _py]) max 0;
			private _top = _terr;
			private _hits = lineIntersectsSurfaces [[_px, _py, _terr + 300], [_px, _py, _terr - 1], _veh, _cargo, true, 1, "GEOM", "NONE"];
			if (_hits isNotEqualTo []) then { _top = _top max (((_hits select 0) select 0) select 2); };
			_floor = _floor max (_top + 6);
		} forEach _pts;
		_veh setVariable ["MCCMK_slAppFloor", _floor];
	};
	private _floor = _veh getVariable ["MCCMK_slAppFloor", _hTgt];
	private _line = _hTgt + (_dist * 0.25);
	private _wantZ = _floor max ((((_pos select 2) max _hTgt)) min _line);
	private _hErr = _wantZ - (_pos select 2);
	private _wz = ((_hErr * 0.6) max -4) min 4;
	private _wx = 0;
	private _wy = 0;
	if (_dist > 0.3) then {
		private _sp = (sqrt (2 * 1.5 * (_dist - 0.3))) min (if (_landThere) then {7} else {12});
		_wx = (_dx / _dist) * _sp;
		_wy = (_dy / _dist) * _sp;
	};
	private _ax = _wx - (_vel select 0);
	private _ay = _wy - (_vel select 1);
	private _aLen = sqrt ((_ax * _ax) + (_ay * _ay));
	private _aMax = (if (_landThere) then {[_veh, _wx, _wy, 4, "landing hop"] call MCCMK_fnc_slSide} else {4}) * _dt;
	if (_aLen > _aMax) then { _ax = (_ax / _aLen) * _aMax; _ay = (_ay / _aLen) * _aMax; };
	private _az = _wz - (_vel select 2);
	private _azMax = (if (_dyn) then {[_veh, _wz, "pick-up"] call MCCMK_fnc_slStr} else {if (_landThere) then {[_veh, _wz, "landing hop"] call MCCMK_fnc_slStr} else {6}}) * _dt;
	_az = (_az max (-_azMax)) min _azMax;
	_veh setVelocity [(_vel select 0) + _ax, (_vel select 1) + _ay, (_vel select 2) + _az];
	if (_dist < 3 && {!(_veh getVariable ["MCCMK_slAppArr", false])}) then {
		_veh setVariable ["MCCMK_slAppArr", true];
		if ((missionNamespace getVariable ["MCC_debug", false]) && {!_landThere}) then {private _topZ = (_cargo modelToWorldWorld [0, 0, ((boundingBoxReal _cargo) select 1) select 2]) select 2; private _gp = _veh getVariable ["MCCMK_slGap", -1]; diag_log format ["MCC MK evac sling: arrived over %1 after %2 s of the script's approach - %3 m above its top (wanted %6, kept above %4 m by what is nearby), %5 km/h%7", typeOf _cargo, round (time - _t0), (round (((_pos select 2) - _topZ) * 10)) / 10, (round ((_floor - _topZ) * 10)) / 10, round (speed _veh), (round ((_hTgt - _topZ) * 10)) / 10, if (_gp >= 0) then {format [" | hook to sling point %1 m (wanted 10)", (round (_gp * 10)) / 10]} else {if (_dyn) then {" | no hook / sling points in the config - 11 m above the top"} else {""}}]};
	};
	if (_landThere && {_dist < 2} && {(sqrt (((_vel select 0) ^ 2) + ((_vel select 1) ^ 2))) < 1.5}) then {
		if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format ["MCC MK evac: %1 over its landing spot after %2 s of the script's approach (%3 m from it, %4 m up) - landing", typeOf _veh, round (time - _t0), (round (_dist * 10)) / 10, round ((getPos _veh) select 2)]};
		_veh land _landMode;
		_veh setVariable ["MCCMK_slAppFloor", nil];
		_veh setVariable ["MCCMK_slAppCheck", nil];
		_veh setVariable ["MCCMK_slAppArr", nil];
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
	};
}, [_veh, _nr, _cargo, time, _landThere, _hAbove, _tMax, _landMode, _dyn, _hookRel, _ptZ]];
