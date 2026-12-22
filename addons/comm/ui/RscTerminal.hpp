class RscText;
class RscPicture;
class RscListBox;
class RscButton;

#define GW (safeZoneH / 40 * 0.75)
#define GH (safeZoneH / 40)
#define PX(N) QUOTE(0.5 - 13 * GW + (N) * GW)
#define PY(N) QUOTE(0.5 - 11 * GH + (N) * GH)
#define PW(N) QUOTE((N) * GW)
#define PH(N) QUOTE((N) * GH)

class GVAR(button): RscButton {
    font = "RobotoCondensed";
    sizeEx = QUOTE(GH * 0.9);
    colorText[] = {0.75, 0.93, 1, 1};
    colorDisabled[] = {0.4, 0.55, 0.65, 0.5};
    colorBackground[] = {0.06, 0.28, 0.42, 0.9};
    colorBackgroundActive[] = {0.12, 0.5, 0.72, 1};
    colorBackgroundDisabled[] = {0.04, 0.12, 0.18, 0.7};
    colorFocused[] = {0.08, 0.36, 0.54, 1};
    colorShadow[] = {0, 0, 0, 0};
    shadow = 0;
    offsetPressedX = 0;
    offsetPressedY = 0;
    w = PW(8);
    h = PH(1.6);
};

class GVAR(terminal) {
    idd = IDD_TERMINAL;
    movingEnable = 0;
    enableSimulation = 1;
    class ControlsBackground {
        class Border: RscText {
            x = PX(-0.1);
            y = PY(-0.1);
            w = PW(26.2);
            h = PH(22.2);
            colorBackground[] = {0.35, 0.8, 1, 0.55};
        };
        class Background: RscText {
            x = PX(0);
            y = PY(0);
            w = PW(26);
            h = PH(22);
            colorBackground[] = {0.01, 0.05, 0.09, 0.96};
        };
        class Icon: RscPicture {
            text = ICON;
            x = PX(0.7);
            y = PY(0.35);
            w = PW(2);
            h = PH(1.5);
            colorText[] = {0.45, 0.85, 1, 1};
        };
        class Title: RscText {
            idc = IDC_TITLE;
            text = CSTRING(TerminalTitle);
            font = "RobotoCondensedBold";
            sizeEx = QUOTE(GH * 1.2);
            x = PX(3);
            y = PY(0.3);
            w = PW(22);
            h = PH(1.6);
            colorText[] = {0.6, 0.9, 1, 1};
        };
    };
    class Controls {
        class Contacts: RscListBox {
            idc = IDC_LIST;
            x = PX(0.8);
            y = PY(2.3);
            w = PW(24.4);
            h = PH(10.6);
            rowHeight = QUOTE(GH * 1.4);
            sizeEx = QUOTE(GH * 0.95);
            colorBackground[] = {0.02, 0.12, 0.19, 0.8};
            colorText[] = {0.75, 0.93, 1, 1};
            onLBDblClick = QUOTE([ARR_2('call',(ctrlParent (_this select 0) getVariable QQGVAR(contacts)) select ((_this select 0) lbValue (_this select 1)))] call FUNC(request));
        };
        class Status: RscText {
            idc = IDC_STATUS;
            x = PX(0.8);
            y = PY(15.1);
            w = PW(24.4);
            h = PH(1.5);
            sizeEx = QUOTE(GH * 0.95);
            colorText[] = {1, 0.85, 0.4, 1};
        };
        class Call: GVAR(button) {
            idc = IDC_CALL;
            text = CSTRING(ActionCall);
            x = PX(0.8);
            y = PY(17.2);
            onButtonClick = QUOTE(private _list = (ctrlParent (_this select 0)) displayCtrl IDC_LIST; [ARR_2('call',(ctrlParent _list getVariable QQGVAR(contacts)) select (_list lbValue lbCurSel _list))] call FUNC(request));
        };
        class Device: Call {
            idc = IDC_DEVICE;
            text = "";
            y = PY(13.2);
            w = PW(24.4);
            onButtonClick = QUOTE(GVAR(useTable) = !GVAR(useTable); call FUNC(terminalRefresh));
        };
        class Accept: Call {
            idc = IDC_ACCEPT;
            text = CSTRING(ActionAccept);
            x = PX(9);
            onButtonClick = QUOTE([ARR_3('accept',objNull,GVAR(useTable))] call FUNC(request); closeDialog 0);
        };
        class Decline: Call {
            idc = IDC_DECLINE;
            text = CSTRING(ActionDecline);
            x = PX(17.2);
            onButtonClick = QUOTE(['decline'] call FUNC(request));
        };
        class Hangup: Call {
            idc = IDC_HANGUP;
            text = CSTRING(ActionHangup);
            y = PY(19.4);
            onButtonClick = QUOTE(['hangup'] call FUNC(request));
        };
        class Place: Hangup {
            idc = IDC_PLACE;
            text = CSTRING(ActionPlace);
            x = PX(9);
            onButtonClick = QUOTE(['place'] call FUNC(request));
        };
        class Close: Hangup {
            idc = 2;
            text = CSTRING(ActionClose);
            x = PX(17.2);
            onButtonClick = "closeDialog 0";
        };
    };
};
