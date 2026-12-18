//(MK) feature on in this mission: All missions / Only in MCC missions / Off
params ["_var", ["_def", 1]];
switch (((missionNamespace getVariable [_var, _def]) max 0) min 2) do {
	case 0: {true};
	case 1: {call MCCMK_fnc_mccActive};
	default {false};
}
