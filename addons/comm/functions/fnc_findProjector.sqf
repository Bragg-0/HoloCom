#include "..\script_component.hpp"
// Nearest fixed projector a unit can use, objNull when there is none.
// In a vehicle: only those on board (attached to the vehicle)
params ["_unit"];

private _vehicle = objectParent _unit;
private _best = objNull;
private _bestDistance = TABLE_RANGE;
{
    private _distance = _unit distance _x;
    if (_distance < _bestDistance && {isNull _vehicle || {attachedTo _x isEqualTo _vehicle}}) then {
        _best = _x;
        _bestDistance = _distance;
    };
} forEach GVAR(projectors);
_best
