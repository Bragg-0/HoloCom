#include "..\script_component.hpp"
// Every frame: places the camera, the panel and the light of each hologram
if (GVAR(holograms) isEqualTo createHashMap) exitWith {};

private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
private _time = diag_tickTime;
private _tier = [0, [1, 2] select (sunOrMoon > 0.9)] select (sunOrMoon > 0.15);
{
    private _hologram = _y;
    private _projector = _hologram get "projector";
    if (isNull _projector) then {continue};
    [_hologram] call FUNC(figureUpdate);
    (_hologram get "info") params ["_scale", "_height"];

    // Direction the hologram faces: the local participant. Fixed for a projector on the ground, so that one can walk around
    private _front = _hologram get "front";
    if (_front < 0 || {!isNull attachedTo _projector}) then {
        private _viewer = _hologram get "viewer";
        _front = [_projector getDir _viewer, (getDirVisual _viewer) + 180] select (!isNull attachedTo _projector);
        _hologram set ["front", _front];
    };

    // Several callers stand side by side
    private _side = ((_hologram get "index") - ((_hologram get "count") - 1) / 2) * 0.85 * _scale;
    private _base = (_projector modelToWorldVisualWorld [0, 0, _height]) vectorAdd [_side * cos _front, -_side * sin _front, 0.06 * _scale];
    private _center = _base vectorAdd [0, 0, FRAME_CENTER * _scale];

    private _view = _center vectorDiff _eye;
    private _distance = vectorMagnitude _view;
    if (_distance < 0.05) then {continue};
    _view = vectorNormalized _view;
    // The panel is never seen from straight above
    _view set [2, (_view select 2) max -0.9 min 0.9];
    _view = vectorNormalized _view;
    private _right = vectorNormalized (_view vectorCrossProduct [0, 0, 1]);
    private _up = _right vectorCrossProduct _view;

    // Same view on the stage, where the figure faces north
    private _cos = cos _front;
    private _sin = sin _front;
    private _fnc_toStage = {[(_this select 0) * _cos - (_this select 1) * _sin, (_this select 0) * _sin + (_this select 1) * _cos, _this select 2]};
    private _stageView = _view call _fnc_toStage;
    private _stageUp = _up call _fnc_toStage;
    private _stageCenter = ((_hologram get "figure") modelToWorldVisualWorld [0, 0, 0]) vectorAdd [0, 0, FRAME_CENTER];
    private _camDistance = _distance / _scale max CAM_DIST_MIN min CAM_DIST_MAX;

    private _camera = _hologram get "camera";
    _camera setPosASL (_stageCenter vectorDiff (_stageView vectorMultiply _camDistance));
    _camera setVectorDirAndUp [_stageView, _stageUp];
    _camera camSetFov (FRAME_SIZE / 2 / _camDistance * FOV_FACTOR);
    _camera camCommit 0;

    private _backdrop = _hologram get "backdrop";
    _backdrop setPosWorld (_stageCenter vectorAdd (_stageView vectorMultiply 3));
    _backdrop setVectorDirAndUp [_stageView, _stageUp];
    _backdrop setObjectScale 14;

    // Unstable signal: slight flicker, short glitches, fades in and out of nothing when it starts
    private _age = _time - (_hologram get "start");
    private _flicker = 0.94 + 0.04 * sin (_time * 2900) + 0.02 * sin (_time * 7700);
    private _glitch = (_age < 0.7 && {random 1 < 0.5}) || {random 1 < 0.004};
    if (_glitch) then {
        _flicker = _flicker * (0.35 + random 0.5);
        _center = _center vectorAdd (_right vectorMultiply ((random 0.08 - 0.04) * _scale));
    };
    private _level = (_age / 0.7 min 1) * _flicker * GVAR(brightness);
    (_hologram get "target") setPiPEffect [3, 1, _level, 1.1, -0.03, [0, 0, 0, 0], [0.3, 0.72, 1.35, 0], [0.299, 0.587, 0.114, 0]];

    // The display exists once the texture has been drawn a first time
    private _display = findDisplay (_hologram get "target");
    if (!isNull _display) then {
        if !(_hologram get "ready") then {
            _hologram set ["ready", true];
            private _picture = _display getVariable [QGVAR(picture), controlNull];
            if (isNull _picture) then {
                _picture = _display ctrlCreate ["RscPicture", -1];
                _display setVariable [QGVAR(picture), _picture];
            };
            // In a display used as a texture, 0..1 is the whole texture, whatever the interface size of the player.
            // The camera films with the proportions of the screen: the picture is widened to restore them, its sides are cut
            private _aspect = getResolution select 4;
            _picture ctrlSetPosition [(1 - _aspect) / 2, 0, _aspect, 1];
            _picture ctrlCommit 0;
            _picture ctrlSetText format ["#(argb,1024,1024,1)r2t(%1,1.0)", _hologram get "target"];
        };
        displayUpdate _display;
    };

    private _screen = _hologram get "screen";
    if (_tier != (_hologram get "tier")) then {
        _hologram set ["tier", _tier];
        {_x setLightIntensity ([1500, 15000, 4000] select _tier)} forEach (_hologram get "lights");
        _screen setObjectMaterial [0, format [QPATHTOF(data\holo_%1.rvmat), _tier]];
        _screen setObjectMaterial [1, format [QPATHTOF(data\holo_dim_%1.rvmat), _tier]];
        (_hologram get "beam") setObjectMaterial [0, format [QPATHTOF(data\beam_%1.rvmat), _tier]];
    };
    _screen setPosWorld _center;
    _screen setVectorDirAndUp [_view, _up];
    _screen setObjectScale (FRAME_SIZE * _scale);

    private _beam = _hologram get "beam";
    _beam setPosWorld (_base vectorAdd [0, 0, -0.06 * _scale]);
    _beam setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
    _beam setObjectScale (1.3 * _scale);

    private _glow = _hologram get "glow";
    _glow setPosASL (_center vectorDiff (_view vectorMultiply (0.5 * _scale)));
    _glow setLightIntensity (900 * _scale * _scale * _level);
} forEach GVAR(holograms);
