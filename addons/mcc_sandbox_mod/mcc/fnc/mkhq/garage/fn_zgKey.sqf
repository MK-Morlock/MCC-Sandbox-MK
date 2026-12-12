/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/

params ["", "_keyCode"];

if (_keyCode == 15) exitWith {
	private _nextTab = [1, 0] param [MCCMK_zgTab, 0];
	[_nextTab] call MCCMK_fnc_zgTab;
	true
};

if (_keyCode == 1) exitWith {
	[] call MCCMK_fnc_zgClose;
	true
};

if (_keyCode == 14) exitWith {
	[] call MCCMK_fnc_zgToggleUI;
	true
};

if (_keyCode in actionKeys "nightVision") exitWith {
	MCCMK_zgVisionMode = (MCCMK_zgVisionMode + 1) % 3;

	switch (MCCMK_zgVisionMode) do {
		case 0: {
			camUseNVG false;
			false setCamUseTI 0;
		};
		case 1: {
			camUseNVG true;
			false setCamUseTI 0;
		};
		default {
			camUseNVG false;
			true setCamUseTI 0;
		};
	};

	playSound ["RscDisplayCurator_visionMode", true];

	true
};

false
