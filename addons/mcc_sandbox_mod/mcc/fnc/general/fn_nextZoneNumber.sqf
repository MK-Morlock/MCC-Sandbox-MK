private _used = [] call MCCMK_fnc_zoneNumbers;	//(MK) only zones that exist (no deleted ones, gaps or repeats)
private _n = 1;
while {_n in _used} do {_n = _n + 1};
_n
