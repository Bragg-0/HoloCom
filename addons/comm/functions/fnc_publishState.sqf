#include "..\script_component.hpp"

if (isNil QGVAR(calls)) then {GVAR(calls) = []}; // the state of the server may not have arrived yet
// Runs where the calling units are local (their player, or the server for the AI): shares what the hologram needs.
// Positions and animations of distant units reach the other clients late, so they are sent explicitly, only on change.
{
    {
        _x params ["_unit", "_projector"];
        if (local _unit && {!isNull _projector}) then {
            // Heading relative to the projector: facing it = facing the viewer on the other side
            private _heading = 0;
            if (isNull attachedTo _projector) then {
                _heading = (round (((getDir _unit) - (_unit getDir _projector)) / 5)) * 5;
                _heading = (_heading + 720) mod 360;
            };
            private _seated = !isNull objectParent _unit;
            private _state = [animationState _unit, gestureState _unit, _heading, [currentWeapon _unit, ""] select _seated, _seated];
            if (_state isNotEqualTo (_unit getVariable [QGVAR(state), []])) then {
                _unit setVariable [QGVAR(state), _state, true];
            };
        };
    } forEach (_x select 1);
} forEach GVAR(calls);
