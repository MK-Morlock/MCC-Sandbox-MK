if (missionNamespace getVariable ["ANC_debug", false]) then {
    private _slowL = missionNamespace getVariable ["ANC_aiArriveSpeed", 2];
    {
        private _boat = _x;
        private _drv = driver _boat;
        if (alive _boat && {!isNull _drv} && {alive _drv} && {!isPlayer _drv}) then {
            private _grp = group _drv;
            private _wps = waypoints _grp;
            private _n = count _wps;
            private _cur = currentWaypoint _grp;
            private _v = abs (speed _boat);
            private _info = format ["%1 | waypoints %2, on %3, types %4 | driver ready %5, its order '%6' | behaviour %7 | speed %8 km/h | line out '%9' | aground %10 | player aboard %11 | arrive setting %12 | manual anchoring %13",
                typeOf _boat, _n, _cur, _wps apply {waypointType _x}, unitReady _drv, (expectedDestination _drv) select 1, behaviour (leader _grp), round _v,
                _boat getVariable ["ANC_mode", ""], [_boat] call ANC_fnc_isAground, ((crew _boat) findIf {alive _x && {isPlayer _x}}) >= 0, missionNamespace getVariable ["ANC_aiArrive", true], _boat getVariable ["ANC_manualAnchor", false]];
            private _trip = _boat getVariable ["ANC_dbgTrip", -1];
            if (_trip < 0) then {
                if (_v > 3 && {(_boat getVariable ["ANC_mode", ""]) isEqualTo ""}) then {
                    _boat setVariable ["ANC_dbgTrip", time];
                    _boat setVariable ["ANC_dbgSaid", -1];
                    diag_log format ["[Anchors] AI boat set off: %1", _info];
                };
            } else {
                if !((_boat getVariable ["ANC_mode", ""]) isEqualTo "") then {
                    diag_log format ["[Anchors] AI boat's trip ended - it now has a line out: %1", _info];
                    _boat setVariable ["ANC_dbgTrip", -1];
                } else {
                    if (_v < _slowL) then {
                        if (_boat getVariable ["ANC_dbgSaid", -1] < 0) then {_boat setVariable ["ANC_dbgStopT", time]};
                        if (time > (_boat getVariable ["ANC_dbgSaid", -1]) + 10) then {
                            _boat setVariable ["ANC_dbgSaid", time];
                            diag_log format ["[Anchors] AI boat stopped, not anchored: %1 | arrival check: last waypoint done %2, more than one waypoint %3, a Cycle waypoint %4, this arrival already handled %5 | on a trip %6, the driver's destination %7 m away, commander %8 (%9)",
                                _info, _cur >= _n, _n > 1, (_wps findIf {(waypointType _x) isEqualTo "CYCLE"}) >= 0, (_boat getVariable ["ANC_arriveDone", []]) isEqualTo [_grp, _n, _cur],
                                _boat getVariable ["ANC_trip", false], round (((expectedDestination _drv) select 0) distance2D _boat), name (effectiveCommander _boat), ["AI", "player"] select (isPlayer (effectiveCommander _boat))];
                        };
                        if (time > (_boat getVariable ["ANC_dbgStopT", time]) + 120) then {
                            diag_log format ["[Anchors] AI boat still not anchored after 2 minutes stopped - no more lines for this stop: %1", _info];
                            _boat setVariable ["ANC_dbgTrip", -1];
                        };
                    } else {
                        _boat setVariable ["ANC_dbgSaid", -1];
                    };
                };
            };
        };
    } forEach (missionNamespace getVariable ["ANC_driftShips", []]);
};
if !(missionNamespace getVariable ["ANC_aiArrive", true]) exitWith {};
private _slow = missionNamespace getVariable ["ANC_aiArriveSpeed", 2];
{
    private _boat = _x;
    private _wait = false;
    if (alive _boat && {!(_boat call ANC_fnc_isSubmersible)} && {!(_boat call ANC_fnc_isLandingCraft)}) then {
        private _drv = driver _boat;
        if (!isNull _drv && {!((_boat getVariable ["ANC_mode", ""]) isEqualTo "")}) then {
            private _g = group _drv;
            if ((currentWaypoint _g) >= (count (waypoints _g))) then {_boat setVariable ["ANC_arriveDone", [_g, count (waypoints _g), currentWaypoint _g]]};
        };
        // a player aboard who isn't driving doesn't stop the AI crew carrying out an order - as in vanilla, where High Command orders still reach the boat; only a player at the wheel takes it over
        if (!isNull _drv && {alive _drv} && {!isPlayer _drv}
            && {(_boat getVariable ["ANC_mode", ""]) isEqualTo ""}
            && {!(_boat getVariable ["ANC_aiWeighing", false])}) then {
            // the driver's group: a player in any other seat becomes the boat's effective commander, but the boat's waypoints (High Command's too) stay with the driver's group
            private _grp = group _drv;
            private _wps = waypoints _grp;
            private _n = count _wps;
            private _cur = currentWaypoint _grp;
            // a waypoint still to do means a new trip: its arrival is a new one, even when High Command's single waypoint makes it look the same as the last
            if (_cur < _n) then {_boat setVariable ["ANC_arriveDone", nil]};
            // a boat on a trip (it weighed anchor or cast off for an order, or was given somewhere to go): when it has done its last waypoint (one, for High Command) and has nowhere left to go, it anchors there
            if (((expectedDestination _drv) select 1) in ["LEADER PLANNED", "VEHICLE PLANNED"]) then {_boat setVariable ["ANC_trip", true]};
            private _onTrip = _boat getVariable ["ANC_trip", false];
            // with a player aboard in command, the driver still reports the trip's destination after the last waypoint is done: being slowed down within 20 m of it counts as arrived
            if (_cur >= _n
                && {_n > 1 || {_onTrip && {unitReady _drv} && {((expectedDestination _drv) select 1) in ["DoNotPlan", "DoNotPlanFormation"]}}
                    || {_onTrip && {((expectedDestination _drv) select 1) isEqualTo "VEHICLE PLANNED"} && {(((expectedDestination _drv) select 0) distance2D _boat) <= 20}}}
                && {(_wps findIf {(waypointType _x) isEqualTo "CYCLE"}) == -1}
                && {_n == 0 || {((toLower (waypointScript (_wps select (_n - 1)))) find "fn_wp") == -1}}
                && {(behaviour (leader _grp)) != "COMBAT"}) then {
                private _key = [_grp, _n, _cur];
                if (!((_boat getVariable ["ANC_arriveDone", []]) isEqualTo _key) && {!([_boat] call ANC_fnc_isAground)}) then {
                    _wait = true;
                    if !((_boat getVariable ["ANC_arriveKey", []]) isEqualTo _key) then {
                        _boat setVariable ["ANC_arriveKey", _key];
                        _boat setVariable ["ANC_arriveT", time];
                    };
                    private _v = abs (speed _boat);
                    // manual anchoring, set per boat by a player aboard: the crew leave the anchor to him - they still weigh it for an order
                    if ((_boat getVariable ["ANC_manualAnchor", false]) && {((crew _boat) findIf {alive _x && {isPlayer _x}}) >= 0}) exitWith {
                        if (_v < _slow) then {_boat setVariable ["ANC_arrDest", (expectedDestination _drv) select 0]};
                    };
                    if (_v < _slow || {(time - (_boat getVariable ["ANC_arriveT", time])) > 45 && {_v < (_slow max 5)}}) then {
                        _boat setVariable ["ANC_arriveDone", _key];
                        _boat setVariable ["ANC_trip", nil];
                        _boat setVariable ["ANC_arrDest", (expectedDestination _drv) select 0];
                        _wait = false;
                        private _order = ["anchor", "moor"] select ((missionNamespace getVariable ["ANC_tieUp", true]) && {count ([_boat] call ANC_fnc_findDock) > 0});
                        [_boat, _order, objNull] call ANC_fnc_aiOrder;
                    };
                };
            };
        };
    };
    if (!_wait) then {_boat setVariable ["ANC_arriveKey", nil]};
} forEach (missionNamespace getVariable ["ANC_driftShips", []]);
