//by Bon_Inf*
if(not isServer) exitWith{};

private "_lasertarget";

params ["_requestor", "_side", ["_snap", []]];

//(MK) the batteries and their settings as they were at Execute (sent by bon_arti_request.sqf): the requestor's own list
// is cleared if he opens the artillery screen again during the radio calls
_cannons_to_fire = if (_snap isNotEqualTo []) then {_snap apply {_x select 0}} else {_requestor getVariable ["requesting_cannons", []]};
_cannons_available = _cannons_to_fire;
if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format["Cannon to fire: %1, Cannon available: %2",_cannons_to_fire, _cannons_available]};	//debug

{//foreach _cannons_to_fire
	_available = MCC_server getVariable [format["Arti_%2_Cannon%1_available",_x,_side], true];
	if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format["Available cannon: %1",_available]};	//debug
	if(_available) then
	{
		_cannonsetup = _requestor getVariable format["Arti_%2_Cannon%1",_x,_side];
		private _cn = _x;
		private _si = _snap findIf {(_x select 0) == _cn};
		if (_si >= 0 && {((_snap select _si) select 1) isNotEqualTo []}) then {_cannonsetup = (_snap select _si) select 1};
		MCC_server setVariable [format["Arti_%2_Cannon%1_available",_x,_side],false,true];

		[_x,_cannonsetup,_requestor,BON_salvo] spawn
		{
			private _cannon = _this select 0;
			private _splashpos = (_this select 1) select 0;
			private _firedelay = (_this select 1) select 1;
			private _artitype = (_this select 1) select 2;
			private _nrshells = (_this select 1) select 3;
			private _spread = (_this select 1) select 4;
			private _salvo = _this select 3;

			_requestor = _this select 2;
			_side = side _requestor;
			_requestor setVariable [format["Arti_%2_Cannon%1",_cannon,_side],nil,true];
			_requestor setVariable [format["Arti_%2_Cannon%1summary",_cannon,_side],nil,true];
			_shellsleft = MCC_server getVariable format["Arti_%1_shellsleft",_side];
			if (missionNamespace getVariable ["MCC_debug", false]) then {diag_log format["Cannon: %1,_splashpos: %2, _firedelay: %3, _artitype: %4, _nrshells: %5, _spread: %6, _requestor: %7, _shellsleft: %8",_cannon,_splashpos,_firedelay,_artitype,
							_nrshells,_spread,_requestor,_shellsleft]};	//debug
			MCC_server setVariable [format["Arti_%1_shellsleft",_side],_shellsleft - _nrshells, true];
			["use", _side, _cannon, _nrshells] call MCCMK_fnc_artyBattery;

			//(MK) radio chatter on or off (set by the requestor's bon_arti_request.sqf); the map cross and its times
			// (MCCMK_fnc_mapMarks on the side's players) and when this battery will be ready again, for the reload message
			private _chat = _requestor getVariable ["MCCMK_artyChatter", true];
			private _now = if (isMultiplayer) then {serverTime} else {time};
			private _wait = 5 + (random 5) + _firedelay;
			private _fall = switch (true) do {
				case (_artitype == "GrenadeHand"): {6};
				case (_artitype in ["Smoke_120mm_AMOS_White", "Smoke_82mm_AMOS_White"]): {6};
				case ((_artitype select [0, 6]) == "F_40mm"): {1};
				default {2};
			};
			private _kind = switch (true) do {
				case ((_artitype select [0, 6]) == "F_40mm"): {"flare"};
				case ((toLower _artitype) find "smoke" >= 0): {"smoke"};
				default {"impact"};
			};
			private _mid = format ["%1_%2", _side, _cannon];
			private _mname = format ["Battery %1", _cannon];
			MCC_server setVariable [format["Arti_%2_Cannon%1_readyAt",_cannon,_side], _now + _wait + 35 * _nrshells, true];
			["vmark", [_mid, _splashpos, _now + _wait + 10 + _fall, _nrshells - 1, _kind, _mname]] remoteExec ["MCCMK_fnc_mapMarks", _side];

			sleep _wait;

			if (MCC_bonFire) then
				{
					MCC_bonFire = false;
					publicVariable "MCC_bonFire";
					if (_chat) then {[[netid _requestor,_requestor], "shoutS5"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
					sleep 2;
					if (_chat) then {[[netid _requestor,_requestor], "shoutO5"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
				};

			//MCC stuff
			for "_i" from 1 to _nrshells do
			{
				if (count MCC_bonCannons >= _cannon) then
				{
					[2, [_cannon,_splashpos]] execVM MCC_path+"mcc\general_scripts\artillery\bon_art.sqf";
				};

				sleep 10;

				if (MCC_bonSplash) then
				{
					MCC_bonSplash = false;
					publicVariable "MCC_bonSplash";
					if (_chat) then {[[netid _requestor,_requestor], "splashS6"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
					sleep 2;
					if (_chat) then {[[netid _requestor,_requestor], "splashO6"] remoteExec ["MCC_fnc_globalSay3D", 0, false]};
				};

				_lasertarget = _requestor call arti_func_getLaser;

				if(_spread == 0 && isNull _lasertarget) exitWith {};
				if(_spread == 0) then
				{
					_splashpos = getPos _lasertarget;
				};

				switch (_artitype) do
					{
						case "GrenadeHand":	//HE DPICM
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyDPICM;
						};
						case "Smoke_120mm_AMOS_White":	//Smokeshell
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyFlare;
						};

						case "Smoke_82mm_AMOS_White":	//Smokeshell
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyFlare;
						};

						case "F_40mm_White":	//Flare White
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyFlare;
						};

						case "F_40mm_Green":	//Flare Green
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyFlare;
						};

						case "F_40mm_Red":	//Flare Red
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyFlare;
						};

						default	//bomb
						{
							[_splashpos, _artitype, _spread, 1, true] spawn MCC_fnc_artyBomb;
						};
					};
				//(MK) this shell's landing time and how many are still to come, for the map cross
				["vmark", [_mid, _splashpos, (if (isMultiplayer) then {serverTime} else {time}) + _fall, _nrshells - _i, _kind, _mname]] remoteExec ["MCCMK_fnc_mapMarks", _side];

				sleep 5;
			};
			["vdone", _mid] remoteExec ["MCCMK_fnc_mapMarks", _side];

			sleep (20 * _nrshells);
			MCC_server SetVariable [format["Arti_%2_Cannon%1_available",_cannon,_side],true,true];
		};
	}
	else {
		_cannons_available = _cannons_available - [_x];
		["vdone", format ["%1_%2", _side, _x]] remoteExec ["MCCMK_fnc_mapMarks", _side];	//(MK) still reloading: no cross
	};
} foreach _cannons_to_fire;

//(MK) none of them could fire (all still reloading): nothing above clears "still firing", so clear it here
if (_cannons_available isEqualTo []) then {
	MCC_bonFire = false;
	MCC_bonSplash = false;
	publicVariable "MCC_bonFire";
	publicVariable "MCC_bonSplash";
};

for "_i" from 1 to (count (["list", _side] call MCCMK_fnc_artyBattery)) do
{
	if(not (_i in _cannons_to_fire)) then{
		_requestor setVariable [format["Arti_%2_Cannon%1",_i,_side],nil,true];
		_requestor setVariable [format["Arti_%2_Cannon%1summary",_i,_side],nil,true];
	};
};

if(true) exitWith
{
	_requestor setVariable ["requesting_cannons",nil,true];
	MCC_server setVariable [format["Arti_%1_requestor",_side],ObjNull,true];
};