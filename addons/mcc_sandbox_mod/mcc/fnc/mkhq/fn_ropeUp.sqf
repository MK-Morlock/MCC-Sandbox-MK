/*
	MCCMK_fnc_ropeUp - (server) a man onto a pickup rope from a hovering helicopter: [unit, helicopter] -> true if he's on.
	A free Advanced Rappelling rope point (the same book-keeping as Advanced Pickup Rope and Advanced Rappelling, so they
	share the points) and a free passenger seat for him (counting those already on their way up); a player then climbs
	with W / S (MK_APR_Client_Pickup_Rope), an AI is winched up (MCCMK_fnc_ropeAIUp). The rope point is free again once he's
	off the rope.
	(MK) A man on foot only gets a rope that comes down to him: what is under its point on the helicopter must be no more
	than 3 m above his feet (a roof between him and the helicopter: no rope - a player is told). Why he got none is left
	on him (MCCMK_ropeNo) for the squad pickup's log.
*/
params [["_u", objNull], ["_h", objNull], ["_pref", -1]];
if (!isServer || {isNull _u} || {isNull _h} || {!alive _u} || {!alive _h}) exitWith {false};
if (isNil "ARMK_Get_Heli_Rappel_Points" || {_u getVariable ["ARMK_Is_Rappelling", false]}) exitWith {false};
private _bt = vehicle _u;
private _notOver = false;
if (_bt != _u && {_bt isKindOf "Ship"} && {!(_u getVariable ["MCCMK_ropeQuiet", false])} && {[_h, _bt] call MCCMK_ropeOverBoat} && {canSuspend} && {!([_h, _bt] call MCCMK_ropeBoatReady)}) then {
	private _tw = time + 90;	//(MK) 90 s: it may be flown to the boat first
	waitUntil { sleep 0.25; ([_h, _bt] call MCCMK_ropeBoatReady) || {time > _tw} || {!alive _u} || {!alive _h} || {(vehicle _u) != _bt} };
	//(MK) not over the boat after 90 s: no rope - it would pull him across to it from where it is
	if (!([_h, _bt] call MCCMK_ropeBoatReady)) then {
		_u setVariable ["MCCMK_ropeNo", "the helicopter is not over his boat"];
		if (isPlayer _u && {alive _u} && {(vehicle _u) == _bt}) then {["The helicopter couldn't get over your boat - request the rope again"] remoteExec ["MCCMK_fnc_hint", _u]};
		_notOver = true;
	};
};
if (_notOver) exitWith {false};
if (!alive _u || {!alive _h} || {_u getVariable ["ARMK_Is_Rappelling", false]}) exitWith {false};
private _up = {(_x getVariable ["ARMK_Is_Rappelling", false]) && {(_x distance _h) < 150}} count (allUnits select {(_x getVariable ["MCCMK_ropeHeli", objNull]) isEqualTo _h});
if ((([_h] call MCCMK_seatsFree) - _up) < 1) exitWith {_u setVariable ["MCCMK_ropeNo", "no free seat"]; false};
private _pts = [_h, missionNamespace getVariable ["MCCMK_pickupRopes", 4]] call ARMK_Get_Heli_Rappel_Points;	//(MK) Addon Options: the number of ropes
private _free = [];
{if (isNull (_h getVariable ["ARMK_Rappelling_Player_" + str _forEachIndex, objNull])) then {_free pushBack _forEachIndex}} forEach _pts;
if (_pref in _free) then {_free = [_pref]};
if (_free isEqualTo []) exitWith {_u setVariable ["MCCMK_ropeNo", "no free rope"]; false};
// (MK) the rope must come down to him (measured as the AI's start on the rope is - MCCMK_fnc_ropeAIUp)
private _fnLevel = {
	params ["_k"];
	if ((vehicle _u) != _u) exitWith {true};
	private _top = _h modelToWorldWorld (_pts select _k);
	private _tz = (getTerrainHeightASL _top) max 0;
	private _hits = lineIntersectsSurfaces [_top vectorAdd [0, 0, -1.5], [_top select 0, _top select 1, _tz - 1], _h, _u, true, 1, "GEOM", "NONE"];
	private _z = if (_hits isEqualTo []) then {_tz} else {(((_hits select 0) select 0) select 2) max _tz};
	(_z - (((getPosASL _u) select 2) max 0)) < 3
};
private _i = -1;
{if ([_x] call _fnLevel) exitWith {_i = _x}} forEach _free;
if (_i < 0) exitWith {
	_u setVariable ["MCCMK_ropeNo", "the rope ends on something above him"];
	if (isPlayer _u) then {["No clear way up to the helicopter here - its ropes end on something above you"] remoteExec ["MCCMK_fnc_hint", _u]};
	false
};
_u setVariable ["MCCMK_ropeNo", nil];
private _sr = _h getVariable ["MCCMK_squadRopes", []];
if (!isNull (_sr param [_i, objNull]) && {(vehicle _u) == _u} && {!(_u getVariable ["MCCMK_ropeQuiet", false])}) then {
	_u setVariable ["MCCMK_ropeQuiet", true, true];
	_u setVariable ["MCCMK_ropeObj", _sr select _i, true];
};
_h setVariable ["ARMK_Rappelling_Player_" + str _i, _u, true];
_u setVariable ["ARMK_Is_Rappelling", true, true];
_u setVariable ["MCCMK_ropeHeli", _h, true];
if (!isNil "ARMK_Rope_Doors") then {[_h] call ARMK_Rope_Doors};
if (isPlayer _u) then {
	[_u, _h, _pts select _i] remoteExec ["MK_APR_Client_Pickup_Rope", owner _u];
} else {
	[_u, _h, _pts select _i] remoteExec ["MCCMK_fnc_ropeAIUp", _u];
};
[_u, _h, _i] spawn {
	params ["_u", "_h", "_i"];
	waitUntil {sleep 2; !alive _u || {!(_u getVariable ["ARMK_Is_Rappelling", false])}};
	_h setVariable ["ARMK_Rappelling_Player_" + str _i, nil, true];
	_u setVariable ["MCCMK_ropeHeli", nil, true];
};
true
