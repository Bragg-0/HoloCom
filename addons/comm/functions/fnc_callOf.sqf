#include "..\script_component.hpp"
// Call a unit takes part in: [callId, participants], or [] when it is not in a call
params ["_unit"];

private _index = GVAR(calls) findIf {(_x select 1) findIf {(_x select 0) isEqualTo _unit} >= 0};
if (_index < 0) exitWith {[]};
GVAR(calls) select _index
