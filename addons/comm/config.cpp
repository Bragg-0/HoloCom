#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        author = AUTHOR;
        authors[] = {"Bragg"};
        name = COMPONENT_NAME;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {QUOTE(MAIN_ADDON), "cba_settings", "cba_keybinding", "cba_main", "A3_Characters_F", "A3_Modules_F", "A3_Structures_F"};
        units[] = {QGVAR(table), QGVAR(moduleProjector)};
        weapons[] = {QGVAR(communicator)};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgGestures.hpp"
#include "CfgSounds.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "ui\RscTerminal.hpp"
