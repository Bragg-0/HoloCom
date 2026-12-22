#include "..\script_component.hpp"
// A unit leaves its call and drops its outgoing calls. A call with a single side left is over: one participant, or
// several around the same projector
params ["_unit"];

private _pending = count GVAR(invites);
GVAR(invites) = GVAR(invites) select {(_x select 1) isNotEqualTo _unit};
if (count GVAR(invites) != _pending) then {GVAR(dirty) = true};

private _call = [_unit] call FUNC(callOf);
if (_call isEqualTo []) exitWith {};
_call params ["_callId", "_participants"];

private _left = _participants select {(_x select 0) isEqualTo _unit};
private _remaining = _participants - _left;
private _sides = _remaining apply {_x select 1};
if (count (_sides arrayIntersect _sides) < 2) then {
    _left append _remaining;
    _remaining = [];
};
_call set [1, _remaining];
if (_remaining isEqualTo []) then {GVAR(calls) = GVAR(calls) select {(_x select 0) isNotEqualTo _callId}};
GVAR(dirty) = true;

[_callId, _left apply {_x select 0}] call FUNC(serverVoice);
[QGVAR(sound), [((_left apply {_x select 1}) arrayIntersect (_left apply {_x select 1})) select {!isNull _x} apply {[_x, getPosASL _x] select (_x isKindOf QGVAR(puck))}, QGVAR(end)]] call CBA_fnc_globalEvent;
{
    if ((_x select 1) isKindOf QGVAR(puck)) then {deleteVehicle (_x select 1)};
} forEach _left;
