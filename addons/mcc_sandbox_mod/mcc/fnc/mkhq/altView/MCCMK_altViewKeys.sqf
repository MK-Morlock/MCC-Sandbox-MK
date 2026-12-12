/*
	(MK) MCC SANDBOX MK - 3D VIEW: its keys (CBA: MCCMK > 3D View). Registered at game start - from XEH_preInit, in the main
	menu too - so they can be set from Options > Controls > Configure Addons before any mission. (MCCMK_altView.sqf
	registers them itself if this did not run.) Each one does nothing unless the 3D View is open.
*/
if (!hasInterface) exitWith {};
if (isClass (configFile >> "CfgPatches" >> "cba_keybinding") && {!isNil "CBA_fnc_addKeybind"}) then {
	private _cat = ["MCCMK", "3D View"];
	{
		_x params ["_id", "_nm", "_tip", "_key", "_mods", "_act"];
		[_cat, _id, [_nm, _tip],
			compile format ["if !(missionNamespace getVariable ['MCCMK_av_on', false]) exitWith {false}; MCCMK_av_hold pushBackUnique '%1'; true", _act],
			compile format ["MCCMK_av_hold = (missionNamespace getVariable ['MCCMK_av_hold', []]) - ['%1']; missionNamespace getVariable ['MCCMK_av_on', false]", _act],
			[_key, _mods], false] call CBA_fnc_addKeybind;
	} forEach [
		["MCCMK_av_fwd", "Camera forward", "First person: move the camera forward (hold)", 200, [false, false, false], "fwd"],
		["MCCMK_av_back", "Camera back", "First person: move the camera back (hold)", 208, [false, false, false], "back"],
		["MCCMK_av_left", "Camera left", "First person: move the camera left (hold)", 203, [false, false, false], "left"],
		["MCCMK_av_right", "Camera right", "First person: move the camera right (hold)", 205, [false, false, false], "right"],
		["MCCMK_av_up", "Camera up", "First person: move the camera up (hold)", 200, [false, true, false], "up"],
		["MCCMK_av_down", "Camera down", "First person: move the camera down (hold)", 208, [false, true, false], "down"],
		["MCCMK_av_fine", "Fine movement (hold)", "Held with the camera movement keys: slow, fine movement (0.5 m a second) in every direction", 54, [false, false, false], "fine"]
	];
	[_cat, "MCCMK_av_next", ["Next crew / group member", "Switch to the next one: pilot > co-pilot > gunner (driver > commander > gunner), then the rest of the group, round to the start"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [1] call MCCMK_fnc_avCycle; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [205, [true, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_prev", ["Previous crew / group member", "Switch back to the previous one"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [-1] call MCCMK_fnc_avCycle; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [203, [true, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_reset", ["Camera reset", "Put the camera back to its default position - first person: on the crewman's eye, looking forward; third person: behind"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; call MCCMK_fnc_avReset; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [57, [false, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_sensUp", ["Mouse speed up", "The camera's mouse speed 10% up"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [true] call MCCMK_fnc_avSensStep; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [201, [false, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_sensDown", ["Mouse speed down", "The camera's mouse speed 10% down"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [false] call MCCMK_fnc_avSensStep; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [209, [false, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_toggle", ["First / third person", "Switch first / third person (the game's own switch-view key works too)"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; MCCMK_av_togT = -1; call MCCMK_fnc_avToggle; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [0, [false, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_bombKey", ["Bomb view on / off", "Switch bomb view on or off (left-click works too)"], { if (!(missionNamespace getVariable ["MCCMK_av_on", false]) || {!(missionNamespace getVariable ["MCCMK_BombViewEnabled", true])}) exitWith {false}; MCCMK_av_bomb = !MCCMK_av_bomb; if (!MCCMK_av_bomb) then { [true] call MCCMK_fnc_avFolEnd; }; call MCCMK_fnc_avText; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [0, [false, false, false]], false] call CBA_fnc_addKeybind;
	// (the two keybinds - their own names, as CBA keeps the keys a keybind was first given in the player's profile)
	[_cat, "MCCMK_av_aiViewV", ["AI view / default view", "First or third person: switch between the default view and the AI view (the game's own camera on the man) - it stays on when first / third person is switched"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; call MCCMK_fnc_avAiToggle; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [47, [false, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_camCycleC", ["View cycle", "The camera views - in a vehicle: Default > Fixed Horizon > Heading Only > No Nose > World Locked > Fly By > Default; on foot: Default > World Locked > Fly By > Default"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [1] call MCCMK_fnc_avFixToggle; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [46, [false, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_camCycleBackC", ["View cycle back", "The camera views, backwards (Shift + C)"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [-1] call MCCMK_fnc_avFixToggle; true }, {missionNamespace getVariable ["MCCMK_av_on", false]}, [46, [true, false, false]], false] call CBA_fnc_addKeybind;
	[_cat, "MCCMK_av_exitKey", ["Exit 3D View", "Back to your own character (right-click works too)"], { if !(missionNamespace getVariable ["MCCMK_av_on", false]) exitWith {false}; [] spawn MCCMK_fnc_avClose; true }, {false}, [0, [false, false, false]], false] call CBA_fnc_addKeybind;
};
MCCMK_av_keysDone = true;
