//(MK) the zones that exist, as numbers 1, 2, 3... (sorted, each once): MCC_zones_numbers can hold gaps, repeats and deleted
// zones - its two uses (a slot per zone number in MCC's original code, a plain list in MK's) were mixed. A zone exists while
// it has a position that isn't the deleted one ([-5000,-5000,0]). [] -> array of numbers
private _pos = missionNamespace getVariable ["mcc_zone_pos", []];
private _out = [];
{
	if (!isNil "_x" && {_x isEqualType 0} && {!(_x in _out)}) then {
		private _p = _pos param [_x, []];
		if (!isNil "_p" && {_p isEqualType []} && {count _p in [2, 3]} && {!(_p isEqualTo [-5000,-5000,0])}) then {_out pushBack _x};
	};
} forEach (missionNamespace getVariable ["MCC_zones_numbers", []]);
_out sort true;
_out
