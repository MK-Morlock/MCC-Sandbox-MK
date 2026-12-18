params [["_h", objNull], ["_kind", "fly"], ["_v", -1]];
if (isNull _h || {!local _h} || {!alive _h}) exitWith {};
if (_v > 0) then {_h setVariable [["MCCMK_evacHov", "MCCMK_evacLastH"] select (_kind == "fly"), _v, true]};
if (isNull (driver _h) || {isPlayer (driver _h)}) exitWith {};
(_h getVariable ["MCCMK_evacPhase", [-1, "", -1]]) params ["_id", "_ph", "_ld"];
if (_id != (_h getVariable ["MCC_evacOrder", 0])) exitWith {};
private _sl = !isNull (getSlingLoad _h);
private _gid = _h getVariable ["MCCMK_glideId", -1];
private _gl = _gid isEqualTo (_h getVariable ["MCCMK_glideLive", -2]);
if (_kind == "fly") exitWith {
	private _f = _h getVariable ["MCCMK_evacLastH", 25];
	if (_gl) then {_h setVariable ["MCCMK_glideFly", _f]};
	if (_ph != "cruise" || {!(_gl || {_gid isEqualTo -1})}) exitWith {};
	_f = _f max ([0, 40] select _sl);
	_h flyInHeight _f;
};
private _hv = (_h getVariable ["MCCMK_evacHov", 25]) max ([5, 1] select (_ld == 2));
_hv = if (_ld == 2) then {_hv max ([0, 40] select _sl)} else {_hv min ([50, 100] select (_ld == 5))};
if (_gl) then {_h setVariable ["MCCMK_glideHov", _hv]};
if (_ph != "hover") exitWith {};
if (isTouchingGround _h && {_ld == 2}) exitWith {
	private _sp = _h getVariable ["MCCMK_mhSpot", []];
	if (_sp isEqualTo []) exitWith {};
	[[_sp], _h getVariable ["MCCMK_evacLastH", 25], 2, [netId _h, _h]] remoteExec ["MCC_fnc_evacMove", _h, false];
};
_h setVariable ["MCCMK_ropeAimLive", [_h getVariable ["MCCMK_ropePosId", 0], _hv]];
_h setVariable ["MCCMK_ropeCheck", 0];
_h setVariable ["MCCMK_ropeUpT", 0];
