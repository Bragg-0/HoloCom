"""Generates the animations of the arm holding the communicator (addons/comm/data/anim/*.rtm) and their config.
Usage: python tools/build_poses.py

One pose per stance and weapon: the arm follows the torso, which leans differently in each of them. The joints below were
read in game with an animation where every bone is at rest (coordinates: x right, y forward, z up, in metres).
"""
from math import atan2, cos, radians, sin, sqrt
from pathlib import Path
import struct

COMM = Path(__file__).resolve().parent.parent / "addons" / "comm"

# The disc is held by its near edge, between the thumb above and the bent index below. In first person the game always
# draws the arms of the player over the other objects: with this grip, what is drawn in front really is in front.
WRIST = [-.09, .36, -.26]   # relative to the eyes
HAND = [.15, 1, 0]          # direction of the fingers
PALM = [1, 0, 0]            # the palm faces right, so the thumb is on top
ELBOW = [-.6, -.1, -1]      # the elbow points down and outwards
REACH = .95             # the arm is never fully stretched

# Left arm at rest: shoulder, elbow, wrist, direction and palm of the hand, second point next to the elbow
SHOULDER, ELBOW0, WRIST0 = [-.2013, -.0260, .4827], [-.3949, -.0765, .2993], [-.5751, -.0521, .0917]
HAND0, PALM0, AXIS0 = [-.43, -.18, -.88], [.808, .349, -.466], [-.3949, -.0265, .2993]

# Same points with the arm at rest in each stance: shoulder, elbow, second point, wrist, then the eyes
STANCES = {
    "percsnonwnon": [[-0.2039, -0.0105, 1.4802], [-0.3967, -0.0425, 1.2918], [-0.3908, 0.0071, 1.2906], [-0.5665, -0.0026, 1.078], [-0.0149, 0.0836, 1.7169]],
    "percslowwrfl": [[-0.1789, 0.0894, 1.4636], [-0.3849, 0.1063, 1.2876], [-0.3625, 0.1503, 1.2799], [-0.5468, 0.1793, 1.0764], [0.017, 0.1391, 1.6806]],
    "percsraswrfl": [[-0.061, 0.3406, 1.3393], [-0.266, 0.4546, 1.2026], [-0.2268, 0.4748, 1.1791], [-0.4164, 0.5818, 1.0094], [0.1479, 0.3478, 1.529]],
    "percslowwpst": [[-0.1456, 0.1623, 1.4334], [-0.3425, 0.2455, 1.266], [-0.3065, 0.2785, 1.2551], [-0.4804, 0.3646, 1.0588], [0.024, 0.1495, 1.644]],
    "percsraswpst": [[-0.1354, 0.2819, 1.3321], [-0.3706, 0.252, 1.2], [-0.3476, 0.2852, 1.1706], [-0.5663, 0.2518, 1.0054], [0.0749, 0.3669, 1.5311]],
    "pknlsnonwnon": [[-0.1692, 0.2013, 0.8063], [-0.3433, 0.0578, 0.6552], [-0.3325, 0.0952, 0.6239], [-0.4849, -0.0467, 0.4427], [0.0306, 0.3976, 1]],
    "pknlslowwrfl": [[-0.1197, 0.2472, 0.8277], [-0.2934, 0.2955, 0.6247], [-0.2561, 0.3265, 0.6126], [-0.4033, 0.3728, 0.3837], [0.056, 0.288, 1.0565]],
    "pknlsraswrfl": [[-0.1165, 0.3258, 0.8642], [-0.288, 0.4001, 0.6674], [-0.2475, 0.4265, 0.6548], [-0.3937, 0.496, 0.4312], [0.1065, 0.3616, 1.0479]],
    "pknlslowwpst": [[-0.1104, 0.2779, 0.8216], [-0.3159, 0.3739, 0.6724], [-0.2777, 0.4004, 0.6538], [-0.4642, 0.4935, 0.4728], [0.0707, 0.2511, 1.0059]],
    "pknlsraswpst": [[-0.1515, 0.3206, 0.7884], [-0.3906, 0.2975, 0.6621], [-0.3654, 0.3254, 0.6292], [-0.589, 0.294, 0.4702], [0.0676, 0.3982, 0.9661]],
    "ppnesnonwnon": [[-0.2114, 0.5509, 0.1517], [-0.4725, 0.4766, 0.1544], [-0.4641, 0.4791, 0.1052], [-0.7201, 0.3785, 0.0823], [-0.0107, 0.7453, 0.2338]],
    "ppnesraswrfl": [[-0.006, 0.6315, 0.2136], [-0.223, 0.7849, 0.1582], [-0.2037, 0.7792, 0.1124], [-0.4309, 0.9115, 0.0283], [0.1662, 0.68, 0.3799]],
    "ppnesraswpst": [[-0.0795, 0.5644, 0.1898], [-0.3261, 0.5274, 0.0827], [-0.2994, 0.5369, 0.0415], [-0.5335, 0.4777, -0.0925], [0.1662, 0.68, 0.38]],
}

# Joints of the fingers at rest, measured on a picture of the hand, then the end of the finger. In centimetres from the wrist:
# along HAND0, towards the thumb, along PALM0
JOINTS = {
    "Pinky": [(10, -2.3, -2.8), (13.6, -2.2, -3.5), (15.7, -2, -4), (18.2, -1.6, -4.5)],
    "Ring": [(10.5, -.3, -2.6), (14.8, 0, -3.4), (17.3, .2, -4), (19.9, .4, -4.6)],
    "Middle": [(10.5, 1.8, -2.5), (15, 3, -3.1), (17.6, 3.5, -3.6), (20.3, 3.8, -4)],
    "Index": [(10, 3.8, -2.4), (13.8, 5.8, -2.7), (16, 6.9, -3), (18.3, 8, -3.3)],
    "Thumb": [(3, 2.8, -.6), (4.9, 4.2, .6), (8.1, 7.7, 1.5), (11.1, 10.7, 1.6)],
}
# Bend of each phalanx towards the palm, in degrees
BEND = {"Pinky": (75, 165, 215), "Ring": (72, 162, 212), "Middle": (68, 158, 208), "Index": (60, 150, 200)}
# The thumb goes up to the edge of the disc, then lies on it: angles from HAND0 towards the top
THUMB = (33, 57, -3)

FINGERS = ["LeftHandRing"] + [f"LeftHand{f}{i}" for f in ("Pinky", "Ring", "Middle", "Index", "Thumb") for i in (1, 2, 3)]
BONES = ["LeftArm", "LeftArmRoll", "LeftForeArm", "LeftForeArmRoll", "LeftHand"] + FINGERS


def add(a, b): return [x + y for x, y in zip(a, b)]
def sub(a, b): return [x - y for x, y in zip(a, b)]
def mul(a, k): return [x * k for x in a]
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
def length(a): return sqrt(dot(a, a))
def norm(a): return mul(a, 1 / length(a))
def reject(a, axis): return norm(sub(a, mul(axis, dot(a, axis))))
def apply(r, v): return [dot(row, v) for row in r]


def frame(axis, hint):
    axis = norm(axis)
    hint = reject(hint, axis)
    return [axis, hint, cross(axis, hint)]


def rotation(start, end):
    return [[sum(end[k][i] * start[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def matrix(r, start, end):
    """Bone matrix turning by r and moving start to end. The convention of the engine was measured in game."""
    t = sub(end, apply(r, start))
    order, sign = [0, 2, 1], [1, -1, 1]
    m = [[r[a][b] for b in order] for a in order]
    return [sign[a] * sign[b] * m[b][a] for a in range(3) for b in range(3)] + [-t[0], t[2], -t[1]]


def pose(shoulder, elbow, axis, wrist, eyes):
    # From the world to the space of the arm at rest, carried by the shoulder
    back = rotation(frame(sub(wrist, shoulder), sub(axis, elbow)), frame(sub(WRIST0, SHOULDER), sub(AXIS0, ELBOW0)))
    target = apply(back, sub(add(eyes, WRIST), shoulder))
    hand, palm, pole = apply(back, HAND), apply(back, PALM), apply(back, ELBOW)

    upper, lower = length(sub(ELBOW0, SHOULDER)), length(sub(WRIST0, ELBOW0))
    distance = min(length(target), REACH * (upper + lower))
    target = norm(target)
    along = (upper ** 2 - lower ** 2 + distance ** 2) / (2 * distance)
    e = add(SHOULDER, add(mul(target, along), mul(reject(pole, target), sqrt(upper ** 2 - along ** 2))))
    w = add(SHOULDER, mul(target, distance))

    hinge0 = cross(sub(ELBOW0, SHOULDER), sub(WRIST0, ELBOW0))
    hinge = cross(sub(e, SHOULDER), sub(w, e))
    r_arm = rotation(frame(sub(ELBOW0, SHOULDER), hinge0), frame(sub(e, SHOULDER), hinge))
    r_fore = rotation(frame(sub(WRIST0, ELBOW0), hinge0), frame(sub(w, e), hinge))
    r_hand = rotation(frame(HAND0, PALM0), frame(hand, palm))

    # The forearm takes a part of the twist of the hand
    fore = norm(sub(w, e))
    a, b = reject(apply(r_fore, hinge0), fore), reject(apply(r_hand, hinge0), fore)
    angle = atan2(dot(cross(a, b), fore), dot(a, b)) * .6
    r_roll = rotation(frame(sub(WRIST0, ELBOW0), hinge0), frame(fore, add(mul(a, cos(angle)), mul(cross(fore, a), sin(angle)))))

    bones = {b: matrix(r_hand, WRIST0, w) for b in BONES[4:]}
    # Fingers, computed in the space of the hand at rest then carried by the hand
    base = frame(HAND0, PALM0)  # fingers, palm, away from the thumb
    def rest(h, t, n): return add(add(mul(base[0], h), mul(base[2], -t)), mul(base[1], n))
    for finger, joints in JOINTS.items():
        joints = [rest(*[c / 100 for c in j]) for j in joints]
        end = joints[0]
        for k in range(3):
            segment = sub(joints[k + 1], joints[k])
            if finger == "Thumb":
                a = radians(THUMB[k])
                direction, hint0, hint = rest(cos(a), sin(a), .08), base[1], base[1]
            else:
                a = radians(BEND[finger][k])
                direction, hint0, hint = rest(cos(a), 0, sin(a)), base[1], rest(-sin(a), 0, cos(a))
            bend = rotation(frame(segment, hint0), frame(direction, hint))
            r = [[dot(row, [bend[m][c] for m in range(3)]) for c in range(3)] for row in r_hand]
            bones[f"LeftHand{finger}{k + 1}"] = matrix(r, add(WRIST0, joints[k]), add(w, apply(r_hand, end)))
            end = add(end, mul(norm(direction), length(segment)))
    bones["LeftArm"] = bones["LeftArmRoll"] = matrix(r_arm, SHOULDER, SHOULDER)
    bones["LeftForeArm"] = matrix(r_fore, ELBOW0, e)
    bones["LeftForeArmRoll"] = matrix(r_roll, ELBOW0, e)
    return bones


def write_rtm(path, bones):
    name = lambda b: b.lower().encode().ljust(32, b"\0")
    data = b"RTM_0101" + struct.pack("<3f2I", 0, 0, 0, 2, len(BONES)) + b"".join(map(name, BONES))
    for time in (0, 1):
        data += struct.pack("<f", time) + b"".join(name(b) + struct.pack("<12f", *bones[b]) for b in BONES)
    path.write_bytes(data)


(COMM / "data" / "anim").mkdir(exist_ok=True)
for key, points in STANCES.items():
    write_rtm(COMM / "data" / "anim" / f"hold_{key}.rtm", pose(*points))

mask = ", ".join(f'"{b}", 1' for b in BONES)
classes = "\n".join(f"        HOLD({key});" for key in STANCES)
(COMM / "CfgGestures.hpp").write_text(f"""// Generated by tools/build_poses.py: the arm holding the communicator, one gesture per stance and weapon
#define HOLD(STANCE) class GVAR(DOUBLES(hold,STANCE)): GVAR(hold) {{file = QPATHTOF(data\\anim\\DOUBLES(hold,STANCE).rtm);}}

class CfgGesturesMale {{
    class Default;
    class BlendAnims {{
        GVAR(arm)[] = {{{mask}}};
    }};
    class States {{
        class GVAR(hold): Default {{
            file = QPATHTOF(data\\anim\\hold_percsnonwnon.rtm);
            mask = QGVAR(arm);
            looped = 1;
            speed = 1;
            interpolationSpeed = 4;
            leftHandIKCurve[] = {{0}}; // the hand leaves the weapon
            rightHandIKCurve[] = {{1}};
            enableOptics = 1;
        }};
{classes}
    }};
}};
""".replace("\\\\", "\\"), encoding="utf-8", newline="\n")
print(len(STANCES), "poses")
