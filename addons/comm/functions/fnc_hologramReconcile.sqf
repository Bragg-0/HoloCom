#include "..\script_component.hpp"
// Decides which holograms this client draws: the nearest ones, within the limit of the settings
if (isNil QGVAR(calls)) exitWith {};

private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
private _player = call CBA_fnc_currentUnit;
private _wanted = [];
// The game cannot film a hologram while a scripted camera (spectator, cinematic) is the main view
private _scripted = !isNull (missionNamespace getVariable ["ace_spectator_camera", objNull]) || {missionNamespace getVariable [QGVAR(disabled), false]};
{
    _x params ["_callId", "_participants"];
    private _done = [];
    {
        _x params ["_viewer", "_projector"];
        // Two participants may share a projector: it is drawn once
        if (isNull _projector || {_projector in _done}) then {continue};
        _done pushBack _projector;
        private _distance = if (_viewer isEqualTo _player && {attachedTo _projector isEqualTo _player}) then {0} else {_eye vectorDistance getPosASL _projector};
        if (_distance > RENDER_RANGE) then {continue};
        private _others = (_participants select {(_x select 1) isNotEqualTo _projector}) apply {_x select 0};
        {
            _wanted pushBack [_distance + _forEachIndex * 0.01, format ["%1:%2:%3", _callId, netId _projector, netId _x], _projector, _x, _viewer, _forEachIndex, count _others];
        } forEach (_others select {!isNull _x});
    } forEach _participants;
} forEach ([GVAR(calls), []] select _scripted);

// The distance and the key are different for each entry: the sort never has to compare the objects
_wanted = _wanted apply {[_x select 0, _x select 1, _x]};
_wanted sort true;
_wanted = (_wanted select [0, round GVAR(maxHolograms)]) apply {_x select 2};

private _keys = _wanted apply {_x select 1};
{
    if !(_x in _keys) then {[_x] call FUNC(hologramDelete)};
} forEach keys GVAR(holograms);

{
    _x params ["", "_key", "_projector", "_unit", "_viewer", "_index", "_count"];
    private _hologram = GVAR(holograms) get _key;
    if (isNil "_hologram") then {_hologram = [_key, _projector, _unit] call FUNC(hologramCreate)};
    _hologram set ["viewer", _viewer];
    _hologram set ["index", _index];
    _hologram set ["count", _count];
    _hologram set ["info", [_projector] call FUNC(projectorInfo)];
} forEach _wanted;
