#include "..\script_component.hpp"
// Sends an action of the player to the server
params ["_action", ["_target", objNull]];

private _player = call CBA_fnc_currentUnit;
switch (_action) do {
    case "call": {
        [QGVAR(call), [_player, _target]] call CBA_fnc_serverEvent;
    };
    case "hangup"; case "place": {
        [format ["%1_%2", QUOTE(ADDON), _action], [_player]] call CBA_fnc_serverEvent;
    };
    case "join": {
        [QGVAR(join), [_player, [_player] call FUNC(findProjector)]] call CBA_fnc_serverEvent;
    };
    case "accept"; case "decline": {
        private _invites = [_player] call FUNC(invitesFor);
        if (_invites isEqualTo []) exitWith {
            // The button "Answer" of the terminal becomes "Join" next to a table in communication
            if (_action isEqualTo "accept" && {GVAR(joinable)}) then {["join"] call FUNC(request)};
        };
        [format ["%1_%2", QUOTE(ADDON), _action], [_player, (_invites select 0) select 0]] call CBA_fnc_serverEvent;
    };
};
