class Logic;
class Module_F: Logic
{
	class EventHandlers;
	class AttributesBase
	{
		class Default;
		class Edit; // Default edit box (i.e., text input field)
		class Combo; // Default combo box (i.e., drop-down menu)
		class Checkbox; // Default checkbox (returned value is Bool)
		class CheckboxNumber; // Default checkbox (returned value is Number)
		class ModuleDescription; // Module description
		class Units; // Selection of units on which the module is applied
	};
	class ModuleDescription
	{
		class AnyPlayer;
		class AnyBrain;
		class EmptyDetector;
	};
};

#include "modules\cfgVehicles.hpp"
#include "curator\cfgVehicles.hpp"

class Box_NATO_Ammo_F;
#include "ammoBox\medicBox.hpp"
#include "ammoBox\tacticalItemsBox.hpp"
#include "ammoBox\miscItemsBox.hpp"

#include "ACE\aceCfg.hpp"

class Box_NATO_AmmoVeh_F;

class MCC_ammoBox : Box_NATO_AmmoVeh_F
{
	ammo = 200;
	model = "\A3\Structures_F_EPB\Items\Military\Ammobox_rounds_F.p3d";
	author = "MCC-Team";
};

class MCC_crateAmmo : Box_NATO_AmmoVeh_F
{
	displayName = "(MCC)Ammo Crate";
	maximumLoad = 600;
	transportAmmo = 12000;
	author = "MCC-Team";
};

class MCC_crateSupply : Box_NATO_AmmoVeh_F
{
	displayName = "(MCC)Supply Crate";
	maximumLoad = 600;
	transportAmmo = 0;
	transportRepair = 90000;
	model = "\A3\Supplies_F_Heli\CargoNets\CargoNet_01_box_F.p3d";
	author = "MCC-Team";
};

class MCC_crateFuel : Box_NATO_AmmoVeh_F
{
	displayName = "(MCC)Fuel Crate";
	maximumLoad = 600;
	transportAmmo = 0;
	transportFuel = 500;
	model = "\A3\Supplies_F_Heli\CargoNets\CargoNet_01_barrels_F.p3d";
	author = "MCC-Team";
};

//Big Crates
//West
class B_Slingload_01_Ammo_F;
class MCC_crateAmmoBigWest : B_Slingload_01_Ammo_F
{
	displayName = "(MCC)Ammo Container";
	maximumLoad = 600*4;
	transportAmmo = 12000*4;
	author = "MCC-Team";
};

class B_Slingload_01_Repair_F;
class MCC_crateSupplyBigWest : B_Slingload_01_Repair_F
{
	displayName = "(MCC)Supply Container";
	maximumLoad = 600*4;
	transportAmmo = 0;
	transportRepair = 90000*4;
	author = "MCC-Team";
};

class B_Slingload_01_Fuel_F;
class MCC_crateFuelBigWest : B_Slingload_01_Fuel_F
{
	displayName = "(MCC)Fuel Container";
	maximumLoad = 600*4;
	transportAmmo = 0;
	transportFuel = 500*4;
	author = "MCC-Team";
};

//East
class Land_Pod_Heli_Transport_04_ammo_F;
class MCC_crateAmmoBigEast : Land_Pod_Heli_Transport_04_ammo_F
{
	displayName = "(MCC)Ammo Pod";
	maximumLoad = 600*4;
	transportAmmo = 12000*4;
	author = "MCC-Team";
};

class Land_Pod_Heli_Transport_04_repair_F;
class MCC_crateSupplyBigEast : Land_Pod_Heli_Transport_04_repair_F
{
	displayName = "(MCC)Supply Pod";
	maximumLoad = 600*4;
	transportAmmo = 0;
	transportRepair = 90000*4;
	author = "MCC-Team";
};

class Land_Pod_Heli_Transport_04_bench_F;
class MCC_podBench : Land_Pod_Heli_Transport_04_bench_F
{
	scope = 1;
	scopeCurator = 0;
	displayName = "(MCC) Drop Pod";
	extCameraPosition[] = {0, 3.2, -20};
	author = "MCC-Team";
};
class Land_Pod_Heli_Transport_04_bench_black_F;
class MCC_podBench_black : Land_Pod_Heli_Transport_04_bench_black_F
{
	scope = 1;
	scopeCurator = 0;
	displayName = "(MCC) Drop Pod (Black)";
	extCameraPosition[] = {0, 3.2, -20};
	author = "MCC Sandbox MK";
};

class Land_Pod_Heli_Transport_04_covered_F;
class MCC_podCovered : Land_Pod_Heli_Transport_04_covered_F
{
	scope = 1;
	scopeCurator = 0;
	displayName = "(MCC) Transport Pod";
	extCameraPosition[] = {0, 3.2, -20};
	author = "MCC Sandbox MK";
	class UserActions
	{
		class OpenDoor_4
		{
			displayName = "Open door";
			displayNameDefault = "Open door";
			position = "Door_4_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_4_move_2') < 0.5) && ((this getVariable ['bis_disabled_Door_4',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_4_move_1', 'Door_4_move_2', 'Door_4_handle_rot'] call BIS_fnc_DoorOpen)";
		};
		class CloseDoor_4
		{
			displayName = "Close door";
			displayNameDefault = "Close door";
			position = "Door_4_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_4_move_2') >= 0.5) && ((this getVariable ['bis_disabled_Door_4',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_4_move_1', 'Door_4_move_2', 'Door_4_handle_rot'] call BIS_fnc_DoorClose)";
		};
		class OpenDoor_5
		{
			displayName = "Open door";
			displayNameDefault = "Open door";
			position = "Door_5_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_5_move_2') < 0.5) && ((this getVariable ['bis_disabled_Door_5',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_5_move_1', 'Door_5_move_2', 'Door_5_handle_rot'] call BIS_fnc_DoorOpen)";
		};
		class CloseDoor_5
		{
			displayName = "Close door";
			displayNameDefault = "Close door";
			position = "Door_5_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_5_move_2') >= 0.5) && ((this getVariable ['bis_disabled_Door_5',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_5_move_1', 'Door_5_move_2', 'Door_5_handle_rot'] call BIS_fnc_DoorClose)";
		};
		class OpenDoor_6
		{
			displayName = "Open door";
			displayNameDefault = "Open door";
			position = "Door_6_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_6_rot') < 0.5) && ((this getVariable ['bis_disabled_Door_6',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animate ['Door_6_rot', 1])";
		};
		class CloseDoor_6
		{
			displayName = "Close door";
			displayNameDefault = "Close door";
			position = "Door_6_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_6_rot') >= 0.5) && ((this getVariable ['bis_disabled_Door_6',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animate ['Door_6_rot', 0])";
		};
		class Ramp_Open
		{
			userActionID = 60;
			displayName = "Open ramp";
			textToolTip = "Open ramp";
			position = "";
			condition = "this doorPhase 'Door_6_source' < 0.5 AND Alive(this) && ({player == _x} count [this turretUnit [0], this turretUnit [1]] > 0)";
			displayNameDefault = "<img image='\A3\Ui_f\data\IGUI\Cfg\Actions\open_door_ca.paa' size='2.5' />";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animateDoor ['Door_6_source', 1])";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
		};
		class Ramp_Close
		{
			userActionID = 61;
			displayName = "Close ramp";
			textToolTip = "Close ramp";
			position = "";
			condition = "this doorPhase 'Door_6_source' > 0.5 AND Alive(this) && ({player == _x} count [this turretUnit [0], this turretUnit [1]] > 0)";
			displayNameDefault = "<img image='\A3\Ui_f\data\IGUI\Cfg\Actions\open_door_ca.paa' size='2.5' />";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animateDoor ['Door_6_source', 0])";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
		};
	};
};
class Land_Pod_Heli_Transport_04_covered_black_F;
class MCC_podCovered_black : Land_Pod_Heli_Transport_04_covered_black_F
{
	scope = 1;
	scopeCurator = 0;
	displayName = "(MCC) Transport Pod (Black)";
	extCameraPosition[] = {0, 3.2, -20};
	author = "MCC Sandbox MK";
	class UserActions
	{
		class OpenDoor_4
		{
			displayName = "Open door";
			displayNameDefault = "Open door";
			position = "Door_4_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_4_move_2') < 0.5) && ((this getVariable ['bis_disabled_Door_4',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_4_move_1', 'Door_4_move_2', 'Door_4_handle_rot'] call BIS_fnc_DoorOpen)";
		};
		class CloseDoor_4
		{
			displayName = "Close door";
			displayNameDefault = "Close door";
			position = "Door_4_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_4_move_2') >= 0.5) && ((this getVariable ['bis_disabled_Door_4',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_4_move_1', 'Door_4_move_2', 'Door_4_handle_rot'] call BIS_fnc_DoorClose)";
		};
		class OpenDoor_5
		{
			displayName = "Open door";
			displayNameDefault = "Open door";
			position = "Door_5_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_5_move_2') < 0.5) && ((this getVariable ['bis_disabled_Door_5',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_5_move_1', 'Door_5_move_2', 'Door_5_handle_rot'] call BIS_fnc_DoorOpen)";
		};
		class CloseDoor_5
		{
			displayName = "Close door";
			displayNameDefault = "Close door";
			position = "Door_5_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_5_move_2') >= 0.5) && ((this getVariable ['bis_disabled_Door_5',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; ([this, 'Door_5_move_1', 'Door_5_move_2', 'Door_5_handle_rot'] call BIS_fnc_DoorClose)";
		};
		class OpenDoor_6
		{
			displayName = "Open door";
			displayNameDefault = "Open door";
			position = "Door_6_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_6_rot') < 0.5) && ((this getVariable ['bis_disabled_Door_6',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animate ['Door_6_rot', 1])";
		};
		class CloseDoor_6
		{
			displayName = "Close door";
			displayNameDefault = "Close door";
			position = "Door_6_trigger";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
			condition = "((this animationPhase 'Door_6_rot') >= 0.5) && ((this getVariable ['bis_disabled_Door_6',1]) != 1) && (alive this)";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animate ['Door_6_rot', 0])";
		};
		class Ramp_Open
		{
			userActionID = 60;
			displayName = "Open ramp";
			textToolTip = "Open ramp";
			position = "";
			condition = "this doorPhase 'Door_6_source' < 0.5 AND Alive(this) && ({player == _x} count [this turretUnit [0], this turretUnit [1]] > 0)";
			displayNameDefault = "<img image='\A3\Ui_f\data\IGUI\Cfg\Actions\open_door_ca.paa' size='2.5' />";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animateDoor ['Door_6_source', 1])";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
		};
		class Ramp_Close
		{
			userActionID = 61;
			displayName = "Close ramp";
			textToolTip = "Close ramp";
			position = "";
			condition = "this doorPhase 'Door_6_source' > 0.5 AND Alive(this) && ({player == _x} count [this turretUnit [0], this turretUnit [1]] > 0)";
			displayNameDefault = "<img image='\A3\Ui_f\data\IGUI\Cfg\Actions\open_door_ca.paa' size='2.5' />";
			statement = "this setVariable ['MCCMK_podDoorsManual', true, true]; (this animateDoor ['Door_6_source', 0])";
			priority = 11;
			radius = 2;
			onlyForPlayer = 1;
		};
	};
};

class Land_Pod_Heli_Transport_04_fuel_F;
class MCC_crateFuelBigEast : Land_Pod_Heli_Transport_04_fuel_F
{
	displayName = "(MCC)Fuel Pod";
	maximumLoad = 600*4;
	transportAmmo = 0;
	transportFuel = 500*4;
	author = "MCC-Team";
};
//(MK) the same service pods in black, to match the black (NATO) Taru pods - four times the normal capacity, as above
class Land_Pod_Heli_Transport_04_ammo_black_F;
class MCC_crateAmmoBigEast_black : Land_Pod_Heli_Transport_04_ammo_black_F
{
	scope = 2;
	scopeCurator = 2;
	side = 3;
	displayName = "(MCC)Ammo Pod (Black)";
	maximumLoad = 600*4;
	transportAmmo = 12000*4;
	author = "MCC Sandbox MK";
};
class Land_Pod_Heli_Transport_04_repair_black_F;
class MCC_crateSupplyBigEast_black : Land_Pod_Heli_Transport_04_repair_black_F
{
	scope = 2;
	scopeCurator = 2;
	side = 3;
	displayName = "(MCC)Supply Pod (Black)";
	maximumLoad = 600*4;
	transportAmmo = 0;
	transportRepair = 90000*4;
	author = "MCC Sandbox MK";
};
class Land_Pod_Heli_Transport_04_fuel_black_F;
class MCC_crateFuelBigEast_black : Land_Pod_Heli_Transport_04_fuel_black_F
{
	scope = 2;
	scopeCurator = 2;
	side = 3;
	displayName = "(MCC)Fuel Pod (Black)";
	maximumLoad = 600*4;
	transportAmmo = 0;
	transportFuel = 500*4;
	author = "MCC Sandbox MK";
};

#include "floatDepth.hpp"
