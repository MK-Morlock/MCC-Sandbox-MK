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

_requestor = _this;

// read out the dialog input
_dlg = findDisplay BON_ARTY_DIALOG;
_x_correction = parseNumber ctrlText (_dlg displayCtrl BON_ARTY_XCORRECTION);
_y_correction = parseNumber ctrlText (_dlg displayCtrl BON_ARTY_YCORRECTION);
_missiontype = lbText [BON_ARTY_MISSIONTYPE,lbCurSel BON_ARTY_MISSIONTYPE];
_spreadtype = lbText [BON_ARTY_SPREAD,lbCurSel BON_ARTY_SPREAD];

_cannons_to_fireVR 		= _requestor getVariable ["requesting_cannons",[]];
_cannons_to_fireReal 	= _requestor getVariable ["requesting_cannonsReal",[]];
if ((count _cannons_to_fireVR) + (count _cannons_to_fireReal) == 0) exitWith {["msg", "Confirm a fire mission first: select the artillery, set it up, press Confirm"] call MCCMK_fnc_artyView};

//(MK) ADJUSTMENT with your own guns: each fires one round of the chosen ammo at the confirmed point, and where the first
// lands becomes the point the corrections start from (MCCMK_fnc_artyView "adjLanded") - it fired the whole mission
if (count _cannons_to_fireReal > 0 && {_missiontype == "ADJUSTMENT"}) then {
	{
		private _k = format ["Arti_%2_Cannon%1", _x, side player];
		private _s = +(_requestor getVariable [_k, []]);
		if (_s isNotEqualTo []) then {_s set [3, 1]; _requestor setVariable [_k, _s, true]};
		private _g = MCCMK_artyList param [_x - 101, objNull];
		if (!isNull _g) then {(vehicle _g) setVariable ["MCCMK_artyAdjust", true]};
	} forEach _cannons_to_fireReal;
	_requestor setVariable ["Arti_adj_splashpos", nil, false];
};
if (count _cannons_to_fireReal > 0) then {[_requestor,_x_correction,_y_correction] call MCC_fnc_consoleFireArtillery; ["msg", if (_missiontype == "ADJUSTMENT") then {"Adjustment round sent - set the corrections from where it lands, Confirm, then fire FOR EFFECT"} else {format ["Fire mission sent to %1 artillery", count _cannons_to_fireReal]}] call MCCMK_fnc_artyView; _requestor setVariable ["requesting_cannonsReal",[],true]};
if (count _cannons_to_fireVR == 0) exitWith {};

if (isnil "MCC_bonFire") then {MCC_bonFire = false};
if (isnil "MCC_bonSplash") then {MCC_bonSplash = false};

if (MCC_bonFire || MCC_bonSplash || {missionNamespace getVariable ["MCCMK_artyPending", false]}) exitWith {["msg", "The batteries are still firing the last fire mission"] call MCCMK_fnc_artyView};
//(MK) a battery still reloading from its last mission: say so and send nothing (the server would skip it, and then
// nothing would clear "still firing"). The ready time is set by bon_arti_fire.sqf.
private _now = if (isMultiplayer) then {serverTime} else {time};
private _busy = [];
{
	if !(MCC_server getVariable [format ["Arti_%2_Cannon%1_available", _x, side player], true]) then {
		private _at = MCC_server getVariable [format ["Arti_%2_Cannon%1_readyAt", _x, side player], -1];
		private _s = (ceil (_at - _now)) max 0;
		_busy pushBack (if (_at < 0) then {format ["Battery %1 is reloading", _x]} else {format ["Battery %1 is reloading - ready in about %2:%3", _x, floor (_s / 60), ["", "0"] select ((_s mod 60) < 10)] + str (_s mod 60)});
	};
} forEach _cannons_to_fireVR;
if (_busy isNotEqualTo []) exitWith {["msg", _busy joinString "\n"] call MCCMK_fnc_artyView};
//(MK) the batteries and their settings as they are now, sent with the fire order: opening the artillery screen again
// during the radio calls clears the requestor's list (bon_initartillery.sqf), and then the mission fired nothing
private _snap = _cannons_to_fireVR apply {[_x, _requestor getVariable [format ["Arti_%2_Cannon%1", _x, side player], []]]};
MCCMK_artyPending = true;
["msg", format ["Fire mission sent to %1 %2", count _cannons_to_fireVR, ["batteries", "battery"] select (count _cannons_to_fireVR == 1)]] call MCCMK_fnc_artyView;
//(MK) radio chatter on or off (the checkbox on the artillery screen); the server reads it from the requestor too
private _chat = profileNamespace getVariable ["MCCMK_artyChatter", true];
_requestor setVariable ["MCCMK_artyChatter", _chat, true];

_message = "Polar,";
if(_x_correction != 0 || _y_correction != 0) then{
	_message = "SHIFT";
	if(_x_correction < 0) then{_message =  format["%1 Left %2,",_message,abs _x_correction]};
	if(_x_correction > 0) then{_message =  format["%1 Right %2,",_message,_x_correction]};
	if(_y_correction < 0) then{_message =  format["%1 Drop %2,",_message,abs _y_correction]};
	if(_y_correction > 0) then{_message =  format["%1 Add %2,",_message,_y_correction]};
};

if(_spreadtype == "LASER") then{_message = "Polar Laser,"};

if (_chat) then {
	_requestor spawn {
		[[netid _this,_this], "requestO1"] remoteExec ["MCC_fnc_globalSay3D", 0, false];
		sleep (5 + random 2);
		[[netid _this,_this], "requestS1"] remoteExec ["MCC_fnc_globalSay3D", 0, false];
		sleep (5 + random 2);
	};
};
sleep (6 + random 6);
MCC_bonFire = true; 
MCC_bonSplash = true; 

publicVariable "MCC_bonFire"; 
publicVariable "MCC_bonSplash"; 
MCCMK_artyPending = false;

switch _missiontype do 
{
	case "ADJUSTMENT" : 
	{
		if (_chat) then {[[netid _requestor,_requestor], "gridO2"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (10 + random 2);
		if (_chat) then {[[netid _requestor,_requestor], "gridS2"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (9 + random 2);
		if (_chat) then {[[netid _requestor,_requestor], "splashO3"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (3 + random 1);
		if (_chat) then {[[netid _requestor,_requestor], "splashS3"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (2.5 + random 1);
		if (_chat) then {[[netid _requestor,_requestor], "messegeS4"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (9 + random 2);
		if (_chat) then {[[netid _requestor,_requestor], "messegeO4"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (9 + random 2);
		//(MK) no battery fires in an adjustment (bon_arti_adjustfire.sqf drops one smoke round), so clear "still firing" here
		MCC_bonFire = false;
		MCC_bonSplash = false;
		publicVariable "MCC_bonFire";
		publicVariable "MCC_bonSplash";
		[] execVM (BON_ARTI_PATH+"bon_arti_adjustfire.sqf");
	};

	case "FOR EFFECT" : 
	{
		//(MK) a red cross on each battery's target on the maps (MCCMK_fnc_mapMarks); bon_arti_fire.sqf sends the times
		{
			private _set = _requestor getVariable [format ["Arti_%2_Cannon%1", _x, side player], []];
			if (_set isNotEqualTo []) then {["vmark", [format ["%1_%2", side player, _x], _set select 0, -1, 0, "impact", format ["Battery %1", _x]]] call MCCMK_fnc_mapMarks};
		} forEach _cannons_to_fireVR;
		// initiate fire mission
		if (_chat) then {[[netid _requestor,_requestor], "gridO2"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (10 + random 2);
		if (_chat) then {[[netid _requestor,_requestor], "gridS2"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (9 + random 2);
		if (_chat) then {[[netid _requestor,_requestor], "splashO3"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (3 + random 1);
		if (_chat) then {[[netid _requestor,_requestor], "splashS3"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
		sleep (2.5 + random 1);
		if(isServer) then{[_requestor,side player,_snap] execVM (BON_ARTI_PATH+"bon_arti_fire.sqf")}
		else{bon_arti_execution = [_requestor,side player,_snap]; publicVariable "bon_arti_execution";};
		arty_LastData = nil;
	};
};

if(true) exitWith{};