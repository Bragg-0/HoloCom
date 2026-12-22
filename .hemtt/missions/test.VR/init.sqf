// Test mission: a holotable in front of the player, and an officer 4 km away who answers calls
if (isServer) then {
    private _table = createVehicle ["brg_holocom_comm_table", player getPos [3, 0], [], 0, "CAN_COLLIDE"];
    _table setVariable ["brg_holocom_comm_name", "Table de test", true];
    officer setVariable ["brg_holocom_comm_forceCommunicator", true, true];
    // He talks with his hands, to see the hologram move
    officer disableAI "ANIM";
    officer switchMove "Acts_CivilTalking_1";
    officer addEventHandler ["AnimDone", {(_this select 0) switchMove selectRandom ["Acts_CivilTalking_1", "Acts_CivilTalking_2"]}];
};
waitUntil {!isNull player};
player addItem "brg_holocom_comm_communicator";
