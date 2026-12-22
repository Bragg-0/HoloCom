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
#include "ui\RscMap.hpp"

class GVAR(cabin_base) {
    idc = -1;
    type = 82;
    model = "";
    scale = 1;
    direction[] = {0, 1, 0};
    up[] = {0, 0, 1};
    x = 0.5;
    y = 0.5;
    z = 1;
    xBack = 0.5;
    yBack = 0.5;
    zBack = 1;
    inBack = 0;
    enableZoom = 0;
    zoomDuration = 0.001;
    shadow = 0;
};
#include "ui\RscCabin.hpp"

class RscTitles {
    class GVAR(cabin) {
        idd = -1;
        movingEnable = 0;
        enableSimulation = 1;
        duration = 1e10;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2('GVAR(cabinDisplay)',_this select 0)]);
        class controls {};
        class Objects {};
    };
};
