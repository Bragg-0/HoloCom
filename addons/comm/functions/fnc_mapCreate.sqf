#include "..\script_component.hpp"
// Starts drawing the map of a projector: a disc in tiles, whose points are raised by mapView and mapFrame
params ["_projector"];

if (isNil QGVAR(mapGrid)) then {
    // Points of each tile: [name of the animation, east, north], for a map of radius 1. Same formula as tools/build_assets.py
    private _half = MAP_TILES * MAP_QUADS / 2;
    GVAR(mapGrid) = [];
    for "_tile" from 0 to (MAP_TILES * MAP_TILES - 1) do {
        private _points = [];
        for "_i" from 0 to MAP_QUADS do {
            for "_j" from 0 to MAP_QUADS do {
                private _a = ((_tile % MAP_TILES) * MAP_QUADS + _i) / _half - 1;
                private _b = (floor (_tile / MAP_TILES) * MAP_QUADS + _j) / _half - 1;
                _points pushBack [format ["p%1_%2", _i, _j], _a * sqrt (1 - _b * _b / 2), _b * sqrt (1 - _a * _a / 2)];
            };
        };
        GVAR(mapGrid) pushBack _points;
    };
};

// The slots are reused: their display stays in memory once created
private _used = (values GVAR(maps)) apply {_x get "slot"};
private _slot = 0;
while {_slot in _used} do {_slot = _slot + 1};
private _target = format ["brgholomap%1", _slot];
private _position = getPosASL _projector;
private _tiles = [];
for "_tile" from 0 to (MAP_TILES * MAP_TILES - 1) do {
    private _object = createSimpleObject [format ["%1_%2", QGVAR(relief), _tile], _position, true];
    _object setObjectTexture [0, format ["#(argb,2048,2048,1)ui('RscDisplayEmpty','%1','ca')", _target]];
    _object hideObject true;
    _tiles pushBack _object;
};
private _glow = "#lightpoint" createVehicleLocal [0, 0, 0];
_glow setLightColor [0.25, 0.6, 1];
_glow setLightAmbient [0.05, 0.12, 0.2];
_glow setLightDayLight true;
_glow setLightIntensity 200;

private _map = createHashMapFromArray [
    ["key", netId _projector], ["projector", _projector], ["slot", _slot], ["target", _target], ["tiles", _tiles], ["glow", _glow], ["blips", []], ["labels", []],
    ["view", []], ["queue", []], ["tier", -1], ["redraw", 0], ["framed", false], ["origin", [0, 0, 0]], ["size", 1], ["base", 0], ["ratio", 0]
];
GVAR(maps) set [netId _projector, _map];
_map
