//(MK) the garage's "this spawn only" looks this machine knows of (MCCMK_garageNextLocal, kept for the 3D editor's preview -
// the server's own are in MCCMK_garageNext): the ones for the classes just spawned from here are used up, as on the
// server. [class, array of classes or group config]
params [["_what", ""]];
if (isNil "MCCMK_garageNextLocal") exitWith {};
private _cls = switch (true) do {
	case (_what isEqualType ""): {if (isClass (configFile >> "CfgVehicles" >> _what)) then {[_what]} else {
		if ((_what find ">>") < 0) exitWith {[]};
		private _c = call compile _what;
		if (!isNil "_c" && {_c isEqualType configNull}) then {(configProperties [_c, "isClass _x"]) apply {getText (_x >> "vehicle")}} else {[]}}};
	case (_what isEqualType configNull): {(configProperties [_what, "isClass _x"]) apply {getText (_x >> "vehicle")}};
	case (_what isEqualType []): {_what select {_x isEqualType ""}};
	default {[]};
};
{MCCMK_garageNextLocal deleteAt (toLower _x)} forEach _cls;
