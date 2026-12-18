#define MCC3D_IDD 8000
#define MCC_UNIT_TYPE 8001
#define MCC_UNIT_CLASS 8002
#define MCC_NAMEBOX 8003 
#define MCC_INITBOX 8004 
#define MCC_PRESETS 8005
#define MCC_SETTING_EMPTY 8006
#define MCC_ZONE_LOC 8007

private "_type";
private "_groupArray";
private "_tempText";
private "_presetText";
private "_pos";
disableSerialization;
params ["_3d"];

if (mcc_missionmaker == (name player)) then 
{
	if (_3d == 0) then //Case we are opening the 3D
	{
		MCC3DRuning = true;
		_pos = _this select 1;
		
		while {dialog} do {closeDialog 0; sleep 0.2};
		_nul=["",_pos] call MCC_3D_PLACER;	
		//(MK) Alt-click on the MCC console map in Spawn mode (groupGen\mouseDown.sqf): what the Spawn panel would spawn goes
		// on the ball, placed with the Spawn panel's settings until something is chosen in the X menu
		private _con = missionNamespace getVariable ["MCCMK_3DFromConsole", []];
		if (count _con > 0) then {
			_con params ["_cKind", "_cUnits", "_cSet"];
			switch (_cKind) do {
				case "zone": {
					MCCMK_3DFromConsole = [];
					MCC_3D_msg = "Garrison / Reinforcement need a zone - use a normal Spawn click in the MCCMK console";
					[] call MCC_3D_panel;
				};
				case "group": {
					mcc_spawntype = "GROUP3D";
					MCC_3D_groupCfg = _cUnits;
					private _cfg = if (_cUnits isEqualType "") then {call compile _cUnits} else {_cUnits};
					private _data = [];
					for "_i" from 0 to ((count _cfg) - 1) do {
						private _u = _cfg select _i;
						if (isClass _u) then {_data pushBack [getText (_u >> "vehicle"), getArray (_u >> "position"), 0]};
					};
					[_data, missionNamespace getVariable ["mcc_spawndisplayname", "Group"]] call MCC_3D_makePreviewParts;
				};
				case "list": {
					mcc_spawntype = "GROUP3D";
					MCC_3D_groupCfg = _cUnits;
					private _data = [];
					{_data pushBack [_x, (_cSet getOrDefault ["spots", []]) param [_forEachIndex, [0, 0, 0]], 0]} forEach _cUnits;
					[_data, format ["%1 units", count _cUnits]] call MCC_3D_makePreviewParts;
				};
				case "evac": {
					mcc_spawntype = "VEHICLE";
					mcc_spawnname = _cUnits;
					[_cUnits, "VEHICLE"] call MCC_3D_makePreview;
				};
				default {[mcc_spawnname, mcc_spawntype] call MCC_3D_makePreview};
			};
		};
		
		while {MCC3DRuning && (alive player) && !isNil "MCC_3D_CAM"} do
		{
			MCC3DgotValue = false; 
			while {!MCC3DgotValue && MCC3DRuning && (alive player) && !isNil "MCC_3D_CAM"} do {sleep 0.1};
			if (MCC3DRuning) then 
			{
				if (MCC_capture_state) then
				{
					 MCC_capture_var = MCC_capture_var + FORMAT ["
										[%1, %2, '%3', '%4', '%5', %6, '%7', '%8', %9, %10] remoteExec ['MCC_fnc_simpleSpawn', 2, false];		
										"
										,MCC3DValue select 0
										,MCC3DValue select 1
										,mcc_spawnname
										,mcc_spawntype
										,mcc_spawnfaction
										,mcc_spawnwithcrew
										,MCC_unitInit
										,MCC_unitName
										,mcc_hc
										,MCC3DValue param [2, false]
										];
				}	
				else
				{
					_pos = MCC3DValue select 0; 
					
					
					//(MK) the menu's ticks: Cache (GAIA caches the group), Spawn on my side (the player's side - a soldier or group as
					// his faction's soldiers for the same jobs, a crewed vehicle with his faction's crew); after an Alt-click on the
					// MCC console map the Spawn panel's settings instead (MCCMK_3DFromConsole)
					private _con = missionNamespace getVariable ["MCCMK_3DFromConsole", []];
					private _cs = _con param [2, createHashMap];
					private _isCon = count _con > 0;
					private _mkCache = if (_isCon) then {_cs getOrDefault ["cache", false]} else {profileNamespace getVariable ["MCCMK_3DCache", false]};
					private _mkMine = if (_isCon) then {_cs getOrDefault ["mySide", false]} else {profileNamespace getVariable ["MCCMK_3DMySide", false]};
					private _mkBeh = if (_isCon) then {_cs getOrDefault ["beh", "bis"]} else {missionNamespace getVariable ["MCC_3D_beh", "hold"]};
					private _mkCmd = if (_isCon) then {_cs getOrDefault ["cmd", true]} else {missionNamespace getVariable ["MCC_3D_cmd", false]};
					private _mkStart = if (_isCon) then {_cs getOrDefault ["start", 1]} else {missionNamespace getVariable ["MCC_3D_start", [0, 1] select (missionNamespace getVariable ["MCC_3D_landed", true])]};
					private _mkLights = if (_isCon) then {_cs getOrDefault ["lights", ""]} else {missionNamespace getVariable ["MCC_3D_lights", ""]};
					private _mkCrew = if (_isCon) then {_cs getOrDefault ["crew", true]} else {mcc_spawnwithcrew};
					private _mkSpots = _cs getOrDefault ["spots", []];
					private _mkCls = mcc_spawnname;
					private _mkFac = "";
					if (_mkMine && {mcc_spawntype == "MAN"}) then {_mkCls = ((([[mcc_spawnname]] call MCCMK_fnc_spawnMySide) select 0) param [0, mcc_spawnname])};
					if (_mkMine && {mcc_spawntype == "VEHICLE"} && {_mkCrew isEqualTo true}) then {_mkFac = faction player};
					if (_isCon && {(_con select 0) == "evac"}) then {
						//(MK) the Evac panel's vehicle (Alt-click): a full evac, facing as placed, written into the mission save as MCC's own
						private _ep = MCC3DValue select 0;
						private _ed = round (MCC3DValue select 1);
						[_con select 1, _ep, false, _ed, _cs getOrDefault ["side", sideUnknown], _cs getOrDefault ["faction", ""], _cs getOrDefault ["h", []]] remoteExec ["MCC_fnc_evacSpawn", 2, false];
						[_con select 1] call MCCMK_fnc_garageNextUsed;	//(MK) a "this spawn only" garage look is used up
						if (!isNil "mcc_safe") then {
							mcc_safe = mcc_safe + format ["['%1', %2, false, %3, %4, '%5'] remoteExec ['MCC_fnc_evacSpawn', 2, false]; sleep 1;", _con select 1, _ep, _ed, (_cs getOrDefault ["side", sideUnknown]) call BIS_fnc_sideID, _cs getOrDefault ["faction", ""]];
						};
					} else {
					//(MK) "this spawn only" garage looks for what is placed are used up (as on the server)
					[if (mcc_spawntype == "GROUP3D") then {MCC_3D_groupCfg} else {_mkCls}] call MCCMK_fnc_garageNextUsed;
					if (mcc_spawntype == "GROUP3D") then {
						if (_mkMine) then {
							([MCC_3D_groupCfg] call MCCMK_fnc_spawnMySide) params ["_u2", "_s2", "_f2", ["_p2", [], [[]]], ["_r2", [], [[]]]];
							if (_p2 isEqualTo []) then {_p2 = _mkSpots};
							[MCC3DValue select 0, _u2, mcc_hc, _s2, MCC3DValue select 1, (MCC3DValue select 0) param [2, 0], _mkBeh, _mkCmd, _mkCache, _f2, [_p2, _r2]] remoteExec ["MCC_fnc_groupPlace3D", 2, false];
						} else {
						if (MCC_3D_groupCfg isEqualType []) then {
							//(MK) a list of soldiers (the Spawn panel's own group): each at its spot in the row it was shown in
							[MCC3DValue select 0, MCC_3D_groupCfg, mcc_hc, mcc_sidename, MCC3DValue select 1, (MCC3DValue select 0) param [2, 0], _mkBeh, _mkCmd, _mkCache, "", [_mkSpots, []]] remoteExec ["MCC_fnc_groupPlace3D", 2, false];
						} else {
						[MCC3DValue select 0, MCC_3D_groupCfg, mcc_hc, mcc_sidename, MCC3DValue select 1, (MCC3DValue select 0) param [2, 0], _mkBeh, _mkCmd, _mkCache] remoteExec ["MCC_fnc_groupPlace3D", 2, false];
						};
						};
					} else {
					[MCC3DValue select 0, MCC3DValue select 1, _mkCls, mcc_spawntype, mcc_spawnfaction, _mkCrew,(if (isNil "MCC_3D_cargoInit") then {MCC_unitInit} else {[MCC_unitInit] call MCC_3D_cargoInit}),MCC_unitName,mcc_hc, MCC3DValue param [2, false], _mkBeh, _mkCmd, _mkStart, _mkLights, _mkCache, _mkFac, missionNamespace getVariable ["MCC_3D_freeze", true]] remoteExec ["MCC_fnc_simpleSpawn", if (mcc_hc == 0) then {2} else {[2] + ([missionNamespace getVariable ["MCC_ownerHC", objNull]] select {!isNull _x})}, false];
					};
					};		
				};
			};
			sleep 0.1;
		};
		
		mcc_isnewzone = false;	//reset stuff
		mcc_grouptype = "";
		mcc_spawntype = "";
		mcc_classtype = "";
		mcc_spawnname = "";
		mcc_spawnfaction = "";
		mcc_resetmissionmaker = false;
		MCC_unitInit = "";
		MCC_unitName = "";
	};
		
	if (_3d == 1) then //Case we are changing the object
	{
		if (!MCC3DInitDone) exitWith {};
		MCCMK_3DFromConsole = [];	//(MK) chosen in the X menu: its own settings from now on
		//(MK) the chosen Class row: its value is its place in the Type row's list (group_change3d.sqf: MCC_3D_curEntries);
		// each entry carries how MCC places it (its kind); the class (or group) chosen is kept in the profile
		private _cc = (findDisplay MCC3D_IDD) displayCtrl MCC_UNIT_CLASS;
		private _r = lbCurSel _cc;
		if (_r < 0 || {isNil "MCC_3D_curEntries"}) exitWith {};
		private _entry = MCC_3D_curEntries param [_cc lbValue _r, []];
		if (_entry isEqualTo []) exitWith {};
		profileNamespace setVariable ["MCCMK_3DClass", _cc lbData _r];
		mcc_hc = (MCC_ZoneLocation select (lbCurSel MCC_ZONE_LOC)) select 1;
		if ((missionNamespace getVariable ["MCC_3D_curKind", ""]) == "GROUP3D") exitWith {
			mcc_spawntype = "GROUP3D";
			MCC_3D_groupCfg = _entry select 2;
			mcc_spawnname = _entry param [3, ""];
			mcc_spawndisplayname = format ["%1 (%2 Units)", _entry param [3, ""], _entry param [4, ""]];
			private _cfg = if (MCC_3D_groupCfg isEqualType "") then {call compile MCC_3D_groupCfg} else {MCC_3D_groupCfg};
			private _data = [];
			for "_i" from 0 to ((count _cfg) - 1) do {
				private _u = _cfg select _i;
				if (isClass _u) then {_data pushBack [getText (_u >> "vehicle"), getArray (_u >> "position"), 0]};
			};
			if (!isNil "MCC_3D_makePreviewParts") then {[_data, mcc_spawndisplayname] call MCC_3D_makePreviewParts};
			["3d"] spawn MCCMK_fnc_spawnStartRefresh;
		};
		mcc_spawntype = _entry param [4, "AMMO"];
		mcc_classtype = _entry select 0;
		mcc_spawnname = _entry select 1;
		mcc_spawnfaction = _entry select 2;
		mcc_spawndisplayname = _entry select 3;
		MCC_unitInit = ctrlText MCC_INITBOX;
		MCC_unitName = ctrlText MCC_NAMEBOX;
		
		mcc_spawnwithcrew = (MCC_spawn_empty select (lbCurSel MCC_SETTING_EMPTY)) select 1;	//let's add the behavior/awerness
		MCC_empty_index = (lbCurSel MCC_SETTING_EMPTY);
		
		if (!isNil "MCC_3D_makePreview") then {[mcc_spawnname, mcc_spawntype] call MCC_3D_makePreview};
		["3d"] spawn MCCMK_fnc_spawnStartRefresh;	//(MK) On water only for a class that floats
	};
		
	if (_3d == 2) then //Case we adding presets
	{	
		//(MK) the presets of what is chosen (as group_change3d.sqf filled them): soldiers, vehicles or objects
		_presets = switch (missionNamespace getVariable ["mcc_spawntype", ""]) do {case "MAN": {mccPresetsUnits}; case "VEHICLE": {mccPresetsVehicle}; case "GROUP3D"; case "DOC": {[]}; default {mccPresetsObjects}};
		if ((lbCurSel MCC_PRESETS) < 0 || {(lbCurSel MCC_PRESETS) >= count _presets}) exitWith {};
		profileNamespace setVariable ["MCCMK_3DPreset", lbText [MCC_PRESETS, lbCurSel MCC_PRESETS]];
		
		_tempText = ctrlText MCC_INITBOX;
		_presetText = (_presets select(lbCurSel MCC_PRESETS)) select 1; 
		ctrlSetText [MCC_INITBOX,format ["%1 %2",_tempText,_presetText]];
		_null = [1] execVM format["%1mcc\pop_menu\spawn_group3d.sqf",MCC_path];
	};
} 
else 
{
	player globalchat "Access Denied";
};	
	
	


 
		