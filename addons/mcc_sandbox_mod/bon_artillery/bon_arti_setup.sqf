//by Bon_Inf*
#define BON_ARTY_DIALOG 999900
#define BON_ARTY_SHELLSLEFT 999901
#define BON_ARTY_XRAY 999902
#define BON_ARTY_YANKEE 999903
#define BON_ARTY_CANNONLIST 999904
#define BON_ARTY_XRAYEDIT 999905
#define BON_ARTY_YANKEEEDIT 999906
#define BON_ARTY_DIRECTION 999907
#define BON_ARTY_DISTANCE 999908
#define BON_ARTY_HEIGHT 999909
#define BON_ARTY_HEIGHTINDEX 999910
#define BON_ARTY_DELAYEDIT 999911
#define BON_ARTY_SUMMARY 999913
#define BON_ARTY_REQUESTBUTTON 999914
#define BON_ARTY_TYPE 999915
#define BON_ARTY_NRSHELLS 999916
#define BON_ARTY_SPREAD 999917
#define BON_ARTY_XCORRECTION 999918
#define BON_ARTY_YCORRECTION 999919
#define BON_ARTY_ADJUSTBUTTON 999920
#define BON_ARTY_MISSIONTYPE 999921
disableSerialization;
private "_splashpos";
private _requestor = player;
private _dlg = findDisplay BON_ARTY_DIALOG;
private _listbox = _dlg displayCtrl BON_ARTY_CANNONLIST;
private _sel = lbSelection _listbox;
if (_sel isEqualTo []) exitWith {["msg", "Select the artillery in the list first"] call MCCMK_fnc_artyView};

// read out the dialog input
private _spotter_xpos = (parseNumber ctrlText (_dlg displayCtrl BON_ARTY_XRAYEDIT)) mod 100000;
private _spotter_ypos = (parseNumber ctrlText (_dlg displayCtrl BON_ARTY_YANKEEEDIT)) mod 100000;
private _degrees = (parseNumber ctrlText (_dlg displayCtrl BON_ARTY_DIRECTION)) mod 360;
private _distance = abs (parseNumber ctrlText (_dlg displayCtrl BON_ARTY_DISTANCE));
private _height_disp = abs sliderPosition BON_ARTY_HEIGHT;
private _firedelay = abs (parseNumber ctrlText (_dlg displayCtrl BON_ARTY_DELAYEDIT));
private _x_correction = parseNumber ctrlText (_dlg displayCtrl BON_ARTY_XCORRECTION);
private _y_correction = parseNumber ctrlText (_dlg displayCtrl BON_ARTY_YCORRECTION);
// resolve artillery type, -spread and nr shells
private _typeSel = (_dlg displayCtrl BON_ARTY_TYPE) lbData (lbCurSel (_dlg displayCtrl BON_ARTY_TYPE));
private _artispread = (HW_arti_spreads select (lbCurSel BON_ARTY_SPREAD)) select 0;
private _artispread_value = (HW_arti_spreads select (lbCurSel BON_ARTY_SPREAD)) select 1;
private _arty_nrshells = (lbCurSel BON_ARTY_NRSHELLS) + 1;

arty_LastData = [_spotter_xpos,_spotter_ypos,_degrees,_distance,_height_disp,_firedelay];
_splashpos = _requestor getVariable "Arti_adj_splashpos";
if (isNil "_splashpos") then {
	_splashpos = [_spotter_xpos,_spotter_ypos,_degrees,_distance,_height_disp] call arti_func_getSplashPos;
	//(MK) a map ruler line drawn: aim at its cross exactly (the boxes hold whole degrees and metres - up to about 35 m off
	// at 2 km). The line always follows the boxes, numbers typed in included (MCCMK_fnc_mapMarks).
	private _re = ["rulerAim"] call MCCMK_fnc_mapMarks;
	if (_re isNotEqualTo []) then {_splashpos = _re};
	if (_artispread_value == 0) then {
		_splashpos = [(_splashpos select 0) + 25 - random 50,(_splashpos select 1) + 25 - random 50,_splashpos select 2];
	};
};
//(MK) the corrections, once, here, along the line from the observer to the target (Corr. distance: further / nearer,
// Corr. left-right: to its right / left). They were taken from the way the player was facing, and with an adjustment
// round your own guns got them twice; the off-map batteries got none without one.
if (_x_correction != 0 || {_y_correction != 0}) then {
	private _cd = [_spotter_xpos, _spotter_ypos] getDir _splashpos;
	_splashpos = [(_splashpos select 0) + _x_correction * (cos _cd) + _y_correction * (sin _cd), (_splashpos select 1) - _x_correction * (sin _cd) + _y_correction * (cos _cd), 0];
};

MCCMK_artyConfirmPos = +_splashpos;	//(MK) where an adjustment round goes (bon_arti_adjustfire.sqf)

//MCC: centre the artillery map on the strike point, so you can watch it land
private _am = if (!isNull (_dlg displayCtrl 9130) && {ctrlShown (_dlg displayCtrl 9130)}) then {9130} else {9120};
if (!isNull (_dlg displayCtrl _am)) then {
	(_dlg displayCtrl _am) ctrlMapAnimAdd [0.5, ctrlMapScale (_dlg displayCtrl _am), _splashpos];
	ctrlMapAnimCommit (_dlg displayCtrl _am);
};

//Check if we are giving command to the same type of artillery pieces
private _kind = _listbox lbData (_sel select 0);
if ((_sel findIf {(_listbox lbData _x) != _kind}) >= 0) exitWith {
	["msg", "Select one kind of artillery for one fire mission: the batteries, or real artillery of one type"] call MCCMK_fnc_artyView;
};

//(MK) a real gun: ammo chosen, and the target in its range with that ammo (Arma ignores a fire order it cannot reach)
private _realSel = _sel select {(_listbox lbData _x) != "vr"};
if (_realSel isNotEqualTo [] && {_typeSel == ""}) exitWith {["msg", "Pick a Type first"] call MCCMK_fnc_artyView};
private _far = [];
{
	private _v = vehicle (MCCMK_artyList param [_x, objNull]);
	if (!isNull _v && {!(_splashpos inRangeOfArtillery [[_v], _typeSel])}) then {_far pushBack (_listbox lbText _x)};
} forEach _realSel;

private _batteries = ["list", side player] call MCCMK_fnc_artyBattery;
private _short = [];
{
	if ((_listbox lbData _x) == "vr") then {
		private _n = _listbox lbValue _x;
		private _left = (_batteries param [_n - 1, []]) param [2, 0];
		if (_left < _arty_nrshells) then {_short pushBack format ["Battery %1 has %2", _n, _left]};
	};
} forEach _sel;

if (_far isNotEqualTo []) exitWith {["msg", format ["Out of range with this ammo (too close or too far): %1", _far joinString ", "]] call MCCMK_fnc_artyView};
if (_short isNotEqualTo []) exitWith {["msg", format ["Not enough shells: %1 - add more in the MCC console's Artillery", _short joinString ", "]] call MCCMK_fnc_artyView};

private _req_cannonsVirtuall = _requestor getVariable ["requesting_cannons",[]];
private _req_cannonsReal = _requestor getVariable ["requesting_cannonsReal",[]];
private _lastSummary = "";
{
	private _isVr = (_listbox lbData _x) == "vr";
	private _id = if (_isVr) then {_listbox lbValue _x} else {101 + _x};
	private _e = if (_isVr) then {_batteries param [(_listbox lbValue _x) - 1, []]} else {[]};
	private _artitype = if (_isVr) then {_e param [1, ""]} else {_typeSel};
	private _typeName = if (_isVr) then {_e param [0, ""]} else {getText (configFile >> "cfgMagazines" >> _typeSel >> "displayName")};
	private _summary = format ["%1\n\nObserver X-ray %2, Yankee %3\nDirection %4, distance %5 m\nHeight diff. %6 m\n\n%7, %8 shells\nSpread %9, delay %10 s",
		_listbox lbText _x, _spotter_xpos, _spotter_ypos, _degrees, _distance, _height_disp, _typeName, _arty_nrshells, _artispread, _firedelay];
		//(MK) what the round does (MCCMK_fnc_artyDesc)
		private _desc = [if (_isVr) then {_artitype} else {_typeSel}, _isVr] call MCCMK_fnc_artyDesc;
		if (_desc != "") then {_summary = _summary + "\n\n" + _desc};
	if (_isVr) then {
		_req_cannonsVirtuall = (_req_cannonsVirtuall - [_id]) + [_id];
	} else {
		_req_cannonsReal = (_req_cannonsReal - [_id]) + [_id];
	};
	_requestor setVariable [format["Arti_%2_Cannon%1",_id,side player],[_splashpos,_firedelay,_artitype,_arty_nrshells,_artispread_value],true];
	_requestor setVariable [format["Arti_%2_Cannon%1Summary",_id,side player],_summary,false];
	_lastSummary = _summary;
} forEach _sel;
_requestor setVariable ["requesting_cannons",_req_cannonsVirtuall,true];
_requestor setVariable ["requesting_cannonsReal",_req_cannonsReal,true];
_requestor setVariable ["Arti_adj_splashpos",nil,false];
ctrlSetText [BON_ARTY_SUMMARY, _lastSummary];
ctrlEnable [BON_ARTY_REQUESTBUTTON,true];
["msg", "Fire mission set - press Execute to fire"] call MCCMK_fnc_artyView;
