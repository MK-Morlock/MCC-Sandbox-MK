params [["_u", objNull], ["_heli", objNull]];
if !(missionNamespace getVariable ["MCCMK_evacMenu", true]) exitWith {false};
if (isNull _heli || {!alive _heli} || {!(_u in (crew _heli))}) exitWith {false};
private _d = driver _heli;
if (isNull _d || {!alive _d} || {isPlayer _d}) exitWith {false};
if !(_heli in (missionNamespace getVariable [format ["MCC_evacVehicles_%1", _heli getVariable ["MCC_evacSide", side (group _u)]], []])) exitWith {false};
if ((missionNamespace getVariable ["MCCMK_evacMenuWho", 0]) == 1) exitWith {true};
if (_u == leader (group _u)) exitWith {true};
if ((getPlayerUID _u) != "" && {((missionNamespace getVariable ["MCC_server", objNull]) getVariable [format ["CP_commander%1", side (group _u)], ""]) == (getPlayerUID _u)}) exitWith {true};
((crew _heli) findIf {isPlayer _x && {_x == leader (group _x)}}) < 0
