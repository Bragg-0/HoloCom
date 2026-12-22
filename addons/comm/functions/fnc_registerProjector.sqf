#include "..\script_component.hpp"
/*
  Turns an object into a fixed projector. Server only.
  0: object <OBJECT>
  1: name in the list of contacts <STRING> (optional)
  2: size of the hologram, 1 = life size <NUMBER> (optional)
  3: height of the light source above the origin of the object, in metres <NUMBER> (optional)
  Example: [holotable, "Bridge", 1.5, 0.9] call brg_holocom_comm_fnc_registerProjector
*/
params [["_object", objNull, [objNull]], ["_name", "", [""]], ["_scale", -1, [0]], ["_height", -1, [0]]];

if (!isServer || {isNull _object}) exitWith {};
if (_name isNotEqualTo "") then {_object setVariable [QGVAR(name), _name, true]};
if (_scale > 0) then {_object setVariable [QGVAR(scale), _scale, true]};
if (_height >= 0) then {_object setVariable [QGVAR(height), _height, true]};
GVAR(projectors) pushBackUnique _object;
GVAR(dirty) = true;
