#include "..\script_component.hpp"
// A unit standing at a fixed projector joins the call in progress there. Can be used by missions through the event:
//  ["brg_holocom_comm_join", [unit, projector]] call CBA_fnc_serverEvent
params ["_unit", "_projector"];

if (!alive _unit || {isNull _projector} || {!(_projector in GVAR(projectors))} || {_unit distance _projector > TABLE_RANGE + 1}) exitWith {};
private _index = GVAR(calls) findIf {(_x select 1) findIf {(_x select 1) isEqualTo _projector} >= 0};
if (_index < 0) exitWith {};
private _call = GVAR(calls) select _index;
if ((_call select 1) findIf {(_x select 0) isEqualTo _unit} >= 0) exitWith {};

[_unit] call FUNC(serverHangup); // his previous call, if any
(_call select 1) pushBack [_unit, _projector];
GVAR(dirty) = true;
[_call select 0] call FUNC(serverVoice);
[QGVAR(sound), [[_projector], QGVAR(connect)]] call CBA_fnc_globalEvent;
