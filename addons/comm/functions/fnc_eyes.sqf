#include "..\script_component.hpp"
// Position of the eyes of a unit (ASL). eyePos is not updated by switchMove, this memory point always follows the stance
params ["_unit"];

_unit modelToWorldWorld (_unit selectionPosition "pilot")
