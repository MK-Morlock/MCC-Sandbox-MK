/*
	(MK) MCCMK_fnc_panelDrag - (client) makes an in-window panel (MCC_fnc_messageBox, MCCMK_fnc_deleteZonePanel) draggable by
	its title: a press on the handle (an invisible control over the title) and the panel follows the pointer until the
	button is let go. The pointer is followed over the handle and over the layer behind the panel. How far it has been
	moved is kept on the handle (MCCMK_dragOff, [x, y]) for a panel that lays itself out again.
	[handle, the layer behind the panel, the panel's controls] -> nothing
*/
params ["_h", "_blk", "_ctrls"];
_h setVariable ["MCCMK_dragCtrls", _ctrls];
_h setVariable ["MCCMK_dragOff", [0, 0]];
_h setVariable ["MCCMK_dragFrom", []];
_blk setVariable ["MCCMK_dragH", _h];
_h setVariable ["MCCMK_dragH", _h];
_h ctrlAddEventHandler ["MouseButtonDown", {params ["_c", "_b"]; if (_b == 0) then {_c setVariable ["MCCMK_dragFrom", getMousePosition]}}];
private _fnMove = {
	private _h = (_this select 0) getVariable ["MCCMK_dragH", controlNull];
	if (isNull _h) exitWith {};
	private _f = _h getVariable ["MCCMK_dragFrom", []];
	if (_f isEqualTo []) exitWith {};
	private _m = getMousePosition;
	private _dx = (_m select 0) - (_f select 0);
	private _dy = (_m select 1) - (_f select 1);
	if (_dx == 0 && {_dy == 0}) exitWith {};
	{
		if (!isNull _x) then {
			private _p = ctrlPosition _x;
			_x ctrlSetPosition [(_p select 0) + _dx, (_p select 1) + _dy, _p select 2, _p select 3];
			_x ctrlCommit 0;
		};
	} forEach ((_h getVariable ["MCCMK_dragCtrls", []]) + [_h]);
	(_h getVariable ["MCCMK_dragOff", [0, 0]]) params ["_ox", "_oy"];
	_h setVariable ["MCCMK_dragOff", [_ox + _dx, _oy + _dy]];
	_h setVariable ["MCCMK_dragFrom", _m];
};
private _fnUp = {private _h = (_this select 0) getVariable ["MCCMK_dragH", controlNull]; if (!isNull _h) then {_h setVariable ["MCCMK_dragFrom", []]}};
{
	_x ctrlAddEventHandler ["MouseMoving", _fnMove];
	_x ctrlAddEventHandler ["MouseHolding", _fnMove];
	_x ctrlAddEventHandler ["MouseButtonUp", _fnUp];
} forEach [_h, _blk];
