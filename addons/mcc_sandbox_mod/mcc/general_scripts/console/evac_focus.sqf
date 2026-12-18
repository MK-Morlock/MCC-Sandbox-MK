#define MCC_MINIMAP 9120
#define mcc_playerConsole_IDD 2993

#define MCC_ConsoleEvacTypeText_IDD 9103
#define MCC_ConsoleEvacApproachComboBox_IDD 9102
#define MCC_ConsoleEvacFlyHightComboBox_IDD 9101

disableSerialization;
["cc"] call MCCMK_fnc_evacFuelShow;
["focus", "cc"] call MCCMK_fnc_evacGround;	//(MK) its name and ground control tick
private _mccdialog = controlNull;
private "_type";
private _pos = [];
private _control = controlNull;
private _markerType = "";
private "_index";
private _comboBox = controlNull;
private _insetionArray = [];
private "_evacVehicles";
_mccdialog = findDisplay mcc_playerConsole_IDD;
_index = lbCurSel MCC_ConsoleEvacTypeText_IDD;
_evacVehicles = missionNamespace getvariable [format ["MCC_evacVehicles_%1",playerSide],[]];

if ((missionNameSpace getvariable ["MCC_evacVehicles_index",0]) !=_index && (count _evacVehicles > 0)) then {
	missionNameSpace setvariable ["MCC_evacVehicles_index",_index];
	if (_index >= 0 && {_index < count _evacVehicles}) then {missionNamespace setVariable ["MCC_evacConsoleObj", _evacVehicles select _index]};
	deletemarkerlocal "currentEvacSelected";
	_type = _evacVehicles select (lbCurSel MCC_ConsoleEvacTypeText_IDD);
	_pos = [(getpos _type) select 0, (getpos _type) select 1];

	_insetionArray = ["Move","RTB"];	//(MK) a car or boat: the plain move order, and RTB
	ctrlShow [MCC_ConsoleEvacFlyHightComboBox_IDD,false];
	_markerType = "b_inf";
	if (_type iskindof "Car") then {_markerType = "b_mech_inf";};
	if (_type iskindof "Tank") then {_markerType = "b_armor";};

	//Case we choose aircrft
	if ([_type] call MCCMK_fnc_evacFlies) then
	{
		_markerType = "b_air";
		_insetionArray = ["Infil","Exfil","Move","Precise Move","Land","Land (engine on)","Sling load","Sling load drop","RTB","Fast-Rope","Rope extraction","Paradrop","Smoke Signal","Helocasting(Water)","Water landing (engine on)","Water landing (engine off)"];
		ctrlShow [MCC_ConsoleEvacFlyHightComboBox_IDD,true];
		_comboBox = _mccdialog displayCtrl MCC_ConsoleEvacFlyHightComboBox_IDD;		//fill combobox Fly in Hight
		lbClear _comboBox;
		{
			_displayname = format ["%1",_x  select 0];
			_index = _comboBox lbAdd _displayname;
		} foreach MCC_evacFlyInHight_array;
		uiNamespace setVariable ["MCCMK_ehsQuiet", true];
		[_comboBox, "MCC_ccEvacHeight"] call MCC_fnc_consoleListMemory;
		uiNamespace setVariable ["MCCMK_ehsQuiet", false];
		["hook", [_comboBox, "fly", 9101]] call MCCMK_fnc_evacHeightSet;
		["show", [_mccdialog, 9101]] call MCCMK_fnc_evacHeightSet;
	};

	createMarkerLocal ["currentEvacSelected",_pos];	//Create group's marker
	//(MK) removed when the console closes (it stayed on the maps where the evac had been)
	if !(_mccdialog getVariable ["MCCMK_evacSelMk", false]) then {
		_mccdialog setVariable ["MCCMK_evacSelMk", true];
		_mccdialog displayAddEventHandler ["Unload", {deleteMarkerLocal "currentEvacSelected"}];
	};
	"currentEvacSelected" setMarkerTypeLocal _markerType;
	"currentEvacSelected" setMarkerColorLocal "ColorBlue";

	_control = _mccdialog displayCtrl MCC_MINIMAP;
	{
		private _cm = _mccdialog displayCtrl _x;
		if (!isNull _cm) then {
			_cm ctrlMapAnimAdd [1, [0.3, ctrlMapScale _cm] select (profileNamespace getVariable ["MCCMK_ccZoomHold", true]), _pos];
			ctrlMapAnimCommit _cm;
		};
	} forEach [MCC_MINIMAP, 9130];

	_comboBox = _mccdialog displayCtrl MCC_ConsoleEvacApproachComboBox_IDD;					//Adjust insertion type by evac type
	lbClear _comboBox;
	{
		_displayname = _x;
		_index = _comboBox lbAdd _displayname;
	} foreach ([_insetionArray, _type] call MCCMK_fnc_evacVtolList);	//(MK) a VTOL plane: no hover orders
	[_comboBox] call MCCMK_fnc_evacInfilTips;
	[_comboBox, "MCC_ccEvacInsertion"] call MCC_fnc_consoleListMemory;
	};