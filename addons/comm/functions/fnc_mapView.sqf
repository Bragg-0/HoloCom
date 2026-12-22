#include "..\script_component.hpp"
// Follows the centre and the radius chosen for the map
params ["_map"];

private _projector = _map get "projector";
private _view = _projector getVariable [QGVAR(map), []];
([_projector] call FUNC(projectorInfo)) params ["_scale", "_height"];
_map set ["size", _scale];
_map set ["lift", _height + MAP_LIFT];
if (_view isEqualTo (_map get "view") || {_view isEqualTo []}) exitWith {};

_map set ["view", _view];
_view params ["_center", "_radius"];
_center params ["_east", "_north"];
private _lowest = 1e9;
private _highest = 0;
private _heights = GVAR(mapGrid) apply {
    _x apply {
        private _z = getTerrainHeightASL [_east + (_x select 1) * _radius, _north + (_x select 2) * _radius] max 0;
        _lowest = _lowest min _z;
        _highest = _highest max _z;
        _z
    }
};
_map set ["base", _lowest];
_map set ["ratio", (MAP_RELIEF / (_highest - _lowest max 1)) min (MAP_EXAGGERATION / _radius)];
_map set ["heights", _heights];
// One tile per frame, from the centre outwards
private _middle = (MAP_TILES - 1) / 2;
private _queue = [];
for "_tile" from 0 to (MAP_TILES * MAP_TILES - 1) do {
    _queue pushBack [((_tile % MAP_TILES) - _middle) ^ 2 + (floor (_tile / MAP_TILES) - _middle) ^ 2, _tile];
};
_queue sort true;
_map set ["queue", _queue apply {_x select 1}];
_map set ["framed", false];
