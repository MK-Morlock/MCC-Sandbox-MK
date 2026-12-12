params [["_g", grpNull, [grpNull]], ["_pos", [0, 0, 0], [[]]]];
if (isNull _g) exitWith {};
private _l = leader _g;
private _d = (getPosATL _l) getDir _pos;
private _form = toUpper (formation _g);
{
	private _i = _forEachIndex + 1;
	private _row = ceil (_i / 2);
	private _s = [1, -1] select (_i % 2 == 0);
	private _off = switch (_form) do {
		case "LINE": {[_s * 5 * _row, 0]};
		case "COLUMN";
		case "FILE": {[0, -5 * _i]};
		case "STAG COLUMN": {[_s * 2.5, -5 * _i]};
		case "ECH LEFT": {[-5 * _i, -5 * _i]};
		case "ECH RIGHT": {[5 * _i, -5 * _i]};
		case "VEE": {[_s * 5 * _row, 5 * _row]};
		default {[_s * 5 * _row, -5 * _row]};
	};
	_off params ["_lx", "_ly"];
	private _slot = [(_pos select 0) + (_lx * cos _d) + (_ly * sin _d), (_pos select 1) + (_ly * cos _d) - (_lx * sin _d), 0];
	if (alive _x && {!isPlayer _x} && {vehicle _x == _x}) then {
		_x doMove _slot;
	};
} forEach ((units _g) select {_x != _l});
private _tok = (_g getVariable ["MCC_fmToken", 0]) + 1;
_g setVariable ["MCC_fmToken", _tok];
[_g, _pos, _tok] spawn {
	params ["_g", "_p", "_tok"];
	private _t = time + 1200;
	waitUntil {sleep 2; isNull _g || {time > _t} || {(_g getVariable ["MCC_fmToken", 0]) != _tok} || {((leader _g) distance2D _p) < 25}};
	if (!isNull _g && {(_g getVariable ["MCC_fmToken", 0]) == _tok}) then {
		_g setFormDir (getDir (leader _g));
		{if (!isPlayer _x && {alive _x}) then {_x doFollow (leader _g)}} forEach (units _g);
	};
};
