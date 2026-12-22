class CBA_Extended_EventHandlers_base;

class CfgFactionClasses {
    class NO_CATEGORY;
    class GVAR(modules): NO_CATEGORY {
        displayName = "HoloCom";
    };
};

class CfgEditorCategories {
    class GVAR(category) {
        displayName = "HoloCom";
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
        };
    };

    // Turns any object (holotable of another mod, console...) into a projector
    class GVAR(moduleProjector): Module_F {
        scope = 2;
        displayName = CSTRING(Module);
        icon = ICON;
        category = QGVAR(modules);
        function = QFUNC(moduleProjector);
        functionPriority = 10;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 1;
        is3DEN = 0;
        class Attributes: AttributesBase {
            class Name: Edit {
                property = QGVAR(moduleProjector_name);
                displayName = CSTRING(AttributeName);
                tooltip = CSTRING(AttributeNameTip);
                typeName = "STRING";
                defaultValue = "''";
            };
            class Scale: Edit {
                property = QGVAR(moduleProjector_scale);
                displayName = CSTRING(AttributeScale);
                tooltip = CSTRING(AttributeScaleTip);
                typeName = "NUMBER";
                defaultValue = "1";
            };
            class Height: Edit {
                property = QGVAR(moduleProjector_height);
                displayName = CSTRING(AttributeHeight);
                tooltip = CSTRING(AttributeHeightTip);
                typeName = "NUMBER";
                defaultValue = "1";
            };
        };
    };

    // Local copy of the caller, filmed out of sight. No XEH and no AI: it is only a picture
    class B_Soldier_F;
    class GVAR(figure): B_Soldier_F {
        author = AUTHOR;
        scope = 1;
        scopeCurator = 0;
        scopeArsenal = 0;
        side = 3;
        faction = "CIV_F";
        fsmDanger = "";
        fsmFormation = "";
        weapons[] = {"Throw", "Put"};
        respawnWeapons[] = {"Throw", "Put"};
        magazines[] = {};
        respawnMagazines[] = {};
        items[] = {};
        respawnItems[] = {};
        linkedItems[] = {};
        respawnLinkedItems[] = {};
        backpack = "";
        SLX_XEH_DISABLED = 1;
        class EventHandlers {};
    };

    class NonStrategic;
    class GVAR(table): NonStrategic {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Table);
        editorCategory = QGVAR(category);
        editorSubcategory = "EdSubcat_Electronics";
        model = QPATHTOF(data\models\table.p3d);
        icon = "iconObject_circle";
        destrType = "DestructNo";
        GVAR(scale) = 1;
        GVAR(height) = 0.63;
        class EventHandlers {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers_base {};
        };
        class Attributes {
            class GVAR(name) {
                property = QGVAR(name);
                control = "Edit";
                displayName = CSTRING(AttributeName);
                tooltip = CSTRING(AttributeNameTip);
                expression = QUOTE(_this setVariable [ARR_3('%s',_value,true)]);
                defaultValue = "''";
                typeName = "STRING";
            };
            class GVAR(scale) {
                property = QGVAR(scale);
                control = "Edit";
                displayName = CSTRING(AttributeScale);
                tooltip = CSTRING(AttributeScaleTip);
                expression = QUOTE(_this setVariable [ARR_3('%s',_value,true)]);
                defaultValue = "1";
                typeName = "NUMBER";
                validate = "number";
            };
        };
    };

    // Panel on which the picture of a hologram is drawn (a class: its texture changes)
    class GVAR(screen): NonStrategic {
        author = AUTHOR;
        scope = 1;
        displayName = "";
        model = QPATHTOF(data\models\screen.p3d);
        hiddenSelections[] = {"screen", "dim"};
        hiddenSelectionsTextures[] = {"#(argb,8,8,3)color(0,0,0,0.5,CA)", "#(argb,8,8,3)color(0,0,0,0.5,CA)"};
        destrType = "DestructNo";
    };

    class GVAR(beam): GVAR(screen) {
        model = QPATHTOF(data\models\beam.p3d);
        hiddenSelections[] = {"beam"};
        hiddenSelectionsTextures[] = {QPATHTOF(data\beam_ca.paa)};
    };

    // Portable projector in use (in front of the holder, or on the ground)
    class GVAR(puck): NonStrategic {
        author = AUTHOR;
        scope = 1;
        displayName = CSTRING(Communicator);
        model = QPATHTOF(data\models\puck.p3d);
        destrType = "DestructNo";
        GVAR(scale) = HAND_SCALE;
        GVAR(height) = 0.027;
    };
};
