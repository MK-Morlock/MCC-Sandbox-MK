/*
	(MK) MCCMK_fnc_deleteZonePanel - Delete Zones' and the Mission Generator's Delete Missions' question, drawn in the MCC
	console or the Mission Generator (like MCC_fnc_messageBox), centred over the window's map and laid out again when the
	question's length changes. Each generated mission has its own colour (MCCMK_fnc_missionColours): a square in the list;
	the ticked zones are tinted on the map (a mission's in its colour, a zone drawn by hand red) until they are unticked or
	the panel closes. The panel can be dragged by its title. Run scheduled.
	"zones": every zone with a tick box (none ticked to start with); all of a generated mission's zones
	ticked deletes the mission, some of them only those zones; "Count the missions as accomplished" (unticked, only with
	all of a mission's zones ticked). [zones, "zones"] -> [zones ticked, count as accomplished] - []
	when cancelled
	"missions": every generated mission (name, time made, zones) with a tick box and "All missions"; the ticked ones'
	zones tinted. [[], "missions"] -> [mission ids ticked] - [] when cancelled
*/
disableSerialization;
params [["_zones", [], [[]]], ["_mode", "zones", [""]]];
private _isZ = _mode == "zones";
private _parent = displayNull;
{private _pd = findDisplay _x; if (!isNull _pd) exitWith {_parent = _pd}} forEach [2989, 2994];
if (isNull _parent) exitWith {[]};
([[] call MCCMK_fnc_zoneNumbers] call MCCMK_fnc_missionColours) params ["_byZone", "_byId"];
// the rows: [value returned, text, marker colour or "", mission name]
private _rows = if (_isZ) then {
	_zones apply {[_x, if (_x in _byZone) then {format ["Zone %1 - %2", _x, (_byZone get _x) select 0]} else {format ["Zone %1", _x]}, if (_x in _byZone) then {(_byZone get _x) select 1} else {""}, ""]}
} else {
	private _g = [+(missionNamespace getVariable ["MCCMK_genZones", []]), [], {_x param [2, 0]}, "ASCEND"] call BIS_fnc_sortBy;
	_g apply {
		_x params ["_id", ["_name", ""], "", ["_zs", []], ["_tt", ""]];
		private _nm = [_name, _id] select (_name == "");
		[_id, format ["%1%2%3", _nm, ["", " - " + _tt] select (_tt != ""), ["", " - zone" + (["", "s"] select (count _zs > 1)) + " " + (_zs joinString ", ")] select (count _zs > 0)], _byId getOrDefault [_id, ""], _nm]
	}
};
if (_rows isEqualTo []) exitWith {[]};
private _made = [];
private _fnMake = {
	params ["_cls", "_pos", ["_grp", controlNull]];
	private _c = if (isNull _grp) then {_parent ctrlCreate [_cls, -1]} else {_parent ctrlCreate [_cls, -1, _grp]};
	_c ctrlSetPosition _pos;
	_c ctrlCommit 0;
	_made pushBack _c;
	_c
};
private _W = [0.24, 0.2] select _isZ;
_W = _W * safezoneW;
private _rowH = 0.0219914 * safezoneH;
private _bW = 0.057292 * safezoneW;
private _fs = ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9;	// the console's left-hand menu size (the title)
private _fs2 = ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.72;	// the rest: the windows' setting names' size
private _lH = ((count _rows) min 10) * _rowH;
// centred over the window's map (else the screen)
private _mapC = _parent displayCtrl 9000;
private _cx = safezoneX + (safezoneW / 2);
private _cy = safezoneY + (safezoneH / 2);
if (!isNull _mapC) then {(ctrlPosition _mapC) params ["_mx", "_my", "_mw", "_mh"]; _cx = _mx + (_mw / 2); _cy = _my + (_mh / 2)};
private _x0 = _cx - (_W / 2);
private _dim = ["RscText", [safezoneX, safezoneY, safezoneW, safezoneH]] call _fnMake;
_dim ctrlSetBackgroundColor [0, 0, 0, 0.25];
private _blk = ["MCCMK_RscTipArea", [safezoneX, safezoneY, safezoneW, safezoneH]] call _fnMake;
private _bg = ["RscPicture", [0, 0, 0, 0]] call _fnMake;
_bg ctrlSetText "\mcc_sandbox_mod\data\panel_round_ca.paa";
_bg ctrlSetTextColor [0.11, 0.12, 0.13, 0.96];
private _tt = ["RscText", [0, 0, 0, 0]] call _fnMake;
_tt ctrlSetFont "RobotoCondensed";
_tt ctrlSetFontHeight _fs;
_tt ctrlSetText (["Delete Missions", "Delete Zone"] select _isZ);
_tt ctrlSetTextColor [0.77, 0.51, 0.08, 1];
private _hd = ["MCCMK_RscTipArea", [0, 0, 0, 0]] call _fnMake;	// the handle the panel is dragged by (over the title)
private _q = ["RscStructuredText", [0, 0, _W - 0.02, _rowH]] call _fnMake;
// the ticked zones' tint on the map (their own colour and alpha put back after), set as the ticks change: a mission's
// zone in its colour, a zone drawn by hand red
private _tint = [];
private _fnTint = {
	params ["_zs"];
	{
		_x params ["_mk", "_c", "_a"];
		if (markerShape _mk != "") then {_mk setMarkerColorLocal _c; _mk setMarkerAlphaLocal _a};
	} forEach _tint;
	_tint = [];
	{
		private _mk = str _x;
		if (markerShape _mk != "") then {
			_tint pushBack [_mk, markerColor _mk, markerAlpha _mk];
			_mk setMarkerColorLocal (if (_x in _byZone) then {(_byZone get _x) select 1} else {"ColorRed"});
			_mk setMarkerAlphaLocal ((markerAlpha _mk) max 0.4);
		};
	} forEach _zs;
};
// the rows, a tick box each (the list scrolls past 10)
private _grp = ["MCC_RscControlsGroup", [0, 0, _W - 0.02, _lH]] call _fnMake;
private _boxes = [];
{
	_x params ["_v", "_txt", "_mc", ""];
	private _ry = _forEachIndex * _rowH;
	private _cb = ["MCC_RscCheckBox", [0, _ry + (_rowH * 0.1), _rowH * (safezoneH / safezoneW) * 0.8, _rowH * 0.8], _grp] call _fnMake;
	_cb cbSetChecked false;
	private _sqW = _rowH * (safezoneH / safezoneW) * 0.55;
	private _lx = _rowH * 1.1;
	if (_mc != "") then {
		private _sq = ["RscText", [_lx, _ry + (_rowH * 0.225), _sqW, _rowH * 0.55], _grp] call _fnMake;
		_sq ctrlSetBackgroundColor ((getArray (configFile >> "CfgMarkerColors" >> _mc >> "color")) apply {if (_x isEqualType "") then {call compile _x} else {_x}});
	};
	_lx = _lx + _sqW + 0.004;
	private _lb = ["RscText", [_lx, _ry, (_W - 0.02) - _lx - 0.012, _rowH], _grp] call _fnMake;
	_lb ctrlSetFont "RobotoCondensed";
	_lb ctrlSetFontHeight _fs2;
	_lb ctrlSetText _txt;
	_lb ctrlSetTooltip _txt;
	_boxes pushBack [_v, _cb];
} forEach _rows;
// the tick under the list: "Count the missions as accomplished" ("zones", only with a mission's zone ticked, else greyed
// out) or "All missions" ("missions")
private _exCb = ["MCC_RscCheckBox", [0, 0, 0, 0]] call _fnMake;
private _exLb = ["RscText", [0, 0, 0, 0]] call _fnMake;
_exLb ctrlSetFont "RobotoCondensed";
_exLb ctrlSetFontHeight _fs2;
_exLb ctrlSetText (["All missions", "Count the missions as accomplished (rewards)"] select _isZ);
if (_isZ) then {{_x ctrlSetTooltip "Ticked: a generated mission whose zones are all deleted counts as accomplished - its open objectives are\nmarked done (its message and rewards), then it is deleted. Unticked: it is deleted as with Delete\nMissions - no message, no rewards."} forEach [_exCb, _exLb]};
private _btnC = ["MCC_RscButtonRoundSmall", "MCC_RscButtonRoundSmall3D"] select (profileNamespace getVariable ["MCC_consoleButtons", false]);
private _ok = [_btnC, [0, 0, 0, 0]] call _fnMake;
_ok ctrlSetText "OK";
private _cancel = [_btnC, [0, 0, 0, 0]] call _fnMake;
_cancel ctrlSetText "Cancel";
// laid out for the question's height: the list straight under it
private _fnLayout = {
	params ["_qH"];
	private _H = 0.012 + _rowH + 0.006 + _qH + 0.006 + _lH + 0.008 + _rowH + 0.012 + _rowH + 0.012;
	// moved by as much as it has been dragged
	(_hd getVariable ["MCCMK_dragOff", [0, 0]]) params ["_ox", "_oy"];
	private _px = _x0 + _ox;
	private _y0 = _cy - (_H / 2) + _oy;
	{_x params ["_c", "_p"]; _c ctrlSetPosition _p; _c ctrlCommit 0} forEach [
		[_bg, [_px - 0.006, _y0, _W + 0.012, _H]],
		[_tt, [_px + 0.004, _y0 + 0.012, _W - 0.008, _rowH]],
		[_hd, [_px + 0.004, _y0 + 0.012, _W - 0.008, _rowH]],
		[_q, [_px + 0.01, _y0 + 0.012 + _rowH + 0.006, _W - 0.02, _qH]],
		[_grp, [_px + 0.01, _y0 + 0.012 + _rowH + 0.006 + _qH + 0.006, _W - 0.02, _lH]],
		[_exCb, [_px + 0.01, _y0 + _H - 0.012 - _rowH - 0.012 - _rowH + (_rowH * 0.1), _rowH * (safezoneH / safezoneW) * 0.8, _rowH * 0.8]],
		[_exLb, [_px + 0.01 + (_rowH * 1.1), _y0 + _H - 0.012 - _rowH - 0.012 - _rowH, _W - 0.04, _rowH]],
		[_ok, [_px + _W - _bW, _y0 + _H - 0.012 - _rowH, _bW, _rowH]],
		[_cancel, [_px, _y0 + _H - 0.012 - _rowH, _bW, _rowH]]
	];
};
MCCMK_msgAnswer = -1;
_ok ctrlAddEventHandler ["ButtonClick", {MCCMK_msgAnswer = 1}];
_cancel ctrlAddEventHandler ["ButtonClick", {MCCMK_msgAnswer = 0}];
// the keyboard on Cancel (the button just pressed would be drawn over the panel); a click behind the panel gives it back
// to Cancel, as the layer taking the click would be drawn over the panel too
_blk setVariable ["MCCMK_back", _cancel];
_blk ctrlAddEventHandler ["SetFocus", {(_this select 0) spawn {disableSerialization; ctrlSetFocus (_this getVariable ["MCCMK_back", controlNull])}}];
[_hd, _blk, [_bg, _tt, _q, _grp, _exCb, _exLb, _ok, _cancel]] call MCCMK_fnc_panelDrag;
// the question follows the ticks
private _last = "";
private _ticked = [];
private _win = false;
private _first1 = true;
private _exWas = false;
while {MCCMK_msgAnswer < 0 && {!isNull _parent}} do {
	if (!_isZ) then {
		// "All missions": ticks or unticks them all; a row unticked unticks it
		private _ex = cbChecked _exCb;
		if !(_ex isEqualTo _exWas) then {{(_x select 1) cbSetChecked _ex} forEach _boxes};
		if (_ex && {(_boxes findIf {!(cbChecked (_x select 1))}) >= 0} && {_ex isEqualTo _exWas}) then {_exCb cbSetChecked false};
		_exWas = cbChecked _exCb;
	};
	_ticked = (_boxes select {cbChecked (_x select 1)}) apply {_x select 0};
	// the missions with all their zones ticked (deleted), and those with only some (carry on)
	private _mAll = [];
	private _mSome = [];
	if (_isZ) then {
		{
			if (_x in _byZone) then {
				(_byZone get _x) params ["_mn", "", "_mid"];
				if (((keys _byZone) findIf {((_byZone get _x) select 2) == _mid && {!(_x in _ticked)}}) < 0) then {_mAll pushBackUnique _mn} else {_mSome pushBackUnique _mn};
			};
		} forEach _ticked;
	};
	private _canWin = _mAll isNotEqualTo [];
	if (_isZ) then {
		_exCb ctrlEnable _canWin;
		_exLb ctrlSetTextColor ([[0.5, 0.5, 0.5, 1], [1, 1, 1, 1]] select _canWin);
	};
	_win = _canWin && {cbChecked _exCb};
	private _key = str [_ticked, _win];
	if (_key != _last) then {
		_last = _key;
		private _t = "";
		if (_isZ) then {
			_t = switch (count _ticked) do {
				case 0: {"Tick the zones to delete"};
				case 1: {format ["Delete zone %1?", _ticked select 0]};
				default {
					private _n = _ticked apply {str _x};
					format ["Delete zones %1 and %2?", (_n select [0, (count _n) - 1]) joinString ", ", _n select ((count _n) - 1)]
				};
			};
			private _gaia = {((_x getVariable ["GAIA_ZONE_INTEND", []]) param [0, ""]) in (_ticked apply {str _x})} count allGroups;
			if (_gaia > 0) then {_t = _t + format ["<br/>%1 GAIA group%2 use%3 %4 as %5 area and will lose it.", _gaia, ["s", ""] select (_gaia == 1), ["", "s"] select (_gaia == 1), ["these zones", "this zone"] select (count _ticked == 1), ["their", "its"] select (_gaia == 1)]};
			if (_canWin) then {
				private _nm = _mAll joinString ", ";
				_t = _t + format [(["<br/><t color='#E8A33C'>All zones of %1 - %2 deleted (no rewards).</t>", "<br/><t color='#E8A33C'>All zones of %1 - %2 count as accomplished, then be deleted.</t>"] select _win), _nm, ["the mission will be", "the missions will"] select (count _mAll > 1)];
			};
			if (_mSome isNotEqualTo []) then {_t = _t + format ["<br/><t color='#E8A33C'>Only some zones of %1 - only those zones are deleted, the mission%2 carr%3 on.</t>", _mSome joinString ", ", ["", "s"] select (count _mSome > 1), ["ies", "y"] select (count _mSome > 1)]};
			[_ticked] call _fnTint;
		} else {
			_t = switch (count _ticked) do {
				case 0: {"Tick the missions to delete"};
				case 1: {format ["Delete %1?", (_rows select ((_rows findIf {(_x select 0) == (_ticked select 0)}) max 0)) select 3]};
				default {format ["Delete %1 missions?", count _ticked]};
			};
			_t = _t + format ["<br/><t color='#E8A33C'>Only what belongs to the mission%1 is deleted - tasks, AI, objects, mines, markers and zones. No rewards.</t>", ["", "s"] select (count _ticked > 1)];
			[(keys _byZone) select {((_byZone get _x) select 2) in _ticked}] call _fnTint;
		};
		_q ctrlSetPosition [0, 0, _W - 0.02, 0.5];
		_q ctrlCommit 0;
		_q ctrlSetStructuredText parseText format ["<t size='0.72' align='center'>%1</t>", _t];
		[((ctrlTextHeight _q) max _rowH) min (0.2 * safezoneH)] call _fnLayout;
		_ok ctrlEnable (count _ticked > 0);
		if (_first1) then {_first1 = false; ctrlSetFocus _cancel};
	};
	uiSleep 0.1;
};
{ctrlDelete _x} forEach (_made select {!isNull _x});
// colours put back; the alpha only while the window is open (closed, its own close code has hidden the zones)
{_x params ["_mk", "_c", "_a"]; if (markerShape _mk != "") then {_mk setMarkerColorLocal _c; if (!isNull _parent) then {_mk setMarkerAlphaLocal _a}}} forEach _tint;
if (MCCMK_msgAnswer != 1 || {_ticked isEqualTo []}) exitWith {[]};
[_ticked, [_ticked, _win]] select _isZ
