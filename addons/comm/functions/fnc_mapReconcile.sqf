#include "..\script_component.hpp"
// Decides which maps this client draws, and refreshes what moves on them
if (isNil QGVAR(projectors) || {isNil QGVAR(calls)}) exitWith {};

private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
private _wanted = [];
{
    // The callers take the place of the map during a call, unless they stand around the table
    private _projector = _x;
    if (isNull _projector || {(_projector getVariable [QGVAR(map), []]) isEqualTo []}) then {continue};
    private _distance = _eye vectorDistance getPosASL _projector;
    if (_distance > MAP_RANGE || {!GVAR(around) && {GVAR(calls) findIf {(_x select 1) findIf {(_x select 1) isEqualTo _projector} >= 0} >= 0}}) then {continue};
    _wanted pushBack [_distance, _forEachIndex, _projector];
} forEach GVAR(projectors);
_wanted sort true;
_wanted = (_wanted select [0, MAP_COUNT]) apply {_x select 2};

{
    if !((_x get "projector") in _wanted) then {[_x] call FUNC(mapDelete)};
} forEach +(values GVAR(maps));
{
    private _map = GVAR(maps) getOrDefault [netId _x, createHashMap];
    if (count _map == 0) then {_map = [_x] call FUNC(mapCreate)};
    [_map] call FUNC(mapView);
    [_map] call FUNC(mapUnits);
} forEach _wanted;
