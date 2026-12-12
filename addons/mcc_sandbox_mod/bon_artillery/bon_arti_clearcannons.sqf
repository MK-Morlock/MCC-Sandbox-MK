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
private _dlg = findDisplay BON_ARTY_DIALOG;
private _listbox = _dlg displayCtrl BON_ARTY_CANNONLIST;
private _requestor = player;
private _vr = _requestor getVariable ["requesting_cannons",[]];
private _real = _requestor getVariable ["requesting_cannonsReal",[]];
{
	private _id = if ((_listbox lbData _x) == "vr") then {_listbox lbValue _x} else {101 + _x};
	_vr = _vr - [_id];
	_real = _real - [_id];
	_requestor setVariable [format["Arti_%2_Cannon%1Summary",_id,side player],nil,false];
	_requestor setVariable [format["Arti_%2_Cannon%1",_id,side player],nil,true];
} foreach lbSelection _listbox;
_requestor setVariable ["requesting_cannons",_vr,true];
_requestor setVariable ["requesting_cannonsReal",_real,true];
ctrlSetText [BON_ARTY_SUMMARY,"Fire mission cleared for the selected artillery."];
ctrlEnable [BON_ARTY_REQUESTBUTTON,true];
