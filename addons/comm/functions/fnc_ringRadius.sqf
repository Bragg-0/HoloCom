#include "..\script_component.hpp"
// Where the callers stand around a fixed projector: [distance to its centre, height of the floor in its model]
params ["_projector"];

(0 boundingBoxReal _projector) params ["_min", "_max"];
private _edge = selectMax ([_min select 0, _min select 1, _max select 0, _max select 1] apply {abs _x});
private _scale = ([_projector] call FUNC(projectorInfo)) select 0;
[(_edge + RING_MARGIN * _scale) min RING_MAX, _min select 2]
