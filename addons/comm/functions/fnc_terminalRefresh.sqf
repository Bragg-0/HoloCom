#include "..\script_component.hpp"
private _display = findDisplay IDD_TERMINAL;
if (isNull _display) exitWith {};
private _player = call CBA_fnc_currentUnit;

// The list is rebuilt only when it changes, to keep the selection and the scroll position
private _list = _display displayCtrl IDC_LIST;
private _contacts = [_player] call FUNC(contacts);
private _rows = _contacts apply {[[_x] call FUNC(contactName), netId _x, _x isKindOf "CAManBase"]};
if (_rows isNotEqualTo (_display getVariable [QGVAR(rows), 0])) then {
    private _selected = _list lbData (lbCurSel _list);
    _display setVariable [QGVAR(rows), _rows];
    _display setVariable [QGVAR(contacts), _contacts];
    lbClear _list;
    {
        _x params ["_name", "_id", "_isUnit"];
        private _row = _list lbAdd _name;
        _list lbSetData [_row, _id];
        _list lbSetValue [_row, _forEachIndex];
        _list lbSetPicture [_row, [ICON, "\a3\ui_f\data\igui\cfg\simpletasks\types\talk_ca.paa"] select _isUnit];
        _list lbSetTooltip [_row, [LLSTRING(Table), LLSTRING(Communicator)] select _isUnit];
        if (_id isEqualTo _selected && {_id isNotEqualTo ""}) then {_list lbSetCurSel _row};
    } forEach _rows;
};

private _call = [_player] call FUNC(callOf);
private _incoming = [_player] call FUNC(invitesFor);
private _outgoing = GVAR(invites) select {(_x select 1) isEqualTo _player};
private _status = switch (true) do {
    case (_incoming isNotEqualTo []): {format [LLSTRING(NotifyIncoming), name (_incoming select 0 select 1)]};
    case (_outgoing isNotEqualTo []): {format [LLSTRING(StatusCalling), [_outgoing select 0 select 2] call FUNC(contactName)]};
    case (_call isNotEqualTo []): {
        format [LLSTRING(StatusInCall), (((_call select 1) apply {_x select 0}) - [_player] apply {name _x}) joinString ", "]
    };
    case (GVAR(joinable)): {LLSTRING(StatusJoinable)};
    case (_contacts isEqualTo []): {LLSTRING(StatusEmpty)};
    default {LLSTRING(StatusReady)};
};
(_display displayCtrl IDC_STATUS) ctrlSetText _status;

// Device used for the next call; during a call, the one in use
private _choice = !isNull GVAR(nearProjector) && {[_player] call FUNC(hasCommunicator)} && {_call isEqualTo []};
private _table = GVAR(useTable) && {!isNull GVAR(nearProjector)};
if (_call isNotEqualTo []) then {
    _table = (_call select 1) findIf {(_x select 0) isEqualTo _player && {!((_x select 1) isKindOf QGVAR(puck))}} >= 0;
};
private _device = _display displayCtrl IDC_DEVICE;
_device ctrlSetText format [LLSTRING(Device), if (_table) then {
    [[GVAR(nearProjector)] call FUNC(contactName), LLSTRING(Table)] select (isNull GVAR(nearProjector))
} else {LLSTRING(Communicator)}];
_device ctrlSetTooltip (["", LLSTRING(DeviceTip)] select _choice);
_device ctrlEnable _choice;

(_display displayCtrl IDC_CALL) ctrlEnable (lbCurSel _list >= 0 && {_outgoing isEqualTo []});
private _join = GVAR(joinable) && {_incoming isEqualTo []};
(_display displayCtrl IDC_ACCEPT) ctrlEnable (_join || {_incoming isNotEqualTo []});
(_display displayCtrl IDC_ACCEPT) ctrlSetText ([LLSTRING(ActionAccept), LLSTRING(ActionJoin)] select _join);
(_display displayCtrl IDC_DECLINE) ctrlEnable (_incoming isNotEqualTo []);
(_display displayCtrl IDC_HANGUP) ctrlEnable GVAR(busy);
(_display displayCtrl IDC_PLACE) ctrlEnable GVAR(portable);
