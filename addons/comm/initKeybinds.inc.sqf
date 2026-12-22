#include "\a3\ui_f\hpp\defineDIKCodes.inc"

["HoloCom", QGVAR(open), LLSTRING(ActionOpen), {
    if !([] call FUNC(terminalOpen)) exitWith {false};
    true
}, {false}, [DIK_H, [true, true, false]]] call CBA_fnc_addKeybind;
