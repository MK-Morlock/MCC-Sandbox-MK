#define MCC_EVAC_SELECTED 42
disableSerialization;
private _evac = [];
private _evacVehicles = [];
params ["_type"];
_evacVehicles = missionNamespace getvariable [format ["MCC_evacVehicles_%1", call MCC_fnc_evacSide],[]];
if ((lbCurSel MCC_EVAC_SELECTED) < 0 || {(lbCurSel MCC_EVAC_SELECTED) >= count _evacVehicles}) exitWith {};
_evac = _evacVehicles select (lbCurSel MCC_EVAC_SELECTED);

switch (_type) do
{
	case 0:
	{
		if (!alive driver _evac) exitWith {};
		["pilot deleted"] call MCCMK_fnc_hint;
	};
	case 1:
	{
		//(MK) Res. Crew: the driver and every seat MCC crewed (MCCMK_evacCrewSeats) whose man is dead or gone
		private _n = ([0, 1] select (!alive driver _evac)) + ({private _tu = _evac turretUnit _x; !alive _tu && {!isPlayer _tu}} count (_evac getVariable ["MCCMK_evacCrewSeats", []]));
		[["The crew are all alive", format ["%1 crew revived", _n]] select (_n > 0)] call MCCMK_fnc_hint;
	};
	case 2:
	{
		if (!alive _evac) exitWith {};
		["Pilot & Chopper deleted"] call MCCMK_fnc_hint;
	};

};

if (MCC_capture_state) then
{
	MCC_capture_var = MCC_capture_var + FORMAT ['
						[%1, objectFromNetId "%2"] remoteExec ["MCC_fnc_evacDelete", 2, false];
						'
						,_type
						,netId _evac
						];
}
else
{
	[_type, _evac] remoteExec ["MCC_fnc_evacDelete", 2, false];
};
;

