/*
	(MK) MCCMK_fnc_mwDeleteMissions - (client, scheduled) the Mission Generator's Delete Missions: a panel of the generated
	missions (MCCMK_fnc_deleteZonePanel "missions"); the ticked ones are deleted as with Delete Missions - only what belongs
	to them, their zones too, no message or rewards (MCC_fnc_generatedMissions "delete").
*/
if ((missionNamespace getVariable ["MCCMK_genZones", []]) isEqualTo []) exitWith {["No generated missions to delete"] call MCCMK_fnc_hint};
private _ids = [[], "missions"] call MCCMK_fnc_deleteZonePanel;
if (_ids isEqualTo []) exitWith {};
{["delete", [_x]] remoteExec ["MCC_fnc_generatedMissions", 2]} forEach _ids;
[format ["%1 mission%2 deleted", count _ids, ["s", ""] select (count _ids == 1)]] call MCCMK_fnc_hint;
//(the zone list once the server has sent the zones' new state)
sleep 1.5;
["fill"] call MCC_fnc_zoneList;
