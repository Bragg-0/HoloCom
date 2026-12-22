#include "..\script_component.hpp"
params ["_key"];

private _hologram = GVAR(holograms) deleteAt _key;
if (isNil "_hologram") exitWith {};
private _camera = _hologram get "camera";
_camera cameraEffect ["terminate", "back", _hologram get "target"];
camDestroy _camera;
{deleteVehicle _x} forEach (_hologram get "objects");
{_x ctrlShow false} forEach (_hologram getOrDefault ["controls", []]);
(_hologram get "projector") hideObject false;
