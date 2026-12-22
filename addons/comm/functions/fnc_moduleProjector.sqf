#include "..\script_component.hpp"
params ["_logic", "_objects", "_activated"];

if (!_activated || {!isServer}) exitWith {};
{
    [_x, _logic getVariable ["Name", ""], _logic getVariable ["Scale", 1], _logic getVariable ["Height", 1]] call FUNC(registerProjector);
} forEach (_objects select {!(_x isKindOf "CAManBase")});
