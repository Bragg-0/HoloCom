class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class GVAR(communicator): CBA_MiscItem {
        scope = 2;
        author = AUTHOR;
        displayName = CSTRING(Communicator);
        descriptionShort = CSTRING(CommunicatorTip);
        model = QPATHTOF(data\models\puck.p3d);
        picture = ICON;
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 4;
        };
    };
};
