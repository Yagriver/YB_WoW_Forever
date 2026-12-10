"""YB 6.4: ConsolePort on Forever. At login YB removes the gamepad-mode keys of Blizzard that clash
(they press the hidden gamepad bar -> "blocked"), keeps the harmless ones, never touches anything with
the gamepad UI on, and /yag cp checks the profile against the import string.
Usage: python3 tools/yb64_cp_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build
import cp_profile

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 3440, 1440 }
CVARS.InputDeviceInterfaceStyle = "0"
CVARS.GamePadEmulateShift = "PADLTRIGGER"; CVARS.GamePadEmulateCtrl = "PADRTRIGGER"; CVARS.GamePadEmulateAlt = "PADLSHOULDER"
CVARS.GamePadEmulateTapWindowMs = "300"
YagriverBindsDB = { device = "pc", auto = true, keys = {}, modes = {} }
Enum = Enum or {}; Enum.BindingContext = { None = 0, GamepadModeInGameCore = 9 }
-- what Forever puts back in its gamepad context when the gamepad UI is switched on
PADCTX = { PAD1 = "GAMEPADACTIONBUTTON8", PAD2 = "GAMEPADACTIONBUTTON7", PAD3 = "GAMEPADACTIONBUTTON5",
  PAD4 = "GAMEPADACTIONBUTTON6", PADLSHOULDER = "GAMEPADLEFTTARGETMODIFIER", PADRSHOULDER = "GAMEPADRIGHTTARGETMODIFIER",
  PADLTRIGGER = "GAMEPADLEFTMOD", PADRTRIGGER = "GAMEPADRIGHTMOD", PADFORWARD = "OPENRADIAL", PADBACK = "TOGGLEUIFOCUS",
  PADRSTICK = "TOGGLEPINGSYSTEM", PADSOCIAL = "TOGGLETALENTS" }
SAVED = { ["SHIFT-Q"] = "MULTIACTIONBAR1BUTTON1" }
function GetBindingAction(k, o, c)
  if c == 9 then return PADCTX[k] or "" end
  if o and OVERRIDES[k] then return OVERRIDES[k] end
  return SAVED[k] or ""
end
C_KeyBindings = { GetBindingContextForAction = function(a) return (a and a:match("^GAMEPAD")) and 9 or 0 end }
GAMEPAD_UI = false
InputUtil = { IsGamepadUIEnabled = function() return GAMEPAD_UI end }
LOADED.ConsolePort = true
LOADED.EasyController = nil
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
ex(r'''
SAVES = 0
function SetBinding(key, action, c) assert(not COMBAT)
  if c == 9 then PADCTX[key] = action else SAVED[key] = action end
  return true
end
function SaveBindings() SAVES = SAVES + 1 end
''')
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

# the profile in YB is the same as the import string
lua_binds = dict(L.eval('function(yb) local t = {} for k, v in pairs(yb.CP_PROFILE.binds) do t[k] = v end return t end')(YB).items())
py_binds = {mod + btn: b for btn, s in cp_profile.BINDINGS.items() for mod, b in s.items()}
check(lua_binds == py_binds, "YB.CP_PROFILE.binds == import bindings (%d)" % len(py_binds))
lua_cv = dict(L.eval('function(yb) local t = {} for k, v in pairs(yb.CP_PROFILE.cvars) do t[k] = v end return t end')(YB).items())
py_cv = {k: str(v) for h in cp_profile.DATA["ConsolePortCvars"].values() for k, v in h.items()}
check(lua_cv == py_cv, "YB.CP_PROFILE.cvars == import CVars")
check(len(set(py_binds.values())) == len(py_binds), "no action on two combinations (ConsolePort would drop one)")
check(cp_profile.decode(cp_profile.encode(cp_profile.DATA)) == cp_profile.DATA, "import string round-trips")

# the import has been applied (default context)
for k, v in py_binds.items():
    L.eval('function(k, v) SAVED[k] = v end')(k, v)

# 1. login with the gamepad UI ON: nothing touched, a clear warning
ex('GAMEPAD_UI = true; LOG = {}; FIRE("PLAYER_LOGIN"); ADVANCE(5)')
check(ev('PADCTX.PAD2') == "GAMEPADACTIONBUTTON7" and ev('SAVES') == 0, "gamepad UI on: Blizzard's keys left alone")
check(ev('LOGHAS("APAGADA")'), "gamepad UI on: tells to switch it off")

# 2. gamepad UI off: clashing keys gone, harmless one kept, saved once
ex('GAMEPAD_UI = false; LOG = {}; YB_ = nil')
L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
for k in ["PAD1", "PAD2", "PAD3", "PAD4", "PADLTRIGGER", "PADRTRIGGER", "PADFORWARD", "PADBACK", "PADLSHOULDER", "PADRSHOULDER", "PADRSTICK"]:
    check(L.eval('function(k) return PADCTX[k] end')(k) in (None, ""), "removed from gamepad context: " + k)
check(ev('PADCTX.PADSOCIAL') == "TOGGLETALENTS", "kept: talents on Home (nothing of yours there)")
check(ev('SAVES') == 1 and ev('LOGHAS("Quitadas 11")'), "saved once and told: " + str(ev('LOG[#LOG]')))
check(ev('SAVED.PAD2') == "ACTIONBUTTON1" and ev('SAVED["SHIFT-Q"]') == "MULTIACTIONBAR1BUTTON1", "your keys untouched (pad and keyboard)")

# 3. second login: nothing to do, silent
ex('LOG = {}'); L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
check(ev('SAVES') == 1 and not ev('LOGHAS("ConsolePort")'), "nothing left: no save, no message")

# 4. check: all OK
ok, lines, wrong = L.eval('function(yb) return yb.CPX:Check() end')(YB)
check(ok, "check all OK")
# a missing key shows up
ex('SAVED["ALT-PAD1"] = nil')
ok, lines, wrong = L.eval('function(yb) return yb.CPX:Check() end')(YB)
check(not ok and "ALT-PAD1 = nada" in str(wrong[1]), "check spots a missing combination: " + str(wrong[1]))
ex('LOG = {}'); L.eval('function(yb) yb:Toggle(true) end')(YB)
ex('local o = FIND("ConsolePort"); o.scripts.OnClick(o)')
check(not ev('LOGHAS("Error:")'), "ConsolePort tab builds")

# 5. in combat: waits
ex('PADCTX.PAD2 = "GAMEPADACTIONBUTTON7"; COMBAT = true')
L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
check(ev('PADCTX.PAD2') == "GAMEPADACTIONBUTTON7", "in combat: waits")
ex('COMBAT = false; FIRE("PLAYER_REGEN_ENABLED")')
check(ev('PADCTX.PAD2') in (None, ""), "after combat: done")

# 6. YB never turns the gamepad UI on while ConsolePort is loaded
check(L.eval('function(yb) return yb:StyleFor("moonlight") end')(YB) == "0", "ConsolePort on: Moonlight keeps the gamepad UI off")

print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
