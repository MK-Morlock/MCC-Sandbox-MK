params [["_d", displayNull, [displayNull]]];
if (isNull _d) exitWith {};
private _wc = _d displayCtrl 9158;
private _fc = _d displayCtrl 9166;
private _sc = _d displayCtrl 9167;
private _bc = _d displayCtrl 9168;
private _lc = _d displayCtrl 9207;
private _cc = _d displayCtrl 9208;
private _llc = _d displayCtrl 9209;
private _lcb = _d displayCtrl 9210;
if (isNull _wc || {isNull _fc}) exitWith {};
private _mkWas = _fc getVariable ["MCCMK_wpReal", false];
_fc setVariable ["MCCMK_wpReal", false];
(ctrlPosition _bc) params ["_bx", "_by", "_bw", "_bh"];
(ctrlPosition _sc) params ["_sx", "_sy", "_sw", "_sh"];
private _full = 0.14 * safezoneW;
private _cw = 0.0105 * safezoneW;
private _chh = 0.018 * safezoneH;
private _tw = 0.036 * safezoneW;
private _wt = _wc lbValue (lbCurSel _wc);
private _isHalo = _wt == 25;
private _isPara = _wt == 26;
private _flyOn = (uiNamespace getVariable ["MCCMK_ccFlyOn", false]) && {!(_wt in [25, 26, 27, 28, 29, 30, 31, 34])};
(_d displayCtrl 9219) ctrlShow _flyOn;
(_d displayCtrl 9232) ctrlShow false;
private _bg = _d displayCtrl 9157;
(ctrlPosition _bg) params ["_gx", "_gy"];
private _four = _flyOn || {_wt == 26};
_bg ctrlSetPosition [_gx, _gy, 0.15 * safezoneW, ([0.18, 0.211] select _four) * safezoneH];
_bg ctrlCommit 0;
private _chOn = _wt == 0;
{(_d displayCtrl _x) ctrlShow _chOn} forEach [9233, 9234];
if (_chOn) then {
	private _chx = _gx + (0.15 * safezoneW) - _cw - (0.005 * safezoneW);
	(_d displayCtrl 9234) ctrlSetPosition [_chx, _gy + (0.004 * safezoneH), _cw, _chh];
	(_d displayCtrl 9233) ctrlSetPosition [_chx - _tw - (0.002 * safezoneW), _gy + (0.002 * safezoneH), _tw, 0.022 * safezoneH];
	{(_d displayCtrl _x) ctrlCommit 0} forEach [9233, 9234];
	(_d displayCtrl 9234) cbSetChecked (profileNamespace getVariable ["MCCMK_ccWpChainOn", false]);
};
{
	private _c = _d displayCtrl _x;
	(ctrlPosition _c) params ["_cx", "", "_cw2", "_ch2"];
	_c ctrlSetPosition [_cx, _gy + (([0.151, 0.182] select _four) * safezoneH), _cw2, _ch2];
	_c ctrlCommit 0;
} forEach [9159, 9160, 9161, 9169];
private _fnc_box = {
	params ["_cb", "_x0", "_y0", "_h0", "_lab", "_box"];
	_cb ctrlSetPosition [_x0, _y0, _full - _cw - _tw - 0.006 * safezoneW, _h0];
	_lab ctrlSetPosition [_x0 + _full - _cw - _tw - 0.003 * safezoneW, _y0, _tw, _h0];
	_box ctrlSetPosition [_x0 + _full - _cw, _y0 + (_h0 - _chh) / 2, _cw, _chh];
	{_x ctrlCommit 0; _x ctrlShow true} forEach [_cb, _lab, _box];
};
private _fnc_wide = {
	{
		_x params ["_cb", "_h0", "_w0"];
		if (_h0 > 0 && {_w0 < (_full - 0.001)}) then {
			(ctrlPosition _cb) params ["_x0", "_y0"];
			_cb ctrlSetPosition [_x0, _y0, _full, _h0];
			_cb ctrlCommit 0;
		};
	} forEach [[_bc, _bh, _bw], [_sc, _sh, _sw]];
};
// (MK) Pod drop / Winch drop: the drop flies itself - no formation, speed or behaviour to choose
//(MK) Fast-rope (30) too
if (_wt in [28, 29]) exitWith {
	{_x ctrlShow false} forEach [_sc, _bc, _lc, _cc, _llc, _lcb];
	_fc ctrlShow true;
	lbClear _fc;
	private _isW = _wt == 29;
	{private _i = _fc lbAdd format [["Height: %1 m", "Approach height: %1 m"] select _isW, _x]; _fc lbSetValue [_i, _x]} forEach ([[150, 200, 250, 300, 350, 400, 450, 500, 550, 600], [30, 40, 50, 60, 75, 100, 125, 150]] select _isW);
	private _key = ["MCC_ccPodHeight", "MCC_ccWinchHeight"] select _isW;
	if ((profileNamespace getVariable [_key, ""]) == "") then {profileNamespace setVariable [_key, ["Height: 150 m", "Approach height: 30 m"] select _isW]};
	[_fc, _key] call MCC_fnc_consoleListMemory;
};
//(MK) Fast-rope (30) and Rope extraction (31): the one thing to choose is the Hover height (the first box) - above the
// ground, or the top of whatever is on the spot; 20 m to start with, the last one chosen after that. It goes to everyone
// as MCCMK_wpHover (MCCMK_fnc_fastRopeRun, MCCMK_fnc_ropeExtract read it).
if (_wt in [30, 31]) exitWith {
	{_x ctrlShow false} forEach [_sc, _bc, _lc, _cc, _llc, _lcb];
	_fc ctrlShow true;
	lbClear _fc;
	{private _i = _fc lbAdd format ["Hover height: %1 m", _x]; _fc lbSetValue [_i, _x]} forEach [5, 10, 15, 20, 25, 30, 40, 50];
	private _sel = ((profileNamespace getVariable ["MCCMK_wpHoverSel", 3]) max 0) min 7;
	_fc lbSetCurSel _sel;
	missionNamespace setVariable ["MCCMK_wpHover", _fc lbValue _sel, true];
	if !(_fc getVariable ["MCCMK_hoverEH", false]) then {
		_fc setVariable ["MCCMK_hoverEH", true];
		_fc ctrlAddEventHandler ["LBSelChanged", {
			params ["_c", "_i"];
			private _w = (ctrlParent _c) displayCtrl 9158;
			if (_i >= 0 && {(_w lbValue (lbCurSel _w)) in [30, 31]}) then {
				profileNamespace setVariable ["MCCMK_wpHoverSel", _i];
				missionNamespace setVariable ["MCCMK_wpHover", _c lbValue _i, true];
			};
		}];
	};
};
{_x ctrlShow true} forEach [_fc, _sc, _bc];
uiNamespace setVariable ["MCCMK_ccParaAIFill", {
	params ["_oc", "_h", "_want"];
	lbClear _oc;
	private _vals = [75, 100, 120, 150, 175, 200] select {_x < _h};
	if (_vals isEqualTo []) then {
		private _k = _oc lbAdd "AI open: on exit";
		_oc lbSetValue [_k, _h];
	} else {
		{private _k = _oc lbAdd format ["AI open: %1 m", _x]; _oc lbSetValue [_k, _x]} forEach _vals;
	};
	private _sel = -1;
	for "_i" from 0 to ((lbSize _oc) - 1) do {if ((_oc lbText _i) == _want) exitWith {_sel = _i}};
	if (_sel < 0) then {for "_i" from 0 to ((lbSize _oc) - 1) do {if ((_oc lbValue _i) == 120) exitWith {_sel = _i}}};
	if (_sel < 0) then {_sel = (lbSize _oc) - 1};
	_oc lbSetCurSel _sel;
}];
if (_isHalo || _isPara) then {
	lbClear _fc;
	private _grps = (missionNamespace getVariable ["MCC_ConsoleGroupSelected", []]) select {!isNull _x};
	private _men = 0;
	{_men = _men + count (units _x)} forEach _grps;
	private _fac = if (count _grps > 0) then {faction leader (_grps select 0)} else {faction player};
	private _key = format [["MCC_ccParaAir_%1", "MCC_ccHaloPlanes_%1"] select _isHalo, playerSide];
	private _list = uiNamespace getVariable [_key, []];
	if (_list isEqualTo []) then {
		private _sideN = [east, west, resistance, civilian] find playerSide;
		isNil {	//(MK) the side's aircraft only (it searched every class in the game), in one go
		{
			private _cl = configName _x;
			if (((_cl isKindOf "Plane") || {!_isHalo && {_cl isKindOf "Helicopter"}}) && {getNumber (_x >> "side") == _sideN} && {getNumber (_x >> "isUav") == 0} && {([_cl, "allCargo"] call MCC_fnc_crewCount) > 0}) then {
				_list pushBack [_cl, format ["%1 (%2)", getText (_x >> "displayName"), getText (configFile >> "CfgFactionClasses" >> getText (_x >> "faction") >> "displayName")], getText (_x >> "picture")];
			};
		} forEach (format ["getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'side') == %1} && {(configName _x) isKindOf 'Air'}", _sideN] configClasses (configFile >> "CfgVehicles"));
		};
		_list = [_list, [], {_x select 1}, "ASCEND"] call BIS_fnc_sortBy;
		uiNamespace setVariable [_key, _list];
	};
	private _auto = if (_isHalo) then {[_fac, playerSide, [_men, 8] select (_men == 0)] call MCC_fnc_haloAutoLabel} else {
		private _pc = [_fac, playerSide, (16 min _men) max 1] call MCC_fnc_paraAutoAircraft;
		format ["%1 (Auto)", getText (configFile >> "CfgVehicles" >> _pc >> "displayName")]
	};
	private _i = _fc lbAdd _auto;
	_fc lbSetData [_i, ""];
	{
		_x params ["_cl", "_nm", "_pic"];
		_i = _fc lbAdd _nm;
		_fc lbSetData [_i, _cl];
		if (_pic != "") then {_fc lbSetPicture [_i, _pic]};
	} forEach _list;
	private _pre = ["MCC_ccPara", "MCC_ccHalo"] select _isHalo;
	[_fc, _pre + "Aircraft"] call MCC_fnc_consoleListMemory;
	private _oc = [_sc, _bc] select _isPara;
	private _chc = [_bc, _d displayCtrl 9232] select _isPara;
	if (_isPara) then {
		lbClear _sc;
		{private _k = _sc lbAdd format ["Height: %1 m", _x]; _sc lbSetValue [_k, _x]; if (_x == 50) then {_sc lbSetColor [_k, [0.93, 0.62, 0.30, 1]]}} forEach [50, 75, 100, 125, 150, 175, 200, 250, 300, 350, 400, 500];
		if ((profileNamespace getVariable ["MCC_ccParaHeight", ""]) == "") then {profileNamespace setVariable ["MCC_ccParaHeight", "Height: 300 m"]};
		[_sc, "MCC_ccParaHeight"] call MCC_fnc_consoleListMemory;
		if !(_sc getVariable ["MCCMK_paraHEH", false]) then {
			_sc setVariable ["MCCMK_paraHEH", true];
			_sc ctrlAddEventHandler ["LBSelChanged", {
				params ["_c", "_i"];
				private _d = ctrlParent _c;
				private _w = _d displayCtrl 9158;
				if (_i >= 0 && {(_w lbValue (lbCurSel _w)) == 26}) then {
					private _oc = _d displayCtrl 9168;
					[_oc, _c lbValue _i, _oc lbText (lbCurSel _oc)] call (uiNamespace getVariable ["MCCMK_ccParaAIFill", {}]);
				};
			}];
		};
		(ctrlPosition _bc) params ["_qx", "_qy", "", "_qh"];
		_chc ctrlSetPosition [_qx, _qy + (0.031 * safezoneH), _full, _qh];
		_chc ctrlCommit 0;
		_chc ctrlShow true;
	};
	if (_isPara) then {
		[_oc, _sc lbValue (lbCurSel _sc), profileNamespace getVariable [_pre + "AIHeight", "AI open: 120 m"]] call (uiNamespace getVariable ["MCCMK_ccParaAIFill", {}]);
	} else {
		lbClear _oc;
		{private _k = _oc lbAdd format ["AI open: %1 m", _x]; _oc lbSetValue [_k, _x]; if (_isHalo && {_x < 120}) then {_oc lbSetColor [_k, [[0.90, 0.38, 0.35, 1], [0.93, 0.62, 0.30, 1]] select (_x == 100)]}} forEach [75, 100, 120, 150, 175, 200];
		if ((profileNamespace getVariable [_pre + "AIHeight", ""]) == "") then {profileNamespace setVariable [_pre + "AIHeight", "AI open: 120 m"]};
		[_oc, _pre + "AIHeight"] call MCC_fnc_consoleListMemory;
	};
	lbClear _chc;
	{_chc lbAdd _x} forEach ["Chute: Auto", "Chute: Manual"];
	[_chc, _pre + "Chute"] call MCC_fnc_consoleListMemory;
	if (_isHalo) then {
		if (_bh > 0) then {[_bc, _bx, _by, _bh, _lc, _cc] call _fnc_box};
		if (_sh > 0) then {[_sc, _sx, _sy, _sh, _llc, _lcb] call _fnc_box};
		_cc cbSetChecked (profileNamespace getVariable ["MCC_ccHaloForm", true]);
		_lcb cbSetChecked (profileNamespace getVariable ["MCC_ccHaloLead", true]);
		_lcb ctrlEnable true;
	} else {
		{_x ctrlShow false} forEach [_lc, _cc, _llc, _lcb];
		call _fnc_wide;
	};
} else {
	if (!_mkWas || {lbSize _fc == 0}) then {
		private _mkG = missionNamespace getVariable ["MCC_ConsoleGroupSelected", []];
		["fill", [_fc, "formation", _mkG]] call MCCMK_fnc_wpCombos;
		["fill", [_sc, "speed", _mkG]] call MCCMK_fnc_wpCombos;
		["fill", [_bc, "behaviour", _mkG]] call MCCMK_fnc_wpCombos;
	};
	_fc setVariable ["MCCMK_wpReal", true];
	{_x ctrlShow false} forEach [_lc, _cc, _llc, _lcb];
	call _fnc_wide;
};
