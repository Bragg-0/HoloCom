#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        author = AUTHOR;
        authors[] = {"Bragg"};
        name = COMPONENT_NAME;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"cba_main", "A3_Ui_F"};
        units[] = {};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

class CfgMods {
    class PREFIX {
        dir = "@HoloCom";
        name = "HoloCom";
        author = AUTHOR;
        overview = "Star Wars style holographic long-range communications.";
        hideName = 0;
        hidePicture = 1;
    };
};
