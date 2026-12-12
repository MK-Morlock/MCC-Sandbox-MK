
disableSerialization;

params ["_type"];
if !mcc_isloading then 
	{
	if (mcc_missionmaker == (name player)) then
	{
		shelltype 		= (MCC_artilleryTypeArray select (lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 30))) select 1;
		MCCSimulate		= (MCC_artilleryTypeArray select (lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 30))) select 2;
		_shellName		= (MCC_artilleryTypeArray select (lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 30))) select 0;
		MCCshellRadius	= (MCC_artilleryTypeArray select (lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 30))) select 3;
		nshell 			= (lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 32))+1;
		MCC_artyDelay 	=(lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 33))*20;
		
		if (isnil "MCC_artyDelay") then {MCC_artyDelay = 0};
		switch (_type) do
		{
		   case 0:		//Request
			{
				shellspread = (MCC_artillerySpreadArray select (lbCurSel ((uiNamespace getVariable "MCC_groupGen_Dialog") displayCtrl 31))) select 1;
				MCCMK_artyCtrlUsed = false;
				missionNameSpace setVariable ["MCC_artilleryEnabled",true];
				["Click on the map where you want to send artillery - hold Ctrl for multiple clicks"] call MCC_fnc_hintBrief; 
				
			};
			case 1:	//Add		
			{
				if (MCC_capture_state) then	
				{
					MCC_capture_var = MCC_capture_var 
						+ FORMAT ["HW_arti_types set [count HW_arti_types,[""%1"", ""%2""]];",_shellName, shelltype]
						+ 		  "publicVariable ""HW_arti_types"";"
						+ FORMAT ["HW_arti_number_shells_per_hour = HW_arti_number_shells_per_hour + %1;",nshell]
						+ 		  "publicVariable ""HW_arti_number_shells_per_hour"";"
						+ FORMAT ["[""add"", ""%1"", ""%2"", ""%3"", %4] call MCCMK_fnc_artyBattery;", mcc_sideName, _shellName, shelltype, nshell]
						+ FORMAT ["[2,{[""MCCNotifications"",[""%1 %2 shells added"",""%3data\ammo_icon.paa"",""""]] call bis_fnc_showNotification;}] remoteExec [""MCC_fnc_globalExecute"", 0, false];",_shellName,nshell,MCC_path];
				} 
				else 
				{
						mcc_safe = mcc_safe + FORMAT ['HW_arti_types set [count HW_arti_types,["%1", "%2"]];
						publicVariable "HW_arti_types";
						HW_arti_number_shells_per_hour = HW_arti_number_shells_per_hour + %3;
						publicVariable "HW_arti_number_shells_per_hour";
						["add", "%4", "%1", "%2", %3] call MCCMK_fnc_artyBattery;
						'
						,_shellName
						,shelltype
						,nshell
						,mcc_sideName
						];
						private _bn = ["add", mcc_sideName, _shellName, shelltype, nshell] call MCCMK_fnc_artyBattery;
						
						if !([_shellName, shelltype] in HW_arti_types) then
						{
							HW_arti_types set [count HW_arti_types,[_shellName, shelltype]]; 
							publicVariable "HW_arti_types"; 
						};
						
						HW_arti_number_shells_per_hour = HW_arti_number_shells_per_hour + nshell;
						publicVariable "HW_arti_number_shells_per_hour";
						
						switch (tolower mcc_sideName) do
						{
							case "west" : {MCC_server setVariable ["Arti_WEST_shellsleft",HW_arti_number_shells_per_hour,true]};
							case "east" : {MCC_server setVariable ["Arti_EAST_shellsleft",HW_arti_number_shells_per_hour,true]};
							case "guer" : {MCC_server setVariable ["Arti_GUER_shellsleft",HW_arti_number_shells_per_hour,true]};
							case "civ" : {MCC_server setVariable ["Arti_CIV_shellsleft",HW_arti_number_shells_per_hour,true]};
						};	
							
						["MCC_fnc_globalExecute", [2,compile format ['["MCCNotifications",["%2 %1 shells added","%3data\ammo_icon.paa",""]] call bis_fnc_showNotification;',nshell,_shellName,MCC_path]], 0, false] call MCC_fnc_secRemote;
						//["MCCNotifications",[format ["%2 %1 shells added",nshell,_shellName],format ["%1data\ammo_icon.paa",MCC_path],""]] call bis_fnc_showNotification;
				};
				[format ["Battery added: %1, %2 shells",_shellName,nshell]] call MCCMK_fnc_hint;
			};
		};
	}	
		else { player globalchat "Access Denied"};
	};