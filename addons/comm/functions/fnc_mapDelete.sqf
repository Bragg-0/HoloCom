#include "..\script_component.hpp"
params ["_map"];

GVAR(maps) deleteAt (_map get "key");
{deleteVehicle _x} forEach ((_map get "tiles") + (_map get "blips") + [_map get "glow"]);
