/*
	MCCMK_fnc_evacLandingIndex - (client) the Evac insertion chosen in a list, as the number the Evac goes by, read from its
	TEXT: [list idc] -> 0 Land (engine on), 1 Land, 2 Precise Move, 3 Helocasting, 4 Smoke Signal, 5 Fast-Rope,
	6 Precise Landing (not offered in the lists), 7 Paradrop, 8 RTB, 9 Rope extraction, 10 Water landing (engine on), 11 Water landing (engine off),
	12 Infil, 13 Exfil, 14 Sling load, 15 Sling load drop, 16 Move (Land and Precise Move looked up under their old names,
	Free Landing and Hover).
	(The lists differ between the consoles and the vehicle types - their positions don't match these numbers.)
*/
params [["_idc", 43]];
private _t = lbText [_idc, lbCurSel _idc];
if (_t == "Precise Move") then {_t = "Hover"};
if (_t == "Land") then {_t = "Free Landing (engine off)"};
if (_t == "Land (engine on)") then {_t = "Free Landing (engine on)"};
private _i = ["Free Landing (engine on)", "Free Landing (engine off)", "Hover", "Helocasting(Water)", "Smoke Signal", "Fast-Rope", "Precise Landing", "Paradrop", "RTB", "Rope extraction", "Water landing (engine on)", "Water landing (engine off)", "Infil", "Exfil", "Sling load", "Sling load drop", "Move"] find _t;
if (_i < 0) then {lbCurSel _idc} else {_i}
