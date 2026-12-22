#include "..\script_component.hpp"
// Gives each caller a place around the fixed projectors, the same for everybody: as far as possible from the people
// already there, and not behind a wall. Angles are relative to the projector, which may be on a moving ship
{
    private _projector = _x;
    if (isNull _projector) then {continue};
    private _old = _projector getVariable [QGVAR(places), []];
    private _index = GVAR(calls) findIf {(_x select 1) findIf {(_x select 1) isEqualTo _projector} >= 0};
    private _callers = if (_index < 0) then {[]} else {
        ((GVAR(calls) select _index select 1) select {(_x select 1) isNotEqualTo _projector}) apply {_x select 0}
    };
    private _places = _old select {(_x select 0) in _callers};
    {
        private _caller = _x;
        if (_places findIf {(_x select 0) isEqualTo _caller} >= 0) then {continue};
        ([_projector] call FUNC(ringRadius)) params ["_radius", "_floor"];
        private _taken = _places apply {_x select 1};
        {
            private _local = _projector worldToModel ASLToAGL getPosASL _x;
            _taken pushBack ((_local select 0) atan2 (_local select 1));
        } forEach ((_projector nearEntities ["CAManBase", _radius + 2]) select {alive _x});

        private _best = 0;
        private _bestScore = -1e9;
        for "_angle" from 0 to 345 step 15 do {
            private _score = 180;
            {
                private _gap = abs (((_angle - _x + 540) mod 360) - 180);
                _score = _score min _gap;
            } forEach _taken;
            private _from = _projector modelToWorldWorld [0, 0, _floor + 1.2];
            private _to = _projector modelToWorldWorld [(_radius + 0.4) * sin _angle, (_radius + 0.4) * cos _angle, _floor + 1.2];
            if (lineIntersectsSurfaces [_from, _to, _projector, attachedTo _projector, true, 1, "GEOM", "NONE"] isNotEqualTo []) then {_score = _score - 1000};
            if (_score > _bestScore) then {
                _best = _angle;
                _bestScore = _score;
            };
        };
        _places pushBack [_caller, _best];
    } forEach _callers;
    if (_places isNotEqualTo _old) then {_projector setVariable [QGVAR(places), _places, true]};
} forEach GVAR(projectors);
