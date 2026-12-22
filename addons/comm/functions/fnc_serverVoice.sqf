#include "..\script_component.hpp"
// Voice between the participants, at any distance:
//  TFAR beta: they share a private intercom, as if they were in the same vehicle
//  otherwise: a custom radio channel of the game (voice and text)
params ["_callId", ["_leaving", []]];

if (!GVAR(voice)) exitWith {};
private _members = [];
{
    if ((_x select 0) isEqualTo _callId) exitWith {_members = (_x select 1) apply {_x select 0}};
} forEach GVAR(calls);

if (isClass (configFile >> "CfgPatches" >> "tfar_core")) exitWith {
    {
        _x setVariable ["TFAR_vehicleIDOverride", nil, true];
        _x setVariable [format ["TFAR_IntercomSlot_%1", netId _x], nil, true];
    } forEach (_leaving select {!isNull _x});
    {
        _x setVariable ["TFAR_vehicleIDOverride", format ["%1_%2", QUOTE(ADDON), _callId], true];
        _x setVariable [format ["TFAR_IntercomSlot_%1", netId _x], 0, true];
    } forEach _members;
};
if (isClass (configFile >> "CfgPatches" >> "acre_main")) exitWith {};

if (isNil QGVAR(channels)) then {GVAR(channels) = createHashMap};
if !(_callId in GVAR(channels)) then {
    if (_members isEqualTo []) exitWith {};
    // The game has 10 custom channels: they are reused from one call to the next
    if (isNil QGVAR(freeChannels)) then {GVAR(freeChannels) = []};
    private _channel = if (GVAR(freeChannels) isEqualTo []) then {
        radioChannelCreate [[0.35, 0.75, 1, 1], "HoloCom", "%UNIT_NAME", []]
    } else {
        GVAR(freeChannels) deleteAt 0
    };
    if (_channel > 0) then {GVAR(channels) set [_callId, _channel]};
};
private _channel = GVAR(channels) getOrDefault [_callId, 0];
if (_channel < 1) exitWith {};
_channel radioChannelRemove (_leaving select {!isNull _x});
_channel radioChannelAdd _members;
if (_members isEqualTo []) then {
    GVAR(channels) deleteAt _callId;
    GVAR(freeChannels) pushBack _channel;
};
