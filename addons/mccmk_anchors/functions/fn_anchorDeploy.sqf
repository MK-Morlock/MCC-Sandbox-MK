/*
    ANC_fnc_anchorDeploy  (server, spawned)
    "anchor" - lowered from the anchor point (never thrown) at a real-life rate
               for the boat's size - dinghies too. Rope / chain is paid out until the anchor is on the bottom; then it
               digs in and the scope from the settings is let out (ANC_fnc_anchorSet). Deeper than everything the boat
               carries: it hangs and doesn't hold.
    "kedge" - landing craft: dropped off the stern, usually on the run in to a
               beach. Cable pays out as the craft moves away; the brake goes on when it stops or beaches. Hauling in
               then pulls it off the beach.
    The anchor is moved by script (straight down, stays where it lands).
*/
params ["_boat", "_player", ["_aim", []], ["_anySpeed", false]];
(_boat call ANC_fnc_info) params ["_mode", "_point", "_max", "_rode", "_kind"];
private _isKedge = _mode isEqualTo "kedge";
private _fail = {
    params ["_msg"];
    _boat setVariable ["ANC_mode", ""];
    _boat setVariable ["ANC_state", ""];
    if (!isNull _player) then {[[_msg], "notify", _player] call ANC_fnc_remote};
};
if (_mode isEqualTo "") exitWith {"This boat has no anchor." call _fail};
if (!_isKedge && {abs (speed _boat) > 10}) exitWith {"Slow down to drop the anchor." call _fail};
// The Kedge waypoint drops it at any speed (landing craft let go on the run in).
if (_isKedge && {!_anySpeed} && {abs (speed _boat) > 20}) exitWith {"Too fast to drop the kedge anchor." call _fail};
if !(surfaceIsWater (_boat modelToWorldWorld _point)) exitWith {"The anchor point isn't over water." call _fail};

[_boat] call ANC_fnc_addBoatHandlers;
_boat setVariable ["ANC_state", "lowering"];
_boat setVariable ["ANC_drift", true, true]; // wind drift on (ANC_fnc_driftInit)
_boat setVariable ["ANC_owner", _player];

private _start = (_boat modelToWorldWorld _point) vectorAdd [0, 0, -0.5];
private _end = createVehicle ["Land_HelipadEmpty_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_end setPosASL _start;
_end setDir getDir _boat;
private _visual = createSimpleObject [call ANC_fnc_anchorModel, _start];
_visual attachTo [_end, [0, 0, 0]];
private _helper = call ANC_fnc_makeHelper;
// the hidden fitting (a hidden vehicle) never collides with this boat - it could knock and damage it unseen
[[_helper, _boat], "disableCollisionWith", 0] call ANC_fnc_remote;
_helper attachTo [_end, [0, 0, 0]];
// The rope runs FROM the boat (always drawn) to the hidden fitting at the anchor. Tied the other way round, Arma
// sometimes skipped drawing it.
private _rope = ropeCreate [_boat, _point, _helper, [0, 0, 0], 1.5];

_boat setVariable ["ANC_end", _end];
_boat setVariable ["ANC_visual", _visual];
_boat setVariable ["ANC_helper", _helper];
_boat setVariable ["ANC_rope", _rope];
if (missionNamespace getVariable ["ANC_debug", false]) then {diag_log format ["[Anchors] Rope created: %1 | boat %2 | from point %3 (%4 m above the water) | segments %5 | anchor model %6",
    !isNull _rope, typeOf _boat, _point, ((_boat modelToWorldVisual _point) select 2) toFixed 2,
    count (ropeSegments _rope), call ANC_fnc_anchorModel]};
if (isNull _rope) exitWith {[_boat] call ANC_fnc_cleanup};

private _rodeName = ["rope", "chain", "cable"] select ((["rope", "chain", "wire"] find _rode) max 0);
[_boat, [format ["Lowering anchor on %1 m of %2...", _max, _rodeName], "Dropping kedge anchor off the stern..."] select _isKedge, _player] call ANC_fnc_tellBoat;

private _speed = ([_boat, _isKedge] call ANC_fnc_speeds) select 0;
_boat setVariable ["ANC_stopLower", nil];
_boat setVariable ["ANC_lowerArgs", [_boat, _player, _point, _max, _rodeName, _isKedge, _end, _rope]];
[{
    params ["_args", "_handle"];
    _args params ["_boat", "_end", "_rope", "_point", "_max", "_speed", "_isKedge", "_pos", "_t0"];
    private _done = {
        params ["_on"];
        [_handle] call CBA_fnc_removePerFrameHandler;
        [_boat, _on] spawn ANC_fnc_anchorLowered;
    };
    if (!alive _boat || {isNull _end}) exitWith { [false] call _done };
    if (!isNil {_boat getVariable "ANC_stopLower"}) exitWith { [false] call _done };
    private _now = diag_tickTime;
    private _dt = ((_now - _t0) max 0) min 2;
    _args set [8, _now];
    private _seabed = getTerrainHeightASL _pos;
    private _next = (_pos select 2) - (_speed * _dt);
    private _bow = _boat modelToWorldWorld _point;
    if (_next <= _seabed + 0.2) exitWith {
        _pos set [2, _seabed + 0.2];
        _end setPosASL _pos;
        [true] call _done;
    };
    if (((_bow select 2) - _next) >= _max - 0.5) exitWith { [false] call _done };
    _pos set [2, _next];
    if (!_isKedge) then {_pos set [0, _bow select 0]; _pos set [1, _bow select 1]};
    _end setPosASL _pos;
    private _want = ((_bow distance _pos) + 1) min _max;
    if (!isNull _rope && {(_want - (ropeLength _rope)) > 0}) then {ropeUnwind [_rope, 6, (_want + 1) min _max]};
}, 0.25, [_boat, _end, _rope, _point, _max, _speed, _isKedge, +_start, diag_tickTime]] call CBA_fnc_addPerFrameHandler;
