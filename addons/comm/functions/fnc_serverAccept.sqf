#include "..\script_component.hpp"
// A unit answers a pending call
params ["_unit", "_inviteId", ["_useTable", true]];

private _index = GVAR(invites) findIf {(_x select 0) isEqualTo _inviteId};
if (_index < 0 || {!alive _unit}) exitWith {};
(GVAR(invites) select _index) params ["", "_caller", "_target", "", "_callerTable"];

// Only the called unit, or somebody standing at the called projector, can answer
if (_target isNotEqualTo _unit && {_unit distance _target > TABLE_RANGE + 1}) exitWith {};
if (_target isNotEqualTo _unit) then {_useTable = true};
GVAR(invites) deleteAt _index;
GVAR(dirty) = true;
if (!alive _caller) exitWith {};

// Projector of each side: the communicator or the fixed one next to the unit, as chosen, or the other when it is not available
private _fnc_projector = {
    params ["_who", "_callId", "_table"];
    private _portable = [_who] call FUNC(hasCommunicator);
    private _fixed = [_who] call FUNC(findProjector);
    private _busy = GVAR(calls) findIf {(_x select 0) isNotEqualTo _callId && {(_x select 1) findIf {(_x select 1) isEqualTo _fixed} >= 0}} >= 0;
    if (!isNull _fixed && {!_busy} && {_table || !_portable}) exitWith {_fixed};
    if (!_portable) exitWith {objNull};
    private _puck = createVehicle [QGVAR(puck), [0, 0, 0], [], 0, "CAN_COLLIDE"];
    [_who, _puck, true] call FUNC(serverPlace);
    _puck
};

// The answering unit leaves its previous call, the caller stays in his (conference)
private _call = [_caller] call FUNC(callOf);
if (_call isEqualTo [] || {(_call select 1) findIf {(_x select 0) isEqualTo _unit} < 0}) then {[_unit] call FUNC(serverHangup)};

private _isNew = _call isEqualTo [];
if (_isNew) then {
    private _projector = [_caller, -1, _callerTable] call _fnc_projector;
    if (isNull _projector) exitWith {};
    _call = [GVAR(nextId), [[_caller, _projector]]];
    GVAR(nextId) = GVAR(nextId) + 1;
};
if (_call isEqualTo []) exitWith {};
if ((_call select 1) findIf {(_x select 0) isEqualTo _unit} >= 0) exitWith {};

private _projector = [_unit, _call select 0, _useTable] call _fnc_projector;
if (isNull _projector) exitWith {
    if (_isNew) then {
        private _own = (_call select 1) select 0 select 1;
        if (_own isKindOf QGVAR(puck)) then {deleteVehicle _own};
    };
    [QGVAR(notify), ["NoProjector", ""], _caller] call CBA_fnc_targetEvent;
};
(_call select 1) pushBack [_unit, _projector];
if (_isNew) then {GVAR(calls) pushBack _call};

[_call select 0] call FUNC(serverVoice);
[QGVAR(sound), [((_call select 1) apply {_x select 1}) arrayIntersect ((_call select 1) apply {_x select 1}), QGVAR(connect)]] call CBA_fnc_globalEvent;
