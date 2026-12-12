private "_uav";
params [["_mode", 0]];
private _seat = if (_mode isEqualType "") then {toLower _mode} else {"gunner"};

if (isnil "MCC_ConolseUAV") exitWith {};
if (!alive MCC_ConolseUAV) exitWith {};
if (_seat == "gunner" && {count (allTurrets [MCC_ConolseUAV, false]) == 0}) then {_seat = "pilot"};

MCC_consoleTakingControl = true;
while {dialog} do {closeDialog 0};

_uav = MCC_ConolseUAV;
player connectTerminalToUAV _uav;
player action [["SwitchToUAVGunner", "SwitchToUAVDriver"] select (_seat == "pilot"), _uav];
[_uav] spawn {
	params ["_u"];
	private _t = time + 10;
	waitUntil {sleep 0.2; ((UAVControl _u) find player) >= 0 || {time > _t} || {!alive _u}};
	if (((UAVControl _u) find player) >= 0) then {
		while {dialog} do {closeDialog 0};
		waitUntil {sleep 0.5; !alive _u || {((UAVControl _u) find player) < 0}};
	};
	MCC_consoleTakingControl = false;
	sleep 0.5;
	if (!dialog && {alive player}) then {[nil, nil, nil, [0]] execVM format ["%1mcc\general_scripts\console\conoleOpenMenu.sqf", MCC_path]};
};

/*
player remoteControl gunner _uav;
gunner _uav switchCamera "Internal";
player remoteControl gunner _uav;
*/