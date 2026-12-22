#include "..\script_component.hpp"
// Every frame: raises the terrain, refreshes the drawing of the map and shows the names and the aim of the player
if (count GVAR(maps) == 0) exitWith {GVAR(mapAim) = []};

private _tier = GVAR(tier);
{
    private _map = _y;
    private _projector = _map get "projector";
    if (isNull _projector) then {continue};
    private _tiles = _map get "tiles";
    private _size = _map get "size";

    // The north of the map is the real north, whatever the direction of the table
    private _origin = _projector modelToWorldVisualWorld [0, 0, _map get "lift"];
    if (_origin isNotEqualTo (_map get "origin")) then {
        _map set ["origin", _origin];
        {
            _x setPosWorld _origin;
            _x setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
            _x setObjectScale _size;
        } forEach _tiles;
        (_map get "glow") setPosASL (_origin vectorAdd [0, 0, 0.8]);
    };
    if (_tier != (_map get "tier")) then {
        _map set ["tier", _tier];
        {
            _x setObjectMaterial [0, format [QPATHTOF(data\relief_%1.rvmat), _tier]];
            _x setObjectMaterial [1, format [QPATHTOF(data\relief_edge_%1.rvmat), _tier]];
            // Opaque by day: the light of the hologram would be lost in front of a sunlit floor
            _x setObjectTexture [2, ["#(argb,8,8,3)color(0.01,0.05,0.1,0.95,CA)", "#(argb,8,8,3)color(0.04,0.17,0.3,1,CA)"] select (_tier >= LIGHT_SUN - 1)];
        } forEach _tiles;
        {_x setObjectMaterial [0, format [QPATHTOF(data\blip_%1.rvmat), _tier]]} forEach (_map get "blips");
    };

    private _queue = _map get "queue";
    if (_queue isNotEqualTo []) then {
        private _index = _queue deleteAt 0;
        private _tile = _tiles select _index;
        private _heights = (_map get "heights") select _index;
        private _base = _map get "base";
        private _ratio = _map get "ratio";
        {
            _tile animate [_x select 0, ((_heights select _forEachIndex) - _base) * _ratio, true];
        } forEach (GVAR(mapGrid) select _index);
        _tile hideObject false;
    };

    // The display exists once the texture has been drawn a first time
    private _display = findDisplay (_map get "target");
    if (!isNull _display && {diag_tickTime > (_map get "redraw")}) then {
        private _control = _display getVariable [QGVAR(map), controlNull];
        if (isNull _control) then {
            _control = _display ctrlCreate [QGVAR(map), -1];
            _control ctrlSetPosition [0, 0, 1, 1];
            _control ctrlCommit 0;
            _display setVariable [QGVAR(map), _control];
        };
        (_map get "view") params ["_center", "_radius"];
        private _width = ((_control ctrlMapScreenToWorld [1, 0.5]) select 0) - ((_control ctrlMapScreenToWorld [0, 0.5]) select 0);
        private _framed = abs (_width - 2 * _radius) < _radius * 0.01 && {(_control ctrlMapScreenToWorld [0.5, 0.5]) distance2D _center < _radius * 0.01};
        if (!_framed && {_width > 0}) then {
            _control ctrlMapAnimAdd [0, ctrlMapScale _control * 2 * _radius / _width, _center];
            ctrlMapAnimCommit _control;
        };
        displayUpdate _display;
        // The markers of the players are drawn by the map itself
        _map set ["redraw", diag_tickTime + ([0, 0.5] select _framed)];
    };

    {
        _x params ["_position", "_text", "_color"];
        drawIcon3D ["", _color, _position, 0, -0.9, 0, _text, 2, 0.028, "RobotoCondensed", "center"];
    } forEach (_map get "labels");
} forEach GVAR(maps);

GVAR(mapAim) = call FUNC(mapAim);
if (GVAR(mapAim) isNotEqualTo []) then {
    GVAR(mapAim) params ["_position", "_ground"];
    drawIcon3D ["\a3\ui_f\data\map\groupicons\selector_selectable_ca.paa", [1, 0.85, 0.4, 0.9], ASLToAGL _position, 0.6, 0.6, 0,
        format ["%1 - %2 m", mapGridPosition _ground, round (getTerrainHeightASL _ground max 0)], 2, 0.026, "RobotoCondensed", "right"];
};
