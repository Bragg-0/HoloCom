#include "..\script_component.hpp"
// Portable projector: in the hand of the holder, or on the ground 1.5 m ahead
params ["_unit", "_puck", "_hold"];

if (_hold) exitWith {
    // In the left hand, see holdPose for the arm
    detach _puck;
    // Follows the rotation of the hand
    _puck attachTo [_unit, HAND_OFFSET, "lefthand", true];
    _puck setVectorDirAndUp [HAND_DIR, HAND_UP];
};
detach _puck;
private _position = _unit getPos [1.5, getDir _unit];
private _from = AGLToASL [_position select 0, _position select 1, 0];
_from set [2, ((getPosASL _unit) select 2) + 1];
private _hits = lineIntersectsSurfaces [_from, _from vectorAdd [0, 0, -4], _unit, _puck, true, 1, "GEOM", "NONE"];
if (_hits isEqualTo []) exitWith {_puck setPosASL [_from select 0, _from select 1, (getPosASL _unit) select 2]};
_puck setPosASL ((_hits select 0) select 0);
_puck setVectorUp ((_hits select 0) select 1);
