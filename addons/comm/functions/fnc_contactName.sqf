#include "..\script_component.hpp"
// Name shown for a contact: a unit or a projector
params ["_contact"];

if (_contact isKindOf "CAManBase") exitWith {name _contact};
private _name = _contact getVariable [QGVAR(name), ""];
if (_name isEqualTo "") then {_name = format ["%1 [%2]", LLSTRING(Table), mapGridPosition _contact]};
_name
