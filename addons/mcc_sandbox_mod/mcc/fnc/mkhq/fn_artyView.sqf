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
		} forEach [[94843, "MCCMK_artyViewOn", true], [94844, "MCCMK_artyViewNV", false], [94845, "MCCMK_artyProjCam", false], [94847, "MCCMK_artyChatter", true]];
		MCCMK_artyOrbitDrag = false;
		_d displayAddEventHandler ["MouseButtonDown", {
			params ["", "_b"];
			if (_b == 1 && {["over"] call MCCMK_fnc_artyView}) then {MCCMK_artyOrbitDrag = true};
			//(MK) a left click on the picture: back to the gun, whatever it was showing
			if (_b == 0 && {["over"] call MCCMK_fnc_artyView}) then {["back"] call MCCMK_fnc_artyView};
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
			//(MK) while it shows an impact: round the impact instead (MCCMK_holdOrbit, the "follow" case)
			if (MCCMK_artyOrbitDrag && {!isNil "MCCMK_artyCam"} && {!isNull MCCMK_artyCam} && {(missionNamespace getVariable ["MCCMK_cam_hitAt", -1]) >= 0}) exitWith {
				(missionNamespace getVariable ["MCCMK_cam_holdOrbit", [0, 30, 30]]) params ["_hy", "_hp", "_hd"];
				missionNamespace setVariable ["MCCMK_cam_holdOrbit", [(_hy + _dx * 4) mod 360, ((_hp - _dy * 3) max 5) min 85, _hd]];
			};
			if (MCCMK_artyOrbitDrag) then {
				MCCMK_artyOrbit set [0, ((MCCMK_artyOrbit select 0) + _dx * 4) mod 360];
				MCCMK_artyOrbit set [1, (((MCCMK_artyOrbit select 1) - _dy * 3) max -45) min 70];
				["aim"] call MCCMK_fnc_artyView;
			};
		}];
		_d displayAddEventHandler ["MouseZChanged", {
			params ["", "_z"];
			if ((["over"] call MCCMK_fnc_artyView) && {!isNil "MCCMK_artyCam"} && {!isNull MCCMK_artyCam} && {(missionNamespace getVariable ["MCCMK_cam_hitAt", -1]) >= 0}) exitWith {
				(missionNamespace getVariable ["MCCMK_cam_holdOrbit", [0, 30, 30]]) params ["_hy", "_hp", "_hd"];
				missionNamespace setVariable ["MCCMK_cam_holdOrbit", [_hy, _hp, ((_hd * (1 - _z * 0.1)) max 5) min 150]];
			};
			if (["over"] call MCCMK_fnc_artyView) then {
				MCCMK_artyOrbit set [2, (((MCCMK_artyOrbit select 2) * (1 - _z * 0.1)) max 0.2) min 3];
				profileNamespace setVariable ["MCCMK_artyOrbit", +MCCMK_artyOrbit];
				["aim"] call MCCMK_fnc_artyView;
			};
		}];
		MCCMK_artyShots = [];
		//(MK) on this screen's maps only (normal and contour): the selected gun's range rings for the selected ammo
		// (MCCMK_fnc_artyRange) and a red cross where each shot in the air will land, with the seconds left
		{
			private _m = _d displayCtrl _x;
			if (!isNull _m) then {
				_m ctrlAddEventHandler ["Draw", {
					params ["_m"];
					(missionNamespace getVariable ["MCCMK_artyRange", []]) params [["_v", objNull], ["_mn", 0], ["_mx", 0]];
					if (!isNull _v && {alive _v} && {_mx > 0}) then {
						private _p = getPosVisual _v;
						private _c = [0.85, 0.15, 0.1, 0.9];
						private _fm = {params ["_r"]; if (_r >= 1000) then {format ["%1 km", (round (_r / 100)) / 10]} else {format ["%1 m", round _r]}};
						_m drawEllipse [_p, _mx, _mx, 0, _c, ""];
						_m drawIcon ["#(argb,8,8,3)color(0,0,0,0)", _c, _p getPos [_mx, 0], 1, 1, 0, format ["Max range %1", [_mx] call _fm], 2, 0.04, "RobotoCondensed", "center"];
						if (_mn > 1) then {
							_m drawEllipse [_p, _mn, _mn, 0, _c, ""];
							_m drawIcon ["#(argb,8,8,3)color(0,0,0,0)", _c, _p getPos [_mn, 0], 1, 1, 0, format ["Min range %1", [_mn] call _fm], 2, 0.04, "RobotoCondensed", "center"];
						};
					};
					private _imp = (missionNamespace getVariable ["MCCMK_artyImpacts", []]) select {!isNull (_x select 2)};
					MCCMK_artyImpacts = _imp;
					{
						_x params ["_pos", "_t"];
						_m drawIcon ["\A3\ui_f\data\map\markers\military\destroy_CA.paa", [0.9, 0.1, 0.1, 1], _pos, 24, 24, 0, if (_t < 0) then {"Impact"} else {format ["Impact %1s", (ceil (_t - time)) max 0]}, 1, 0.045, "RobotoCondensed", "right"];
					} forEach _imp;
					["draw", _m] call MCCMK_fnc_mapMarks;	//(MK) the ruler line and the off-map batteries' crosses
				}];
			};
		} forEach [9120, 9130];
		["refresh"] call MCCMK_fnc_artyView;
	};
	case "hook": {
		//(MK) a gun's shots seen by this screen: the follow camera and the impact crosses (MCC_fnc_consoleFireArtillery
		// hooks every gun it orders to fire; "select" the one shown)
		if (isNull _arg || {_arg getVariable ["MCCMK_artyFiredEH", false]}) exitWith {};
		_arg setVariable ["MCCMK_artyFiredEH", true];
		_arg addEventHandler ["Fired", {["fired", _this] call MCCMK_fnc_artyView}];
	};
	case "fired": {
		_arg params ["_v", "", "", "", "", "_mag", "_proj"];
		if (isNull _proj) exitWith {};
		//(MK) shells and rockets only - not a machine gun on the same vehicle
		if !((toLower getText (configFile >> "CfgAmmo" >> typeOf _proj >> "simulation")) in ["shotshell", "shotrocket", "shotmissile", "shotsubmunitions"]) exitWith {};
		// the cross where it lands (the point its fire order aimed at), with the flight time the game works out
		//(MK) only the shots its fire order asked for (MCCMK_artyAimLeft: ammo, rounds left) - not the crew's own fighting after
		private _aLeft = _v getVariable ["MCCMK_artyAimLeft", ["", 0]];
		private _aim = if ((_aLeft select 0) == _mag && {(_aLeft select 1) > 0}) then {_v getVariable ["MCCMK_artyAim", []]} else {[]};
		if (_aim isNotEqualTo []) then {
			_v setVariable ["MCCMK_artyAimLeft", [_mag, (_aLeft select 1) - 1]];
			//(MK) an ADJUSTMENT round: where it lands is where the corrections start from ("adjLanded")
			if (_v getVariable ["MCCMK_artyAdjust", false]) then {
				_v setVariable ["MCCMK_artyAdjust", false];
				_proj addEventHandler ["Explode", {["adjLanded", _this] call MCCMK_fnc_artyView}];
				_proj addEventHandler ["SubmunitionCreated", {["adjSub", _this] call MCCMK_fnc_artyView}];
			};
			private _eta = _v getArtilleryETA [_aim, _mag];
			if (!isNull _d) then {MCCMK_artyImpacts = (missionNamespace getVariable ["MCCMK_artyImpacts", []]) + [[_aim, [-1, time + _eta] select (_eta > 0), _proj]]};
			//(MK) the main map's cross for the side's players with a GPS (MCCMK_fnc_mapMarks) - sent with this screen closed too
			if (_eta > 0) then {["gmark", [_aim, (if (isMultiplayer) then {serverTime} else {time}) + _eta, getText (configFile >> "CfgVehicles" >> typeOf _v >> "displayName")]] remoteExec ["MCCMK_fnc_mapMarks", playerSide]};
		};
		if (isNull _d) exitWith {};
		if !(profileNamespace getVariable ["MCCMK_artyProjCam", false]) exitWith {};
		if !(profileNamespace getVariable ["MCCMK_artyViewOn", true]) exitWith {};
		// the first shot is followed; later ones wait their turn (taken after the 15 s on the impact)
		MCCMK_artyShots = ((missionNamespace getVariable ["MCCMK_artyShots", []]) select {!isNull _x}) + [_proj];
		if (isNil "MCCMK_artyCamEH") then {["follow", _proj] call MCCMK_fnc_artyView};
	};
	case "adjLanded": {
		//(MK) an ADJUSTMENT round from your own gun has landed (one that opens high up waits for its warhead): the point the
		// corrections start from at the next Confirm, as with the off-map batteries' smoke round; the correction boxes to 0
		_arg params ["_p", "_pos"];
		if (((_pos select 2) - ((getTerrainHeightASL _pos) max 0)) > 20) exitWith {};
		player setVariable ["Arti_adj_splashpos", [_pos select 0, _pos select 1, 0], false];
		arty_xcorrection = 0;
		arty_ycorrection = 0;
		ctrlSetText [999918, "0"];
		ctrlSetText [999919, "0"];
		["msg", "Adjustment round landed - set the corrections from there, Confirm, then fire FOR EFFECT"] call MCCMK_fnc_artyView;
	};
	case "adjSub": {
		_arg params ["", "_s"];
		if (isNull _s) exitWith {};
		_s addEventHandler ["Explode", {["adjLanded", _this] call MCCMK_fnc_artyView}];
	};
	case "back": {
		if (!isNil "MCCMK_artyCamEH") then {removeMissionEventHandler ["EachFrame", MCCMK_artyCamEH]; MCCMK_artyCamEH = nil};
		["refresh"] call MCCMK_fnc_artyView;
	};
	case "select": {
		private _g = MCCMK_artyList param [_arg, objNull];
		MCCMK_artyViewVeh = if (isNull _g) then {objNull} else {vehicle _g};
		MCCMK_artyViewSel = ["real", "vr"] select (isNull _g);
		if (!isNil "MCCMK_artyCamEH") then {removeMissionEventHandler ["EachFrame", MCCMK_artyCamEH]; MCCMK_artyCamEH = nil};
		["hook", MCCMK_artyViewVeh] call MCCMK_fnc_artyView;
		["refresh"] call MCCMK_fnc_artyView;
	};
	case "follow": {
		if (isNil "MCCMK_artyCam" || {isNull MCCMK_artyCam} || {isNull _arg}) exitWith {};
		detach MCCMK_artyCam;
		if (!isNil "MCCMK_artyCamEH") then {removeMissionEventHandler ["EachFrame", MCCMK_artyCamEH]};
		MCCMK_artyShots = (missionNamespace getVariable ["MCCMK_artyShots", []]) - [_arg];
		missionNamespace setVariable ["MCCMK_cam_hitAt", -1];
		missionNamespace setVariable ["MCCMK_cam_lastPos", getPosASL _arg];
		//(MK) the camera's state is kept here, not on the camera: the game keeps no values stored on a camera, so they came
		// back empty every frame and the camera chased its own position (it flew off along the ground or up into the sky)
		//(MK) the moment it hits: the game's report of the hit, the explosion or a bounce (a shell or rocket can skid on
		// before it is gone - the camera followed it along the ground)
		MCCMK_cam_proj = _arg;
		MCCMK_cam_hitWhy = "";
		//(MK) a rocket or shell that opens in the air and lets out a warhead or bomblets (the Sandstorm's 230 mm opens
		// about 400 m up): the camera follows the first one down instead of stopping where it opened
		MCCMK_cam_sub = objNull;
		_arg addEventHandler ["SubmunitionCreated", {
			params ["_p", "_s"];
			if (_p isEqualTo (missionNamespace getVariable ["MCCMK_cam_proj", objNull]) && {isNull (missionNamespace getVariable ["MCCMK_cam_sub", objNull])}) then {MCCMK_cam_sub = _s};
		}];
		{_arg addEventHandler [_x, {if ((_this select 0) isEqualTo (missionNamespace getVariable ["MCCMK_cam_proj", objNull])) then {MCCMK_cam_hitWhy = "hit reported"}}]} forEach ["HitPart", "Explode", "Deflected"];
		MCCMK_artyCamEH = addMissionEventHandler ["EachFrame", {
			_thisArgs params ["_p"];
			private _cam = missionNamespace getVariable ["MCCMK_artyCam", objNull];
			if (isNull _cam || {isNull (findDisplay 999900)}) exitWith {removeMissionEventHandler ["EachFrame", _thisEventHandler]; MCCMK_artyCamEH = nil};
			if ((missionNamespace getVariable ["MCCMK_cam_hitAt", -1]) < 0 && {!isNull (missionNamespace getVariable ["MCCMK_cam_sub", objNull])}) exitWith {
				private _s = MCCMK_cam_sub;
				["follow", _s] call MCCMK_fnc_artyView;
			};
			//(MK) hit: the game reported it, it is within 2 m of the ground on the way down, or it is gone - from then on the
			// camera holds there, even if the round skids on
			if ((missionNamespace getVariable ["MCCMK_cam_hitAt", -1]) < 0 && {!isNull _p} && {(missionNamespace getVariable ["MCCMK_cam_hitWhy", ""]) == ""}) then {
				private _pv = getPosASLVisual _p;
				if (((velocity _p) select 2) < 0 && {((_pv select 2) - ((getTerrainHeightASL _pv) max 0)) < 2}) then {MCCMK_cam_hitWhy = "within 2 m of the ground"};
			};
			if ((missionNamespace getVariable ["MCCMK_cam_hitAt", -1]) < 0 && {!isNull _p} && {(missionNamespace getVariable ["MCCMK_cam_hitWhy", ""]) == ""}) then {
				private _pp = getPosASLVisual _p;
				private _vel = velocity _p;
				//(MK) straight behind it along its line of flight, 10 m back and 2 m up (never under the ground)
				private _back = if ((vectorMagnitude _vel) > 1) then {vectorNormalized _vel} else {missionNamespace getVariable ["MCCMK_cam_backDir", [0, 1, 0]]};
				missionNamespace setVariable ["MCCMK_cam_backDir", _back];
				private _cp = (_pp vectorDiff (_back vectorMultiply 10)) vectorAdd [0, 0, 2];
				_cp set [2, (_cp select 2) max (((getTerrainHeightASL _cp) max 0) + 1)];
				_cam camSetPos (ASLToAGL _cp);
				_cam camSetTarget _p;
				_cam camCommit 0;
				missionNamespace setVariable ["MCCMK_cam_lastPos", _pp];
			} else {
				//(MK) it has come down: 15 s on where it landed - whether or not the game reported the explosion (when it
				// didn't, the camera went straight back to the gun). It starts 25 m away on the side it was as the shot hit,
				// at least 45 degrees up, looking at the ground there; right-drag orbits round it and the mouse wheel zooms
				private _hit = missionNamespace getVariable ["MCCMK_cam_lastPos", getPosASL _cam];
				private _gnd = [_hit select 0, _hit select 1, (getTerrainHeightASL _hit) max 0];
				if ((missionNamespace getVariable ["MCCMK_cam_hitAt", -1]) < 0) then {
					missionNamespace setVariable ["MCCMK_cam_hitAt", time];
					private _rel = (getPosASL _cam) vectorDiff _gnd;
					private _len = 25;
					missionNamespace setVariable ["MCCMK_cam_holdOrbit", [(_rel select 0) atan2 (_rel select 1), ((asin (((_rel select 2) / ((vectorMagnitude _rel) max 0.1)) max -1 min 1)) max 45) min 85, _len]];
				};
				(missionNamespace getVariable ["MCCMK_cam_holdOrbit", [0, 30, 30]]) params ["_hy", "_hp", "_hd"];
				_cam camSetPos (ASLToAGL (_gnd vectorAdd [_hd * (cos _hp) * (sin _hy), _hd * (cos _hp) * (cos _hy), _hd * (sin _hp)]));
				_cam camSetTarget (ASLToAGL _gnd);
				_cam camCommit 0;
				if ((time - (missionNamespace getVariable ["MCCMK_cam_hitAt", time])) > 15) then {
					missionNamespace setVariable ["MCCMK_cam_hitAt", -1];
					removeMissionEventHandler ["EachFrame", _thisEventHandler];
					MCCMK_artyCamEH = nil;
					// then the shot still in the air nearest to that impact, or back to the gun
					private _left = (missionNamespace getVariable ["MCCMK_artyShots", []]) select {!isNull _x};
					MCCMK_artyShots = _left;
					if (_left isEqualTo []) then {["refresh"] call MCCMK_fnc_artyView} else {
						private _at = ASLToAGL _hit;
						private _next = _left select 0;
						{if ((_x distance2D _at) < (_next distance2D _at)) then {_next = _x}} forEach _left;
						["follow", _next] call MCCMK_fnc_artyView;
					};
				};
			};
		}, [_arg]];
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
