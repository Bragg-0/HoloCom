#include "..\script_component.hpp"
// Allied units on the map: a pin for each man on foot, an arrow for each vehicle, the name of the groups
params ["_map"];

private _view = _map get "view";
if (_view isEqualTo []) exitWith {};
_view params ["_center", "_radius"];
private _player = call CBA_fnc_currentUnit;
private _side = side group _player;
private _origin = _map get "origin";
private _size = _map get "size";
private _base = _map get "base";
private _ratio = _map get "ratio";

private _shown = [];
private _labels = [];
{
    private _unit = _x;
    private _vehicle = vehicle _unit;
    if (!alive _unit || {_unit distance2D _center > _radius} || {!([side group _unit, _side] call BIS_fnc_sideIsFriendly)} || {isObjectHidden _vehicle}) then {continue};
    (getPosASLVisual _vehicle) params ["_east", "_north", "_z"];
    // Aircraft fly above the relief
    private _position = _origin vectorAdd ([
        (_east - (_center select 0)) / _radius,
        (_north - (_center select 1)) / _radius,
        ((_z - _base) * _ratio max 0 min 0.8) + 0.004
    ] vectorMultiply _size);
    private _own = _unit isEqualTo _player;
    private _color = switch (true) do {
        case (_own): {"#(argb,8,8,3)color(1,0.75,0.2,1,CO)"};
        case (group _unit isEqualTo group _player): {"#(argb,8,8,3)color(0.35,1,0.45,1,CO)"};
        default {"#(argb,8,8,3)color(0.4,0.85,1,1,CO)"};
    };
    private _index = _shown findIf {(_x select 0) isEqualTo _vehicle};
    if (_index < 0) then {
        if (count _shown < MAP_BLIPS) then {_shown pushBack [_vehicle, _position, _color, _vehicle isNotEqualTo _unit]};
    } else {
        // The colour of the player wins on board
        if (_own) then {(_shown select _index) set [2, _color]};
    };
    if (leader _unit isEqualTo _unit) then {
        _labels pushBack [ASLToAGL (_position vectorAdd [0, 0, 0.06 * _size]), groupId group _unit, [0.75, 0.95, 1, 0.9]];
    };
} forEach allUnits;
_map set ["labels", _labels];

private _blips = _map get "blips";
private _tier = (_map get "tier") max 0;
private _new = [];
{
    _x params ["_vehicle", "_position", "_color", "_isVehicle"];
    private _type = [QGVAR(blip_man), QGVAR(blip_vehicle)] select _isVehicle;
    private _index = _blips findIf {typeOf _x isEqualTo _type};
    private _blip = objNull;
    if (_index >= 0) then {
        _blip = _blips deleteAt _index;
    } else {
        _blip = createSimpleObject [_type, _position, true];
        _blip setObjectMaterial [0, format [QPATHTOF(data\blip_%1.rvmat), _tier]];
    };
    _blip setObjectTexture [0, _color];
    _blip setPosWorld _position;
    private _direction = getDirVisual _vehicle;
    _blip setVectorDirAndUp [[sin _direction, cos _direction, 0], [0, 0, 1]];
    _blip setObjectScale (([0.05, 0.07] select _isVehicle) * _size);
    _new pushBack _blip;
} forEach _shown;
{deleteVehicle _x} forEach _blips;
_map set ["blips", _new];
