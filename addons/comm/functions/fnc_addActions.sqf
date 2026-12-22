#include "..\script_component.hpp"
// Scroll-wheel actions of the player (added again after each respawn)
params ["_unit"];

if (isNull _unit || {_unit getVariable [QGVAR(hasActions), false]}) exitWith {};
_unit setVariable [QGVAR(hasActions), true];

private _fnc_add = {
    params ["_title", "_color", "_code", "_condition", ["_priority", 6], ["_hide", true]];
    // In a vehicle, _target is the vehicle
    _unit addAction [
        format ["<t color='%1'><img image='%2'/> %3</t>", _color, ICON, _title],
        _code, nil, _priority, false, _hide, "", format ["_this isEqualTo _originalTarget && {%1}", _condition]
    ];
};

[LLSTRING(ActionAccept), "#7CFC9A", {["accept"] call FUNC(request)}, QUOTE(GVAR(incoming) isNotEqualTo []), 9] call _fnc_add;
[LLSTRING(ActionAcceptTable), "#7CFC9A", {["accept", objNull, true] call FUNC(request)}, QUOTE(GVAR(tableAnswer)), 8.95] call _fnc_add;
[LLSTRING(ActionDecline), "#FF8A80", {["decline"] call FUNC(request)}, QUOTE(GVAR(incoming) isNotEqualTo []), 8.9] call _fnc_add;
[LLSTRING(ActionJoin), "#7CFC9A", {["join"] call FUNC(request)}, QUOTE(GVAR(joinable)), 7] call _fnc_add;
[LLSTRING(ActionHangup), "#FF8A80", {["hangup"] call FUNC(request)}, QUOTE(GVAR(busy)), 5] call _fnc_add;
[LLSTRING(ActionPlace), "#6EC6FF", {["place"] call FUNC(request)}, QUOTE(GVAR(portable)), 4.9] call _fnc_add;
[LLSTRING(ActionOpen), "#6EC6FF", {[true] call FUNC(terminalOpen)}, QUOTE(!isNull GVAR(nearProjector)), 4.8] call _fnc_add;
[LLSTRING(ActionMapOn), "#6EC6FF", {["map", "on"] call FUNC(request)}, QUOTE(GVAR(mapState) == 1), 4.7] call _fnc_add;
[LLSTRING(ActionMapCenter), "#FFD966", {["map", "center"] call FUNC(request)}, QUOTE(GVAR(mapState) == 2 && {GVAR(mapAim) isNotEqualTo []}), 4.6, false] call _fnc_add;
[LLSTRING(ActionMapIn), "#6EC6FF", {["map", "in"] call FUNC(request)}, QUOTE(GVAR(mapState) == 2), 4.5, false] call _fnc_add;
[LLSTRING(ActionMapOut), "#6EC6FF", {["map", "out"] call FUNC(request)}, QUOTE(GVAR(mapState) == 2), 4.4, false] call _fnc_add;
[LLSTRING(ActionMapOff), "#FF8A80", {["map", "off"] call FUNC(request)}, QUOTE(GVAR(mapState) == 2), 4.3] call _fnc_add;
