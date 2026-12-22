#include "..\script_component.hpp"
// Values refreshed by clientTick and read by the actions
GVAR(incoming) = [];
GVAR(busy) = false;
GVAR(portable) = false;
GVAR(joinable) = false;
GVAR(tableAnswer) = false;
GVAR(useTable) = true;
GVAR(nearProjector) = objNull;
GVAR(lastRing) = -10;
GVAR(announced) = -1;
GVAR(holding) = [];

// Holograms being drawn: key -> hashmap, see hologramCreate
GVAR(holograms) = createHashMap;

// Holographic maps being drawn: netId of the projector -> hashmap, see mapCreate
GVAR(maps) = createHashMap;
GVAR(mapAim) = [];
GVAR(tier) = 0; // see lightTier
GVAR(tierGain) = 1;
GVAR(sun) = false;
GVAR(mapState) = 0; // of the projector next to the player: 0 unavailable, 1 off, 2 on

[QGVAR(notify), {
    params ["_key", "_name"];
    private _text = switch (_key) do {
        case "Busy": {LLSTRING(NotifyBusy)};
        case "Declined": {LLSTRING(NotifyDeclined)};
        case "NoAnswer": {LLSTRING(NotifyNoAnswer)};
        default {LLSTRING(NotifyNoProjector)};
    };
    [[ICON, 1.2], [format [_text, _name]]] call CBA_fnc_notify;
}] call CBA_fnc_addEventHandler;

[QGVAR(sound), {
    params ["_sources", "_sound"];
    {
        // A portable projector is deleted when the call ends: its position is sent instead
        if (_x isEqualType objNull) then {
            _x say3D [_sound, 40];
        } else {
            playSound3D [QPATHTOF(data\sounds\end.ogg), objNull, false, _x, 1.5, 1, 40, 0, true];
        };
    } forEach _sources;
}] call CBA_fnc_addEventHandler;

["unit", {[_this select 0] call FUNC(addActions)}, true] call CBA_fnc_addPlayerEventHandler;

[LINKFUNC(clientTick), 0.25] call CBA_fnc_addPerFrameHandler;
[LINKFUNC(holdPose), 0.2] call CBA_fnc_addPerFrameHandler;
[LINKFUNC(hologramReconcile), 0.5] call CBA_fnc_addPerFrameHandler;
[LINKFUNC(mapReconcile), 0.25] call CBA_fnc_addPerFrameHandler;
addMissionEventHandler ["EachFrame", {call FUNC(lightTier); call FUNC(hologramFrame); call FUNC(mapFrame)}];

if (!isPiPEnabled) then {
    [{[[ICON, 1.2], [LLSTRING(NotifyPiP)]] call CBA_fnc_notify}, [], 5] call CBA_fnc_waitAndExecute;
};
