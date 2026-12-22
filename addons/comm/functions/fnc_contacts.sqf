#include "..\script_component.hpp"
// Contacts the player can call: projectors first, then the units carrying a communicator
params ["_player"];

private _own = [_player] call FUNC(findProjector);
private _projectors = GVAR(projectors) select {_x isNotEqualTo _own};
private _units = allUnits select {
    _x isNotEqualTo _player
    && {alive _x}
    && {!GVAR(sameSide) || {[side group _x, side group _player] call BIS_fnc_sideIsFriendly}}
    && {[_x] call FUNC(hasCommunicator)}
};
_projectors + _units
