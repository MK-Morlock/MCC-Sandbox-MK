/*
    ANC_fnc_aiWatch  (server, every 2 s)
    AI-crewed boats that are anchored, moored or have a shore line out.

    The driver is held still (vanilla disableAI "MOVE") from the moment the boat is anchored or moored, so it can't
    drive off with the anchor down. When the crew are given an order to move, they weigh anchor / cast off - still
    held - and only then is the driver let go to carry out the order.

    "An order" is any of: a new waypoint or moving on to the next one (Eden, Zeus, High Command - including mods that
    issue normal waypoints); a direct order from the command menu (currentCommand); somewhere to go
    (expectedDestination); the crew going into combat.

    Only looks at boats with something out, plus held drivers - next to nothing when no AI boats are anchored.
*/
if (isNil "ANC_aiPaused") then {ANC_aiPaused = []};

// Let drivers go once their boat is free - or a player has taken the wheel.
{
    private _b = _x;
    if (isNull _b || {(_b getVariable ["ANC_mode", ""]) isEqualTo ""} || {isPlayer (driver _b)}) then {[_b, false] call ANC_fnc_aiPause};
} forEach +ANC_aiPaused;

{
    private _boat = _x;
    private _mode = _boat getVariable ["ANC_mode", ""];
    // A kedge being dropped or paying out on the run in to a beach: the craft must keep going, so it isn't held and
    // new waypoints don't weigh it.
    private _running = _mode isEqualTo "kedge" && {(_boat getVariable ["ANC_state", ""]) in ["lowering", "kedgePaying"]};
    if (_running) then {_boat setVariable ["ANC_aiBase", nil]};
    if (alive _boat && {_mode in ["anchor", "kedge", "moor", "shore"]} && {!_running}) then {
        private _crew = (crew _boat) select {alive _x};
        // a player aboard who isn't driving doesn't stop the AI crew carrying out an order - as in vanilla, where High Command orders still reach the boat; only a player at the wheel takes it over
        if ((_crew findIf {!isPlayer _x}) >= 0 && {!isPlayer (driver _boat)}) then {
            // Hold the driver while anything is out.
            if !(_boat in ANC_aiPaused) then {[_boat, true] call ANC_fnc_aiPause};

            private _stE = _boat getVariable ["ANC_state", ""];
            private _setE = (_mode isEqualTo "anchor" && {_stE isEqualTo "fixed"}) || {_mode isEqualTo "moor" && {_stE isEqualTo "moored"}};
            if (_setE && {missionNamespace getVariable ["ANC_aiEngineOff", true]} && {!(_boat getVariable ["ANC_aiWeighing", false])}) then {
                private _t0 = _boat getVariable ["ANC_engSetT", -1];
                if (_t0 < 0) then {_boat setVariable ["ANC_engSetT", time]} else {
                    if (time >= _t0 + 30 && {isEngineOn _boat}) then {
                        [[_boat], "engineOff", _boat] call ANC_fnc_remote;
                        if (missionNamespace getVariable ["ANC_debug", false]) then {
                            diag_log format ["[Anchors] Engine off: %1 | %2 | anchor state '%3' | %4 s after it set", typeOf _boat,
                                ["first time since it set", "the AI had started it again while held"] select (_boat getVariable ["ANC_engOff", false]), _stE, round (time - _t0)];
                        };
                        _boat setVariable ["ANC_engOff", true];
                    };
                };
            } else {
                _boat setVariable ["ANC_engSetT", nil];
            };

            if !(_boat getVariable ["ANC_aiWeighing", false]) then {
                private _drv = driver _boat;
                // the driver's group: a player in any other seat becomes the boat's effective commander, but the boat's waypoints (High Command's too) stay with the driver's group
                private _grp = group ([(_crew select {!isPlayer _x}) select 0, _drv] select (!isNull _drv && {alive _drv}));
                private _now = [count (waypoints _grp), currentWaypoint _grp];
                private _base = _boat getVariable ["ANC_aiBase", []];
                if (count _base == 0) exitWith {_boat setVariable ["ANC_aiBase", _now]};
                // a boat anchored on arrival still reports the trip it has just finished: only a different destination or a new waypoint after that is an order to weigh anchor
                private _ad = _boat getVariable ["ANC_arrDest", []];
                private _same = alive _drv && {_ad isNotEqualTo []} && {(((expectedDestination _drv) select 0) distance2D _ad) <= 20};
                private _ordered = (!(_now isEqualTo _base) && {(_now select 0) > (_base select 0) || {(_now select 1) < (_now select 0)}})
                    || {!_same && {!isNull _drv && {!((currentCommand _drv) in ["", "WAIT", "STOP"])}}}
                    || {!_same && {alive _drv && {!(((expectedDestination _drv) select 1) in ["DoNotPlan", "DoNotPlanFormation"])}}}
                    || {(behaviour (leader _grp)) isEqualTo "COMBAT"};
                private _st = _boat getVariable ["ANC_state", ""];
                if (_ordered && {missionNamespace getVariable ["ANC_debug", false]} && {!((_boat getVariable ["ANC_dbgOrd", ""]) isEqualTo _st)}) then {
                    _boat setVariable ["ANC_dbgOrd", _st];
                    private _ec = effectiveCommander _boat;
                    diag_log format ["[Anchors] AI order seen: %1 | anchor state '%2' | driver held %3 (driver MOVE %4) | effective commander %5 (%6) | waypoints %7, on %8 | driver's order '%9' / '%10' | speed %11 km/h",
                        typeOf _boat, _st, _boat in ANC_aiPaused, !isNull _drv && {_drv checkAIFeature "MOVE"}, name _ec, ["AI", "player"] select (isPlayer _ec), _now select 0, _now select 1,
                        if (!alive _drv) then {""} else {(expectedDestination _drv) select 1}, if (isNull _drv) then {""} else {currentCommand _drv}, round (speed _boat)];
                };
                if (!_ordered) then {_boat setVariable ["ANC_dbgOrd", nil]};
                // an order while the anchor is still going down: it stops there and is weighed straight away, so the boat doesn't drive off with it
                if (_ordered && {_st isEqualTo "lowering"} && {_mode in ["anchor", "kedge"]}) exitWith {
                    _boat setVariable ["ANC_aiWeighing", true];
                    _boat setVariable ["ANC_aiBase", nil];
                    _boat setVariable ["ANC_trip", true];
                    _boat setVariable ["ANC_arriveDone", nil];
                    _boat setVariable ["ANC_arrDest", nil];
                    _boat setVariable ["ANC_stopLower", objNull];
                };
                if (_ordered && {_st in ["fixed", "hanging", "kedgePaying", "moored", "loose", "held", "tied"]}) then {
                    _boat setVariable ["ANC_aiWeighing", true];
                    _boat setVariable ["ANC_aiBase", nil];
                    _boat setVariable ["ANC_trip", true];
                    _boat setVariable ["ANC_arriveDone", nil];
                    _boat setVariable ["ANC_arrDest", nil];
                    [_boat, "weigh", objNull] call ANC_fnc_aiOrder;
                };
            };
        };
    };
} forEach ((missionNamespace getVariable ["ANC_lineBoats", []]) + ((missionNamespace getVariable ["ANC_driftShips", []]) select {(_x getVariable ["ANC_state", ""]) isEqualTo "lowering" && {!(_x in (missionNamespace getVariable ["ANC_lineBoats", []]))}}));
