/*
	MCCMK_fnc_consoleFull - (MK; client) the MCC console's full screen button (left of the cog; the choice is kept in the
	profile, MCCMK_consoleFull). [mode: "init" (the console has opened) / "toggle" (the button)]
	Full screen: the console's panels go out to the edges of the screen and the map takes the room. Every top-level part is
	moved once, by how far its own edge or corner of the console moved (MCCMK_fnc_consoleFullPos), and that shift is kept on
	it, so the window is put back by taking the same shift off again. The parts inside the panels are not touched.
	The backgrounds and the maps are then set on whole pixels from the same four lines (the map's edges), so no gap shows
	where two of them meet.
	Full screen: square corners (a plain picture for the top and bottom bars in place of their rounded ones), and no
	dragging - the backgrounds are enabled for full screen and disabled for the window: as tested in game, the console
	drags by them while they are disabled and not while they are enabled.
*/
disableSerialization;
params [["_mode", "init", [""]]];
private _d = uiNamespace getVariable ["MCC_groupGen_Dialog", displayNull];
if (isNull _d) exitWith {};
private _want = profileNamespace getVariable ["MCCMK_consoleFull", false];
if (_mode == "toggle") then {
	_want = !_want;
	profileNamespace setVariable ["MCCMK_consoleFull", _want];
};
(_d displayCtrl 94905) ctrlSetText (["\mcc_sandbox_mod\data\mk_full_ca.paa", "\mcc_sandbox_mod\data\mk_restore_ca.paa"] select _want);
(_d displayCtrl 94906) ctrlSetTooltip (["Full screen", "Back to a window"] select _want);
if (_want isEqualTo (_d getVariable ["MCCMK_fullOn", false])) exitWith {};

private _all = allControls _d;
{
	private _c = _d displayCtrl _x;
	if (!isNull _c) then {_all pushBackUnique _c};
} forEach [9002, 9006, 9004, 9005, 9001, 9000, 9010];
_all = _all select {isNull (ctrlParentControlsGroup _x)};

private _fnBox = {	//[sign] -> the console's and the map's edges as they are now, and how far each edge has to go
	params ["_sign"];
	(ctrlPosition (_d displayCtrl 9002)) params ["_tx", "_ty", "_tw"];
	(ctrlPosition (_d displayCtrl 9006)) params ["", "_by", "", "_bh"];
	(ctrlPosition (_d displayCtrl 9000)) params ["_mx", "_my", "_mw", "_mh"];
	private _go = _d getVariable ["MCCMK_fullGo", []];
	if (_sign > 0) then {
		_go = [safezoneX - _tx, (safezoneX + safezoneW) - (_tx + _tw), safezoneY - _ty, (safezoneY + safezoneH) - (_by + _bh)];
		_d setVariable ["MCCMK_fullGo", _go];
	};
	[_tx, _tx + _tw, _mx, _my, _mw, _mh, _sign * (_go select 0), _sign * (_go select 1), _sign * (_go select 2), _sign * (_go select 3)]
};
private _fnMove = {
	params ["_c", "_dl"];
	private _p = ctrlPosition _c;
	_c ctrlSetPosition [(_p select 0) + (_dl select 0), (_p select 1) + (_dl select 1), (_p select 2) + (_dl select 2), (_p select 3) + (_dl select 3)];
	_c ctrlCommit 0;
};

if (_want) then {
	private _box = [1] call _fnBox;
	{
		if ((_x getVariable ["MCCMK_fullDelta", []]) isEqualTo []) then {
			private _dl = [ctrlPosition _x, ctrlClassName _x, ctrlIDC _x, _box] call MCCMK_fnc_consoleFullPos;
			[_x, _dl] call _fnMove;
			_x setVariable ["MCCMK_fullDelta", _dl];
		};
		if ((ctrlClassName _x) == "MCC_consoleTabletFrame" && {ctrlShown _x}) then {
			_x ctrlShow false;
			_x setVariable ["MCCMK_fullHid", true];
		};
	} forEach _all;
	(ctrlPosition (_d displayCtrl 9000)) params ["_fx", "_fy", "_fw", "_fh"];
	private _l0 = safezoneX;
	private _r0 = safezoneX + safezoneW;
	private _t0 = safezoneY;
	private _b0 = safezoneY + safezoneH;
	private _l1 = safezoneX + (round ((_fx - safezoneX) / pixelW)) * pixelW;
	private _r1 = safezoneX + (round ((_fx + _fw - safezoneX) / pixelW)) * pixelW;
	private _t1 = safezoneY + (round ((_fy - safezoneY) / pixelH)) * pixelH;
	private _b1 = safezoneY + (round ((_fy + _fh - safezoneY) / pixelH)) * pixelH;
	private _mid = [_l1, _t1, _r1 - _l1, _b1 - _t1];
	{
		_x params ["_idc", "_to"];
		private _c = _d displayCtrl _idc;
		if (!isNull _c) then {
			private _p = ctrlPosition _c;
			private _dl = _c getVariable ["MCCMK_fullDelta", [0, 0, 0, 0]];
			_c setVariable ["MCCMK_fullDelta", [0, 1, 2, 3] apply {(_dl select _x) + (_to select _x) - (_p select _x)}];
			_c ctrlSetPosition _to;
			_c ctrlCommit 0;
		};
	} forEach [[9002, [_l0, _t0, _r0 - _l0, _t1 - _t0]], [9006, [_l0, _b1, _r0 - _l0, _b0 - _b1]], [9004, [_l0, _t1, _l1 - _l0, _b1 - _t1]], [9005, [_r1, _t1, _r0 - _r1, _b1 - _t1]], [9001, _mid], [9000, _mid], [9010, _mid]];
	_d setVariable ["MCCMK_fullBox", _box];
	_d setVariable ["MCCMK_fullOn", true];
} else {
	//a part made while it was full screen has no shift of its own: it goes back by where it stands on the full screen
	private _back = [-1] call _fnBox;
	{
		private _dl = _x getVariable ["MCCMK_fullDelta", []];
		if (_dl isEqualTo []) then {
			_dl = [ctrlPosition _x, ctrlClassName _x, ctrlIDC _x, _back] call MCCMK_fnc_consoleFullPos;
		} else {
			_dl = _dl apply {-_x};
		};
		[_x, _dl] call _fnMove;
		_x setVariable ["MCCMK_fullDelta", nil];
		if (_x getVariable ["MCCMK_fullHid", false]) then {
			_x ctrlShow true;
			_x setVariable ["MCCMK_fullHid", nil];
		};
	} forEach _all;
	_d setVariable ["MCCMK_fullBox", nil];
	_d setVariable ["MCCMK_fullOn", false];
};
{(_d displayCtrl _x) ctrlEnable _want} forEach [9002, 9006, 9004, 9005];
(_d displayCtrl 9002) ctrlSetText (["\mcc_sandbox_mod\data\panel_top_ca.paa", "#(argb,8,8,3)color(1,1,1,1)"] select _want);
(_d displayCtrl 9006) ctrlSetText (["\mcc_sandbox_mod\data\panel_bottom_ca.paa", "#(argb,8,8,3)color(1,1,1,1)"] select _want);
