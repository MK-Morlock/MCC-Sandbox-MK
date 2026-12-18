params [["_mode", "", [""]], ["_args", []]];
if (!isServer) exitWith {[_mode, _args] remoteExec ["MCC_fnc_generatedMissions", 2]};

private _registry = missionNamespace getVariable "MCC_generatedMissions";
if (isNil "_registry") then {_registry = createHashMap; missionNamespace setVariable ["MCC_generatedMissions", _registry]};

private _isPlayerThing = {
	params ["_o"];
	if (_o isEqualType grpNull) exitWith {(units _o) findIf {isPlayer _x} >= 0};
	isPlayer _o || {(crew _o) findIf {isPlayer _x} >= 0} || {(units group _o) findIf {isPlayer _x} >= 0 && {_o isKindOf "CAManBase"}}
};
//(MK) what is MARKED as a mission's (MCCMK_fnc_genTag): its groups (marked, or holding a marked unit, or crewing a marked
// vehicle), its objects and mines, and its markers. Only this is ever removed with the mission - never anything else that
// happened to be created while it was being generated (anchors, a player's spawn, Zeus, another system's units).
private _marked = {
	params ["_id"];
	private _is = {(_this getVariable ["MCCMK_genId", ""]) isEqualTo _id};
	private _objs = (allMissionObjects "") select {_x call _is};
	private _mines = allMines select {_x call _is};
	private _veh = _objs select {_x isKindOf "AllVehicles" && {!(_x isKindOf "CAManBase")}};
	private _grps = allGroups select {(_x call _is) || {((units _x) findIf {_x call _is}) >= 0} || {((units _x) findIf {(vehicle _x) in _veh}) >= 0}};
	private _mk = ((missionNamespace getVariable ["MCCMK_genMarkers", createHashMap]) getOrDefault [_id, []]) select {(markerShape _x) != ""};
	[_grps, _objs, _mines, _mk]
};
private _publish = {
	//(MK) also its centre, objective tasks, groups and starting soldiers, and when it was made - for the console's Missions tab
	MCC_generatedMissionsList = (values _registry select {_x getOrDefault ["done", false]}) apply {[_x get "id", _x get "name", _x get "timeText", _x getOrDefault ["center", []], _x getOrDefault ["taskIds", []], _x getOrDefault ["groups", []], _x getOrDefault ["men0", 0], _x getOrDefault ["created", 0]]};
	publicVariable "MCC_generatedMissionsList";
	//(MK) each mission's zones (as text), from the moment it is generated, for Delete Zones and the Mission Generator's
	// Delete Missions: [id, name, when made, zones, time of day made]
	MCCMK_genZones = (values _registry select {"zones" in _x && {!(_x getOrDefault ["deletePending", false])}}) apply {[_x get "id", _x getOrDefault ["name", ""], _x getOrDefault ["madeAt", 0], _x get "zones", _x getOrDefault ["timeText", ""]]};
	publicVariable "MCCMK_genZones";
};

switch (_mode) do {
	case "start": {
		_args params ["_id"];
		_registry set [_id, createHashMapFromArray [
			["id", _id],
			["snapMarkers", allMapMarkers],
			["snapMines", allMines],
			["snapZones", +(missionNamespace getVariable ["MCC_zones_numbers", []])],
			["snapHidden", +(missionNamespace getVariable ["MCC_MWHiddenTerrain", []])]
		]];
	};

	case "finish": {
		_args params ["_id", ["_name", ""], ["_tasks", []], ["_center", [], [[]]], ["_pSide", sideUnknown, [west]]];
		private _r = _registry getOrDefault [_id, createHashMap];
		if (count _r == 0) exitWith {};
		//(MK) the mission's own, as marked when created (MCCMK_fnc_genTag) - not "everything new in the world", which
		//would take in whatever else is created meanwhile (anchors and their ropes, a player's spawn)
		([_id] call _marked) params ["_mGroups", "_mObjs", "_mMines", "_mMarkers"];
		private _groups = _mGroups select {!([_x] call _isPlayerThing)};
		private _objects = _mObjs select {!([_x] call _isPlayerThing)};
		//(MK) Anchors' own objects are never the mission's. Everything created between "start" and "finish" counts as
		// the mission's, and Anchors had just anchored the boats at mission start - its hidden rope helpers
		// (B_Quadbike_01_F, the "invisible quad bikes under the ground" in this list), anchors and end pads. Found from
		// every ANC_ variable on every ship (the anchor, its end pad, the rope, the helper) and the helpers' own mark.
		private _ancObjs = [];
		{
			private _sh = _x;
			{
				private _av = _sh getVariable [_x, objNull];
				if (_av isEqualType objNull && {!isNull _av}) then {_ancObjs pushBack _av};
			} forEach ((allVariables _sh) select {(toLower (_x select [0, 4])) == "anc_"});
		} forEach (vehicles select {_x isKindOf "Ship"});
		_objects = _objects select {!(_x in _ancObjs) && {!(_x getVariable ["ANC_isHelper", false])}};
		_r set ["groups", _groups];
		_r set ["men0", call {private _n = 0; {_n = _n + ({alive _x} count units _x)} forEach _groups; _n}];
		_r set ["created", time];
		//(MK) estimate against result (the generator's group estimate learns from the last five), and a typical mission's
		// rival groups for the console's Forces bars
		private _es = _r getOrDefault ["eSide", sideUnknown];
		if !(_es isEqualTo sideUnknown) then {
			private _aR = {(side _x) isEqualTo _es} count _groups;
			private _aC = {(side _x) isEqualTo civilian} count _groups;
			private _h = missionNamespace getVariable ["MCCMK_genHistory", []];
			_h pushBack [_r getOrDefault ["estR", 0], _aR, _r getOrDefault ["estC", 0], _aC];
			if (count _h > 5) then {_h deleteAt 0};
			missionNamespace setVariable ["MCCMK_genHistory", _h];
			MCCMK_genTypical = (selectMax (_h apply {_x select 1})) max 40;
			publicVariable "MCCMK_genTypical";
		};
		_r set ["objects", _objects];
		_r set ["markers", _mMarkers];
		_r set ["mines", _mMines];
		if !("zones" in _r) then {_r set ["zones", ((missionNamespace getVariable ["MCC_zones_numbers", []]) - (_r get "snapZones")) apply {str _x}]};	//(MK) kept from "zones" if recorded then
		_r set ["tasks", _tasks];
		_r set ["hidden", (missionNamespace getVariable ["MCC_MWHiddenTerrain", []]) - (_r getOrDefault ["snapHidden", []])];
		_r deleteAt "snapHidden";
		{_r deleteAt _x} forEach ["snapMarkers", "snapMines", "snapZones"];
		_r set ["name", [_name, _id] select (_name == "")];
		_r set ["timeText", [daytime, "HH:MM"] call BIS_fnc_timeToString];
		_r set ["done", true];
		private _tids = [];
		{
			private _tn = _x getVariable ["taskName", ""];
			if (_tn isEqualType []) then {_tids pushBackUnique (_tn select 0)};
		} forEach (_objects select {typeOf _x == "MCC_ModuleObjective_FCurator"});
		if (_tids isEqualTo []) then {_tids = +_tasks};
		_r set ["taskIds", _tids];
		private _zs = _r get "zones";
		private _live = _objects select {!isNull _x};
		_r set ["center", if (count _zs > 0) then {getMarkerPos (_zs select 0)} else {
			if (_live isEqualTo []) then {[]} else {private _s = [0, 0, 0]; {_s = _s vectorAdd (getPosATL _x)} forEach _live; _s vectorMultiply (1 / (count _live))}
		}];
		{_x setVariable ["MCC_MWid", _id]; if (({alive _x} count (crew _x)) > 0) then {_x setVariable ["MCC_hadCrew", true]}} forEach (_live select {_x isKindOf "AllVehicles"});
		{{_x setVariable ["MCC_MWid", _id]; if (vehicle _x != _x) then {(vehicle _x) setVariable ["MCC_MWid", _id]; (vehicle _x) setVariable ["MCC_hadCrew", true]}} forEach units _x} forEach _groups;
		if (isNil "MCC_autoCleanupRunning") then {MCC_autoCleanupRunning = true; [] spawn MCC_fnc_MWAutoCleanup};
		call _publish;
		//(MK) deleted before it was recorded (Delete Zones): deleted now
		if (_r getOrDefault ["deletePending", false]) then {["delete", [_id]] call MCC_fnc_generatedMissions};
	};

	//(MK) as soon as the mission is generated: its name and zones (the rest is recorded 45 s later, "finish"), so Delete
	// Zones shows them at once and a zone drawn meanwhile isn't counted as the mission's
	case "zones": {
		_args params ["_id", ["_name", ""]];
		private _r = _registry getOrDefault [_id, createHashMap];
		if (count _r == 0) exitWith {};
		_r set ["zones", ((missionNamespace getVariable ["MCC_zones_numbers", []]) - (_r getOrDefault ["snapZones", []])) apply {str _x}];
		_r set ["name", [_name, _id] select (_name == "")];
		_r set ["madeAt", time];
		_r set ["timeText", [daytime, "HH:MM"] call BIS_fnc_timeToString];
		call _publish;
	};

	//(MK) Delete Zones' "Count the missions as accomplished": the mission's open objectives marked succeeded, so it ends
	// as accomplished (its message and rewards), then it is deleted (after 15 s at most)
	case "win": {
		_args params ["_id"];
		[_id] spawn {
			params ["_id"];
			{
				if ((_x getVariable ["RscAttributeTaskState", ""]) in ["created", "assigned"]) then {
					_x setVariable ["RscAttributeTaskState", "Succeeded", true];
					_x setVariable ["updated", true, true];
				};
			} forEach ((missionNamespace getVariable ["MCCMK_objModules", []]) select {!isNull _x && {(_x getVariable ["MCC_MWMissionId", ""]) == _id} && {_x getVariable ["MCC_customTask", false]}});
			private _t = time + 15;
			waitUntil {sleep 1; !(_id in (missionNamespace getVariable ["MCC_MWRunningMissions", []])) || {time > _t}};
			sleep 2;
			["delete", [_id]] call MCC_fnc_generatedMissions;
		};
	};

	//(MK) a zone deleted (Delete Zone / Delete Zones): no longer any mission's
	case "zoneGone": {
		_args params [["_zs", [], [[]]]];
		{
			//(MK) its reinforcements sent to a zone deleted now (only some of its zones deleted) marked as the mission's, so
			// they still go with it - they're found by their zone otherwise
			private _id = _x;
			private _gone = (_y getOrDefault ["zones", []]) arrayIntersect _zs;
			if (_gone isNotEqualTo []) then {
				{_x setVariable ["MCCMK_genId", _id]} forEach ((allGroups + vehicles) select {(_x getVariable ["MCC_MWReinforceZone", ""]) in _gone});
			};
			_y set ["zones", (_y getOrDefault ["zones", []]) - _zs];
		} forEach _registry;
		call _publish;
	};

	case "addObjects": {
		_args params [["_anchor", objNull, [objNull]], ["_objects", [], [[]]]];
		private _found = false;
		{
			private _r = _y;
			if ((_r getOrDefault ["done", false]) && {_anchor in (_r getOrDefault ["objects", []])}) exitWith {
				_r set ["objects", (_r get "objects") + _objects];
				_found = true;
			};
		} forEach _registry;
		if (!_found) then {["WARN", "MCC_fnc_generatedMissions", "addObjects: no recorded mission has %1 - %2 objects not added", [_anchor, count _objects]] call MCC_fnc_log};
	};

	case "delete": {
		_args params ["_id"];
		private _ids = if (_id == "ALL") then {keys _registry} else {[_id]};
		{
			private _r = _registry getOrDefault [_x, createHashMap];
			//(MK) not recorded yet (the 45 s after it was generated): no win or rewards from now; what is already marked as its
			// own deleted now, and the rest once it is recorded
			if (count _r > 0 && {!(_r getOrDefault ["done", false])}) then {
				missionNamespace setVariable [format ["MCC_missionDeleted_%1", _x], true, true];
				_r set ["deletePending", true];
				([_x] call _marked) params ["_pGroups", "_pObjs", "_pMines", "_pMarkers"];
				{
					{
						private _v = vehicle _x;
						if (_v != _x && {((crew _v) findIf {isPlayer _x}) < 0} && {!(_v getVariable ["MCC_seized", false])}) then {deleteVehicle _v};
						if (!isPlayer _x) then {deleteVehicle _x};
					} forEach units _x;
					deleteGroup _x;
				} forEach (_pGroups select {!isNull _x && {!([_x] call _isPlayerThing)}});
				{if (!isNull _x && {!([_x] call _isPlayerThing)} && {!(_x getVariable ["MCC_seized", false])}) then {deleteVehicle _x}} forEach (_pObjs + _pMines);
				{deleteMarker _x} forEach _pMarkers;
				// and its zones now too (known from the end of generation - "zones"); none then, they go once it is recorded
				private _pz = _r getOrDefault ["zones", []];
				if (_pz isNotEqualTo []) then {
					{
						private _zn = parseNumber _x;
						if (_zn > 0 && {!isNil "mcc_zone_pos"} && {!isNil "mcc_zone_size"}) then {
							mcc_zone_pos set [_zn, [-5000,-5000,0]];
							mcc_zone_size set [_zn, [1,1]];
							deleteMarker _x;
							deleteMarker format ["LABEL_%1", _x];
							["call", [[_x], {params ["_m"]; deleteMarkerLocal _m; deleteMarkerLocal format ["LABEL_%1", _m]}], 0, false] call MCC_fnc_secRemote;
						};
					} forEach _pz;
					if (!isNil "mcc_zone_pos") then {publicVariable "mcc_zone_pos"; publicVariable "mcc_zone_size"};
					MCC_zones_numbers = ((missionNamespace getVariable ["MCC_zones_numbers", []]) select {!isNil "_x" && {_x isEqualType 0}}) - (_pz apply {parseNumber _x});
					publicVariable "MCC_zones_numbers";
					_r set ["zones", []];	// not deleted again later (a new zone may take the number)
				};
			};
			if (count _r > 0 && {_r getOrDefault ["done", false]}) then {
				missionNamespace setVariable [format ["MCC_missionDeleted_%1", _x], true, true];
				private _zones = _r getOrDefault ["zones", []];
				//(MK) and anything marked as this mission's since it was recorded (an ambush, a camp, reinforcements created later)
				([_x] call _marked) params ["_lGroups", "_lObjs", "_lMines", "_lMarkers"];
				_r set ["objects", ((_r getOrDefault ["objects", []]) + _lObjs) select {!isNull _x}];
				_r set ["mines", ((_r getOrDefault ["mines", []]) + _lMines) select {!isNull _x}];
				_r set ["markers", (_r getOrDefault ["markers", []]) + (_lMarkers - (_r getOrDefault ["markers", []]))];
				private _groups = (_r getOrDefault ["groups", []]) + _lGroups + (allGroups select {((_x getVariable ["MCC_MWReinforcement", false]) && {((_x getVariable ["GAIA_ZONE_INTEND", []]) param [0, ""]) in _zones}) || {((_x getVariable ["MCC_MWReinforceZone", ""]) in _zones)}});
				// (MK) the mission's QRF vehicles, marked when they spawned - empty ones too (not one a player is in or seized)
				{deleteVehicle _x} forEach (vehicles select {((_x getVariable ["MCC_MWReinforceZone", ""]) in _zones) && {((crew _x) findIf {isPlayer _x}) < 0} && {!(_x getVariable ["MCC_seized", false])}});
				_groups = (_groups arrayIntersect _groups) select {!isNull _x && {!([_x] call _isPlayerThing)}};
				private _n = 0;
				{
					private _grp = _x;
					{
						private _v = vehicle _x;
						if (_v != _x && {(crew _v) findIf {isPlayer _x} < 0} && {!(_v getVariable ["MCC_seized", false])}) then {deleteVehicle _v};
						deleteVehicle _x;
						_n = _n + 1;
					} forEach units _grp;
					deleteGroup _grp;
				} forEach _groups;
				{if (!isNull _x && {!([_x] call _isPlayerThing)} && {!(_x getVariable ["MCC_seized", false])}) then {deleteVehicle _x}} forEach ((_r getOrDefault ["objects", []]) + (_r getOrDefault ["mines", []]));
				{deleteMarker _x} forEach (_r getOrDefault ["markers", []]);
				private _hid = _r getOrDefault ["hidden", []];
				if (count _hid > 0) then {
					private _others = [];
					{
						if !(_x in _ids) then {_others append ((_registry getOrDefault [_x, createHashMap]) getOrDefault ["hidden", []])};
					} forEach (keys _registry);
					private _builtOver = {
						params ["_h"];
						private _br = (((boundingBoxReal _h) select 2) * 0.5) max 2;
						((nearestObjects [getPos _h, [], _br]) findIf {(getObjectType _x) == 8 && {_x != _h} && {!isObjectHidden _x} && {!(_x isKindOf "AllVehicles")} && {!(_x isKindOf "Logic")} && {!(_x isKindOf "EmptyDetector")} && {!(_x isKindOf "WeaponHolder")} && {!(_x isKindOf "WeaponHolderSimulated")}}) >= 0
					};
					private _keptHidden = 0;
					{
						if (!isNull _x && {!(_x in _others)}) then {
							if ([_x] call _builtOver) then {_keptHidden = _keptHidden + 1} else {_x hideObjectGlobal false; _x allowDamage true};
						};
					} forEach _hid;
					MCC_MWHiddenTerrain = (missionNamespace getVariable ["MCC_MWHiddenTerrain", []]) - _hid;
				};

				{
					private _zn = parseNumber _x;
					if (_zn > 0 && {!isNil "mcc_zone_pos"} && {!isNil "mcc_zone_size"}) then {
						mcc_zone_pos set [_zn, [-5000,-5000,0]];
						mcc_zone_size set [_zn, [1,1]];
						deleteMarker _x;
						deleteMarker format ["LABEL_%1", _x];
						["call", [[_x], {params ["_m"]; deleteMarkerLocal _m; deleteMarkerLocal format ["LABEL_%1", _m]}], 0, false] call MCC_fnc_secRemote;
					};
				} forEach _zones;
				if (!isNil "mcc_zone_pos") then {publicVariable "mcc_zone_pos"; publicVariable "mcc_zone_size"};
				MCC_zones_numbers = ((missionNamespace getVariable ["MCC_zones_numbers", []]) select {!isNil "_x" && {_x isEqualType 0}}) - (_zones apply {parseNumber _x});	//(MK) and any gaps
				publicVariable "MCC_zones_numbers";
				{if (_x call BIS_fnc_taskExists) then {_x call BIS_fnc_deleteTask}} forEach (_r getOrDefault ["tasks", []]);
				_registry deleteAt _x;
				private _gm = missionNamespace getVariable ["MCCMK_genMarkers", createHashMap];
				if (_gm isEqualType createHashMap) then {_gm deleteAt _x};
			};
		} forEach _ids;
		call _publish;
	};
};
