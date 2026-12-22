#include "..\script_component.hpp"
// _table: opened from a fixed projector. Otherwise the communicator of the player is used, when he has one
params [["_table", false]];
private _player = call CBA_fnc_currentUnit;
if (!alive _player || {!isNull findDisplay IDD_TERMINAL} || {isNil QGVAR(projectors)}) exitWith {false};
if (isNull ([_player] call FUNC(findProjector)) && {!([_player] call FUNC(hasCommunicator))}) exitWith {false};

GVAR(useTable) = _table || {!([_player] call FUNC(hasCommunicator))};
createDialog QGVAR(terminal);
call FUNC(terminalRefresh);
true
