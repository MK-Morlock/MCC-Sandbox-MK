#define MCC_MINIMAP 9000
#define MCC_SANDBOX2_IDD (uiNamespace getVariable "MCC_groupGen_Dialog")
#define MCC_EVAC_TYPE 40
#define MCC_EVAC_CLASS 41
#define MCC_EVAC_SELECTED 42
#define MCC_EVAC_INSERTION 43
#define MCC_EVAC_FLIGHTHIGHT 44

disableSerialization;
["mcc"] call MCCMK_fnc_evacFuelShow;
["focus", "mcc"] call MCCMK_fnc_evacGround;	//(MK) its name and ground control tick
private _mccdialog = 0;
private _type = [];
private _pos = [];
private _control = controlNull;
private _index = 0;
private _comboBox = controlNull;
private _insetionArray = [];
private _evacVehicles = [];
_mccdialog = MCC_SANDBOX2_IDD;
_evacVehicles = missionNamespace getvariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide],[]];

missionNameSpace setvariable ["MCC_evacVehicles_index",lbCurSel MCC_EVAC_SELECTED];
if ((lbCurSel MCC_EVAC_SELECTED) >= 0 && {(lbCurSel MCC_EVAC_SELECTED) < count _evacVehicles}) then
{
	missionNamespace setVariable ["MCC_evacSelectedObj", _evacVehicles select (lbCurSel MCC_EVAC_SELECTED)];

	_type = _evacVehicles select (lbCurSel MCC_EVAC_SELECTED);
	_pos = [(getpos _type) select 0, (getpos _type) select 1];

	_insetionArray = ["Move","RTB"];	//(MK) a car or boat: the plain move order, and RTB
	//(MK) also shown while the Type chosen is one that flies (helicopters, VTOL planes) - Spawn uses it for the next one
	ctrlShow [MCC_EVAC_FLIGHTHIGHT, missionNamespace getVariable ["MCCMK_evacCatFlies", true]];

	//Case we choose aircrft
	if ([_type] call MCCMK_fnc_evacFlies) then
	{
		_insetionArray = ["Infil","Exfil","Move","Precise Move","Land","Land (engine on)","Sling load","Sling load drop","RTB","Fast-Rope","Rope extraction","Paradrop","Smoke Signal","Helocasting(Water)","Water landing (engine on)","Water landing (engine off)"];
		ctrlShow [MCC_EVAC_FLIGHTHIGHT,true];
	};

	if ((missionNameSpace getvariable ["MCC_evacVehicles_last",0]) != (missionNameSpace getvariable ["MCC_evacVehicles_index",0])) then {
		_control = _mccdialog displayCtrl MCC_MINIMAP;
		_control ctrlMapAnimAdd [1, ctrlMapScale _control, _pos];
		ctrlMapAnimCommit _control;
	};

	missionNameSpace setvariable ["MCC_evacVehicles_last",MCC_evacVehicles_index];

	_comboBox = _mccdialog displayCtrl MCC_EVAC_INSERTION;					//Adjust insertion type by evac type
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ([_insetionArray, _type] call MCCMK_fnc_evacVtolList);	//(MK) a VTOL plane: no hover orders
	[_comboBox] call MCCMK_fnc_evacInfilTips;
	//(MK) back on the insertion chosen last (a refill is not a choice)
	uiNamespace setVariable ["MCCMK_evacInsQuiet", true];
	[_comboBox, "MCC_mccEvacInsertion"] call MCC_fnc_consoleListMemory;
	uiNamespace setVariable ["MCCMK_evacInsQuiet", false];
};
["show", [_mccdialog, 44]] call MCCMK_fnc_evacHeightSet;