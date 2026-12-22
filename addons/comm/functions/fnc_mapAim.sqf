#include "..\script_component.hpp"
// Place of the map the player looks at: [position on the table (ASL), position on the terrain], [] when he looks elsewhere
if (isNull GVAR(nearProjector)) exitWith {[]};
private _map = GVAR(maps) getOrDefault [netId GVAR(nearProjector), createHashMap];
if (count _map == 0 || {(_map get "view") isEqualTo []}) exitWith {[]};

private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
private _look = (AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff _eye;
private _origin = _map get "origin";
private _size = _map get "size";
if ((_look select 2) > -0.05) exitWith {[]};

(_map get "view") params ["_center", "_radius"];
private _base = _map get "base";
private _ratio = _map get "ratio";
// From the top of the relief down to its base, until the sight meets the terrain
private _fnc_distance = {((_origin select 2) + _this * _size - (_eye select 2)) / (_look select 2)};
private _from = ((MAP_RELIEF + 0.01) call _fnc_distance) max 0;
private _step = ((-0.01 call _fnc_distance) - _from) / 50;
private _result = [];
for "_i" from 0 to 50 do {
    private _position = _eye vectorAdd (_look vectorMultiply (_from + _i * _step));
    private _local = (_position vectorDiff _origin) vectorMultiply (1 / _size);
    _local params ["_x1", "_y1", "_z1"];
    if (_x1 * _x1 + _y1 * _y1 > 1) then {continue};
    private _ground = [(_center select 0) + _x1 * _radius, (_center select 1) + _y1 * _radius, 0];
    if (_z1 <= ((getTerrainHeightASL _ground max 0) - _base) * _ratio) exitWith {_result = [_position, _ground]};
};
_result
