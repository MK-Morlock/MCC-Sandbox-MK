if !(call MCCMK_fnc_mccActive) exitWith {_this spawn {waitUntil {sleep 2; call MCCMK_fnc_mccActive}; _this call MCCMK_fnc_dropNowInit}};
if (!hasInterface) exitWith {};

MCCMK_fnc_dropNowCan = {
	params ["_u"];
	(vehicle _u != _u) && {(leader (group _u)) isEqualTo _u} && {(((group _u) getVariable ["MCCMK_dropNowAir", []]) findIf {alive _x && {_x getVariable ["MCCMK_dropArmed", false]} && {!(_x getVariable ["MCCMK_dropNow", false])}}) >= 0}
};

if (call MCCMK_fnc_aceMenus) then {
	private _a = ["MCCMK_dropNow", "Drop now", "", {[group _player, _player] remoteExec ["MCCMK_fnc_dropNow", 2]}, {!visibleMap && {[_player] call MCCMK_fnc_dropNowCan}}] call ace_interact_menu_fnc_createAction;
	["CAManBase", 1, ["ACE_SelfActions"], _a, true] call ace_interact_menu_fnc_addActionToClass;
};
if !(call MCCMK_fnc_scrollMenus) exitWith {};

["dropNow", {
	params ["_u"];
	[
		_u addAction ["<t color='#FF9900'>Drop now</t>", {params ["_c"]; [group _c, _c] remoteExec ["MCCMK_fnc_dropNow", 2]}, nil, 1.5, false, true, "", "[_this] call MCCMK_fnc_dropNowCan"]
	]
}] call MCCMK_fnc_unitActsRegister;
