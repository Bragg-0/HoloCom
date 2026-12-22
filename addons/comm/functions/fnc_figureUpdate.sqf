#include "..\script_component.hpp"
// Copies the look and the stance of the caller on his figure
params ["_hologram"];

private _unit = _hologram get "unit";
private _figure = _hologram get "figure";

// Equipment, checked every 2 s
if (diag_tickTime > (_hologram getOrDefault ["nextLoadout", 0])) then {
    _hologram set ["nextLoadout", diag_tickTime + 2];
    private _loadout = getUnitLoadout _unit;
    // Without the content of the containers: it is not visible
    {
        private _container = _loadout select _x;
        if (_container isNotEqualTo []) then {_container set [1, []]};
    } forEach [3, 4, 5];
    if (_loadout isNotEqualTo (_hologram getOrDefault ["loadout", []])) then {
        _hologram set ["loadout", +_loadout];
        _figure setUnitLoadout _loadout;
        _figure setFace face _unit;
        _hologram set ["state", []];
    };
};

private _state = _unit getVariable [QGVAR(state), [animationState _unit, "<none>", 0, currentWeapon _unit, false]];
private _previous = _hologram getOrDefault ["state", []];

// The figure may have left an animation that the caller still plays (repeated gesture, late state): start it again
if (animationState _figure == _state select 0) then {
    _hologram set ["inSync", diag_tickTime];
} else {
    if (_state isEqualTo _previous && {diag_tickTime - (_hologram getOrDefault ["inSync", 0]) > 0.5}) then {
        _hologram set ["inSync", diag_tickTime];
        _figure switchMove [_state select 0, 0, 0.35, false];
    };
};
// A seated caller: his seat is not drawn, his feet are put on the projector
private _shift = [0, 0, 0];
if (_state param [4, false]) then {
    private _pelvis = _figure selectionPosition "pelvis";
    private _left = _figure selectionPosition "leftfoot";
    private _right = _figure selectionPosition "rightfoot";
    // The ankles are 10 cm above the soles
    _shift = [_pelvis select 0, ((_pelvis select 1) + ((_left select 1) max (_right select 1))) / 2, ((_left select 2) min (_right select 2)) - 0.1];
};
private _old = _hologram getOrDefault ["shift", _shift];
_hologram set ["shift", _old vectorAdd ((_shift vectorDiff _old) vectorMultiply 0.1)];
if (_state isEqualTo _previous) exitWith {};
_hologram set ["state", _state];
_state params ["_animation", "_gesture", "_heading", "_weapon"];
_previous params [["_oldAnimation", ""], ["_oldGesture", "<none>"], ["_oldHeading", -1], ["_oldWeapon", "?"]];

if (_weapon isNotEqualTo _oldWeapon) then {_figure selectWeapon _weapon};
if (_animation isNotEqualTo _oldAnimation) then {
    if (_oldAnimation isEqualTo "") then {
        _figure switchMove _animation;
    } else {
        _figure switchMove [_animation, 0, 0.35, false];
    };
};
if (_gesture isNotEqualTo _oldGesture) then {
    if (_gesture isNotEqualTo "<none>") exitWith {_figure playGesture _gesture};
    // The gesture of the hand holding the communicator never ends by itself
    if ((toLower gestureState _figure) find QGVAR(hold) == 0) then {_figure playGesture "GestureEmpty"};
};
if (_heading isNotEqualTo _oldHeading) then {_figure setDir _heading};
