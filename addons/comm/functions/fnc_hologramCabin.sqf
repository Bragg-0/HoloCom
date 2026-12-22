#include "..\script_component.hpp"
// Draws a hologram in the interface, in front of the interior of the vehicle of the player.
// _mode: 0 hidden (the hologram is drawn in the world), 1 at its place in the vehicle, 2 at the bottom left of the screen, 3 hidden
params ["_hologram", "_mode", "_origin", "_base", "_center", "_view", "_up", "_axisFront", "_axisUp"];

if (visibleMap && {_mode > 0}) then {_mode = 3};
private _projector = _hologram get "projector";
private _controls = _hologram getOrDefault ["controls", []];
if (_mode == 0 && {(_hologram getOrDefault ["mode", 0]) == 0}) exitWith {};

// The panel, the light and the projector of the world are hidden meanwhile
if (_mode isNotEqualTo (_hologram getOrDefault ["mode", 0])) then {
    _hologram set ["mode", _mode];
    {_x hideObject (_mode > 0)} forEach [_hologram get "screen", _hologram get "beam", _projector];
};
if (_mode > 0 && {!isObjectHidden _projector}) then {_projector hideObject true}; // shown again by another hologram that ended
if (_mode in [0, 3]) exitWith {
    {_x ctrlShow false} forEach _controls;
    _hologram set ["controls", []];
};

private _display = uiNamespace getVariable [QGVAR(cabinDisplay), displayNull];
if (isNull _display) then {
    (QGVAR(cabin) call BIS_fnc_rscLayer) cutRsc [QGVAR(cabin), "PLAIN", 0, false];
    _display = uiNamespace getVariable [QGVAR(cabinDisplay), displayNull];
};
if (isNull _display) exitWith {};
if (_controls isEqualTo [] || {isNull (_controls select 0)}) then {
    // Panel with the proportions of the screen
    private _aspect = getResolution select 4;
    private _differences = CABIN_ASPECTS apply {abs (_x - _aspect)};
    private _index = _differences find selectMin _differences;
    _controls = [QGVAR(cabin_shade), QGVAR(cabin_puck), QGVAR(cabin_beam), format ["%1_%2_%3", QGVAR(cabin), _hologram get "slot", _index]] apply {
        // The game does not remove the 3D controls it is asked to delete: they are hidden, and used again by the next hologram
        private _name = format ["%1:%2", _x, _hologram get "slot"];
        private _control = _display getVariable [_name, controlNull];
        if (isNull _control) then {
            _control = _display ctrlCreate [_x, -1];
            _display setVariable [_name, _control];
        };
        _control
    };
    _hologram set ["controls", _controls];
};
_controls params ["_shade", "_puck", "_beam", "_screen"];

(_hologram get "info") params ["_scale"];
private _points = [_center, _center, _base vectorDiff (_axisUp vectorMultiply (0.06 * _scale)), _origin];
private _directions = [[_view, _up], [_view, _up], [_axisFront, _axisUp], [_axisFront, _axisUp]];
private _zoom = 1; // apparent size compared with an object of the interface
private _place = [];

if (_mode == 1) then {
    // From the world to the axes of the camera: right, forward, up
    private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
    private _cameraAxes = [[1, 0, 0], [0, 0, 1], [0, 1, 0]] apply {(AGLToASL positionCameraToWorld _x) vectorDiff _eye};
    private _fnc_toCamera = {
        private _vector = _this;
        _cameraAxes apply {_vector vectorDotProduct _x}
    };
    _points = _points apply {(_x vectorDiff _eye) call _fnc_toCamera};
    _directions = _directions apply {_x apply {_x call _fnc_toCamera}};

    // Field of view: distance on the screen between two directions
    private _middle = worldToScreen positionCameraToWorld [0, 0, 100];
    private _top = worldToScreen positionCameraToWorld [0, 10, 100];
    if (_middle isEqualTo [] || {_top isEqualTo []}) exitWith {_points = []};
    _zoom = ((_middle select 1) - (_top select 1)) * 10 / safeZoneH / CABIN_FOCAL;
    _place = [0.5, 0.5];
} else {
    // Seen slightly from above, in the corner of the screen
    private _tilt = [[0, 1, 0], [0, -0.2, 0.98]];
    private _side = ((_hologram get "count") - (_hologram get "index") - 0.5) * 0.85 * _scale;
    _points = [[_side, 1.1, FRAME_CENTER * _scale], [_side, 1.1, FRAME_CENTER * _scale], [_side, 1.1, 0], [((_hologram get "count") / 2) * 0.85 * _scale, 1.1, -0.024]];
    _directions = [[[0, 1, 0], [0, 0, 1]], [[0, 1, 0], [0, 0, 1]], _tilt, _tilt];
    _place = [safeZoneX + 0.02 * safeZoneW, safeZoneY + 0.78 * safeZoneH];
};

private _sizes = [FRAME_SIZE * _scale, FRAME_SIZE * _scale, 1.3 * _scale, 1];
{
    private _point = _points param [_forEachIndex, [0, -1, 0]];
    _point params ["_x1", "_depth", "_z1"];
    // One projector, even with several callers
    private _show = _depth > 0.1 && {_x isNotEqualTo _puck || {(_hologram get "index") == 0}};
    _x ctrlShow _show;
    if (!_show) then {continue};
    private _unit = _zoom * CABIN_FOCAL * safeZoneH / _depth;
    _x ctrlSetPosition [(_place select 0) + _x1 * _unit * 0.75, _depth, (_place select 1) - _z1 * _unit];
    _x ctrlSetModelScale ((_sizes select _forEachIndex) * _zoom * safeZoneH);
    _x ctrlSetModelDirAndUp (_directions select _forEachIndex);
    _x ctrlCommit 0;
} forEach [_shade, _screen, _beam, _puck];
