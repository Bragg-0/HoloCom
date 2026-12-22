#include "..\script_component.hpp"
// Sends an action of the player to the server
// _table: use the fixed projector next to the player (true) or his communicator (false)
params ["_action", ["_target", objNull], "_table"];

private _player = call CBA_fnc_currentUnit;
switch (_action) do {
    case "call": {
        [QGVAR(call), [_player, _target, if (isNil "_table") then {GVAR(useTable)} else {_table}]] call CBA_fnc_serverEvent;
    };
    case "hangup"; case "place": {
        [format ["%1_%2", QUOTE(ADDON), _action], [_player]] call CBA_fnc_serverEvent;
    };
    case "join": {
        [QGVAR(join), [_player, [_player] call FUNC(findProjector)]] call CBA_fnc_serverEvent;
    };
    case "map": {
        // _target: action, see serverMap
        private _projector = [_player] call FUNC(findProjector);
        if (isNull _projector) exitWith {};
        private _position = [];
        if (_target isEqualTo "center") then {
            if (GVAR(mapAim) isEqualTo []) exitWith {};
            _position = (GVAR(mapAim) select 1) select [0, 2];
        };
        [QGVAR(map), [_projector, _target, _position]] call CBA_fnc_serverEvent;
    };
    case "accept"; case "decline": {
        private _invites = [_player] call FUNC(invitesFor);
        if (_invites isEqualTo []) exitWith {
            // The button "Answer" of the terminal becomes "Join" next to a table in communication
            if (_action isEqualTo "accept" && {GVAR(joinable)}) then {["join"] call FUNC(request)};
        };
        // A personal call is answered on the communicator, unless the player chooses the table
        [format ["%1_%2", QUOTE(ADDON), _action], [_player, (_invites select 0) select 0, if (isNil "_table") then {false} else {_table}]] call CBA_fnc_serverEvent;
    };
};
