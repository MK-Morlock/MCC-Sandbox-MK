/*
	MCCMK_fnc_artyDesc - (client) (MK) a short line on what a kind of artillery round does, for the fire mission summary:
	[class, off-map battery?] -> text ("" if there is nothing useful to say).
	Off-map batteries (an ammo class from MCC_artilleryTypeArray): a line written for each, plus the blast size from the
	config where it has one. Real guns (a magazine): worked out from the magazine's ammo in the config - the kind of round
	and its blast size.
*/
params [["_cls", ""], ["_vr", false]];
if (_cls == "") exitWith {""};
private _ammo = if (_vr) then {_cls} else {getText (configFile >> "CfgMagazines" >> _cls >> "ammo")};
private _c = configFile >> "CfgAmmo" >> _ammo;
private _blast = {
	params ["_cfg"];
	private _r = getNumber (_cfg >> "indirectHitRange");
	if (_r > 0) then {format ["full blast within about %1 m", round _r]} else {""}
};

if (_vr) exitWith {
	private _b = if (isClass _c) then {[_c] call _blast} else {""};
	private _w = switch (_ammo) do {
		case "GrenadeHand": {"Bursts about 100 m above the target and scatters 15 small anti-personnel bomblets - best against troops in the open"};
		case "Sh_120mm_HE_Tracer_Red": {"120 mm high-explosive shell"};
		case "Sh_155mm_AMOS": {"155 mm high-explosive shell"};
		case "Mo_cluster_AP": {"One small anti-personnel bomblet per shell"};
		case "Mine_155mm_AMOS_range": {"Drops a mine on the target area, one per shell"};
		case "Bo_GBU12_LGB": {"500 lb bomb (GBU-12) - with the LASER spread it drops on your laser mark"};
		case "Sh_82mm_AMOS": {"82 mm high-explosive mortar round"};
		case "Fire_82mm_AMOS": {"82 mm incendiary mortar round"};
		case "Smoke_120mm_AMOS_White";
		case "Smoke_82mm_AMOS_White": {"White smoke screen over the target - hides movement"};
		case "G_40mm_SmokeGreen": {"Green smoke to mark the target"};
		case "G_40mm_SmokeRed": {"Red smoke to mark the target"};
		case "F_40mm_White": {"White flare that lights up the area at night"};
		case "F_40mm_Green": {"Green flare, for signalling or light at night"};
		case "F_40mm_Red": {"Red flare, for signalling or light at night"};
		default {""};
	};
	if (_w != "" && {_b != ""} && {_ammo in ["Sh_120mm_HE_Tracer_Red", "Sh_155mm_AMOS", "Mo_cluster_AP", "Bo_GBU12_LGB", "Sh_82mm_AMOS", "Fire_82mm_AMOS"]}) then {_w = _w + " - " + _b};
	_w
};

// a real gun's magazine
if (!isClass _c) exitWith {""};
private _sim = toLower getText (_c >> "simulation");
private _subE = _c >> "submunitionAmmo";
private _sub = if (isText _subE) then {getText _subE} else {if (isArray _subE) then {(getArray _subE) param [0, ""]} else {""}};
if !(_sub isEqualType "") then {_sub = ""};
private _sc = configFile >> "CfgAmmo" >> _sub;
private _ssim = if (_sub != "" && {isClass _sc}) then {toLower getText (_sc >> "simulation")} else {""};
private _smoke = ["shotsmoke", "shotsmokex"];
call {
	if (_sim == "shotilluminating" || {_ssim == "shotilluminating"}) exitWith {"Flare - lights up the area"};
	if (_sim in _smoke || {_ssim in _smoke}) exitWith {"Smoke - a smoke screen over the target"};
	if (_ssim == "shotmine") exitWith {"Mines - scatters mines over the target area"};
	if (getNumber (_c >> "laserLock") == 1 || {_sub != "" && {getNumber (_sc >> "laserLock") == 1}}) exitWith {
		private _b = [_c] call _blast;
		if (_b == "" && {_sub != ""} && {isClass _sc}) then {_b = [_sc] call _blast};
		private _t = "Laser-guided - steers onto a laser mark near the target";
		if (_b != "") then {_t + " - " + _b} else {_t}
	};
	if (_ssim == "shotmissile") exitWith {
		private _t = "Guided - homes onto a target near the aim point";
		if (([_sc] call _blast) != "") then {_t + " - " + ([_sc] call _blast)} else {_t}
	};
	if (_sub != "" && {isClass _sc}) exitWith {
		private _t = "Cluster - scatters bomblets over the target area";
		if (([_sc] call _blast) != "") then {_t + " - each bomblet " + ([_sc] call _blast)} else {_t}
	};
	if (([_c] call _blast) != "") exitWith {"High explosive - " + ([_c] call _blast)};
	""
}
