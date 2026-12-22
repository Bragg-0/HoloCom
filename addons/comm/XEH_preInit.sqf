#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"
#include "initKeybinds.inc.sqf"

// Shared state, written by the server only:
//  calls:      [[callId, [[unit, projector], ...]], ...]
//  invites:    [[inviteId, caller, target (unit or projector), expiry (CBA_missionTime of the server)], ...]
//  projectors: [object, ...]
if (isServer) then {
    GVAR(calls) = [];
    GVAR(invites) = [];
    GVAR(projectors) = [];
    GVAR(nextId) = 1;
    GVAR(dirty) = false;
};

ADDON = true;
