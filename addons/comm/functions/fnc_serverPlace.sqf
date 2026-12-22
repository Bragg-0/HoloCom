#include "..\script_component.hpp"
// Portable projector: in the hand of the holder, in front of him in a vehicle, or on the ground 1.5 m ahead
params ["_unit", "_puck", "_hold"];

if (_hold && {!isNull objectParent _unit}) exitWith {
    // In a vehicle the hands are busy: the projector stays in front of the eyes of the occupant, and turns with his seat
    detach _puck;
    // The eyes of a seated unit are 0.7 m above its origin (eyePos is not reliable for a remote crew)
    _puck attachTo [_unit, SEAT_OFFSET vectorAdd [0, 0.05, 0.7]];
    _puck setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
    _puck setVariable [QGVAR(seated), true];
};
if (_hold) exitWith {
    _puck setVariable [QGVAR(seated), false];
    // In the left hand, see holdPose for the arm
    detach _puck;
    // Follows the rotation of the hand
    _puck attachTo [_unit, HAND_OFFSET, "lefthand", true];
    _puck setVectorDirAndUp [HAND_DIR, HAND_UP];
    // The clients miss a rotation sent together with a new attachment: holdPose applies it there
    _puck setVariable [QGVAR(attachment), (_puck getVariable [QGVAR(attachment), 0]) + 1, true];
};
detach _puck;
private _position = _unit getPos [1.5, getDir _unit];
private _from = AGLToASL [_position select 0, _position select 1, 0];
_from set [2, ((getPosASL _unit) select 2) + 1];
private _hits = lineIntersectsSurfaces [_from, _from vectorAdd [0, 0, -4], _unit, _puck, true, 1, "GEOM", "NONE"];
if (_hits isEqualTo []) exitWith {_puck setPosASL [_from select 0, _from select 1, (getPosASL _unit) select 2]};
_puck setPosASL ((_hits select 0) select 0);
_puck setVectorUp ((_hits select 0) select 1);
