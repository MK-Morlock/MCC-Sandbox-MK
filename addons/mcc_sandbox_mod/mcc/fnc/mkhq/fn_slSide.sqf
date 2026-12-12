params ["_veh", "_wx", "_wy", "_base", "_what"];
private _now = diag_tickTime;
if (_now > (_veh getVariable ["MCCMK_slSideT", 0])) then {
	_veh setVariable ["MCCMK_slSideT", _now + 0.5];
	private _s = (_veh getVariable ["MCCMK_slSide", -1]) max _base;
	private _vel = velocity _veh;
	private _want = sqrt ((_wx * _wx) + (_wy * _wy));
	private _tow = if (_want > 0) then {(((_vel select 0) * _wx) + ((_vel select 1) * _wy)) / _want} else {0};
	private _err = sqrt ((((_vel select 0) - _wx) ^ 2) + (((_vel select 1) - _wy) ^ 2));
	private _dbg = missionNamespace getVariable ["MCC_debug", false];
	if (_tow < (_want - 1)) then {
		_veh setVariable ["MCCMK_slSideOk", -1];
		if (_s < (_base * 5)) then {
			_s = (_s + (_base * 0.5)) min (_base * 5);
			_veh setVariable ["MCCMK_slSide", _s];
			if (_dbg) then {diag_log format ["MCC MK evac sling sideways strength: %1 %2 - up to %3 (towards the spot %4 m/s, asked %5)", typeOf _veh, _what, _s, (round (_tow * 10)) / 10, (round (_want * 10)) / 10]};
		};
	} else {
		if (_err < 0.5) then {
			if ((_veh getVariable ["MCCMK_slSideOk", -1]) < 0) then { _veh setVariable ["MCCMK_slSideOk", _now]; };
			if ((_now - (_veh getVariable ["MCCMK_slSideOk", _now])) >= 2 && {_s > _base}) then {
				_s = (_s - (_base * 0.5)) max _base;
				_veh setVariable ["MCCMK_slSide", _s];
				if (_dbg) then {diag_log format ["MCC MK evac sling sideways strength: %1 %2 - following, down to %3", typeOf _veh, _what, _s]};
			};
		} else { _veh setVariable ["MCCMK_slSideOk", -1]; };
	};
};
(_veh getVariable ["MCCMK_slSide", -1]) max _base
