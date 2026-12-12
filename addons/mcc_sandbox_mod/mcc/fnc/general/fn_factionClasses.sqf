params [["_faction", "", [""]]];
private _key = "MCC_factionClasses_" + toLower _faction;
private _cached = uiNamespace getVariable _key;
if (!isNil "_cached") exitWith {_cached};

private _cond = if (toLower _faction == "all") then {"getNumber (_x >> 'scope') == 2"} else {
	format ["getNumber (_x >> 'scope') == 2 && {toLower getText (_x >> 'faction') == '%1'}", toLower _faction]
};
private _classes = _cond configClasses (configFile >> "CfgVehicles");
uiNamespace setVariable [_key, _classes];
_classes
