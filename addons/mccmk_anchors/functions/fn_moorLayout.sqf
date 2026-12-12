/*
    ANC_fnc_moorLayout
    Which mooring points a boat type uses, chosen in the attachment point editor (L key) and saved per boat type with
    the other points:
      "ends" - bow and stern lines (default): moorBow and moorStern "sides" - port / starboard side cleats, one
      towards the bow and one towards
                the stern: moorFwd and moorAft (on the side facing the dock)
    [boat or class name]
*/
params ["_b"];
// a layout saved for this boat only comes first
if (_b isEqualType objNull && {((_b getVariable ["ANC_boatPoints", []]) findIf {(_x select 0) isEqualTo "moorLayout"}) >= 0}) exitWith {
    private _v = (((_b getVariable ["ANC_boatPoints", []]) select {(_x select 0) isEqualTo "moorLayout"}) select 0) select 1;
    if (count _v == 3 && {(_v select 0) == 1}) then {"sides"} else {"ends"}
};
private _class = if (_b isEqualType objNull) then {typeOf _b} else {_b};
private _all = missionNamespace getVariable ["ANC_pointOverrides", createHashMap];
private _forClass = _all getOrDefault [_class, createHashMap];
private _v = _forClass getOrDefault ["moorLayout", []];
if (count _v != 3) then {
    private _fnModel = {
        params ["_c"];
        private _m = toLower (getText (configFile >> "CfgVehicles" >> _c >> "model"));
        if ((_m select [0, 1]) isEqualTo "\") then {_m = _m select [1]};
        if ((count _m) > 4 && {(_m select [(count _m) - 4]) isEqualTo ".p3d"}) then {_m = _m select [0, (count _m) - 4]};
        _m
    };
    private _model = [_class] call _fnModel;
    if (_model != "") then {
        {
            if (count _v != 3 && {"moorLayout" in _y} && {([_x] call _fnModel) isEqualTo _model}) then {_v = _y get "moorLayout"};
        } forEach _all;
    };
};
if (count _v == 3 && {(_v select 0) == 1}) then {"sides"} else {"ends"}
