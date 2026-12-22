#include "..\script_component.hpp"
private _player = call CBA_fnc_currentUnit;
if (isNull _player || {isNil QGVAR(calls)} || {isNil QGVAR(invites)} || {isNil QGVAR(projectors)}) exitWith {};

GVAR(nearProjector) = [_player] call FUNC(findProjector);
GVAR(incoming) = [_player] call FUNC(invitesFor);

private _call = [_player] call FUNC(callOf);
GVAR(busy) = _call isNotEqualTo [] || {GVAR(invites) findIf {(_x select 1) isEqualTo _player} >= 0};
GVAR(portable) = _call isNotEqualTo [] && {isNull objectParent _player} && {
    (_call select 1) findIf {(_x select 0) isEqualTo _player && {(_x select 1) isKindOf QGVAR(puck)}} >= 0
};
// A call is in progress on the table next to the player, without him
GVAR(joinable) = _call isEqualTo [] && {!isNull GVAR(nearProjector)} && {
    GVAR(calls) findIf {(_x select 1) findIf {(_x select 1) isEqualTo GVAR(nearProjector)} >= 0} >= 0
};

private _tableFree = !isNull GVAR(nearProjector) && {GVAR(calls) findIf {(_x select 1) findIf {(_x select 1) isEqualTo GVAR(nearProjector)} >= 0} < 0};
// A personal call can also be answered on the table
GVAR(tableAnswer) = _tableFree && {GVAR(incoming) isNotEqualTo []} && {(GVAR(incoming) select 0 select 2) isEqualTo _player};
GVAR(mapState) = 0;
if (!isNull GVAR(nearProjector) && {GVAR(around) || _tableFree}) then {
    GVAR(mapState) = [2, 1] select ((GVAR(nearProjector) getVariable [QGVAR(map), []]) isEqualTo []);
};

// Ringing: projectors around, communicator of the player
if (diag_tickTime > GVAR(lastRing) + 2.5 && {GVAR(invites) isNotEqualTo []}) then {
    GVAR(lastRing) = diag_tickTime;
    {
        private _target = _x select 2;
        if (_target isEqualTo _player || {_target distance _player < 40}) then {_target say3D [QGVAR(ring), 40]};
    } forEach GVAR(invites);
};
if (GVAR(incoming) isNotEqualTo []) then {
    (GVAR(incoming) select 0) params ["_inviteId", "_caller"];
    if (_inviteId isNotEqualTo GVAR(announced)) then {
        GVAR(announced) = _inviteId;
        [[ICON, 1.2], [format [LLSTRING(NotifyIncoming), name _caller]], [LLSTRING(NotifyIncomingTip)]] call CBA_fnc_notify;
    };
};

if (!isNull findDisplay IDD_TERMINAL) then {call FUNC(terminalRefresh)};
