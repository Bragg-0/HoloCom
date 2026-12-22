#include "script_component.hpp"

[LINKFUNC(publishState), 0.1] call CBA_fnc_addPerFrameHandler;

if (isServer) then {
    call FUNC(serverInit);
};

if (hasInterface) then {
    call FUNC(clientInit);
};
