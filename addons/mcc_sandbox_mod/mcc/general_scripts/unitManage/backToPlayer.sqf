private "_groupSide";
private _group = grpNull;
private "_hijackedSide";
private _delete = false;
private "_preUnit";
params ["_caller"];	//Who activate the script
If (!(isPlayer _caller) || !(local player)) exitWith{};
if (!alive MCC_Prev_Player) exitWith {
	systemchat "Previous player is no longer alive"; player removeaction MCC_backToplayerIndex;
	[MCC_Prev_Player] spawn {
		params ["_orig"];
		if (isNull _orig) exitWith {};
		waitUntil {sleep 0.5; alive player};
		private _got = [];
		{
			if (!isNil {_orig getVariable _x}) then {player setVariable [_x, _orig getVariable _x, true]; _got pushBack _x};
		} forEach ["MCCMK_defaultLoadout", "MCCMK_lastVALoadout", "MCC_valorPoints"];
		["INFO", "back to player", "original unit dead - copied %1 to %2", [_got, name player]] call MCC_fnc_log;
	};
};
_delete = false; 

//If we came here because we died then delete the old character if it respawned. 
if (!alive _caller) then 
{
	waituntil{alive player};
	_delete = true; 
}; 
_preUnit = vehicle player; 
_hijackedSide = side _caller;


_groupSide = switch (format ["%1", MCC_Prev_Side]) do 
		{
			case "EAST": {east}; 			
			case "WEST": {west};			
			case "GUER": {resistance};
			default {civilian};
		};
	
_group = creategroup _groupSide;
[MCC_Prev_Player] joinSilent _group;
[_caller] joinSilent _group;
_caller removeaction MCC_backToplayerIndex; 
if ((_caller getVariable ["MCC_actionBackToPlayer", -1]) != -1) then {_caller removeAction (_caller getVariable ["MCC_actionBackToPlayer", -1]); _caller setVariable ["MCC_actionBackToPlayer", -1]};
if ((_caller getVariable ["MCC_actionMCCMain", -1]) != -1) then {_caller removeAction (_caller getVariable ["MCC_actionMCCMain", -1]); _caller setVariable ["MCC_actionMCCMain", -1]};
player setVariable ["MCC_allowed",true,true];
//_caller removeaction mcc_actionInedx; 

private _camera = "";
private "_ppgrain";
_camera = "Camera" camcreate [(getpos MCC_Prev_Player) select 0, (getpos MCC_Prev_Player) select 1,((getpos MCC_Prev_Player) select 2) + 100];
_camera cameraeffect ["internal","back"];
_camera camPrepareFOV 0.900;
_camera camsetTarget MCC_Prev_Player;
_camera campreparefocus [-1,-1];
_camera camCommitPrepared 0;
_camera camcommit 0.01;
cameraEffectEnableHUD true;

_ppgrain = ppEffectCreate ["radialBlur", 100];
_ppgrain ppEffectAdjust [0.5, 0.5, 0.3, 0.3];
_ppgrain ppEffectCommit 0;
_ppgrain ppEffectEnable true;

playsound "MCC_woosh"; 				
for "_i" from floor(((getpos MCC_Prev_Player) select 2) + 100) to 0 step -3 do 
{
	_camera camsetpos [(getpos MCC_Prev_Player) select 0, (getpos MCC_Prev_Player) select 1,_i];
	_camera camcommit 0.01;
	sleep 0.01;
}; 


_camera cameraEffect ["TERMINATE", "BACK"];
camdestroy _camera;
_camera = nil; 
				
_group selectLeader player;
selectPlayer MCC_Prev_Player;
MCC_Prev_Player = objNull;
player setcaptive false; 

if (!isnull MCC_Prev_Group) then
{
	[player] joinSilent MCC_Prev_Group;
	waituntil {group player == MCC_Prev_Group};
	if (MCC_Prev_GroupIsLeader) then 
	{
		// Give the player back the lead of his own squad (not the hijacked unit), so no AI squad mate keeps the lead after
		// "Back To Player".
		if (isMultiplayer) then
		{
			[group player, player] remoteExec ["selectLeader", 0, false];	// runs where the group is local
		}
		else
		{
			(group player) selectLeader player;
		};
	};
};

_ppgrain ppEffectEnable false;
MCC_hijack_effect ppEffectEnable false;

deleteGroup _group;

if (MCC_PrevHijacked_Group == "") then
{
	_group = creategroup _hijackedSide;
}
else
{
	_group =  groupFromNetID MCC_PrevHijacked_Group;
};

[_preUnit] joinSilent _group;

waituntil {group _preUnit == _group};
if (MCC_Prev_HijackedGroupIsLeader) then
{
	if (isMultiplayer) then
	{
		["MCC_fnc_globalExecute", [2, compile format ["(groupFromNetID '%1') selectLeader objectFromNetId '%2'",netID (group _preUnit), netID _preUnit]], _preUnit, false] call MCC_fnc_secRemote;
	}
	else
	{
		(group _preUnit) selectLeader _preUnit;
	};
}; 

if (_delete) then 
{
	if (!isnil "_preUnit") then {deletevehicle _preUnit};
}; 
