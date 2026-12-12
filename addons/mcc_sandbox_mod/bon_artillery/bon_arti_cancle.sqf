//by Bon_Inf*
#define BON_ARTY_DIALOG 999900
#define BON_ARTY_SHELLSLEFT 999901
#define BON_ARTY_SUMMARY 999913
#define BON_ARTY_REQUESTBUTTON 999914

_requestor = _this;

[playerSide,"HQ"] sidechat "Fire Mission canceled";
["msg", "Fire mission cancelled - nothing fired"] call MCCMK_fnc_artyView;

// clean up
{
	_requestor setVariable [format["Arti_%2_Cannon%1",_x,playerSide],nil,true];
	_requestor setVariable [format["Arti_%2_Cannon%1Summary",_x,playerSide],nil,false];
} forEach ((_requestor getVariable ["requesting_cannons",[]]) + (_requestor getVariable ["requesting_cannonsReal",[]]));
MCC_server setVariable [format["Arti_%1_requestor",playerSide],ObjNull,true];
_requestor setVariable ["requesting_cannons",nil,true];
_requestor setVariable ["requesting_cannonsReal",[],true];
arty_CurrNrShellsTotal = 0;
ctrlSetText [BON_ARTY_SUMMARY,"Fire mission cancelled."];
ctrlEnable [BON_ARTY_REQUESTBUTTON,true];
(findDisplay BON_ARTY_DIALOG displayCtrl BON_ARTY_SHELLSLEFT) ctrlSetTextColor [1,1,1,1];


arty_LastData = nil;
_requestor setVariable ["Arti_adj_splashpos",nil,false];


if(true) exitWith{};