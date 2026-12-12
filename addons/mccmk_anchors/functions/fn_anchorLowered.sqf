/*
    ANC_fnc_anchorLowered  (server, spawned by ANC_fnc_anchorDeploy once the anchor has stopped going down)
    [boat, on the bottom]
*/
params ["_boat", "_onBottom"];
(_boat getVariable ["ANC_lowerArgs", []]) params [["_b", objNull], ["_player", objNull], ["_point", [0, 0, 0]], ["_max", 0], ["_rodeName", ""], ["_isKedge", false], ["_end", objNull]];
_boat setVariable ["ANC_lowerArgs", nil];
if (!alive _boat || {isNull _end}) exitWith {[_boat] call ANC_fnc_cleanup};
if (!isNil {_boat getVariable "ANC_stopLower"}) exitWith {
    private _by = _boat getVariable ["ANC_stopLower", _player];
    _boat setVariable ["ANC_stopLower", nil];
    _boat setVariable ["ANC_state", "hanging"];
    if (missionNamespace getVariable ["ANC_debug", false]) then {diag_log format ["[Anchors] %1: anchor stopped on its way down (%2 m out) - weighing it", typeOf _boat, (ropeLength (_boat getVariable ["ANC_rope", objNull])) toFixed 1]};
    [_boat, _by] call ANC_fnc_anchorRaise;
};

if (!_onBottom) exitWith {
    _boat setVariable ["ANC_state", "hanging"];
    [_boat, format ["Too deep - the anchor can't reach the bottom on %1 m of %2. It's hanging and won't hold.", _max, _rodeName], _player] call ANC_fnc_tellBoat;
    [_boat] spawn ANC_fnc_watchdog;
};

if (_isKedge) exitWith {
    [_boat] call ANC_fnc_digIn;
    _boat setVariable ["ANC_state", "kedgePaying"];
    [_boat, "Kedge anchor down - paying out cable. Stop or beach the craft and the brake goes on.", _player] call ANC_fnc_tellBoat;
    [_boat] spawn ANC_fnc_watchdog;
};

[_boat, _player] call ANC_fnc_anchorSet;
[_boat] spawn ANC_fnc_watchdog;
