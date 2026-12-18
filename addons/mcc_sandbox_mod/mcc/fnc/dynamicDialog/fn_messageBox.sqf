/*================================================================== MCC_fnc_messageBox ==================================================================
	MCC-styled question box, a drop-in replacement for BIS_fnc_guiMessage (same arguments and result), so every MCC menu
	looks the same: dark panel with a cyan title like the CAS and Evac menus, instead of the coloured BIS title bar.
	Must be run scheduled (spawn / execVM).
	(MK) With the MCC console or the Mission Generator open, it is drawn as a panel in that window (no window of its own).

	<IN>	0: STRING message (structured text allowed)
			1: STRING title
			2: STRING or BOOL text of the OK button (true / nil = OK)
			3: STRING or BOOL text of the Cancel button (true / nil = Cancel, false = no Cancel button)
	<OUT>	BOOL true when OK was pressed
==========================================================================================================================================================*/
disableSerialization;
params [["_text", "", [""]], ["_title", "", [""]], ["_okText", true, [true, ""]], ["_cancelText", true, [true, ""]], ["_compact", false, [false]]];

if (!isNull (findDisplay 1031982)) exitWith {false};
//(MK) with the Mission Generator or the MCC console open, the question is a panel drawn in that window: a window of its own
// on top made Arma hide the console until it was answered. A see-through layer over the rest takes the clicks meanwhile.
private _parent = displayNull;
{private _pd = findDisplay _x; if (!isNull _pd) exitWith {_parent = _pd}} forEach [2989, 2994];
if (!isNull _parent) exitWith {
	private _made = [];
	private _fnMake = {
		params ["_cls", "_pos"];
		private _c = _parent ctrlCreate [_cls, -1];
		_c ctrlSetPosition _pos;
		_c ctrlCommit 0;
		_made pushBack _c;
		_c
	};
	private _W = 0.2 * safezoneW;
	private _rowH = 0.0219914 * safezoneH;
	//(MK) centred over the window's map (else the screen)
	private _mapC = _parent displayCtrl 9000;
	private _cx = safezoneX + (safezoneW / 2);
	private _cy = safezoneY + (safezoneH / 2);
	if (!isNull _mapC) then {(ctrlPosition _mapC) params ["_mx", "_my", "_mw", "_mh"]; _cx = _mx + (_mw / 2); _cy = _my + (_mh / 2)};
	private _x0 = _cx - (_W / 2);
	private _bW = 0.057292 * safezoneW;
	//(MK) the question at the windows' setting names' size (callers give 0.8, or no size)
	_text = if ((_text find "size='") >= 0) then {_text regexReplace ["size='0\.8'", "size='0.72'"]} else {"<t size='0.72'>" + _text + "</t>"};
	// the text's height, measured first
	private _tmp = _parent ctrlCreate ["RscStructuredText", -1];
	_tmp ctrlSetPosition [0, 0, _W - 0.02, 1];
	_tmp ctrlSetStructuredText parseText _text;
	_tmp ctrlCommit 0;
	private _tH = ((ctrlTextHeight _tmp) max _rowH) min (0.6 * safezoneH);
	ctrlDelete _tmp;
	private _H = 0.012 + _rowH + 0.008 + _tH + 0.012 + _rowH + 0.012;
	private _y0 = _cy - (_H / 2);
	private _dim = ["RscText", [safezoneX, safezoneY, safezoneW, safezoneH]] call _fnMake;
	_dim ctrlSetBackgroundColor [0, 0, 0, 0.25];
	private _blk = ["MCCMK_RscTipArea", [safezoneX, safezoneY, safezoneW, safezoneH]] call _fnMake;
	private _bg = ["RscPicture", [_x0 - 0.006, _y0, _W + 0.012, _H]] call _fnMake;
	_bg ctrlSetText "\mcc_sandbox_mod\data\panel_round_ca.paa";
	_bg ctrlSetTextColor [0.11, 0.12, 0.13, 0.96];
	private _tt = ["RscText", [_x0 + 0.004, _y0 + 0.012, _W - 0.008, _rowH]] call _fnMake;
	_tt ctrlSetFont "RobotoCondensed";
	_tt ctrlSetFontHeight (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.9);	//(MK) the console's left-hand menu size
	_tt ctrlSetText _title;
	_tt ctrlSetTextColor [0.77, 0.51, 0.08, 1];
	private _hd = ["MCCMK_RscTipArea", [_x0 + 0.004, _y0 + 0.012, _W - 0.008, _rowH]] call _fnMake;	//(MK) the handle the panel is dragged by
	private _st = ["RscStructuredText", [_x0 + 0.01, _y0 + 0.012 + _rowH + 0.008, _W - 0.02, _tH]] call _fnMake;
	_st ctrlSetStructuredText parseText _text;
	private _btnC = ["MCC_RscButtonRoundSmall", "MCC_RscButtonRoundSmall3D"] select (profileNamespace getVariable ["MCC_consoleButtons", false]);
	private _bY = _y0 + _H - 0.012 - _rowH;
	private _ok = [_btnC, [_x0 + _W - _bW, _bY, _bW, _rowH]] call _fnMake;
	_ok ctrlSetText (if (_okText isEqualType "") then {_okText} else {"OK"});
	private _cancel = [_btnC, [_x0, _bY, _bW, _rowH]] call _fnMake;
	_cancel ctrlSetText (if (_cancelText isEqualType "") then {_cancelText} else {"Cancel"});
	if (_cancelText isEqualTo false) then {_cancel ctrlShow false};
	[_hd, _blk, [_bg, _tt, _st, _ok, _cancel]] call MCCMK_fnc_panelDrag;
	MCCMK_msgAnswer = -1;
	_ok ctrlAddEventHandler ["ButtonClick", {MCCMK_msgAnswer = 1}];
	_cancel ctrlAddEventHandler ["ButtonClick", {MCCMK_msgAnswer = 0}];
	//(MK) the keyboard on Cancel (else OK): the button just pressed, or the layer taking a click behind the panel, would be
	// drawn over the panel while it has the keyboard
	private _home = [_cancel, _ok] select (_cancelText isEqualTo false);
	_blk setVariable ["MCCMK_back", _home];
	_blk ctrlAddEventHandler ["SetFocus", {(_this select 0) spawn {disableSerialization; ctrlSetFocus (_this getVariable ["MCCMK_back", controlNull])}}];
	ctrlSetFocus _home;
	waitUntil {MCCMK_msgAnswer >= 0 || {isNull _parent}};
	{ctrlDelete _x} forEach (_made select {!isNull _x});
	MCCMK_msgAnswer == 1
};
private _display = displayNull;
if (createDialog ("MCC_DynamicDialog" call MCC_fnc_dialogName)) then {
	waitUntil {!isNull (findDisplay 1031982)};
	_display = findDisplay 1031982;
};
if (isNull _display) exitWith {false};
(_display displayCtrl 10002) ctrlSetText _title;

private _content = _display displayCtrl 10003;
(ctrlPosition _content) params ["", "", "_w", "_h"];
private _st = _display ctrlCreate ["RscStructuredText", -1, _content];
_st ctrlSetPosition [0, 0, _w, _h];
_st ctrlSetStructuredText parseText _text;
_st ctrlCommit 0;

private _ok = _display displayCtrl 10007;
private _cancel = _display displayCtrl 2;
private _need = (ctrlTextHeight _st) + 0.01;
private _newH = if (_need > _h) then {_need min ((safezoneH * 0.7) max _h)} else {[_h, _need max (0.04 * safezoneH)] select _compact};
if (_newH != _h) then {
	private _d = _newH - _h;
	{
		private _p = ctrlPosition _x;
		_x ctrlSetPosition [_p select 0, (_p select 1) - _d / 2, _p select 2, _p select 3];
		_x ctrlCommit 0;
	} forEach [_display displayCtrl 10002];
	(ctrlPosition _content) params ["_cx", "_cy", "_cw"];
	_content ctrlSetPosition [_cx, _cy - _d / 2, _cw, _newH];
	_content ctrlCommit 0;
	{
		private _p = ctrlPosition _x;
		_x ctrlSetPosition [_p select 0, (_p select 1) + _d / 2, _p select 2, _p select 3];
		_x ctrlCommit 0;
	} forEach [_ok, _cancel, _display displayCtrl 10006];
	_st ctrlSetPosition [0, 0, _w, _need];
	_st ctrlCommit 0;
};

if (_compact) then {
	private _tw = ctrlTextWidth _st;
	if (_tw <= 0) then {
		private _tmp = _display ctrlCreate ["RscText", -1];
		_tmp ctrlSetFontHeight ((ctrlTextHeight _st) * 0.8);
		_tmp ctrlSetText (_text regexReplace ["<[^>]*>", ""]);
		_tw = ctrlTextWidth _tmp;
		ctrlDelete _tmp;
	};
	if (_tw > 0) then {
		private _bw = (ctrlPosition _ok) select 2;
		private _W = ((_tw + 0.04) max ((2 * _bw) + 0.04)) min ((ctrlPosition (_display displayCtrl 10001)) select 2);
		private _l = safezoneX + (safezoneW / 2) - (_W / 2);
		{
			private _p = ctrlPosition _x;
			_x ctrlSetPosition [_l, _p select 1, _W, _p select 3];
			_x ctrlCommit 0;
		} forEach [_display displayCtrl 10001, _display displayCtrl 10002];
		private _cp = ctrlPosition _content;
		_content ctrlSetPosition [_l + 0.01, _cp select 1, _W - 0.02, _cp select 3];
		_content ctrlCommit 0;
		_st ctrlSetPosition [0, 0, _W - 0.02, (ctrlPosition _st) select 3];
		_st ctrlCommit 0;
		private _cn = ctrlPosition _cancel;
		_cancel ctrlSetPosition [_l, _cn select 1, _cn select 2, _cn select 3];
		_cancel ctrlCommit 0;
		private _op = ctrlPosition _ok;
		_ok ctrlSetPosition [_l + _W - (_op select 2), _op select 1, _op select 2, _op select 3];
		_ok ctrlCommit 0;
	};
};
_ok ctrlSetText (if (_okText isEqualType "") then {_okText} else {"OK"});	//(message boxes keep "OK"; settings pages say "Apply")
if (_cancelText isEqualType "") then {_cancel ctrlSetText _cancelText};
if (_cancelText isEqualTo false) then {_cancel ctrlShow false};
(_display displayCtrl 10006) ctrlShow false;

missionNamespace setVariable ["MCC_DynamicDialogOK", false];
_ok ctrlSetEventHandler ["ButtonClick", "missionNamespace setVariable ['MCC_DynamicDialogOK', true];"];

//One rounded window from above the title to below the buttons, like the settings pages
private _t = ctrlPosition (_display displayCtrl 10002);
private _b = ctrlPosition _ok;
private _bg = _display displayCtrl 10001;
private _bp = ctrlPosition _bg;
_bg ctrlSetPosition [(_bp select 0) - 0.006, (_t select 1) - 0.012, (_bp select 2) + 0.012, ((_b select 1) + (_b select 3) + 0.015) - ((_t select 1) - 0.012)];
_bg ctrlCommit 0;
[_display] call MCC_fnc_applyTheme;	//MCC look
waitUntil {(missionNamespace getVariable ["MCC_DynamicDialogOK", false]) || {isNull _display}};
private _result = missionNamespace getVariable ["MCC_DynamicDialogOK", false];
if (!isNull _display) then {_display closeDisplay 1};
_result
