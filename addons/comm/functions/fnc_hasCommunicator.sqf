#include "..\script_component.hpp"
// The variable lets a mission give a communicator to a unit (an NPC) without the item
params ["_unit"];

_unit getVariable [QGVAR(forceCommunicator), false] || {QGVAR(communicator) in (items _unit)}
