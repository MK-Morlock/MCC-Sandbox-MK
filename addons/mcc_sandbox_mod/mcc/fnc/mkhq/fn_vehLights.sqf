params [["_mode", ""], ["_v", objNull], ["_on", false]];

private _fnMode = {
	params ["_v"];
	private _m = _v getVariable ["MCCMK_lights", ""];
	if (!(_m isEqualType "") || {!(_m in ["parked", "drl"])}) then {_m = ""};
	_m
};
private _fnSet = {
	params ["_v", "_s"];
	private _d = driver _v;
	_v setVariable ["MCCMK_lightsSet", _s];
	if (_s == "ai") then {
		_v enableAI "LIGHTS";
		if (!isNull _d) then { _d enableAI "LIGHTS"; };
	} else {
		_v disableAI "LIGHTS";
		if (!isNull _d) then { _d disableAI "LIGHTS"; };
		_v setPilotLight (_s == "on");
	};
};
private _fnDrl = {
	params ["_v"];
	sunOrMoon > 0 && {(behaviour (driver _v)) in ["SAFE", "AWARE"]}
};
private _fnWait = { ((missionNamespace getVariable ["MCCMK_vehLightsDelay", 2]) max 0) * 60 };
private _fnOurs = {
	params ["_v"];
	!isNull _v && {alive _v} && {local _v} && {(_v getVariable ["MCCMK_lightsEH", -1]) >= 0} && {!isPlayer (driver _v)} && {([_v] call _fnMode) != ""}
};

switch (_mode) do {
	case "apply": {
		if !(_on isEqualType "" && {_on in ["parked", "drl"]}) exitWith {};
		private _vehs = switch (true) do {
			case (_v isEqualType objNull): {[_v]};
			case (_v isEqualType grpNull): {private _a = (units _v) apply {vehicle _x}; _a arrayIntersect _a};
			default {[]};
		};
		{
			if (!isNull _x && {(_x isKindOf "LandVehicle") || {_x isKindOf "Ship"}}) then {
				_x setVariable ["MCCMK_lights", _on, true];
				["add", _x] call MCCMK_fnc_vehLights;
			};
		} forEach _vehs;
	};

	case "add": {
		if (isNull _v || {!local _v} || {!((_v isKindOf "LandVehicle") || {_v isKindOf "Ship"})} || {([_v] call _fnMode) == ""}) exitWith {};
		private _old = _v getVariable ["MCCMK_lightsEH", -1];
		if (_old >= 0) then { _v removeEventHandler ["Engine", _old]; };
		private _id = _v addEventHandler ["Engine", { params ["_veh", "_state"]; ["engine", _veh, _state] call MCCMK_fnc_vehLights; }];
		_v setVariable ["MCCMK_lightsEH", _id];
		_v setVariable ["MCCMK_lightsGen", (_v getVariable ["MCCMK_lightsGen", 0]) + 1];
		if (!isEngineOn _v) then { [_v, "off"] call _fnSet; };
		private _loop = (_v getVariable ["MCCMK_lightsLoop", 0]) + 1;
		_v setVariable ["MCCMK_lightsLoop", _loop];
		[_v, _loop] spawn {
			params ["_v", "_loop"];
			while {!isNull _v && {alive _v} && {(_v getVariable ["MCCMK_lightsLoop", 0]) == _loop} && {(_v getVariable ["MCCMK_lightsEH", -1]) >= 0}} do {
				sleep 5;
				["tick", _v] call MCCMK_fnc_vehLights;
			};
		};
		["DEBUG", "vehLights", "%1 - spawn lights %2", [typeOf _v, _v getVariable ["MCCMK_lights", ""]]] call MCC_fnc_log;
	};

	case "remove": {
		if (isNull _v) exitWith {};
		private _old = _v getVariable ["MCCMK_lightsEH", -1];
		if (_old < 0) exitWith {};
		_v removeEventHandler ["Engine", _old];
		_v setVariable ["MCCMK_lightsEH", -1];
		_v setVariable ["MCCMK_lightsGen", (_v getVariable ["MCCMK_lightsGen", 0]) + 1];
		_v setVariable ["MCCMK_lightsLoop", (_v getVariable ["MCCMK_lightsLoop", 0]) + 1];
		_v setVariable ["MCCMK_lights", "", true];
		_v enableAI "LIGHTS";
		if (!isNull (driver _v)) then { (driver _v) enableAI "LIGHTS"; };
		["DEBUG", "vehLights", "%1 - spawn lights handed over (Zeus lights)", [typeOf _v]] call MCC_fnc_log;
	};

	case "engine": {
		if !([_v] call _fnOurs) exitWith {};
		private _gen = (_v getVariable ["MCCMK_lightsGen", 0]) + 1;
		_v setVariable ["MCCMK_lightsGen", _gen];
		if (_on) then {
			_v setVariable ["MCCMK_lightsStop", -1];
			[_v, ["ai", "on"] select ((([_v] call _fnMode) == "drl") && {[_v] call _fnDrl})] call _fnSet;
		} else {
			[_v, _gen, call _fnWait] spawn {
				params ["_v", "_gen", "_wait"];
				sleep _wait;
				if (isNull _v || {(_v getVariable ["MCCMK_lightsGen", 0]) != _gen}) exitWith {};
				["timeout", _v] call MCCMK_fnc_vehLights;
			};
		};
	};

	case "timeout": {
		if !([_v] call _fnOurs) exitWith {};
		if (isEngineOn _v) exitWith {};
		[_v, "off"] call _fnSet;
	};

	case "tick": {
		if !([_v] call _fnOurs) exitWith {};
		if (!isEngineOn _v) exitWith {};
		private _cur = _v getVariable ["MCCMK_lightsSet", ""];
		if ((abs (speed _v)) < 2) then {
			private _since = _v getVariable ["MCCMK_lightsStop", -1];
			if (_since < 0) then { _v setVariable ["MCCMK_lightsStop", time]; _since = time; };
			if ((time - _since) >= (call _fnWait) && {_cur != "off"}) then {
				[_v, "off"] call _fnSet;
				["DEBUG", "vehLights", "%1 stopped with its engine running for %2 s - lights off", [typeOf _v, round (time - _since)]] call MCC_fnc_log;
			};
		} else {
			_v setVariable ["MCCMK_lightsStop", -1];
			private _drl = ([_v] call _fnMode) == "drl";
			private _want = ["ai", "on"] select (_drl && {[_v] call _fnDrl});
			if (_cur != _want) then {
				[_v, _want] call _fnSet;
				if (_drl) then { ["DEBUG", "vehLights", "%1 DRL - %2 (driver %3)", [typeOf _v, ["Arma's driver decides", "lights on"] select (_want == "on"), behaviour (driver _v)]] call MCC_fnc_log; };
			};
		};
	};
};
