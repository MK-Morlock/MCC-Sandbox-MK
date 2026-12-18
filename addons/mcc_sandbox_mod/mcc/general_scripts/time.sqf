private _weather = [];
private _month = 0;
private _day = 0;
private _year = 0;
private _hour = 0;
private _minute = 0;
params ["_type"];

switch (_type) do
{
	case 0:	//Set weather
	{
		_weather 	= param [1, [], [[]]];
		if ((count _weather) < 5) exitWith {["ERROR", "time.sqf", "invalid weather array %1", [_weather]] call MCC_fnc_log};
		MCC_Overcast	= (_weather select 0);
		MCC_WindForce 	= (_weather select 1);
		MCC_Waves 		= (_weather select 2);
		MCC_Rain 		= (_weather select 3);
		MCC_Lightnings	= (_weather select 4);
		publicVariable "MCC_Overcast";
		publicVariable "MCC_WindForce";
		publicVariable "MCC_Waves";
		publicVariable "MCC_Rain";
		publicVariable "MCC_Lightnings";

		if ((count _weather) > 5) then {MCC_Fog =(_weather select 5);publicVariable "MCC_Fog"};
		//(MK) set by hand: Stop Effects no longer brings back the weather from before a weather effect
		missionNamespace setVariable ["MCCMK_wxSaved", nil, true];
		missionNamespace setVariable ["MCCMK_wxTouched", (missionNamespace getVariable ["MCCMK_wxTouched", 0]) + 1, true];
		[_weather] remoteExec ["MCC_fnc_setWeather", 0, false];
	};

    case 3:	//Set time
	{
		_month = _this select 1;
		_day = _this select 2;
		_year = _this select 3;
		_hour = _this select 4;
		_minute = _this select 5;

		MCC_date=[_year, _month, _day, _hour, _minute];
		publicVariable "MCC_date";
		[MCC_date] remoteExec ["MCC_fnc_setTime", 0, false];
	};
};



