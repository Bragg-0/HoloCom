#include "..\script_component.hpp"
// [size of the hologram, height of the light source above the origin of the object]
params ["_projector"];

if (_projector isKindOf QGVAR(puck) && {isNull attachedTo _projector}) exitWith {[GROUND_SCALE, 0.024]};
private _config = configOf _projector;
[
    _projector getVariable [QGVAR(scale), [_config >> QGVAR(scale), "NUMBER", 1] call CBA_fnc_getConfigEntry],
    _projector getVariable [QGVAR(height), [_config >> QGVAR(height), "NUMBER", 1] call CBA_fnc_getConfigEntry]
]
