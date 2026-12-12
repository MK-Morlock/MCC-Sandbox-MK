/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params [["_vehicle", objNull, [objNull]], ["_texture", false], ["_animations", false]];

if (isNull _vehicle) exitWith {};

if ((missionNamespace getVariable ["MCCMK_zgMode", "zeus"]) == "zeus") exitWith {
	if (_animations isEqualType []) then {
		[_vehicle, false, _animations, true] remoteExec ["BIS_fnc_initVehicle", _vehicle];
	} else {
		[_vehicle, _texture] remoteExec ["BIS_fnc_initVehicle", _vehicle];
	};
};

if (_texture isEqualType []) then {
	private _textures = getArray (configOf _vehicle >> "textureSources" >> (_texture select 0) >> "textures");
	{_vehicle setObjectTexture [_forEachIndex, _x]} forEach _textures;
};
if (_animations isEqualType []) then {
	for "_i" from 0 to ((count _animations) - 2) step 2 do {
		_vehicle animateSource [_animations select _i, _animations select (_i + 1), true];
	};
};
