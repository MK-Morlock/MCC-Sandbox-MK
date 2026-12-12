params [["_mode", "refresh", [""]], ["_arg", -1]];
disableSerialization;
private _d = findDisplay 999900;
private _fnStop = {
	if (!isNil "MCCMK_artyCam" && {!isNull MCCMK_artyCam}) then {
		MCCMK_artyCam cameraEffect ["TERMINATE", "BACK"];
		detach MCCMK_artyCam;
		camDestroy MCCMK_artyCam;
	};
	MCCMK_artyCam = objNull;
	if (!isNil "MCCMK_artyCamEH") then {removeMissionEventHandler ["EachFrame", MCCMK_artyCamEH]; MCCMK_artyCamEH = nil};
};
if (isNil "MCCMK_artyOrbit") then {MCCMK_artyOrbit = +(profileNamespace getVariable ["MCCMK_artyOrbit", [28, 19, 1]])};
private _fnAim = {
	params ["_v"];
	if (isNull MCCMK_artyCam || {isNull _v}) exitWith {};
	detach MCCMK_artyCam;
	private _r = ((boundingBoxReal _v) select 2) max 3;
	MCCMK_artyCam attachTo [_v, [_r * 2.7] call MCCMK_artyOrbitOff];
	MCCMK_artyCam camSetTarget _v;
	MCCMK_artyCam camCommit 0;
};
MCCMK_artyOrbitOff = {
	params ["_dist", ["_h", -1]];
	MCCMK_artyOrbit params ["_y", "_p", "_z"];
	private _dd = _dist * _z;
	private _o = [_dd * (sin _y) * (cos _p), -_dd * (cos _y) * (cos _p), _dd * (sin _p)];
	if (_h < 0) exitWith {_o};
	[(_o select 0) * (cos _h) + (_o select 1) * (sin _h), -(_o select 0) * (sin _h) + (_o select 1) * (cos _h), _o select 2]
};
switch (_mode) do {
	case "msg": {
		[_arg] call MCCMK_fnc_hint;
		if (!isNull _d) then {(_d displayCtrl 94846) ctrlSetText _arg};
	};
	case "over": {
		if (isNull _d) exitWith {false};
		private _c = _d displayCtrl 94841;
		if (isNull _c || {!ctrlShown _c}) exitWith {false};
		(ctrlPosition _c) params ["_x0", "_y0", "_w", "_h"];
		getMousePosition params ["_mx", "_my"];
		_mx >= _x0 && {_mx <= _x0 + _w} && {_my >= _y0} && {_my <= _y0 + _h}
	};
	case "aim": {
		if (isNil "MCCMK_artyCam" || {isNull MCCMK_artyCam} || {!isNil "MCCMK_artyCamEH"}) exitWith {};
		[missionNamespace getVariable ["MCCMK_artyViewVeh", objNull]] call _fnAim;
	};
	case "close": {
		call _fnStop;
		MCCMK_artyViewVeh = objNull;
	};
	case "init": {
		if (isNull _d) exitWith {};
		MCCMK_artyViewVeh = objNull;
		MCCMK_artyViewSel = "";
		{
			_x params ["_idc", "_key", "_def"];
			private _c = _d displayCtrl _idc;
			_c cbSetChecked (profileNamespace getVariable [_key, _def]);
			_c setVariable ["MCCMK_key", _key];
			_c ctrlAddEventHandler ["CheckedChanged", {
				params ["_c", "_s"];
				profileNamespace setVariable [_c getVariable ["MCCMK_key", ""], _s == 1];
				["refresh"] call MCCMK_fnc_artyView;
			}];
		} forEach [[94843, "MCCMK_artyViewOn", true], [94844, "MCCMK_artyViewNV", false], [94845, "MCCMK_artyProjCam", false]];
		MCCMK_artyOrbitDrag = false;
		_d displayAddEventHandler ["MouseButtonDown", {
			params ["", "_b"];
			if (_b == 1 && {["over"] call MCCMK_fnc_artyView}) then {MCCMK_artyOrbitDrag = true};
		}];
		_d displayAddEventHandler ["MouseButtonUp", {
			params ["", "_b"];
			if (_b == 1 && {MCCMK_artyOrbitDrag}) then {
				MCCMK_artyOrbitDrag = false;
				profileNamespace setVariable ["MCCMK_artyOrbit", +MCCMK_artyOrbit];
			};
		}];
		_d displayAddEventHandler ["MouseMoving", {
			params ["", "_dx", "_dy"];
			if (MCCMK_artyOrbitDrag) then {
				MCCMK_artyOrbit set [0, ((MCCMK_artyOrbit select 0) + _dx * 4) mod 360];
				MCCMK_artyOrbit set [1, (((MCCMK_artyOrbit select 1) - _dy * 3) max -45) min 70];
				["aim"] call MCCMK_fnc_artyView;
			};
		}];
		_d displayAddEventHandler ["MouseZChanged", {
			params ["", "_z"];
			if (["over"] call MCCMK_fnc_artyView) then {
				MCCMK_artyOrbit set [2, (((MCCMK_artyOrbit select 2) * (1 - _z * 0.1)) max 0.2) min 3];
				profileNamespace setVariable ["MCCMK_artyOrbit", +MCCMK_artyOrbit];
				["aim"] call MCCMK_fnc_artyView;
			};
		}];
		["refresh"] call MCCMK_fnc_artyView;
	};
	case "select": {
		private _g = MCCMK_artyList param [_arg, objNull];
		MCCMK_artyViewVeh = if (isNull _g) then {objNull} else {vehicle _g};
		MCCMK_artyViewSel = ["real", "vr"] select (isNull _g);
		if (!isNil "MCCMK_artyCamEH") then {removeMissionEventHandler ["EachFrame", MCCMK_artyCamEH]; MCCMK_artyCamEH = nil};
		if (!isNull MCCMK_artyViewVeh && {!(MCCMK_artyViewVeh getVariable ["MCCMK_artyFiredEH", false])}) then {
			MCCMK_artyViewVeh setVariable ["MCCMK_artyFiredEH", true];
			MCCMK_artyViewVeh addEventHandler ["Fired", {
				params ["_v", "", "", "", "", "", "_proj"];
				if (isNull (findDisplay 999900) || {_v != (missionNamespace getVariable ["MCCMK_artyViewVeh", objNull])}) exitWith {};
				if !(profileNamespace getVariable ["MCCMK_artyProjCam", false]) exitWith {};
				if !(profileNamespace getVariable ["MCCMK_artyViewOn", true]) exitWith {};
				["follow", _proj] call MCCMK_fnc_artyView;
			}];
		};
		["refresh"] call MCCMK_fnc_artyView;
	};
	case "follow": {
		if (isNil "MCCMK_artyCam" || {isNull MCCMK_artyCam} || {isNull _arg}) exitWith {};
		detach MCCMK_artyCam;
		if (!isNil "MCCMK_artyCamEH") then {removeMissionEventHandler ["EachFrame", MCCMK_artyCamEH]};
		MCCMK_artyCam setVariable ["MCCMK_hitAt", -1];
		MCCMK_artyCam setVariable ["MCCMK_exploded", false];
		_arg addEventHandler ["Explode", {
			params ["_p", "_pos"];
			private _cam = missionNamespace getVariable ["MCCMK_artyCam", objNull];
			if (!isNull _cam) then {_cam setVariable ["MCCMK_exploded", true]; _cam setVariable ["MCCMK_lastPos", _pos]};
		}];
		["INFO", "artillery", "projectile cam: following %1 from %2", [typeOf _arg, typeOf MCCMK_artyViewVeh]] call MCC_fnc_log;
		MCCMK_artyCamEH = addMissionEventHandler ["EachFrame", {
			_thisArgs params ["_p", "_veh"];
			private _cam = missionNamespace getVariable ["MCCMK_artyCam", objNull];
			if (isNull _cam || {isNull (findDisplay 999900)}) exitWith {removeMissionEventHandler ["EachFrame", _thisEventHandler]; MCCMK_artyCamEH = nil};
			if (!isNull _p) then {
				private _pp = getPosASLVisual _p;
				private _vel = velocity _p;
				private _hd = if ((vectorMagnitude [_vel select 0, _vel select 1, 0]) > 1) then {((_vel select 0) atan2 (_vel select 1) + 360) mod 360} else {_cam getVariable ["MCCMK_head", 0]};
				_cam setVariable ["MCCMK_head", _hd];
				_cam camSetPos (ASLToAGL (_pp vectorAdd ([25, _hd] call MCCMK_artyOrbitOff)));
				_cam camSetTarget _p;
				_cam camCommit 0;
				_cam setVariable ["MCCMK_lastPos", _pp];
			} else {
				if !(_cam getVariable ["MCCMK_exploded", false]) exitWith {
					removeMissionEventHandler ["EachFrame", _thisEventHandler];
					MCCMK_artyCamEH = nil;
					["refresh"] call MCCMK_fnc_artyView;
				};
				if ((_cam getVariable ["MCCMK_hitAt", -1]) < 0) then {_cam setVariable ["MCCMK_hitAt", time]};
				private _hit = _cam getVariable ["MCCMK_lastPos", getPosASL _cam];
				_cam camSetPos (ASLToAGL (_hit vectorAdd ([96, _cam getVariable ["MCCMK_head", 0]] call MCCMK_artyOrbitOff)));
				_cam camSetTarget (ASLToAGL _hit);
				_cam camCommit 0;
				if ((time - (_cam getVariable ["MCCMK_hitAt", time])) > 15) then {
					_cam setVariable ["MCCMK_hitAt", -1];
					removeMissionEventHandler ["EachFrame", _thisEventHandler];
					MCCMK_artyCamEH = nil;
					["refresh"] call MCCMK_fnc_artyView;
				};
			};
		}, [_arg, MCCMK_artyViewVeh]];
	};
	case "refresh": {
		if (isNull _d) exitWith {call _fnStop};
		private _veh = missionNamespace getVariable ["MCCMK_artyViewVeh", objNull];
		private _on = profileNamespace getVariable ["MCCMK_artyViewOn", true];
		private _pic = _d displayCtrl 94841;
		private _txt = _d displayCtrl 94842;
		if (!_on || {isNull _veh} || {!alive _veh}) exitWith {
			call _fnStop;
			_pic ctrlShow false;
			_txt ctrlShow true;
			_txt ctrlSetText (if (!_on) then {"View off"} else {if (isNull _veh) then {["Select artillery to see it", "No view - batteries are off the map"] select ((missionNamespace getVariable ["MCCMK_artyViewSel", ""]) == "vr")} else {"No view"}});
		};
		if (isNil "MCCMK_artyCam" || {isNull MCCMK_artyCam}) then {
			MCCMK_artyCam = "camera" camCreate (getPos _veh);
			MCCMK_artyCam cameraEffect ["INTERNAL", "BACK", "rendertarget13"];
		};
		if (isNil "MCCMK_artyCamEH") then {[_veh] call _fnAim};
		"rendertarget13" setPiPEffect ([[0], [1]] select (profileNamespace getVariable ["MCCMK_artyViewNV", false]));
		(ctrlPosition _pic) params ["", "", "_w", "_h"];
		private _ratio = ((_w / safezoneW) * (getResolution select 0)) / (((_h / safezoneH) * (getResolution select 1)) max 1);
		_pic ctrlSetText format ["#(argb,512,512,1)r2t(rendertarget13,%1)", _ratio];
		_pic ctrlShow true;
		_txt ctrlShow false;
	};
};
