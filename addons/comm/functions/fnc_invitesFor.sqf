#include "..\script_component.hpp"
// Pending calls a unit can answer: its own, and those ringing on the projector next to it
params ["_unit"];

private _projector = [_unit] call FUNC(findProjector);
GVAR(invites) select {
    private _target = _x select 2;
    _target isEqualTo _unit || {!isNull _projector && {_target isEqualTo _projector} && {(_x select 1) isNotEqualTo _unit}}
}
