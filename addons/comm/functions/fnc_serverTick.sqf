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
            || {_unit distance _projector > LEAVE_RANGE}
            || {_projector isKindOf QGVAR(puck) && {!([_unit] call FUNC(hasCommunicator))}}
        ) then {
            [_unit] call FUNC(serverHangup);
        } else {
            // Portable projector in hand: follows the stance, but not the small movements of the head
            private _height = (([_unit] call FUNC(eyes)) select 2) - ((getPosASL _unit) select 2);
            if (attachedTo _projector isEqualTo _unit && {abs (_height - (_projector getVariable [QGVAR(eyes), 0])) > 0.15}) then {
                [_unit, _projector, true] call FUNC(serverPlace);
            };
        };
    } forEach (_x select 1);
} forEach +GVAR(calls);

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
