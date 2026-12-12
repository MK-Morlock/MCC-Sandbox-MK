params [["_ctrl", controlNull, [controlNull]]];
if (isNull _ctrl) exitWith {};
for "_i" from 0 to ((lbSize _ctrl) - 1) do {
	switch (_ctrl lbText _i) do {
		case "Infil": {_ctrl lbSetTooltip [_i, "Lands at the point and holds there under fire until every\npassenger is out, then flies back to its start.\nAnyone aboard can use Take off to leave early."]};
		case "Move": {_ctrl lbSetTooltip [_i, "Flies to the point and holds there at the flight height.\nIt carries a sling load with it."]};
		case "Sling load": {_ctrl lbSetTooltip [_i, "Click near the cargo, then pick it from the list. The\nhelicopter hooks it up and holds in a hover for orders."]};
		case "Sling load drop": {_ctrl lbSetTooltip [_i, "Click where the slung load is to be set down. The\nhelicopter sets it down there and holds in a hover."]};
		case "Exfil": {_ctrl lbSetTooltip [_i, "Lands at the point and holds there under fire until someone\naboard uses Take off, then flies back to its start.\nA new order releases it at any time."]};
	};
};
