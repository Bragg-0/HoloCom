#include "..\script_component.hpp"
// Arm of the units holding a communicator: each client plays the gesture that fits their stance and weapon
if (isNil QGVAR(calls)) exitWith {};
private _holding = [];
{
    {
        _x params ["_unit", "_projector"];
        if (!isNull _projector && {attachedTo _projector isEqualTo _unit} && {alive _unit} && {isNull objectParent _unit}) then {
            _holding pushBack _unit;
            // Rotation of the projector in the hand, set three times after each attachment: see serverPlace
            private _attachment = _projector getVariable [QGVAR(attachment), 0];
            (_projector getVariable [QGVAR(rotated), [0, 0]]) params ["_last", "_times"];
            if (_last != _attachment) then {_times = 0};
            if (_times < 3) then {
                _projector setVectorDirAndUp [HAND_DIR, HAND_UP];
                _projector setVariable [QGVAR(rotated), [_attachment, _times + 1]];
            };
        };
    } forEach (_x select 1);
} forEach GVAR(calls);

{
    // Name of an animation: Amov Perc Mstp Slow Wrfl Dnon = action, stance, movement, weapon position, weapon, direction
    private _animation = toLower animationState _x;
    private _stance = _animation select [4, 4];
    if !(_stance in ["perc", "pknl", "ppne"]) then {_stance = ["perc", "pknl", "ppne"] select ((["STAND", "CROUCH", "PRONE"] find (stance _x)) max 0)};
    private _weapon = _animation select [16, 4];
    private _position = ["slow", "sras"] select (_stance isEqualTo "ppne" || {(_animation select [12, 4]) isEqualTo "sras"});
    if !(_weapon in ["wrfl", "wpst"]) then {_weapon = "wnon"; _position = "snon"};
    private _gesture = format ["%1_%2%3%4", QGVAR(hold), _stance, _position, _weapon];

    // Reloading and the other gestures of the player go first, except the idle ones
    private _current = toLower gestureState _x;
    if (_current isNotEqualTo _gesture && {_current in ["", "<none>", "gestureempty"] || {(_current find QUOTE(ADDON)) == 0} || {(_current find "aidl") == 0}}) then {
        _x playGesture _gesture;
    };
} forEach _holding;

{
    if ((toLower gestureState _x) find QGVAR(hold) == 0) then {_x playGesture "GestureEmpty"};
} forEach (GVAR(holding) - _holding - [objNull]);
GVAR(holding) = _holding;
