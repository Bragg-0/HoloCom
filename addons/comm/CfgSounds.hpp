class CfgSounds {
    class GVAR(ring) {
        name = QGVAR(ring);
        sound[] = {QPATHTOF(data\sounds\ring.ogg), 1.5, 1, 40};
        titles[] = {};
    };
    class GVAR(connect): GVAR(ring) {
        name = QGVAR(connect);
        sound[] = {QPATHTOF(data\sounds\connect.ogg), 1.5, 1, 40};
    };
    class GVAR(end): GVAR(ring) {
        name = QGVAR(end);
        sound[] = {QPATHTOF(data\sounds\end.ogg), 1.5, 1, 40};
    };
};
