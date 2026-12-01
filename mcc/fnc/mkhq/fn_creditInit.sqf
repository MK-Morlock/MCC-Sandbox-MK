if !(call MCCMK_fnc_mccActive) exitWith {_this spawn {waitUntil {sleep 2; call MCCMK_fnc_mccActive}; _this call MCCMK_fnc_creditInit}};
if (isServer) then {
	MCCMK_creditRestored = [];
	if (isNil "MCCMK_creditKey") then {MCCMK_creditKey = ""};	//(MK) not kept until a campaign or the mission's saving sets it
	addMissionEventHandler ["HandleDisconnect", {
		params ["_u", "_id", "_uid", "_name"];
		if (_uid != "" && {_uid in MCCMK_creditRestored}) then {[_uid, _name, _u getVariable ["MCC_valorPoints", 50]] call MCCMK_fnc_creditStore};
		MCCMK_creditRestored = MCCMK_creditRestored - [_uid];
		false
	}];
	// Every 30 s: credits that CHANGED are stored; the profile is written to disk at most every 5 minutes, and only
	// when something changed (writing the whole profile every 30 s made the game hitch), and when the mission ends.
	MCCMK_creditLast = createHashMap;
	MCCMK_creditDirty = false;
	MCCMK_creditSaveAt = 1800;
	MCCMK_creditSavedAt = 0;
	MCCMK_creditSync = {
		private _defer = missionNamespace getVariable ["MCC_dbDeferSave", false];
		MCC_dbDeferSave = true;
		{
			private _uid = getPlayerUID _x;
			private _v = _x getVariable ["MCC_valorPoints", 50];
			if (_uid in MCCMK_creditRestored && {(MCCMK_creditLast getOrDefault [_uid, -1e9]) != _v}) then {
				[_uid, name _x, _v] call MCCMK_fnc_creditStore;
				MCCMK_creditLast set [_uid, _v];
				MCCMK_creditDirty = true;
			};
		} forEach allPlayers;
		MCC_dbDeferSave = _defer;
	};
	MCCMK_creditFlush = {
		params [["_why", "", [""]]];
		if (MCCMK_creditDirty && {!(missionNamespace getVariable ["MCC_dbDeferSave", false])} && {!(missionNamespace getVariable ["MCC_iniDBenabled", false])}) then {private _t0 = diag_tickTime; saveProfileNamespace; if (missionNamespace getVariable ["MCC_debug", false]) then {["INFO", "credits", "profile written to disk for Valor (%2) - took %1 ms", [round ((diag_tickTime - _t0) * 1000), _why]] call MCC_fnc_log}};
		MCCMK_creditDirty = false;
		MCCMK_creditSaveAt = time + 1800;
		MCCMK_creditSavedAt = time;
		MCCMK_creditWaitLogged = false;
	};
	MCCMK_creditQuiet = {
		params [["_why", "", [""]]];
		if (time < (MCCMK_creditSavedAt + 1200)) exitWith {};
		call MCCMK_creditSync;
		if (MCCMK_creditDirty) then {[_why] call MCCMK_creditFlush};
	};
	addMissionEventHandler ["Ended", {call MCCMK_creditSync; ["mission end"] call MCCMK_creditFlush}];
	addMissionEventHandler ["MPEnded", {call MCCMK_creditSync; ["mission end"] call MCCMK_creditFlush}];
	if (hasInterface) then {
		addMissionEventHandler ["Map", {params ["_open"]; if (_open) then {["map opened"] call MCCMK_creditQuiet}}];
		[missionNamespace, "OnGameInterrupt", {["pause menu"] call MCCMK_creditQuiet}] call BIS_fnc_addScriptedEventHandler;
	};
	[] spawn {
		while {true} do {
			sleep 30;
			call MCCMK_creditSync;
			if (MCCMK_creditDirty && {time >= MCCMK_creditSaveAt}) then {
				private _busy = objNull;
				{
					private _p = _x;
					private _ps = side group _p;
					if (((units group _p) findIf {alive _x && {behaviour _x == "COMBAT"}}) >= 0 || {(allUnits findIf {alive _x && {(_x distance _p) < 500} && {[_ps, side group _x] call BIS_fnc_sideIsEnemy} && {behaviour _x == "COMBAT"}}) >= 0}) exitWith {_busy = _p};
				} forEach (allPlayers - (entities "HeadlessClient_F"));
				if (isNull _busy) then {
					["30 minutes, no combat near players"] call MCCMK_creditFlush;
				} else {
					if (time >= (MCCMK_creditSaveAt + 1800)) then {
						["60 minutes, saved during combat"] call MCCMK_creditFlush;
					} else {
						if !(missionNamespace getVariable ["MCCMK_creditWaitLogged", false]) then {
							MCCMK_creditWaitLogged = true;
							["INFO", "credits", "30-minute save waiting - combat near %1", [name _busy]] call MCC_fnc_log;
						};
					};
				};
			};
			if (hasInterface && {([2993, 5000, 5010] findIf {!isNull (findDisplay _x)}) >= 0}) then {["console open"] call MCCMK_creditQuiet};
		};
	};
};
if (hasInterface) then {
	[] spawn {
		waitUntil {sleep 0.5; !isNull player && {getPlayerUID player != ""}};
		sleep 2;
		[player] remoteExec ["MCCMK_fnc_creditRestore", 2];
		player addEventHandler ["Respawn", {
			params ["_new", "_old"];
			if (!isNull _old) then {_new setVariable ["MCC_valorPoints", _old getVariable ["MCC_valorPoints", 50], true]};
		}];
	};
};
