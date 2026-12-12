//by Bon_Inf*
#define BON_ARTY_DIALOG 999900
#define BON_ARTY_SHELLSLEFT 999901
#define BON_ARTY_XRAY 999902
#define BON_ARTY_YANKEE 999903
#define BON_ARTY_CANNONLIST 999904
#define BON_ARTY_XRAYEDIT 999905
#define BON_ARTY_YANKEEEDIT 999906
#define BON_ARTY_DIRECTION 999907
#define BON_ARTY_DISTANCE 999908
#define BON_ARTY_HEIGHT 999909
#define BON_ARTY_HEIGHTINDEX 999910
#define BON_ARTY_DELAYEDIT 999911
#define BON_ARTY_SUMMARY 999913
#define BON_ARTY_REQUESTBUTTON 999914
#define BON_ARTY_TYPE 999915
#define BON_ARTY_NRSHELLS 999916
#define BON_ARTY_SPREAD 999917
#define BON_ARTY_XCORRECTION 999918
#define BON_ARTY_YCORRECTION 999919
#define BON_ARTY_ADJUSTBUTTON 999920
#define BON_ARTY_MISSIONTYPE 999921
disableSerialization;

private "_arti_settings";
private "_shellsleft";
private "_cannon";
private _comboBox = controlNull;
private _artidialog = controlNull;
private _displayname = "";
private _comboBox = controlNull;
private "_allAmmo";
private _ammoTypes = [];
private _selectedCannon = controlNull;
private "_ammo";
private _isCommander = false;

params ["_ctrl", "_index"];
_artidialog = findDisplay BON_ARTY_DIALOG;

//is the player the commander or just using the artillery computer
_isCommander = ((MCC_server getVariable [format ["CP_commander%1",side player],""]) == getPlayerUID player) or ("MCC_itemConsole" in (assignedItems player));

private _lb = _artidialog displayCtrl BON_ARTY_CANNONLIST;
switch (ctrlIDC _ctrl) do
{
	//Selecting another cannon
	case (BON_ARTY_CANNONLIST):
	{
		private _isVr = (_lb lbData _index) == "vr";
		private _id = if (_isVr) then {_lb lbValue _index} else {101 + _index};
		_arti_settings = player getVariable format["Arti_%2_Cannon%1Summary",_id,playerSide];
		ctrlSetText [BON_ARTY_SUMMARY, if (isNil "_arti_settings") then {format ["%1\n\nNo fire mission set.", _lb lbText _index]} else {_arti_settings}];
		["select", _index] call MCCMK_fnc_artyView;

		_comboBox = _artidialog displayCtrl BON_ARTY_TYPE;
		lbClear _comboBox;
		//Real cannon
		if (!_isVr) then
		{
			_cannon = MCCMK_artyList param [_index, objNull];
			_allAmmo = magazinesAmmo vehicle _cannon;
			_ammoTypes = [];
			//Make it uniqe array
			{
				if !((_x select 0) in _ammoTypes) then {_ammoTypes pushBack (_x select 0)};
			} foreach _allAmmo;
			{
				_displayname = getText(configFile >> "cfgMagazines" >> _x >> "displayname");
				private _i = _comboBox lbAdd _displayname;
				_comboBox lbsetData [_i, _x];
			} foreach _ammoTypes;
			_comboBox lbSetCurSel 0;
		}
		//Virtual cannon
		else
		{
			private _e = (["list", side player] call MCCMK_fnc_artyBattery) param [(_lb lbValue _index) - 1, []];
			ctrlSetText [BON_ARTY_SHELLSLEFT, format ["Shells left: %1", _e param [2, 0]]];
			private _i = _comboBox lbAdd (_e param [0, ""]);
			_comboBox lbsetData [_i, _e param [1, ""]];
			_comboBox lbSetCurSel 0;
		};
	};
	//Changing the ordnance type
	case (BON_ARTY_TYPE):
	{
		_selectedCannon = lbcursel _lb;
		//Real cannon
		if (_selectedCannon >= 0 && {(_lb lbData _selectedCannon) != "vr"}) then
		{
			_cannon = MCCMK_artyList param [_selectedCannon, objNull];
			_ammo = _ctrl lbData _index;
			//Real ammo
			if (_ammo != "") then
			{
				_allAmmo = magazinesAmmo vehicle _cannon;
				//count ammo
				_shellsleft = 0;
				//Make it uniqe array
				{
					if ((_x select 0) == _ammo) then {_shellsleft = _shellsleft +(_x select 1)};
				} foreach _allAmmo;
				ctrlSetText [BON_ARTY_SHELLSLEFT,format["Shells left: %1",_shellsleft]];
			};
		};
	};
};
true
