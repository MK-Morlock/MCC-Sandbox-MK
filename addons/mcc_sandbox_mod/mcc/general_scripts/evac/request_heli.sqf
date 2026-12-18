#define MCC_SANDBOX2_IDD (uiNamespace getVariable "MCC_groupGen_Dialog")
#define MCC_EVAC_TYPE 40
#define MCC_EVAC_CLASS 41
#define MCC_EVAC_SELECTED 42
#define MCC_EVAC_INSERTION 43
#define MCC_EVAC_FLIGHTHIGHT 44

disableSerialization;
private _evacArray = [];
private _mccdialog = 0;
private _option = 0;
private _type = 0;
private _comboBox = controlNull;
private _vehicleDisplayName = "";
private _displayname = "";
private _index = 0;
private _countVehicles = 0;
_mccdialog = MCC_SANDBOX2_IDD;


if !mcc_isloading then
{
	if (mcc_missionmaker == (name player)) then
	{
		_option = _this select 0;
		_type 	= lbCurSel MCC_EVAC_TYPE;
		switch (_type) do		//Which evac do we want
		{
			case 0:			//Choppers
			{
				_evacArray = U_GEN_HELICOPTER;
			};
			case 1:			//Vehicles
			{
				_evacArray = U_GEN_CAR;
			};
			case 2:			//Tracked
			{
				_evacArray = U_GEN_TANK;
			};
			case 3:			//Ships
			{
				_evacArray = U_GEN_SHIP;
			};
		};

		MCCEvacHeliType = (_mccdialog displayCtrl MCC_EVAC_CLASS) lbData (lbCurSel MCC_EVAC_CLASS);
		MCCEvacSide = call MCC_fnc_evacSide;
		if (MCCEvacHeliType == "") exitWith {["No vehicle of this type for that faction"] call MCCMK_fnc_hint};
		//(MK) the Name box and Ground ctrl tick, for the evac about to be spawned (MCCMK_fnc_evacGround "init")
		MCCMK_evacNext = [ctrlText (_mccdialog displayCtrl 94891), profileNamespace getVariable ["MCCMK_evacGroundNext", true], missionNamespace getVariable ["MCCMK_evacLightsNext", ""]];
		publicVariableServer "MCCMK_evacNext";
		(_mccdialog displayCtrl 94891) ctrlSetText "";	//(MK) cleared: the next spawn does not get this one's name
		MCCMK_evacSpawnH = [(MCC_evacFlyInHight_array param [(lbCurSel (_mccdialog displayCtrl MCC_EVAC_FLIGHTHIGHT)) max 0, ["", 25]]) select 1, profileNamespace getVariable ["MCCMK_evacHoverVal", 25]];

		//Spawn on LHD
		if (_option == 0) then
		{
			if (MCCLHDSpawned) then
			{
				["Evac Vehicle spawned on LHD"] call MCCMK_fnc_hint;
				_pos = getmarkerpos "pos4";
				[MCCEvacHeliType, _pos, false, 0, MCCEvacSide, missionNamespace getVariable ["MCCMK_evacFaction", ""], MCCMK_evacSpawnH] remoteExec ["MCC_fnc_evacSpawn", 2, false];
				[MCCEvacHeliType] call MCCMK_fnc_garageNextUsed;	//(MK) a "this spawn only" garage look is used up (the 3D editor's preview)
				mcc_safe = mcc_safe + FORMAT ["
											['%1',%2, false, 0, %3, '%4'] remoteExec ['MCC_fnc_evacSpawn', 2, false];
											"
											, MCCEvacHeliType
											, _pos
											, MCCEvacSide call BIS_fnc_sideID
											, missionNamespace getVariable ["MCCMK_evacFaction", ""]
											];
			}
			else
			{
				["LHD is not available, evac chopper can't be spawned"] call MCCMK_fnc_hint
			};
		};

		//Spawn on land
		if (_option == 1) then
		{
			//(MK) Spawn always arms a new click (it cancelled when a spawn was still marked as waiting - and another map
			// click feature could leave it marked); right-click cancels
			MCC_evacSpawnPending = true;
			["Click on the map to spawn the evac vehicle (right-click to cancel)" + toString [10] + "Hold Alt and click map to place in 3D editor"] call MCCMK_fnc_hint;
			//(MK) a click with Alt held is left to the MCC console (groupGen\mouseDown.sqf): the 3D editor places the evac
			onMapSingleClick " 	if (_alt) exitWith {true};
								hint ""Evac Vehicle spawned."";
								MCC_evacSpawnPending = false;
								[MCCEvacHeliType] call MCCMK_fnc_garageNextUsed;
								[MCCEvacHeliType, _pos, false, 0, MCCEvacSide, missionNamespace getVariable [""MCCMK_evacFaction"", """"], missionNamespace getVariable [""MCCMK_evacSpawnH"", []]] remoteExec [""MCC_fnc_evacSpawn"", 2, false];
								mcc_safe=mcc_safe + FORMAT ['
									[""%1"",%2, false, 0, %3, ""%4""] remoteExec [""MCC_fnc_evacSpawn"", 2, false];
									sleep 1;'
									, MCCEvacHeliType
									, _pos
									, MCCEvacSide call BIS_fnc_sideID
									, missionNamespace getVariable [""MCCMK_evacFaction"", """"]
									];
								onMapSingleClick """";
								";
		};

	}
	else
	{
		player globalchat "Access Denied"
	};
};

