#include "..\script_component.hpp"
/*
  Holographic map of a fixed projector. Server only.
  0: projector <OBJECT>
  1: "on", "off", "in", "out" or "center" <STRING>
  2: centre [x, y] for "on" and "center"; the projector itself for "on" without a centre <ARRAY> (optional)
  3: radius of the terrain in metres, for "on" <NUMBER> (optional)
*/
params [["_projector", objNull, [objNull]], ["_action", "on", [""]], ["_position", [], [[]]], ["_radius", 1000, [0]]];

if !(_projector in GVAR(projectors)) exitWith {};
private _map = _projector getVariable [QGVAR(map), []];
private _radii = MAP_RADII;
if (_action isEqualTo "on") exitWith {
    if (_position isEqualTo []) then {_position = getPosWorld _projector};
    _projector setVariable [QGVAR(map), [_position select [0, 2], _radius max 50 min 20000], true];
    [QGVAR(sound), [[_projector], QGVAR(connect)]] call CBA_fnc_globalEvent;
};
if (_map isEqualTo []) exitWith {};
if (_action isEqualTo "off") exitWith {
    _projector setVariable [QGVAR(map), [], true];
    [QGVAR(sound), [[getPosASL _projector], ""]] call CBA_fnc_globalEvent;
};
_map params ["_center", "_current"];
switch (_action) do {
    case "in": {
        private _smaller = _radii select {_x < _current};
        if (_smaller isNotEqualTo []) then {_current = selectMax _smaller};
    };
    case "out": {
        private _larger = _radii select {_x > _current};
        if (_larger isNotEqualTo []) then {_current = selectMin _larger};
    };
    case "center": {
        if (count _position >= 2) then {_center = _position select [0, 2]};
    };
};
if ([_center, _current] isNotEqualTo _map) then {_projector setVariable [QGVAR(map), [_center, _current], true]};
