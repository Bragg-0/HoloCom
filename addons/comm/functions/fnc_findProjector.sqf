#include "..\script_component.hpp"
// Nearest fixed projector a unit can use, objNull when there is none
params ["_unit"];

private _best = objNull;
private _bestDistance = TABLE_RANGE;
{
    private _distance = _unit distance _x;
    if (_distance < _bestDistance) then {
        _best = _x;
        _bestDistance = _distance;
    };
} forEach GVAR(projectors);
_best
