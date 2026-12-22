#include "..\script_component.hpp"
// Every frame: places the camera, the panel and the light of each hologram
if (GVAR(holograms) isEqualTo createHashMap) exitWith {};

private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
private _time = diag_tickTime;
private _player = call CBA_fnc_currentUnit;
private _vehicle = objectParent _player;
private _inside = cameraView isEqualTo "INTERNAL" && {cameraOn isEqualTo _vehicle};
// In the vehicle the hologram stays in front of the player: it comes back into view when he turns his head, or with his turret
if (_inside) then {
    private _look = _vehicle vectorWorldToModelVisual ((AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff _eye);
    private _heading = (_look select 0) atan2 (_look select 1);
    if (isNil QGVAR(cabinHeading)) then {GVAR(cabinHeading) = _heading};
    private _turn = ((_heading - GVAR(cabinHeading) + 540) mod 360) - 180;
    GVAR(cabinHeading) = GVAR(cabinHeading) + _turn * (diag_deltaTime / 0.8 min 1);
} else {
    GVAR(cabinHeading) = nil;
};
private _tier = GVAR(tier);
private _daylight = [0, [1, 2] select (sunOrMoon > 0.9)] select (sunOrMoon > 0.15);
{
    private _hologram = _y;
    private _projector = _hologram get "projector";
    if (isNull _projector) then {continue};
    [_hologram] call FUNC(figureUpdate);
    (_hologram get "info") params ["_scale", "_height"];

    // How it is seen: 0 in the world, 1 over the interior of the vehicle, 2 in a corner of the screen, 3 hidden (see hologramCabin)
    private _viewer = _hologram get "viewer";
    private _seated = !isNull objectParent _viewer && {attachedTo _projector isEqualTo _viewer};
    private _mode = 0;
    if (_seated) then {
        if (_viewer isEqualTo _player) exitWith {_mode = [2, 1] select _inside};
        // The game puts some crew members at the centre of their vehicle instead of their seat: nothing is shown then
        if ((_viewer modelToWorldVisual [0, 0, 0]) distance (objectParent _viewer modelToWorldVisual [0, 0, 0]) < 0.1) then {_mode = 3};
    };

    // Axes of the hologram: to its right, in front of it, up. It faces the local participant.
    // Fixed for a projector on the ground, so that one can walk around. In a vehicle, it leans with the seat
    private _axes = [];
    // Around a table: everybody stands on the floor, turned towards its centre
    private _place = [];
    if (GVAR(around) && {_projector in GVAR(projectors)}) then {
        private _unit = _hologram get "unit";
        _place = (_projector getVariable [QGVAR(places), []]) select {(_x select 0) isEqualTo _unit};
    };
    private _origin = _projector modelToWorldVisualWorld [0, 0, _height];
    if (_seated) then {
        private _axisFront = vectorDirVisual _viewer;
        private _axisUp = vectorUpVisual _viewer;
        if (_mode == 1) then {
            // The camera is the only reliable position of a seat
            _axisFront = _vehicle vectorModelToWorldVisual [sin GVAR(cabinHeading), cos GVAR(cabinHeading), 0];
            _axisUp = vectorUpVisual _vehicle;
            SEAT_OFFSET params ["_x1", "_y1", "_z1"];
            _origin = _eye vectorAdd ((_axisFront vectorCrossProduct _axisUp) vectorMultiply _x1) vectorAdd (_axisFront vectorMultiply _y1) vectorAdd (_axisUp vectorMultiply (_z1 + _height));
        };
        _axisFront = _axisFront vectorMultiply -1;
        _axes = [_axisFront vectorCrossProduct _axisUp, _axisFront, _axisUp];
    };
    if (_place isNotEqualTo []) then {
        private _angle = _place select 0 select 1;
        ([_projector] call FUNC(ringRadius)) params ["_radius", "_floor"];
        _origin = _projector modelToWorldVisualWorld [_radius * sin _angle, _radius * cos _angle, _floor];
        private _out = _projector vectorModelToWorldVisual [sin _angle, cos _angle, 0];
        private _front = ((_out select 0) atan2 (_out select 1)) + 180;
        _axes = [[cos _front, -sin _front, 0], [sin _front, cos _front, 0], [0, 0, 1]];
        _height = 0;
    };
    if (_axes isEqualTo []) then {
        private _front = _hologram get "front";
        if (_front < 0 || {!isNull attachedTo _projector}) then {
            _front = [_projector getDir _viewer, (getDirVisual _viewer) + 180] select (!isNull attachedTo _projector);
            _hologram set ["front", _front];
        };
        _axes = [[cos _front, -sin _front, 0], [sin _front, cos _front, 0], [0, 0, 1]];
    };
    _axes params ["_axisRight", "_axisFront", "_axisUp"];
    private _fnc_toWorld = {
        params ["_x1", "_y1", "_z1"];
        (_axisRight vectorMultiply _x1) vectorAdd (_axisFront vectorMultiply _y1) vectorAdd (_axisUp vectorMultiply _z1)
    };

    // Several callers stand side by side
    private _side = if (_place isNotEqualTo []) then {0} else {((_hologram get "index") - ((_hologram get "count") - 1) / 2) * 0.85 * _scale};
    private _base = _origin vectorAdd ([_side, 0, 0.06 * _scale] call _fnc_toWorld);
    private _center = _base vectorAdd (_axisUp vectorMultiply (FRAME_CENTER * _scale));

    private _view = _center vectorDiff _eye;
    private _distance = vectorMagnitude _view;
    if (_distance < 0.05) then {continue};
    // Same view on the stage, where the figure faces north
    private _stageView = vectorNormalized ([_view vectorDotProduct _axisRight, _view vectorDotProduct _axisFront, _view vectorDotProduct _axisUp]);
    if (_mode == 2) then {
        // Seen by the occupant from his seat, whatever the camera
        _stageView = vectorNormalized [0, -1, -0.2];
        _distance = 0.6;
    };
    // The panel is never seen from straight above
    _stageView set [2, (_stageView select 2) max -0.9 min 0.9];
    _stageView = vectorNormalized _stageView;
    private _stageRight = vectorNormalized (_stageView vectorCrossProduct [0, 0, 1]);
    private _stageUp = _stageRight vectorCrossProduct _stageView;
    _view = _stageView call _fnc_toWorld;
    private _right = _stageRight call _fnc_toWorld;
    private _up = _stageUp call _fnc_toWorld;
    private _stageCenter = ((_hologram get "figure") modelToWorldVisualWorld (_hologram get "shift")) vectorAdd [0, 0, FRAME_CENTER];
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
    private _level = (_age / 0.7 min 1) * _flicker * ([GVAR(tierGain), GVAR(brightness)] select (_mode in [1, 2])); // the interface has no exposure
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

    // The interior of a vehicle is always drawn over the world: the hologram is drawn over it, in the interface
    [_hologram, _mode, _origin vectorDiff (_axisUp vectorMultiply _height), _base, _center, _view, _up, _axisFront, _axisUp] call FUNC(hologramCabin);

    private _screen = _hologram get "screen";
    if (_tier != (_hologram get "tier")) then {
        _hologram set ["tier", _tier];
        {_x setLightIntensity ([1500, 15000, 4000] select _daylight)} forEach (_hologram get "lights");
        _screen setObjectMaterial [0, format [QPATHTOF(data\holo_%1.rvmat), _tier]];
        _screen setObjectMaterial [1, format [QPATHTOF(data\holo_dim_%1.rvmat), _tier]];
        (_hologram get "beam") setObjectMaterial [0, format [QPATHTOF(data\beam_%1.rvmat), _tier]];
    };
    _screen setPosWorld _center;
    _screen setVectorDirAndUp [_view, _up];
    _screen setObjectScale (FRAME_SIZE * _scale);

    private _shade = _hologram get "shade";
    _shade hideObject (!GVAR(sun) || {_mode > 0});
    _shade setPosWorld (_center vectorAdd ((vectorNormalized _view) vectorMultiply (0.1 * _scale)));
    _shade setVectorDirAndUp [_view, _up];
    _shade setObjectScale (FRAME_SIZE * _scale);

    private _beam = _hologram get "beam";
    _beam setPosWorld (_base vectorDiff (_axisUp vectorMultiply (0.06 * _scale)));
    _beam setVectorDirAndUp [_axisFront, _axisUp];
    _beam setObjectScale (1.3 * _scale);

    private _glow = _hologram get "glow";
    _glow setPosASL (_center vectorDiff (_view vectorMultiply (0.5 * _scale)));
    _glow setLightIntensity (900 * _scale * _scale * _level / (_hologram get "count"));
} forEach GVAR(holograms);
