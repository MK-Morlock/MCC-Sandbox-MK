[
    "MCCMK_outsideMCC",
    "CHECKBOX",
    ["MCC MK extras outside MCC missions", "Off: MCC MK's extra features and MCC's gameplay changes only\nstart once MCC is in use (an MCC module, a console login\nor a side commander). On: they run in every mission."],
    "MCCMK General",
    false,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_squadRearmMode",
    "LIST",
    ["Squad rearm and unstick", """Rearm"" on ammo boxes, Rearm - Default Loadout, Rearm -\nLast VA Loadout and Unstick AI in the 6 menu.\nAll missions: in every mission. Only in MCC missions: once\nMCC is in use (an MCC module, a console login or a side\ncommander). Off: never."],
    "MCCMK General",
    [[0, 1, 2], ["All missions", "Only in MCC missions", "Off"], 1],
    true,
    {if (time > 0 && {!isNil "MCCMK_fnc_squadRearmInit"}) then {[] spawn MCCMK_fnc_squadRearmInit}}
] call CBA_Settings_fnc_init;

[
    "MCCMK_unitSwitchMode",
    "LIST",
    ["Switch to squad member", "The key (and 6 menu action) to take control of a selected\nAI squad member, and to switch back.\nAll missions: in every mission. Only in MCC missions: once\nMCC is in use (an MCC module, a console login or a side\ncommander). Off: never."],
    "MCCMK General",
    [[0, 1, 2], ["All missions", "Only in MCC missions", "Off"], 1],
    true,
    {if (time > 0 && {!isNil "MCCMK_fnc_unitSwitchInit"}) then {[] spawn MCCMK_fnc_unitSwitchInit}}
] call CBA_Settings_fnc_init;

[
    "MCCMK_rappelMode",
    "LIST",
    ["Rappelling", "Rappel Self and Rappel AI Units: choose who goes\ndown.\nAll missions: in every mission. Only in MCC missions: once\nMCC is in use (an MCC module, a console login or a side\ncommander). Off: never."],
    "MCCMK General",
    [[0, 1, 2], ["All missions", "Only in MCC missions", "Off"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_pickupRopeMode",
    "LIST",
    ["Pickup ropes", "Request pickup rope and Pickup rope: choose who goes up.\nAll missions: in every mission. Only in MCC missions: once\nMCC is in use (an MCC module, a console login or a side\ncommander). Off: never."],
    "MCCMK General",
    [[0, 1, 2], ["All missions", "Only in MCC missions", "Off"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_rappelRopes",
    "LIST",
    ["Rappelling: number of ropes", "How many ropes a helicopter has for rappelling.\nIn this order: 1 the middle right, 2 both middle,\n3 and the back right, 4 both back, 5 and the front\nright, 6 both front. A helicopter with no room for one\nof them has fewer. Applies to the next man who rappels."],
    "MCCMK General",
    [[1, 2, 3, 4, 5, 6], ["1", "2", "3", "4", "5", "6"], 3],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_pickupRopes",
    "LIST",
    ["Rope pickup: number of ropes", "How many ropes a helicopter lets down for a rope\npickup. In this order: 1 the middle right, 2 both\nmiddle, 3 and the back right, 4 both back, 5 and the\nfront right, 6 both front. A helicopter with no room\nfor one of them has fewer. Applies to the next pickup."],
    "MCCMK General",
    [[1, 2, 3, 4, 5, 6], ["1", "2", "3", "4", "5", "6"], 3],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_hideBodyMode",
    "LIST",
    ["Hide body", """Hide body"" on dead bodies.\nAll missions: in every mission. Only in MCC missions: once\nMCC is in use (an MCC module, a console login or a side\ncommander). Off: never."],
    "MCCMK General",
    [[0, 1, 2], ["All missions", "Only in MCC missions", "Off"], 1],
    true,
    {if (time > 0 && {!isNil "MCCMK_fnc_hideBodyInit"}) then {[] spawn MCCMK_fnc_hideBodyInit}}
] call CBA_Settings_fnc_init;

[
    "MCCMK_swimMode",
    "LIST",
    ["Faster swimming", "Faster swimming and diving (after ""Swim Faster"" by\nAlkanet, used with permission) - speeds under Swimming.\nOff: vanilla speeds.\nAll missions: in every mission. Only in MCC missions: once\nMCC is in use (an MCC module, a console login or a side\ncommander). Off: never."],
    "MCCMK General",
    [[0, 1, 2], ["All missions", "Only in MCC missions", "Off"], 1],
    true,
    {if (time > 0 && {!isNil "MCCMK_fnc_swimFaster"}) then {[] spawn MCCMK_fnc_swimFaster}}
] call CBA_Settings_fnc_init;

private _haloVals = ["", "MCC_ORIGINAL"];
private _haloNames = ["Automatic (faction's own C-130, then CUP C-130, then others)", "MCC original (Blackfish for West, Xi'an for East,\nMohawk otherwise)"];
private _haloList = [];
{
	private _c = configName _x;
	private _uc = toUpper _c;
	private _seats = if (!isNil "MCC_fnc_crewCount") then {[_c, "allCargo"] call MCC_fnc_crewCount} else {getNumber (_x >> "transportSoldier")};
	if (_seats >= 8) then {
		private _fac = getText (configFile >> "CfgFactionClasses" >> getText (_x >> "faction") >> "displayName");
		_haloList pushBack [if ((_uc find "C130") >= 0) then {0} else {[1, 2] select ((_uc find "VTOL") >= 0)}, getText (_x >> "displayName"), _c, _fac, _seats];
	};
} forEach ("getNumber (_x >> 'scope') == 2 && {(configName _x) isKindOf 'Plane'}" configClasses (configFile >> "CfgVehicles"));
_haloList sort true;
{
	_x params ["", "_name", "_c", "_fac", "_seats"];
	_haloVals pushBack _c;
	_haloNames pushBack format ["%1 - %2 (%3 seats)", _name, [_fac, "no faction"] select (_fac == ""), _seats];
} forEach _haloList;
//(MK) the last step of every faction vehicle choice: the faction's own, then a sibling faction's (same mod, same side),
// then - with this on - the side's vanilla vehicle; off: nothing spawns that the faction (or its siblings) doesn't have
[
    "MCCMK_vanillaFallback",
    "CHECKBOX",
    ["Vanilla vehicle fallback", "When a faction (and its sibling factions from the same\nmod) has no suitable vehicle - an armed helicopter for\nCAS, an armed boat, tanks, a transport helicopter - use\nthe side's vanilla one, so every mechanic still works.\nOff: only the faction's own kit; what it doesn't have\ndoesn't spawn. Soldiers and crews are never vanilla.\n(Mission air defence has its own fallback setting.)"],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

//(MK) where MCC MK's own actions go with ACE loaded (MCCMK_fnc_aceMenus) - replaces "Ship actions in"
[
    "MCCMK_aceActions",
    "LIST",
    ["MCC actions with ACE", "With ACE: where MCC MK's own actions (Hide body,\nCheck supplies, salvage, the ship and pod actions, Taru\npods, Anchors...) go - directly in the ACE menu, on the\nscroll menu, or both. Without ACE they're always scroll\nactions. The original MCC's interactions aren't affected.\nNeeds a mission restart."],
    "MCCMK General",
    [[2, 0, 1], ["ACE menu only", "ACE menu and scroll menu", "Scroll menu only"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCC_haloAircraft",
    "LIST",
    ["HALO aircraft","The aircraft for HALO drops.\nAutomatic: the faction's own C-130, else CUP's or any\nother C-130, then any transport plane that seats the\nwhole stick.\nMCC original: Blackfish, Xi'an or Mohawk.\nOr pick an installed plane with 8+ seats."],
    "MCCMK General",
    [_haloVals, _haloNames, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacLandDist",
    "SLIDER",
    ["Infil / Exfil landing distance", "Infil and Exfil: how far from the point (m) the helicopter\nmay touch down. Further away, it is sent back to the point -\nup to 3 times, then it hovers there: 'No landing zone here'."],
    "MCCMK General",
    [20, 150, 50, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacLandTime",
    "SLIDER",
    ["Infil / Exfil landing time", "Infil and Exfil: how long (s) the helicopter has to land at\nthe point. Not down in time counts as a failed try, and it is\nsent back to the point - up to 3 times."],
    "MCCMK General",
    [30, 300, 120, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacReturnTime",
    "SLIDER",
    ["Infil / Exfil return time", "Infil and Exfil: after a failed try, how long (s) the\nhelicopter has to get back over the point before it is told\nto land again."],
    "MCCMK General",
    [30, 300, 90, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_vehLightsDelay",
    "SLIDER",
    ["Lights off after stopping (minutes)", "Vehicles spawned from the MCC console's Spawn panel with Lights\nset to Off when parked or DRL: how long after one parks (engine\noff, or stopped with the engine running) its lights go off.\n0: at once."],
    ["MCCMK General", "Vehicle lights"],
    [0, 10, 2, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacUsesFuel",
    "CHECKBOX",
    ["Evac vehicles use fuel", "On: evac aircraft, cars and tracked vehicles burn fuel like\nany other vehicle. Off: they are refuelled to full with every\norder. Boats have their own options below."],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacRtbRefuel",
    "CHECKBOX",
    ["Evac vehicles refuel on RTB", "On: an evac aircraft, car or tracked vehicle that gets back\nto its start point on an RTB order is refuelled to full."],
    "MCCMK General",
    false,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacBoatFuel",
    "CHECKBOX",
    ["Evac boats use fuel", "On: evac boats burn fuel like any other boat.\nOff: they are refuelled to full with every order."],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacBoatRtbRefuel",
    "CHECKBOX",
    ["Evac boats refuel on RTB", "On: an evac boat that gets back to its start point on an RTB\norder is refuelled to full. Only matters while evac boats use fuel."],
    "MCCMK General",
    false,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_allowNoUpkeep",
    "CHECKBOX",
    ["Commandable groups can skip food and bunks", "On: groups spawned from the MCC console or the 3D editor can be\nset to 'Yes - don't count towards food and bunks', and the\nForces panel (P) has an Upkeep button to switch it.\nOff: every commandable group counts for food and bunks, as in\nthe original MCC - groups marked earlier count too."],
    "MCCMK General",
    false,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacMenu",
    "CHECKBOX",
    ["Evac vehicle scroll menu", "On: aboard an evac vehicle, its orders are in the scroll\nmenu (or the ACE menu) - Infil, Exfil, Move, Land, the sling\nload orders, RTB, Hold and Wave Off (a car or boat: Move and RTB)."],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacMenuWho",
    "LIST",
    ["Evac vehicle menu - who can use it", "Who can use an evac vehicle's orders aboard it. The side's commander always can.\nSquad leaders carrying a Commander console: only squad\nleaders who have the console item.\nEveryone with a Commander console: any player who has it.\nEveryone: everyone aboard.\nIf nobody aboard may, everyone aboard can."],
    "MCCMK General",
    [[0, 2, 3, 1], ["Squad leaders", "Squad leaders carrying a Commander console", "Everyone with a Commander console", "Everyone"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_evacGroundWho",
    "LIST",
    ["Evac ground control - who can use it", "Who gets the orders of an evac vehicle with Ground control ticked:\nfrom out of the vehicle, from anywhere (scroll menu or ACE menu). The side's commander always can.\nSquad leaders carrying a Commander console: only squad\nleaders who have the console item.\nEveryone with a Commander console: any player who has it.\nEveryone: any player on the vehicle's side."],
    "MCCMK General",
    [[0, 2, 1, 3], ["Squad leaders", "Squad leaders carrying a Commander console", "Everyone with a Commander console", "Everyone"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_slingMark",
    "CHECKBOX",
    ["Sling load drop marker", "On: a purple dot on the map marks where the evac helicopter\nset a sling load down. It is removed 5 minutes after the\nvehicle has moved more than 100 m away."],
    "MCCMK General",
    false,
    true
] call CBA_Settings_fnc_init;

{
    _x params ["_s", "_n"];
    [
        format ["MCC_taruLivery%1", _s],
        "LIST",
        [format ["Taru livery - %1", _n], format ["The livery of the Taru (and its pod) MCC uses for %1 drop pods: the faction's own Taru of that livery if it has one, otherwise the Taru Pod Mod's Taru for %1 (its own pilots) when the mcc_taru_pods add-on is in the addons folder, or the CSAT Taru without it.", _n]],
        "MCCMK General",
        [[0, 1], ["Hex", "Black"], [1, 0, 0] select (["B", "O", "I"] find _s)],
        true
    ] call CBA_Settings_fnc_init;
} forEach [["B", "West"], ["O", "East"], ["I", "Independent"]];

[
    "MCC_debug",
    "CHECKBOX",
    ["Debug logging","Write MCC's detailed DEBUG lines to the RPT log (and\nshow MCC's debug messages). Turn on to find a problem,\nthen send the RPT; off for normal play."],
    "MCCMK General",
    false,
    true,
    {
        params [["_on", false, [false]]];
        missionNamespace setVariable ["MCC_debug", _on];
        if (!_on && {!isNil "MCCMK_debugMarkers"}) then {{deleteMarkerLocal _x} forEach MCCMK_debugMarkers; MCCMK_debugMarkers = []};
        // debug off: every debug-only marker goes (IEDs, suicide bombers, armed civilians, roadblocks, road network)
        if (!_on) then {
            {
                private _m = _x;
                if ((["iedMarker_", "SBMarker", "ACMarker_", "Rpdblock_", "markername_"] findIf {(_m find _x) == 0}) >= 0) then {deleteMarkerLocal _m};
            } forEach allMapMarkers;
        };
    }
] call CBA_Settings_fnc_init;

//Teleport
[
    "MCC_t2tIndex",
    "LIST",
    ["Teleport to Team","Players can teleport to squad leader"],
    "MCCMK General",
    [[0,1,2,3],["Disabled","JIP Only","After Respawn","Always"],1],
    true,
    {
        params ["_value"];
        if (_value isEqualTo 0) then {MCC_teleportToTeam = false};
    }
] call CBA_Settings_fnc_init;

//MCC Chat
[
    "MCC_MessagesIndex",
    "CHECKBOX",
    ["MCCMK Chat", "Will show MCC chat"],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

//Sync at start
[
    "MCC_syncOn",
    "CHECKBOX",
    ["Sync Jip","JIP players will sync with the server"],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

//Ambient Birds
[
    "MCC_ambientBirdsSettingIndex",
    "CHECKBOX",
    ["Ambient Birds","Random flocks of birds will take flight when units are\nnear"],
    ["MCCMK General", "Ambient Birds"],
    true,
    true,
    {
        params ["_value"];
         if (_value) then {
            [] spawn {waitUntil {sleep 2; ((missionNamespace getVariable ["MCCMK_outsideMCC", false]) || {missionNamespace getVariable ["MCCMK_mccUsed", false]})}; [] spawn MCC_fnc_ambientBirdsSpawnInit};
        };
    }
] call CBA_Settings_fnc_init;

//Ambient Fire
[
    "MCC_ambientFireSettingIndex",
    "CHECKBOX",
    ["Ambient Fire","Explosions may start fires that spread with the wind.\nUnticking puts out all fires and stops new ones."],
    ["MCCMK General", "Ambient Fire"],
    false,
    true,
    {
        params ["_value"];
        if (_value) then {
            [] spawn MCC_fnc_ambientFireInit;
        } else {
            // switched off: put out existing fires (server); new ones are blocked in ambientFireStart/Propagation
            if (isServer && {time > 0}) then {[] call MCC_fnc_ambientFireExtinguish};
        };
    },
    false
] call CBA_Settings_fnc_init;

//Ambient Fire vehicle burn chance
[
    "MCC_fnc_ambientFireInitVehicleBurnChance",
    "SLIDER",
    ["Vehicle fire chance","Chance a destroyed vehicle will start a fire"],
    ["MCCMK General", "Ambient Fire"],
    [0,100,50,0],
    true,
    {},
    false
] call CBA_Settings_fnc_init;

//Ambient Fire explosives burn chance
[
    "MCC_fnc_ambientFireInitExplosivesBurnChance",
    "SLIDER",
    ["Explosives rounds fire chance","Chance an explosive round starts a new fire. Also\naffects the chance of non-explosive rounds starting one"],
    ["MCCMK General", "Ambient Fire"],
    [0,100,3,0],
    true,
    {},
    false
] call CBA_Settings_fnc_init;


//Ambient Fire spread chance
[
    "MCC_ambientFireSpreadChance",
    "SLIDER",
    ["Fire spread chance","Chance a burning tree or house starts a new fire around\nit. Lower = fires stay smaller."],
    ["MCCMK General", "Ambient Fire"],
    [0,100,40,0],
    true,
    {},
    false
] call CBA_Settings_fnc_init;

//Ambient Fire crew burn chance
[
    "MCC_fnc_ambientFireInitCrewBurnChance",
    "SLIDER",
    ["Burning crew escape chance","Chance of each crew member of a destroyed vehicle\ncatching fire and running out of it"],
    ["MCCMK General", "Ambient Fire"],
    [0,100,50,0],
    true,
    {},
    false
] call CBA_Settings_fnc_init;

//Ambient Fire burnt crew member will start a new fire
[
    "MCC_fnc_ambientFireInitCrewNewFireChance",
    "SLIDER",
    ["Burning crew new fire chance","Chance a burnet crew member will start a new fire"],
    ["MCCMK General", "Ambient Fire"],
    [0,100,10,0],
    true,
    {},
    false
] call CBA_Settings_fnc_init;

//Artillery computer
[
    "MCC_artilleryComputerIndex",
    "CHECKBOX",
    ["Artillery Computer","Enable/disable BI artillery computer"],
    ["MCCMK General", "Artillery"],
    true,
    true,
    {
        _this spawn {
            params ["_value"];
            waitUntil {time > 10};
            enableEngineArtillery _value;
        };
    },
    true
] call CBA_Settings_fnc_init;

//Artillery Spread
[
    "MCC_artillerySpreadArray",
    "EDITBOX",
    ["Artillery spread","First element display name second spread in meters"],
    ["MCCMK General", "Artillery"],
    '[["On-target",0], ["Precise",100], ["Tight",200], ["Wide",400]]',
    true,
    {
        params ["_value"];
        MCC_artillerySpreadArray = [_value, '[["On-target",0], ["Precise",100], ["Tight",200], ["Wide",400]]', "MCC_artillerySpreadArray"] call MCC_fnc_parseSetting;
    }
] call CBA_Settings_fnc_init;

//Time Multiplier
[
    "MCC_timeMultiplier_settings",
    "SLIDER",
    "Time Multiplier",
    "MCCMK General",
    [0.5, 24, 1, 1],
    true,
    {
        _this spawn {
            params ["_value"];
            waitUntil {time > 10};
            if (isServer) then {setTimeMultiplier _value};
        };
    }
] call CBA_Settings_fnc_init;

//(MK) Campaign / RTS: how fast time passes, how often the weather changes and how often the enemy's attack builds up
[
    "MCCMK_campaignTimeSpeed",
    "LIST",
    ["Campaign time speed", "How fast time passes in a campaign, set when it starts.\nThe daily report and the food and bunk check come once per in-game day:\nslower time means they come less often.\nAt least 12x: 12x, or the Time Multiplier if that is faster."],
    "MCCMK General",
    [[0, 12, 8, 6, 4, 3, 2, 1], ["At least 12x - a day in 2 hours or less (as now)", "12x - a day and night in 2 real hours", "8x - 3 real hours", "6x - 4 real hours", "4x - 6 real hours", "3x - 8 real hours", "2x - 12 real hours", "Real time - 24 real hours"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_rtsTimeSpeed",
    "LIST",
    ["RTS time speed", "How fast time passes with an RTS base outside a campaign, set when the\nfirst base is built. Unchanged: the time speed is left as it is."],
    "MCCMK General",
    [[0, 12, 8, 6, 4, 3, 2, 1], ["Unchanged (as now)", "12x - a day and night in 2 real hours", "8x - 3 real hours", "6x - 4 real hours", "4x - 6 real hours", "3x - 8 real hours", "2x - 12 real hours", "Real time - 24 real hours"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_campaignWeatherHours",
    "LIST",
    ["Campaign / RTS weather change", "How often the weather gets a step better or worse in a campaign or with\nan RTS base, in in-game time (worse more often in the winter months)."],
    "MCCMK General",
    [[24, 12, 6, 3, 1], ["Once a day (as now)", "Every 12 hours", "Every 6 hours", "Every 3 hours", "Every hour"], 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_campaignAttackPace",
    "LIST",
    ["Campaign base attacks", "How often the Infamous Level rises (the enemy attacks your base when it\nreaches 90% - about every 4 to 8 rises).\nWith the in-game day: once per in-game day, with the daily report.\nThe others are in real time, whatever the time speed. Off: no attacks."],
    "MCCMK General",
    [[0, 7200, 3600, 1800, 900, -1], ["With the in-game day (as now)", "Every 2 real hours", "Every hour", "Every 30 minutes", "Every 15 minutes", "Off"], 0],
    true
] call CBA_Settings_fnc_init;

//Disable Curator Edit
[
    "MCC_CuratorEditDisabled",
    "CHECKBOX",
    ["Disable MCC Zeus Edit","Disable the custom MCC interface when editing an object\nin Zeus"],
    "MCCMK General",
    false,
    false
] call CBA_Settings_fnc_init;

//Logistics
[
    "MCC_allowlogistics",
    "CHECKBOX",
    ["Logistics System","Allows player to load equipment, vehicles, resources\nand items into vehicles"],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

//Armed Civilians Weapons
[
    "MCC_armedCivilansWeapons",
    "EDITBOX",
    ["Armed Civilians Weapons","Armed Civilians default Weapons"],
    "MCCMK General",
    '["hgun_P07_F","hgun_Rook40_F","hgun_ACPC2_F","hgun_Pistol_heavy_01_F","hgun_Pistol_heavy_02_F","SMG_01_F","SMG_02_F","hgun_PDW2000_F"]',
    true,
    {
        params ["_value"];
        MCC_armedCivilansWeapons = [_value, '["hgun_P07_F","hgun_Rook40_F","hgun_ACPC2_F","hgun_Pistol_heavy_01_F","hgun_Pistol_heavy_02_F","SMG_01_F","SMG_02_F","hgun_PDW2000_F"]', "MCC_armedCivilansWeapons"] call MCC_fnc_parseSetting;
    }
] call CBA_Settings_fnc_init;
//Hostile civilians
[
    "MCC_hostileCivAmount",
    "SLIDER",
    ["Hostile Civilian Amount","Multiplies how many armed civilians and suicide bombers\ngenerated and campaign missions create.\n1 = original MCC amount, 0.5 = about half, 2 = about\ndouble, 0 = none.\nExample at 1: 120 enemies and 2 objectives give about\n13 armed civilians and 7 suicide bombers.\nOrdinary civilians aren't affected."],
    ["MCCMK General", "Hostile Civilians"],
    [0, 4, 1, 2],
    true
] call CBA_Settings_fnc_init;

[
    "MCC_armedCivReactDist",
    "SLIDER",
    ["Armed Civilian Reaction Distance","How close (metres) a player-side unit must come before\nan armed civilian may draw a weapon. Original MCC: 25.\nIED ambush leaders and ambient civilians keep their own\ndistances."],
    ["MCCMK General", "Hostile Civilians"],
    [5, 100, 25, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCC_armedCivDrawChance",
    "SLIDER",
    ["Armed Civilian Draw Chance","Chance (percent) an armed civilian draws a weapon at\neach check, every 2 s while a player-side unit is\nwithin the reaction distance. Original MCC: 15 (about\n56% after 10 s, 80% after 20 s)."],
    ["MCCMK General", "Hostile Civilians"],
    [1, 100, 15, 0],
    true
] call CBA_Settings_fnc_init;

[
    "MCC_bomberReactDist",
    "SLIDER",
    ["Suicide Bomber Reaction Distance","How close (metres) a player-side unit or crewed vehicle\nmust come before a suicide bomber arms and moves in.\nOriginal MCC: 100. Under 40 m it runs at the target and\ndetonates at about 15 m."],
    ["MCCMK General", "Hostile Civilians"],
    [20, 300, 100, 0],
    true
] call CBA_Settings_fnc_init;


// ==================== SQL PDA ==========================================

//SQL PDA
[
    "MCC_allowsqlPDA",
    "CHECKBOX",
    ["SQL PDA Enabled","Any team leader will have access to a PDA with a Blue\nForce tracker"],
    ["MCCMK General", "Squad Leader PDA"],
    true,
    true
] call CBA_Settings_fnc_init;

//MCC's own Zeus
[
    "MCC_giveZeus",
    "CHECKBOX",
    ["Give MCC's Zeus","Ticked (original): the mission maker gets MCC's Zeus\nwhen logging in or opening the MCC console.\nUntick to use your own Game Master module instead.\nPlayers who already own a Zeus keep it."],
    "MCCMK General",
    true,
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_zonesPersonal",
    "SLIDER",
    ["Map zones opacity (personal)","How strongly the campaign territory squares are drawn\non YOUR map - only on your computer. 1 = as the mission\nmaker set them, 0 = hidden."],
    ["MCCMK General","Map"],
    [0, 1, 1, 2],
    false,
    {[] call MCCMK_fnc_zonesPersonalApply}
] call CBA_Settings_fnc_init;

//(MK) Swimming - after "Swim Faster" by Alkanet (MCCMK_fnc_swimFaster)
[
    "MCCMK_swimSurface",
    "LIST",
    ["Swim faster: surface speed", "Swimming on the surface, times vanilla speed\n(1.5x: as Swim Faster)."],
    ["MCCMK General", "Swimming"],
    [[0, 1, 2, 3], ["1.25x", "1.5x", "1.75x", "2x"], 1],
    true
] call CBA_Settings_fnc_init;

[
    "MCCMK_swimDive",
    "LIST",
    ["Swim faster: diving speed", "Diving, times vanilla speed\n(1.5x: as Swim Faster)."],
    ["MCCMK General", "Swimming"],
    [[0, 1, 2, 3], ["1.25x", "1.5x", "1.75x", "2x"], 1],
    true
] call CBA_Settings_fnc_init;
