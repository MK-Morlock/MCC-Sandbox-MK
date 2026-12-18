//(MK) 3D editor, G (pick up and set down): moves an object, on the machine where it is local (a turn only works
// there), to the place and facing of its copy; sent here by remoteExec with the object as the target
params [["_obj", objNull, [objNull]], ["_posASL", [], [[]]], ["_dir", [0, 1, 0], [[]]], ["_up", [0, 0, 1], [[]]]];
if (isNull _obj || {count _posASL < 3}) exitWith {};
if (!local _obj) exitWith {_this remoteExec ["MCCMK_fnc_move3D", _obj]};
if (_obj isKindOf "Man") then {
	_obj setDir ((_dir select 0) atan2 (_dir select 1));
} else {
	_obj setVectorDirAndUp [_dir, _up];
};
_obj setPosASL _posASL;
if (_obj isKindOf "AllVehicles" && {!(_obj isKindOf "Man")}) then {_obj setVelocity [0, 0, 0]};
