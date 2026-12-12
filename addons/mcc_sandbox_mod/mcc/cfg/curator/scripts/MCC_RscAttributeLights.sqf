#include "\A3\ui_f_curator\ui\defineResinclDesign.inc"

params ["_mode", "_params", "_entity"];


_idcs = [
	23503, //On
	23504,	//Off
	23505	//Auto
];

switch _mode do {
	case "onLoad": {

		_display = _params select 0;

		//--- Add handlers to all buttons
		{
			_ctrl = _display displayctrl _x;
			_ctrl ctrladdeventhandler ["buttonclick","with uinamespace do {['onButtonClick',[_this select 0,0.1]] call MCC_RscAttributeLights};"];
			_ctrl ctrlcommit 0;
		} foreach _idcs;

		//--- Select the current rank
		if (typename _entity == typename grpnull) then {_entity = vehicle leader _entity;};

		_idc = if (_entity getVariable ["MCCcuratorUnitLights",-1] == 2) then {23505} else {
			if (isLightOn _entity) then {23503} else {23504};
		};

		uinamespace setVariable ["MCCMK_lightsClicked", false];
		['onButtonClick',[_display displayctrl _idc,0]] call MCC_RscAttributeLights;
	};
	case "onButtonClick": {
		_control = _params select 0;
		_delay = _params select 1;
		_display = ctrlparent _control;
		{
			_ctrl = _display displayctrl _x;
			_ctrl ctrlsettextcolor [1,1,1,0.5];
			[_ctrl,1,_delay] call bis_fnc_ctrlsetscale;
		} foreach _idcs;
		_control ctrlsettextcolor [1,1,1,1];
		[_control,1.25,_delay] call bis_fnc_ctrlsetscale;
		MCC_RscAttributeLights_selected = _idcs find (ctrlidc _control);
		if (_delay > 0) then {uinamespace setVariable ["MCCMK_lightsClicked", true];};
	};
	case "confirmed": {
		_display = _params select 0;
		_selected = uinamespace getvariable ["MCC_RscAttributeLights_selected",0];
		if !(uinamespace getvariable ["MCCMK_lightsClicked", false]) exitWith {false};
		_entities = if (typename _entity == typename grpnull) then {vehicle leader _entity} else {[_entity]};

		{
			if ((_x getVariable ["MCCMK_lights", ""]) != "") then {["remove", _x] remoteExec ["MCCMK_fnc_vehLights", _x];};
			[_x, _selected] remoteExec ["MCC_fnc_vehicleLights", _x];
		} foreach _entities;
		false
	};
	case "onUnload": {
		MCC_RscAttributeLights_selected = nil;
		MCCMK_lightsClicked = nil;
	};
};