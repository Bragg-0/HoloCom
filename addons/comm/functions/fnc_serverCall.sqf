#include "..\script_component.hpp"
// A unit calls a contact: a unit or a fixed projector. Can be used by missions through the event:
//  ["brg_holocom_comm_call", [caller, target]] call CBA_fnc_serverEvent
// _useTable: false to use the communicator even next to a fixed projector
params ["_caller", "_target", ["_useTable", true]];

if (!alive _caller || {isNull _target} || {_caller isEqualTo _target}) exitWith {};
if (isNull ([_caller] call FUNC(findProjector)) && {!([_caller] call FUNC(hasCommunicator))}) exitWith {};

// Busy: already ringing, or already in a call
private _inCall = GVAR(calls) findIf {(_x select 1) findIf {_target in _x} >= 0} >= 0;
if (_inCall || {GVAR(invites) findIf {(_x select 2) isEqualTo _target || {(_x select 1) isEqualTo _target}} >= 0}) exitWith {
    [QGVAR(notify), ["Busy", [_target] call FUNC(contactName)], _caller] call CBA_fnc_targetEvent;
};

// One outgoing call at a time
GVAR(invites) = GVAR(invites) select {(_x select 1) isNotEqualTo _caller};
private _inviteId = GVAR(nextId);
GVAR(nextId) = GVAR(nextId) + 1;
GVAR(invites) pushBack [_inviteId, _caller, _target, CBA_missionTime + INVITE_TIME, _useTable];
GVAR(dirty) = true;

if (_target isKindOf "CAManBase" && {!isPlayer _target} && {GVAR(aiAnswer)}) then {
    [FUNC(serverAccept), [_target, _inviteId], 3] call CBA_fnc_waitAndExecute;
};
