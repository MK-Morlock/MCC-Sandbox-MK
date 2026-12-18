//(MK) the search and filter boxes (MCC console faction search, 3D editor Search / Type / Class filters): true when a word
// in the name starts with the text typed - "men" finds "Men" and "Groups: Mechanized..." words, not "Environment".
// [name, text (lower case)]; an empty text matches everything
params [["_name", "", [""]], ["_txt", "", [""]]];
if (_txt == "") exitWith {true};
private _n = toLower _name;
if ((_n find _txt) == 0) exitWith {true};
private _seps = " ():-/[],._";
private _ok = false;
for "_i" from 1 to ((count _n) - 1) do {
	if (((_seps find (_n select [_i - 1, 1])) >= 0) && {((_n select [_i]) find _txt) == 0}) exitWith {_ok = true};
};
_ok
