#include "..\script_component.hpp"
// Starts drawing _unit above _projector.
// A local copy of the unit stands in front of a black panel, high above the projector. A camera films it from the
// direction in which the spectator looks at the projector: the picture, drawn with additive blending on a panel
// facing him, is seen as a volume, whatever the equipment of the unit and the size of the hologram.
params ["_key", "_projector", "_unit"];

// The slots are reused: their display stays in memory once created
private _used = (values GVAR(holograms)) apply {_x get "slot"};
private _slot = 0;
while {_slot in _used} do {_slot = _slot + 1};
private _target = format ["brgholo%1", _slot];

private _stage = getPosASL _projector;
_stage = [_stage select 0, _stage select 1, 1500 + 40 * _slot];

// An attached object is simulated at the rate of its parent: never with a simple object, twice a second with most props.
// With a logic it is every frame, so that the animations of the figure play smoothly
private _anchor = "Logic" createVehicleLocal [0, 0, 0];
_anchor setPosASL _stage;
private _figure = QGVAR(figure) createVehicleLocal [0, 0, 0];
_figure allowDamage false;
_figure setPosASL _stage;
_figure attachTo [_anchor, [0, 0, 0]];

private _backdrop = createSimpleObject [QPATHTOF(data\models\backdrop.p3d), _stage, true];

// Same light by day and by night
private _lights = [[2.2, 2.5, 2.6], [-2.5, 1.5, 1.2]] apply {
    private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
    _light setPosASL (_stage vectorAdd _x);
    _light setLightColor [1, 1, 1];
    _light setLightAmbient [0.25, 0.25, 0.25];
    _light setLightAttenuation [0, 0, 0, 2];
    _light setLightDayLight true;
    _light
};

private _camera = "camera" camCreate (ASLToAGL _stage);
_camera cameraEffect ["internal", "back", _target];

private _screen = createSimpleObject [QGVAR(screen), getPosASL _projector, true];
// The engine draws the picture of a camera as opaque. Shown in a display used as a texture ("ca" = with transparency),
// the additive blending of the material is respected and the black background disappears
{_screen setObjectTexture [_x, format ["#(argb,1024,1024,1)ui('RscDisplayEmpty','%1','ca')", _target]]} forEach [0, 1];
private _shade = createSimpleObject [QPATHTOF(data\models\shade.p3d), getPosASL _projector, true];
_shade hideObject true;
private _beam = createSimpleObject [QGVAR(beam), getPosASL _projector, true];
private _glow = "#lightpoint" createVehicleLocal [0, 0, 0];
_glow setLightColor [0.25, 0.6, 1];
_glow setLightAmbient [0.05, 0.12, 0.2];
_glow setLightDayLight true;

private _hologram = createHashMapFromArray [
    ["projector", _projector], ["unit", _unit], ["target", _target], ["stage", _stage], ["figure", _figure], ["camera", _camera],
    ["screen", _screen], ["shade", _shade], ["beam", _beam], ["glow", _glow], ["backdrop", _backdrop], ["start", diag_tickTime],
    ["slot", _slot], ["lights", _lights], ["ready", false], ["tier", -1], ["index", 0], ["count", 1], ["front", -1],
    ["objects", [_figure, _anchor, _backdrop, _screen, _shade, _beam, _glow] + _lights]
];
GVAR(holograms) set [_key, _hologram];
[_hologram] call FUNC(figureUpdate);
_hologram
