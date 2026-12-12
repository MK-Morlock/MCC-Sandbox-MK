#include "\A3\ui_f_curator\ui\defineResinclDesign.inc"

params ["_mode", "_params", "_unit"];
switch _mode do {
	case "onLoad": {
		_display = _params select 0;
		_ctrlSlider = _display displayctrl 23702;
		_ctrlTitle = _display displayctrl 23701;
		_cfgMags = configFile >> "CfgMagazines";
		_levels = [];
		{
			_x params ["_mag", "", "_rounds"];
			_full = getNumber (_cfgMags >> _mag >> "count");
			if (_mag != "Laserbatteries" && {_full > 0}) then {_levels pushBack (_rounds / _full);};
		} forEach magazinesAllTurrets _unit;
		_level = if (_levels isEqualTo []) then {1} else {_levels call BIS_fnc_arithmeticMean};
		_ctrlSlider slidersetposition (_level * 10);
		_ctrlSlider ctrlenable (alive _unit && {_levels isNotEqualTo []});
		_display setVariable ["MCCMK_ammoStart", sliderPosition _ctrlSlider];
		_tip = "The vehicle's ammo now. OK changes it only if you move the slider.\nPayload loads its pylons at this level.";
		_ctrlSlider ctrlSetTooltip _tip;
		_ctrlTitle ctrlSetTooltip _tip;
		_ctrlTitle ctrlSetText format ["%1 %2", localize "STR_DISP_CURATOR_AMMO", (str round ((sliderPosition _ctrlSlider) * 10)) + "%"];
		_ctrlSlider ctrlAddEventHandler ["SliderPosChanged", {
			params ["_ctrl", "_pos"];
			((ctrlParentControlsGroup _ctrl) controlsGroupCtrl 23701) ctrlSetText format ["%1 %2", localize "STR_DISP_CURATOR_AMMO", (str round (_pos * 10)) + "%"];
		}];
	};
	case "confirmed": {
		_display = _params select 0;
		_ctrlSlider = _display displayctrl 23702;
		if ((sliderPosition _ctrlSlider) isEqualTo (_display getVariable ["MCCMK_ammoStart", -1])) exitWith {};
		_ammo = sliderposition _ctrlSlider * 0.1;
		_unit setVariable ["MCC_ammoCountCurator",_ammo,true];
		[_unit, _ammo] call (missionNamespace getVariable ["MCC_fnc_vehicleAmmoLevel", {}]);
	};
	case "onUnload": {
	};
};
