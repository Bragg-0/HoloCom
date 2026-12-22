#include "script_component.hpp"

// Loaded only with ACE: the same actions in the self-interaction menu.
// ACE appends "&& {...}" to the conditions: those with || need their own parentheses
class CfgPatches {
    class ADDON {
        author = AUTHOR;
        authors[] = {"Bragg"};
        name = COMPONENT_NAME;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {QUOTE(DOUBLES(PREFIX,comm)), "ace_interact_menu"};
        skipWhenMissingDependencies = 1;
        units[] = {};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#define ICON QPATHTOEF(comm,data\ui\icon_ca.paa)

class CfgVehicles {
    class Man;
    class CAManBase: Man {
        class ACE_SelfActions {
            class GVAR(holocom) {
                displayName = "HoloCom";
                icon = ICON;
                condition = QUOTE((EGVAR(comm,busy) || {EGVAR(comm,incoming) isNotEqualTo []} || {!isNull EGVAR(comm,nearProjector)} || {[_player] call EFUNC(comm,hasCommunicator)}));
                exceptions[] = {"isNotSitting", "isNotInside"};
                class Open {
                    displayName = ECSTRING(comm,ActionOpen);
                    icon = ICON;
                    condition = QUOTE((!isNull EGVAR(comm,nearProjector) || {[_player] call EFUNC(comm,hasCommunicator)}));
                    statement = QUOTE([] call EFUNC(comm,terminalOpen));
                    exceptions[] = {"isNotSitting", "isNotInside"};
                };
                class Accept: Open {
                    displayName = ECSTRING(comm,ActionAccept);
                    condition = QUOTE(EGVAR(comm,incoming) isNotEqualTo []);
                    statement = QUOTE(['accept'] call EFUNC(comm,request));
                };
                class AcceptTable: Accept {
                    displayName = ECSTRING(comm,ActionAcceptTable);
                    condition = QUOTE(EGVAR(comm,tableAnswer));
                    statement = QUOTE([ARR_3('accept',objNull,true)] call EFUNC(comm,request));
                };
                class Decline: Accept {
                    displayName = ECSTRING(comm,ActionDecline);
                    statement = QUOTE(['decline'] call EFUNC(comm,request));
                };
                class Join: Open {
                    displayName = ECSTRING(comm,ActionJoin);
                    condition = QUOTE(EGVAR(comm,joinable));
                    statement = QUOTE(['join'] call EFUNC(comm,request));
                };
                class Hangup: Open {
                    displayName = ECSTRING(comm,ActionHangup);
                    condition = QUOTE(EGVAR(comm,busy));
                    statement = QUOTE(['hangup'] call EFUNC(comm,request));
                };
                class MapOn: Open {
                    displayName = ECSTRING(comm,ActionMapOn);
                    condition = QUOTE(EGVAR(comm,mapState) == 1);
                    statement = QUOTE([ARR_2('map','on')] call EFUNC(comm,request));
                };
                class MapIn: Open {
                    displayName = ECSTRING(comm,ActionMapIn);
                    condition = QUOTE(EGVAR(comm,mapState) == 2);
                    statement = QUOTE([ARR_2('map','in')] call EFUNC(comm,request));
                };
                class MapOut: MapIn {
                    displayName = ECSTRING(comm,ActionMapOut);
                    condition = QUOTE(EGVAR(comm,mapState) == 2);
                    statement = QUOTE([ARR_2('map','out')] call EFUNC(comm,request));
                };
                class MapCenter: Open {
                    displayName = ECSTRING(comm,ActionMapCenter);
                    condition = QUOTE(EGVAR(comm,mapState) == 2 && {EGVAR(comm,mapAim) isNotEqualTo []});
                    statement = QUOTE([ARR_2('map','center')] call EFUNC(comm,request));
                };
                class MapOff: MapIn {
                    displayName = ECSTRING(comm,ActionMapOff);
                    condition = QUOTE(EGVAR(comm,mapState) == 2);
                    statement = QUOTE([ARR_2('map','off')] call EFUNC(comm,request));
                };
                class Place: Open {
                    displayName = ECSTRING(comm,ActionPlace);
                    condition = QUOTE(EGVAR(comm,portable));
                    statement = QUOTE(['place'] call EFUNC(comm,request));
                };
            };
        };
    };
};
