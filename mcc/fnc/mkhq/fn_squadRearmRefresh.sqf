params ["_units"];

private _originalPlayer = player;
private _viewAtStart = cameraView;
private _unitsToRefresh = _units select {_x != _originalPlayer && {alive _x}};

if (count _unitsToRefresh == 0) exitWith {MCCMK_srNVG = nil};

MCCMK_srRefreshBusy = true;

private _group = group _originalPlayer;
private _originalLeader = leader _group;
private _originalTeams = [];
{
	_originalTeams pushBack [_x, assignedTeam _x];
} forEach (units _group);

[_originalPlayer, _unitsToRefresh, _group, _originalLeader, _originalTeams, _viewAtStart] spawn {
	params ["_originalPlayer", "_unitsToRefresh", "_group", "_originalLeader", "_originalTeams", ["_viewAtStart", cameraView]];

	private _view = if (_viewAtStart in ["INTERNAL", "EXTERNAL"]) then {_viewAtStart} else {"INTERNAL"};
	private _fnNoteView = {
		if (cameraView in ["INTERNAL", "EXTERNAL"]) then {_view = cameraView};
	};
	private _fnCarryView = {
		if (alive player && {cameraView != _view}) then {player switchCamera _view};
	};

	private _nvWas = missionNamespace getVariable ["MCCMK_srNVG", (currentVisionMode _originalPlayer) == 1];
	private _fnKeepNV = {
		if (_nvWas && {alive player} && {(currentVisionMode player) != 1}) then {player action ["nvGoggles", player]};
		if (!_nvWas && {alive player} && {player == _originalPlayer} && {(currentVisionMode player) == 1}) then {player action ["nvGogglesOff", player]};
	};

	private _fnHoldOrder = {
		if (alive _originalLeader && {leader _group != _originalLeader}) then {
			_group selectLeader _originalLeader;
		};
	};

	private _fnSwitchAndHold = {
		params ["_unit"];

		_unit setVariable ["MCCMK_srGestureDone", false];
		private _gestureEHId = _unit addEventHandler ["GestureDone", {
			params ["_unit"];
			_unit setVariable ["MCCMK_srGestureDone", true];
		}];

		call _fnNoteView;
		selectPlayer _unit;
		call _fnHoldOrder;
		call _fnCarryView;
		call _fnKeepNV;
		sleep 0.2;
		call _fnCarryView;

		[_unit] call MCCMK_fnc_squadForceReload;

		private _waited = 0;
		while {
			(_waited < 0.85) ||
			{!(_unit getVariable ["MCCMK_srGestureDone", false]) && {_waited < 4}}
		} do {
			sleep 0.1;
			_waited = _waited + 0.1;
			call _fnNoteView;
			call _fnHoldOrder;
		};

		_unit removeEventHandler ["GestureDone", _gestureEHId];
	};

	{
		private _unit = _x;

		if (_unit == _originalLeader) then {
			[_unit] call _fnSwitchAndHold;
			call _fnNoteView;
			selectPlayer _originalPlayer;
			call _fnHoldOrder;
			call _fnCarryView;
			call _fnKeepNV;
		} else {
			private _homeGroup = group _unit;
			private _hisFireOrder = unitCombatMode _unit;
			private _tempGroup = createGroup [side _unit, true];
			_tempGroup setCombatMode (combatMode _homeGroup);
			[_unit] joinSilent _tempGroup;

			[_unit] call _fnSwitchAndHold;

			call _fnNoteView;
			selectPlayer _originalPlayer;
			[_unit] joinSilent _homeGroup;
			if (alive _unit && {_hisFireOrder in ["BLUE", "GREEN", "WHITE", "YELLOW", "RED"]}) then {_unit setUnitCombatMode _hisFireOrder};
			if (!isNull _tempGroup) then {deleteGroup _tempGroup};
			call _fnHoldOrder;
			call _fnCarryView;
			call _fnKeepNV;
		};

		sleep 0.1;
		call _fnHoldOrder;
		call _fnCarryView;
	} forEach _unitsToRefresh;

	call _fnHoldOrder;

	{
		_x params ["_unit", "_team"];
		if (alive _unit && {assignedTeam _unit != _team}) then {
			_unit assignTeam _team;
		};
	} forEach _originalTeams;

	call _fnKeepNV;
	MCCMK_srNVG = nil;

	MCCMK_srRefreshBusy = false;
};
