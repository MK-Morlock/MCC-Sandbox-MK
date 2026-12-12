params ["_veh", "_wz", "_what"];
private _now = diag_tickTime;
if (_now > (_veh getVariable ["MCCMK_slStrT", 0])) then {
	_veh setVariable ["MCCMK_slStrT", _now + 0.5];
	private _s = _veh getVariable ["MCCMK_slStr", 6];
	private _vz = (velocity _veh) select 2;
	private _dbg = missionNamespace getVariable ["MCC_debug", false];
	if ((abs (_vz - _wz)) > 1) then {
		_veh setVariable ["MCCMK_slOk", -1];
		if (_wz < -0.5 && {_vz > (_wz + 1)} && {!(_veh getVariable ["MCCMK_slLow", false])}) then {
			_veh setVariable ["MCCMK_slLow", true];
			_veh flyInHeight 10;
			if (_dbg) then {diag_log format ["MCC MK evac sling strength: %1 %2 - not following (climb %3 m/s, asked %4) - pilot's flying height set to 10 m", typeOf _veh, _what, (round (_vz * 10)) / 10, (round (_wz * 10)) / 10]};
		};
		if (_s < 30) then {
			_s = (_s + 3) min 30;
			_veh setVariable ["MCCMK_slStr", _s];
			if (_dbg) then {diag_log format ["MCC MK evac sling strength: %1 %2 - up to %3 (climb %4 m/s, asked %5 - %6)", typeOf _veh, _what, _s, (round (_vz * 10)) / 10, (round (_wz * 10)) / 10, if (_vz < _wz) then {"too fast down, braking"} else {if (_wz < -0.5) then {"too slow"} else {"climbing, braking"}}]};
		};
	} else {
		if ((abs (_vz - _wz)) < 0.5) then {
			if ((_veh getVariable ["MCCMK_slOk", -1]) < 0) then { _veh setVariable ["MCCMK_slOk", _now]; };
			if ((_now - (_veh getVariable ["MCCMK_slOk", _now])) >= 2 && {_s > 6}) then {
				_s = (_s - 3) max 6;
				_veh setVariable ["MCCMK_slStr", _s];
				if (_dbg) then {diag_log format ["MCC MK evac sling strength: %1 %2 - following, down to %3", typeOf _veh, _what, _s]};
			};
		} else { _veh setVariable ["MCCMK_slOk", -1]; };
	};
};
_veh getVariable ["MCCMK_slStr", 6]
