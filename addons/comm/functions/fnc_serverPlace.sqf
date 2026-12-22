#include "..\script_component.hpp"
// Portable projector: in front of the holder (hand height), or on the ground 1.5 m ahead
params ["_unit", "_puck", "_hold"];

if (_hold) exitWith {
    // Below and ahead of the eyes, whatever the stance: serverTick calls this again when they have moved.
    // Placed in the world then attached as it is: the origin used by attachTo depends on the stance
    private _eyes = [_unit] call FUNC(eyes);
    private _direction = getDir _unit;
    private _ground = (getPosASL _unit) select 2;
    private _position = _eyes vectorAdd [
        0.75 * sin _direction - 0.1 * cos _direction,
        0.75 * cos _direction + 0.1 * sin _direction,
        -0.45
    ];
    _position set [2, (_position select 2) max (_ground + 0.03)];
    detach _puck;
    _puck setDir _direction;
    _puck setPosASL _position;
    _puck attachTo [_unit];
    _puck setVariable [QGVAR(eyes), (_eyes select 2) - _ground];
};
detach _puck;
private _position = _unit getPos [1.5, getDir _unit];
private _from = AGLToASL [_position select 0, _position select 1, 0];
_from set [2, ((getPosASL _unit) select 2) + 1];
private _hits = lineIntersectsSurfaces [_from, _from vectorAdd [0, 0, -4], _unit, _puck, true, 1, "GEOM", "NONE"];
if (_hits isEqualTo []) exitWith {_puck setPosASL [_from select 0, _from select 1, (getPosASL _unit) select 2]};
_puck setPosASL ((_hits select 0) select 0);
_puck setVectorUp ((_hits select 0) select 1);
