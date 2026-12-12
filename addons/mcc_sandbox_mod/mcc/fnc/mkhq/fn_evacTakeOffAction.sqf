params [["_heli", objNull, [objNull]]];
if (!hasInterface || {isNull _heli} || {_heli getVariable ["MCCMK_evacTakeOffAdded", false]}) exitWith {};
_heli setVariable ["MCCMK_evacTakeOffAdded", true];
private _menu = call MCCMK_fnc_aceMode;
private _ace = !isNil "ace_interact_menu_fnc_createAction";
if (_ace && {_menu in [0, 2]}) then {
	private _a = ["MCCMK_evacTakeOff", "Take off", "", {_target setVariable ["MCCMK_evacTakeOff", true, true]}, {!visibleMap && {(vehicle _player) == _target} && {_target getVariable ["MCCMK_evacHolding", false]}}] call ace_interact_menu_fnc_createAction;
	[_heli, 1, ["ACE_SelfActions"], _a] call ace_interact_menu_fnc_addActionToObject;
};
if (!_ace || {_menu in [0, 1]}) then {
	_heli addAction ["Take off", {(_this select 0) setVariable ["MCCMK_evacTakeOff", true, true]}, [], 6, true, true, "", "(vehicle _this) == _target && {_target getVariable ['MCCMK_evacHolding', false]}"];
};
