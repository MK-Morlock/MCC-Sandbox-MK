/*
	MCCMK_fnc_spawnKind - (MK) the Spawn panel's chosen Class row as MCC's basic kind: 0 infantry, 1 wheeled, 2 tracked /
	static, 3 motorcycle, 4 helicopter, 5 fixed-wing, 6 boat, 7 ammo; -1 with nothing chosen, or Groups shown.
	The Type list shows Arma's editor categories (MCC_fnc_spawnLists) and one category can hold several kinds, so each
	Class row carries its kind in its value: kind x 100000 + its place in that kind's list (MCCMK_fnc_classRow: the place).
	["ui"]: the controls that depend on the kind are set for the chosen row - Empty, Start (aircraft), lights, Garage.
*/
disableSerialization;
params [["_mode", ""]];
if !(_mode isEqualType "") then {_mode = ""};
private _d = findDisplay 2994;
if (isNull _d) exitWith {-1};
private _c = _d displayCtrl 3011;
private _units = _c getVariable ["MCCMK_classKinds", false];
private _r = lbCurSel _c;
private _k = if (!_units || {_r < 0}) then {-1} else {floor ((_c lbValue _r) / 100000)};
if (_mode != "ui" || {!_units}) exitWith {_k};
private _veh = _k in [1, 2, 3, 4, 5, 6];
(_d displayCtrl 3016) ctrlShow _veh;	//Empty
(_d displayCtrl 3017) ctrlShow _veh;
{(_d displayCtrl _x) ctrlShow (_k in [4, 5])} forEach [3091, 3092];	//Start: helicopters and fixed-wing only
{(_d displayCtrl _x) ctrlShow (_k in [1, 2, 3, 6])} forEach [3097, 3098];
if (_k in [4, 5]) then {["panel"] spawn MCCMK_fnc_spawnStartRefresh};
(_d displayCtrl 3093) ctrlEnable _veh;	//Garage: vehicles only
if (_k == 7) then {MCC_isEmpty = true};
MCC_class_index = _k max 0;
_k
