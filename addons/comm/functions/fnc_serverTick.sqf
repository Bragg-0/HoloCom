#include "..\script_component.hpp"
// Ends the calls that cannot go on, drops the unanswered ones and publishes the state when it changed
{
    _x params ["_inviteId", "_caller", "_target", "_expiry"];
    if (isNull _target || {!alive _caller} || {CBA_missionTime > _expiry}) then {
        GVAR(invites) = GVAR(invites) select {(_x select 0) isNotEqualTo _inviteId};
        GVAR(dirty) = true;
        if (CBA_missionTime > _expiry) then {
            [QGVAR(notify), ["NoAnswer", [_target] call FUNC(contactName)], _caller] call CBA_fnc_targetEvent;
        };
    };
} forEach +GVAR(invites);

{
    {
        _x params ["_unit", "_projector"];
        if (!alive _unit
            || {isNull _projector}
            || {attachedTo _projector isNotEqualTo _unit && {_unit distance _projector > LEAVE_RANGE}} // held, it may lag behind a fast vehicle
            || {_projector isKindOf QGVAR(puck) && {!([_unit] call FUNC(hasCommunicator))}}
        ) then {
            [_unit] call FUNC(serverHangup);
            continue;
        };
        // Follows the unit in and out of vehicles
        if (_projector isKindOf QGVAR(puck)) then {
            private _seated = _projector getVariable [QGVAR(seated), false];
            private _move = if (isNull objectParent _unit) then {
                _seated && {!isNull attachedTo _projector}
            } else {
                !_seated || {isNull attachedTo _projector}
            };
            if (_move) then {[_unit, _projector, true] call FUNC(serverPlace)};
        };
    } forEach (_x select 1);
} forEach +GVAR(calls);

if (GVAR(around)) then {call FUNC(serverRing)};

if (objNull in GVAR(projectors)) then {
    GVAR(projectors) = GVAR(projectors) - [objNull];
    GVAR(dirty) = true;
};

if (GVAR(dirty)) then {
    GVAR(dirty) = false;
    publicVariable QGVAR(calls);
    publicVariable QGVAR(invites);
    publicVariable QGVAR(projectors);
};
