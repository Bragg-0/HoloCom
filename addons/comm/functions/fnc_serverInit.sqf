#include "..\script_component.hpp"
[QGVAR(call), LINKFUNC(serverCall)] call CBA_fnc_addEventHandler;
[QGVAR(accept), LINKFUNC(serverAccept)] call CBA_fnc_addEventHandler;
[QGVAR(join), LINKFUNC(serverJoin)] call CBA_fnc_addEventHandler;
[QGVAR(hangup), LINKFUNC(serverHangup)] call CBA_fnc_addEventHandler;
[QGVAR(map), LINKFUNC(serverMap)] call CBA_fnc_addEventHandler;
[QGVAR(decline), {
    params ["_unit", "_inviteId"];
    private _index = GVAR(invites) findIf {(_x select 0) isEqualTo _inviteId};
    if (_index < 0) exitWith {};
    private _invite = GVAR(invites) deleteAt _index;
    GVAR(dirty) = true;
    [QGVAR(notify), ["Declined", [_invite select 2] call FUNC(contactName)], _invite select 1] call CBA_fnc_targetEvent;
}] call CBA_fnc_addEventHandler;
[QGVAR(place), {
    params ["_unit"];
    private _call = [_unit] call FUNC(callOf);
    if (_call isEqualTo [] || {!isNull objectParent _unit}) exitWith {};
    private _projector = ((_call select 1) select {(_x select 0) isEqualTo _unit}) select 0 select 1;
    if !(_projector isKindOf QGVAR(puck)) exitWith {};
    [_unit, _projector, isNull attachedTo _projector] call FUNC(serverPlace);
}] call CBA_fnc_addEventHandler;

[LINKFUNC(serverTick), 0.25] call CBA_fnc_addPerFrameHandler;
