private _message = "";
private _messageFinal = [];
private "_time";
private _ok = false;
private "_type";
private _nul = [];
private _stance = "";
// By: Shay_gman
// Version: 1.1 (May 2012)
#define MCC_playerConsoleLoading_IDD 2991

#define MCC_ConsoleLoadingText 9105
disableSerialization;

_type = (_this select 3) select 0; 								//Switch we are opening the console or the other options

closedialog 0;
_ok = createDialog "MCC_playerConsoleLoading";

_time = time + 3;

if (_type == 0) then {											//Opening the conole
	if (vehicle player == player ) then
		{
			switch (stance player) do
				{
				   case "STAND":
					{
						_stance = "AinvPercMstpSrasWrflDnon";
					};

					case "CROUCH":
					{
						_stance = "AinvPknlMstpSrasWrflDnon";
					};

					case "LYING":
					{
						_stance = "AinvPpneMstpSrasWrflDnon";
					};

					default
					{
						_stance = "";
					}
				};
			player playMove _stance;
		};
	//(MK) no "Searching Satellites / Connecting" animation: the console opens straight away
	MCC_CASConsoleFirstTime = false;

	_commander = ((MCC_server getVariable [format ["CP_commander%1",side player],""]) == getPlayerUID player) or ("MCC_itemConsole" in (assignedItems player));

	//sign in
	if (dialog && _commander) then
	{
		closedialog 0;
		//(MK) back to the page it was on last: F4 (the artillery) or F1 (MCCMK_consolePage)
		if ((missionNamespace getVariable ["MCCMK_consolePage", 1]) == 4) then {
			MCC_Console1Open = false;
			MCC_Console2Open = false;
			MCC_Console3Open = false;
			MCC_Console4Open = true;
			_nul=[1] execVM MCC_path + "bon_artillery\dialog\openMenu.sqf";
		} else {
			_ok = createDialog ("MCC_playerConsole" call MCC_fnc_dialogName);
		};
	};

	//access denied
	if (dialog && !_commander) then
	{
		ctrlSetText [9105, "Access denied: Not commander"];
		sleep 1.5;
		closedialog 0;
	};
	};

if (_type == 1) then {											//Switching to Artillery
	//(MK) no "Connecting Steel Rain..." typed out first: the artillery screen opens straight away
	if (dialog) then {
		closedialog 0;
		MCCMK_consolePage = 4;	//(MK) reopens on this page next time
		MCC_Console1Open = false;
		MCC_Console2Open = false;
		MCC_Console3Open = false;
		MCC_Console4Open = true;
		_nul=[1] execVM MCC_path + "bon_artillery\dialog\openMenu.sqf";
		};
	};