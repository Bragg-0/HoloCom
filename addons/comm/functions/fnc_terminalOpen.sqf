#include "..\script_component.hpp"
private _player = call CBA_fnc_currentUnit;
if (!alive _player || {!isNull findDisplay IDD_TERMINAL} || {isNil QGVAR(projectors)}) exitWith {false};
if (isNull ([_player] call FUNC(findProjector)) && {!([_player] call FUNC(hasCommunicator))}) exitWith {false};

createDialog QGVAR(terminal);
call FUNC(terminalRefresh);
true
