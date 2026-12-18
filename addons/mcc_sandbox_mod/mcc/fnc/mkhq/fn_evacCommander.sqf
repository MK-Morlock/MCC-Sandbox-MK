params [["_h", objNull, [objNull]], ["_range", 1000]];
if (!alive _h || {!([_h] call MCCMK_fnc_evacFlies)}) exitWith {};
private _pilot = driver _h;
if (isNull _pilot || {!alive _pilot} || {isPlayer _pilot}) exitWith {};
private _known = [];
{_known append (_x targets [true, _range, [], 60])} forEach ((crew _h) select {alive _x && {!isPlayer _x}});
_known = _known arrayIntersect _known;
private _cmd = _pilot;
if (_known isNotEqualTo []) then {
	private _guns = ((fullCrew [_h, "turret", false]) select {
		_x params ["_u", "", "", "_path"];
		alive _u && {!isPlayer _u} && {lifeState _u != "INCAPACITATED"}
		&& {(_h weaponsTurret _path) isNotEqualTo []}
		&& {getNumber (([_h, _path] call BIS_fnc_turretConfig) >> "isCopilot") != 1}
	}) apply {_x select 0};
	private _squad = _guns select {((units group _x) findIf {isPlayer _x}) >= 0};
	private _pick = [_guns, _squad] select (_squad isNotEqualTo []);
	if (_pick isNotEqualTo []) then {
		private _cur = effectiveCommander _h;
		_cmd = if (_cur in _pick) then {_cur} else {_pick select 0};
	};
};
private _was = effectiveCommander _h;
if (_was isEqualTo _cmd) exitWith {};
if (local _h) then {_h setEffectiveCommander _cmd} else {[_h, _cmd] remoteExec ["setEffectiveCommander", _h]};
