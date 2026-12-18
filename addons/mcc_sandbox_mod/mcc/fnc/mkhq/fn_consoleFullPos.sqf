/*
	MCCMK_fnc_consoleFullPos - (MK; client) how far a top-level part of the MCC console moves for full screen
	(MCCMK_fnc_consoleFull): [its place [x, y, w, h], its class name, its idc, the edges] -> [dx, dy, dw, dh].
	The edges: [console left, console right, map x, y, w, h, left edge's move, right edge's, top edge's, bottom edge's].
	Each part keeps its place against the edge or corner it belongs to:
	- the backgrounds and the maps stretch;
	- the cog, the full screen button and the cog's panel: the top right corner; Kick, Ban, Logout, Save/Load, Close: the
	  bottom right corner;
	- the top bar: the title and the faction lists (the left third) with the left edge, the rest stays together in the
	  middle; the bottom bar: under the left menu, and the help button, with the left edge, the rest stays together in the
	  middle;
	- over the map: with the map's nearer side; the lowest fifth of the map with its bottom edge, the rest with its top.
*/
params [["_p", [0, 0, 0, 0], [[]]], ["_name", "", [""]], ["_idc", -1, [0]], ["_box", [], [[]]]];
if (count _box < 10) exitWith {[0, 0, 0, 0]};
_box params ["_cx0", "_cx1", "_mx", "_my", "_mw", "_mh", "_dxL", "_dxR", "_dyT", "_dyB"];
_p params ["_x", "_y", "_w", "_h"];
if (_idc == 9002) exitWith {[_dxL, _dyT, _dxR - _dxL, 0]};
if (_idc == 9006) exitWith {[_dxL, _dyB, _dxR - _dxL, 0]};
if (_idc == 9004) exitWith {[_dxL, _dyT, 0, _dyB - _dyT]};
if (_idc == 9005) exitWith {[_dxR, _dyT, 0, _dyB - _dyT]};
if (_idc in [9001, 9000, 9010]) exitWith {[_dxL, _dyT, _dxR - _dxL, _dyB - _dyT]};
private _dxC = (_dxL + _dxR) / 2;
private _right = _idc == 9170 || {(toLower _name) in ["mcc_displaysettingsround", "mcc_displaysettingsicon", "mcc_displaysettingsbtn", "mccmk_fullround", "mccmk_fullicon", "mccmk_fullbtn", "mcc_umkick", "mcc_umban", "mcc_login", "mcc_saveload", "closegeneratorbutton"]};
private _dy = [_dyT, _dyB] select (_y >= _my + 0.8 * _mh);
private _dx = switch (true) do {
	case (_right): {_dxR};
	case ((toLower _name) in ["mcc_helpround", "mcc_helplabel", "mcc_help"]): {_dxL};
	case ((_y + _h / 2) < _my): {[_dxC, _dxL] select (_x < _cx0 + 0.34 * (_cx1 - _cx0))};
	case (_y >= _my + _mh - 0.005 * safezoneH): {[_dxC, _dxL] select ((_x + _w / 2) < _mx)};
	default {[_dxR, _dxL] select ((_x + _w / 2) < (_cx0 + _cx1) / 2)};
};
[_dx, _dy, 0, 0]
