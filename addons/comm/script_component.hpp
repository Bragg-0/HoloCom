#define COMPONENT comm
#define COMPONENT_BEAUTIFIED Comm
#include "\x\brg_holocom\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\x\brg_holocom\addons\main\script_macros.hpp"

#define ICON QPATHTOF(data\ui\icon_ca.paa)

#define TABLE_RANGE 4       // m, distance to use a holotable
#define LEAVE_RANGE 8       // m, going further away from the projector ends the call
#define RENDER_RANGE 40     // m, holograms are drawn within this distance
#define INVITE_TIME 30      // s, before an unanswered call is dropped

#define FRAME_SIZE 2.6      // m, width and height filmed around the figure
#define FRAME_CENTER 1.05   // m, height of the middle of the frame above the feet
#define FOV_FACTOR 1.25     // measured in game: the hologram has the size of a real unit at the same place
#define CAM_DIST_MIN 1.2
#define CAM_DIST_MAX 12     // beyond, the perspective no longer changes visibly
#define HAND_SCALE 0.16     // size of the hologram of the portable projector, held
#define GROUND_SCALE 0.5    // and put on the ground

// Portable projector between the thumb and the index, see tools/build_poses.py. In the space of the hand at rest:
#define HAND_DIR [-0.43, -0.18, -0.88]      // direction of the fingers
#define HAND_UP [-0.40, 0.917, -0.006]      // direction of the thumb
#define HAND_OFFSET [-0.0155, 0.0482, -0.0131]

// In a vehicle, from the eyes of the occupant: right, forward, up
#define SEAT_OFFSET [-0.2, 0.55, -0.3]
#define CABIN_ASPECTS [1.25, 1.333, 1.6, 1.778, 2.37, 3.556]    // same as tools/build_assets.py
#define CABIN_FOCAL 1.3333  // measured in game: height of the screen covered by 1 m at 1 m in the interface

#define IDD_TERMINAL 86240
#define IDC_TITLE 100
#define IDC_LIST 101
#define IDC_STATUS 102
#define IDC_CALL 103
#define IDC_ACCEPT 104
#define IDC_DECLINE 105
#define IDC_HANGUP 106
#define IDC_PLACE 107
