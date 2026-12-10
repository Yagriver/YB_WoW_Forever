"""Builds a ConsolePort import string (format "!1": base64url(deflate(CBOR))) with Yago's starting
layout: ZL = Shift, ZR = Ctrl, L = Alt (tap L = nearest friend), R tap = nearest enemy, the pad
mirroring his keyboard bars, four rings on ZL+ZR + face buttons, rings aimed with the right stick.
Usage: python3 tools/cp_profile.py <out dir>
"""
import sys, os, zlib, base64, json
import cbor2

AB = lambda i: "ACTIONBUTTON%d" % i
M1 = lambda i: "MULTIACTIONBAR1BUTTON%d" % i
M2 = lambda i: "MULTIACTIONBAR2BUTTON%d" % i
RING = lambda name: "CLICK ConsolePortUtilityToggle:%s" % name

# PAD1 abajo (B en Switch), PAD2 derecha (A), PAD3 izquierda (Y), PAD4 arriba (X)
# '' solo, SHIFT- = ZL, CTRL- = ZR, CTRL-SHIFT- = ZL+ZR, ALT- = L
BINDINGS = {
    "PAD1":      {"": "JUMP",            "SHIFT-": AB(7),  "CTRL-": M1(3),  "CTRL-SHIFT-": RING("Emergencias"), "ALT-": M1(11)},
    "PAD3":      {"": "INTERACTTARGET",  "SHIFT-": AB(8),  "CTRL-": M1(4),  "CTRL-SHIFT-": RING("Formas"),      "ALT-": M1(12)},
    "PAD4":      {"": AB(2),             "SHIFT-": AB(9),  "CTRL-": M1(5),  "CTRL-SHIFT-": RING("Utilidad"),    "ALT-": M2(1)},
    "PAD2":      {"": AB(1),             "SHIFT-": AB(10), "CTRL-": M1(6),  "CTRL-SHIFT-": RING("Habilidades"), "ALT-": M2(2)},
    "PADDUP":    {"": AB(3),             "SHIFT-": AB(11), "CTRL-": M1(7),  "CTRL-SHIFT-": "CLICK ConsolePortUtilityToggle:LeftButton", "ALT-": M2(3)},
    "PADDRIGHT": {"": AB(4),             "SHIFT-": AB(12), "CTRL-": M1(8),  "CTRL-SHIFT-": M2(7),  "ALT-": M2(4)},
    "PADDDOWN":  {"": AB(5),             "SHIFT-": M1(1),  "CTRL-": M1(9),  "CTRL-SHIFT-": M2(8),  "ALT-": M2(5)},
    "PADDLEFT":  {"": AB(6),             "SHIFT-": M1(2),  "CTRL-": M1(10), "CTRL-SHIFT-": M2(10), "ALT-": M2(6)},
    "PADLSHOULDER": {"": "TARGETNEARESTFRIEND"},
    "PADRSHOULDER": {"": "TARGETNEARESTENEMY"},
    "PADLSTICK":    {"": "TOGGLEAUTORUN"},
    "PADRSTICK":    {"": "CLICK ConsolePortRaidCursorToggle:LeftButton"},
    "PADFORWARD":   {"": "TOGGLEGAMEMENU"},
    "PADBACK":      {"": "CLICK ConsolePortCursor:LeftButton"},   # - = cursor de ConsolePort para menús
}

SP = lambda i: {"type": "spell", "spell": i}
IT = lambda i: {"type": "item", "item": i}
RINGS = {
    "Emergencias": [SP(29166), SP(22812), SP(16810), SP(8939), SP(2782), SP(2893), SP(2637)],
    "Formas":      [SP(768), SP(5215), SP(1850), SP(5487), SP(5229), SP(783), SP(1066)],
    "Utilidad":    [IT(1710), SP(18960), IT(3531), IT(3385), IT(2459), IT(6948)],
    "Habilidades": [SP(6756), SP(437138), IT(1708), SP(20484), SP(1075), SP(2637), IT(2687)],
}

DATA = {
    "ConsolePortCvars": {"Modifiers": {
        "GamePadEmulateShift": "PADLTRIGGER", "GamePadEmulateCtrl": "PADRTRIGGER",
        "GamePadEmulateAlt": "PADLSHOULDER", "GamePadEmulateTapWindowMs": 300},
        "Interact": {"SoftTargetInteract": 3}},   # A/Y "Interactuar" también sin la IU para mandos
    "ConsolePortSettings": {
        "radialPrimaryStick": "Camera", "ringPressAndHold": False, "ringStickySelect": True,
        "ringAcceptButton": "PADRSHOULDER", "ringRemoveButton": "PAD3", "ringHoldToEdit": False},
    "ConsolePortBindings": BINDINGS,
    "ConsolePortUtility1": RINGS,
}

def encode(data, raw=True):
    cbor = cbor2.dumps(data)
    if raw:
        c = zlib.compressobj(9, zlib.DEFLATED, -15)
        packed = c.compress(cbor) + c.flush()
    else:
        packed = zlib.compress(cbor, 9)
    return "!1" + base64.urlsafe_b64encode(packed).decode()

def decode(text, raw=True):
    packed = base64.urlsafe_b64decode(text[2:])
    cbor = zlib.decompress(packed, -15 if raw else 15)
    return cbor2.loads(cbor)

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    a, b = encode(DATA, True), encode(DATA, False)
    assert decode(a, True) == DATA and decode(b, False) == DATA
    open(os.path.join(out, "consoleport_importar.txt"), "w").write(a + "\n")
    open(os.path.join(out, "consoleport_importar_B.txt"), "w").write(b + "\n")
    print(len(a), len(b))
