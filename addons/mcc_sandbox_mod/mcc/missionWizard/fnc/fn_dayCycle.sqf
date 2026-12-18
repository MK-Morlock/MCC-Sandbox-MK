//======================================================MCC_fnc_dayCycle=================================================================================================
//Control day and night cycle gain tickets and change weather every day
//=======================================================================================================================================================================
private "_dayCounter";
private "_hourCounter";
private "_goingUp";
private "_overcast";
private "_WindForce";
private "_Waves";
private "_Rain";
private "_Lightnings";
private "_fog";
private _time = 0;
private _sideRep = 0;
private "_sidePlayer2";
private _CompleteText = "";
private "_side";
private _resVar = "";
private "_resArray";
private _resourceDecreasing = false;
private _units = {};
private _tickets = [];
private "_isElecOn";
private _buildingLevel = 0;
private _sides = [];
private "_value";
private _showText = false;
private _factionEnemy = "";
private _elecVar = "";
private "_enemySides";
waitUntil {time >0};

_sidePlayer = param [0, west, [sideLogic]];
_sidePlayer2 = param[1, sideLogic, [sideLogic]];
_factionEnemy = param [2,"",[""]];

_sides = if (_sidePlayer2 in [west,east,resistance]) then {[_sidePlayer,_sidePlayer2]} else {[_sidePlayer]};

//Check if the functin already running
if (missionNamespace getVariable ["MCC_fnc_dayCycle_isRunning",false] || !isServer) exitWith {};
missionNamespace setVariable ["MCC_fnc_dayCycle_isRunning",true];
publicVariable "MCC_fnc_dayCycle_isRunning";


_dayCounter = dateToNumber date;
_hourCounter = dateToNumber date;
_sideRep = 0;

//(MK) the weather a step better or worse (worse more often from November to April), over 60 s: once a day with the daily
// report as before, or more often ("Campaign / RTS weather change", CBA). Not while a weather effect runs. -> worse?
private _wxCounter = dateToNumber date;
private _fnWeather = {
	_goingUp =  if ((date select 1) in [11,12,1,2,3,4]) then {random 1 > 0.3} else {random 1 > 0.7};
	if !((missionNamespace getVariable ["MCC_ppEffect", "clear"]) in ["", "clear"]) exitWith {_goingUp};
	_time = 60;
	if (_goingUp) then {
		_overcast = (overcast +0.2) min 1;
		_WindForce = (windStr +0.2) min 1;
		_Waves = (Waves +0.2) min 1;
		_Rain = (Rain +0.2) min 1;
		_Lightnings = (Lightnings +0.2) min 1;
		_fog = (fog +0.2) min 0.6;
	} else {
		_overcast = (overcast -0.2) max 0;
		_WindForce = (windStr -0.2) max 0;
		_Waves = (Waves -0.2) max 0;
		_Rain = (Rain -0.2) max 0;
		_Lightnings = (Lightnings -0.2) max 0;
		_fog = (fog -0.2) max 0;
	};
	[[_overcast, _WindForce, _Waves, _Rain, _Lightnings,_fog,_time]] remoteExec ["MCC_fnc_setWeather", 0,false];
	_goingUp
};
//(MK) one rise of a side's Infamous Level (by a fifth; at 90% the enemy attacks and it starts again - MCCMK_fnc_baseAttack
// says what is attacked): once a day with the daily report as before, or in real time ("Campaign base attacks", CBA).
// [side] -> [the level shown, the line for the report]
private _repLast = time;
private _fnRep = {
	params ["_rs"];
	private _rep = (missionNamespace getvariable [format ["campaignRep_%1",_rs],(10 + (floor random 20))])*1.2; //rep increase by 20% every day
	private _shown = floor (_rep min 100);
	private _line = "";
	//we really pissed them off lets start a war
	if (_rep >= 90) then {
		_rep = 10 + (floor random 20);
		_line = format ["<t color='#FF0000'>%1 <br/></t>", [_rs, _factionEnemy] call MCCMK_fnc_baseAttack];
	} else {
		if (random 100 < _rep) then {
			_line = "<t color='#FF0000'>Your actions did not go unnoticed, enemy forces are more likely to attack. <br/></t>";
			_rep = _rep *2;
		} else {
			_line = "Enemy forces are not searching for your forces<br/>";
		};
	};
	missionNamespace setvariable [format ["campaignRep_%1",_rs],_rep];
	publicVariable format ["campaignRep_%1",_rs];
	[_shown, _line]
};

while {true} do {

	//find enemy faction
	if (_factionEnemy isEqualTo "") then {
		_enemySides = ([_sidePlayer] call BIS_fnc_enemySides);

		{
			if (side _x in _enemySides && (tolower (getText(configfile >> "CfgVehicles" >>typeOf _x >> "simulation")) isEqualTo "soldier")) exitWith {
				_factionEnemy = faction _x;
			};
		} forEach allunits;
	};

	//Every hour
	if ((dateToNumber date - _hourCounter) > (0.00273973/24)) then {
		_hourCounter = dateToNumber date;

		_CompleteText =         "<t align='center' size='1.8' color='#FFCF11'> Warning </t><br/>"
									+"____________________<br/>";

		{
			//resources
			_side = _x;

			_showText = false;

			//get number of storage
			// _side, not playerSide: this runs on the server, where playerSide is not the side being checked
			([["resources","units","electricity"],_side] call MCC_fnc_rtsCalculateResourceTreshold) params [
									["_cargoSpace",0,[0]],
									["_unitsSpace",0,[0]],
									["_fuelForElectricity",0,[0]]
								   ];


			//get resources
			_resVar = format ["MCC_res%1", _side];
			_resArray = missionNamespace getvariable [_resVar,[]];

			//Electricity
			_elecVar = format ["MCC_rtsElecOn_%1", _side];
			_isElecOn = missionNamespace getvariable [_elecVar,false];
			if (_isElecOn) then {
				_resArray set [2,((_resArray select 2) - _fuelForElectricity) max 0];

				//No fuel no electricity
				if (_resArray select 2 <=0) then {
					missionNamespace setvariable [_elecVar,false];
					publicVariable _elecVar;
					["update", _side] remoteExec ["MCCMK_fnc_helipadLights", 0, format ["MCCMK_padLights_%1", _side]];	//(MK) lit helipads
					_CompleteText = _CompleteText + format ["<img image='%1data\IconFuel.paa'/> The Diesel Generator is out of fuel<br/><br/>", MCC_path];
					_showText = true;
				};
			};

			//reduce resources
			_resourceDecreasing = false;
			{
				if (_x > _cargoSpace) then {
					_resArray set [_foreachindex, _x *0.9];
					_resourceDecreasing = true;
				};
			} foreach _resArray;

			if (_resourceDecreasing) then {
				_CompleteText = _CompleteText + format ["<img image='%1data\IconRepair.paa'/> We are losing resources. Build more Storage Areas<br/><br/>", MCC_path];
				_showText = true;
			} else {
				_CompleteText = _CompleteText + format ["<img image='%1data\IconRepair.paa'/> We have enough Storage Areas<br/><br/>", MCC_path];
			};

			//Broadcast resources
			missionNamespace setVariable [_resVar,_resArray];
			publicVariable _resVar;

			//Send hint
			if (_showText) then {
				[_CompleteText,true] remoteExec ["MCC_fnc_globalHint",_side,false];
			};

		} forEach _sides;
	};

	//A day passed
	if ((dateToNumber date - _dayCounter) > 0.00273973) then {
		_dayCounter = dateToNumber date;

		_CompleteText =         "<t align='center' size='1.8' color='#FFCF11'> Day End</t><br/>"
									+"____________________<br/><br/>";

		//Turn food and meds into tickets
		{
			_side = _x;

			([["units"],_side,true] call MCC_fnc_rtsCalculateResourceTreshold) params [
									["_unitsSpace",0,[0]],
									["_buildings",[],[[]]]
								   ];

			//get resources
			_resVar = format ["MCC_res%1", _side];
			_resArray = missionNamespace getvariable [_resVar,[500,500,200,200,100]];

			//units
			_CompleteText = _CompleteText + format ["<t align='center' size='1.2' color='#FFCF11'><img image='%1data\IconMen.paa'/> Morale <br/></t>", MCC_path];

			_units = [_side] call MCC_fnc_rtsCountPersonnel;

			if (_units > _unitsSpace) then {
				_tickets = [_side, (_units - _unitsSpace)*-1] call BIS_fnc_respawnTickets;
				_CompleteText = _CompleteText + format ["<t color='#FF0000'>Missing %1 sleeping bunks - tickets reduced by %1<br/></t>",(_units - _unitsSpace)];
			} else {
				_CompleteText = _CompleteText + "We have enough sleeping bunks<br/>";
			};

			_CompleteText = _CompleteText + "<br/>";

			//Food
			_CompleteText = _CompleteText + format ["<t align='center' size='1.2' color='#FFCF11'><img image='%1data\IconFood.paa'/> Food <br/></t>", MCC_path];

			_CompleteText = _CompleteText + format ["Food Consumption - %1 food for %2 units<br/>", floor _units*2,floor _units];
			_value = ((_resArray select 3) - (_units*2)) max 0;
			_resArray set [3,_value];

			if ((_resArray select 3)<=0) then {
				_CompleteText = _CompleteText + "<t color='#FF0000'>Out of Food - 5 tickets decreased<br/></t>";
				_tickets = [_side,-5] call BIS_fnc_respawnTickets;
			};

			_buildingLevel = 1;
			{
				_buildingLevel = _buildingLevel max (_x getVariable ["mcc_constructionItemTypeLevel",1]);
			} forEach (_buildings select 0);

			//Spoil Chance
			if (random 10 > (6+_buildingLevel)) then {
				_value = floor (_resArray select 3)*0.4;
				_CompleteText = _CompleteText + format ["<t color='#FF0000'>Food Spoilage - %1 food lost<br/></t>", floor _value];
				_resArray set [3,(_resArray select 3) - _value];
			};

			_CompleteText = _CompleteText + "<br/>";

			//Broadcast resources
			missionNamespace setVariable [_resVar,_resArray];
			publicVariable _resVar;

			//War effort
			if !(_x in [sideLogic,_sidePlayer2]) then {
				//(MK) with the in-game day: the level rises now; on a real-time pace (or off) it is only shown here
				if ((missionNamespace getVariable ["MCCMK_campaignAttackPace", 0]) == 0) then {
					([_x] call _fnRep) params ["_repShown", "_repLine"];
					_CompleteText = _CompleteText 	+  "<t align='center' size='1.2' color='#FFCF11'> Infamous Level</t><br/>"
													+	str _repShown + "%<br/>" + _repLine;
				} else {
					_sideRep = missionNamespace getvariable [format ["campaignRep_%1",_x],0];
					_CompleteText = _CompleteText 	+  "<t align='center' size='1.2' color='#FFCF11'> Infamous Level</t><br/>"
													+	(if ((missionNamespace getVariable ["MCCMK_campaignAttackPace", 0]) < 0) then {"Base attacks are off<br/>"} else {str floor (_sideRep min 100) + "%<br/>"});
				};

				//Change weather (MK: with the daily report only when it changes once a day)
				if ((missionNamespace getVariable ["MCCMK_campaignWeatherHours", 24]) >= 24) then {
					call _fnWeather;
					_wxCounter = dateToNumber date;
					_CompleteText = _CompleteText 	+  "<t align='center' size='1.2' color='#FFCF11'> Weather</t><br/>"
														+ format ["It seems today's weather is going to get %1<br/>", if (_goingUp) then {"worse"} else {"better"}];
				};
			};


			//Send hint
			[_CompleteText,true] remoteExec ["MCC_fnc_globalHint",_x];
		} forEach _sides;
	};
	//(MK) the weather more often than once a day ("Campaign / RTS weather change", in-game hours)
	private _wxH = missionNamespace getVariable ["MCCMK_campaignWeatherHours", 24];
	if (_wxH < 24 && {abs ((dateToNumber date) - _wxCounter) > ((0.00273973/24) * _wxH)}) then {
		_wxCounter = dateToNumber date;
		call _fnWeather;
	};
	//(MK) the Infamous Level on a real-time pace ("Campaign base attacks"): a rise per step; an attack gets its own warning
	private _pace = missionNamespace getVariable ["MCCMK_campaignAttackPace", 0];
	if (_pace > 0 && {(time - _repLast) >= _pace}) then {
		_repLast = time;
		{
			if !(_x in [sideLogic,_sidePlayer2]) then {
				([_x] call _fnRep) params ["_repShown", "_repLine"];
				if (_repShown >= 90) then {
					[format ["<t align='center' size='1.8' color='#FFCF11'> Warning </t><br/>____________________<br/>%1", _repLine], true] remoteExec ["MCC_fnc_globalHint", _x];
				};
			};
		} forEach _sides;
	};
	if (_pace <= 0) then {_repLast = time};
	sleep 1;
};