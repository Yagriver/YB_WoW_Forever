"""YB 6.5: back from ConsolePort. With ConsolePort off, YB puts the pad exactly as Forever ships it
(YBProbe 22/11): no pad key in the normal context, the 128 stock keys in the gamepad context, stock
modifiers. Keyboard keys untouched. Silent when there is nothing to do.
Usage: python3 tools/yb65_revert_test.py addon/YagriverBinds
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
-- YB 6.4 swept some of Forever's keys; others are still there
PADCTX = { PADSOCIAL = "TOGGLETALENTS", ["SHIFT-PAD1"] = "GAMEPADACTIONBUTTON8" }
SAVED = { ["SHIFT-Q"] = "MULTIACTIONBAR1BUTTON1", Q = "ACTIONBUTTON1" }
function GetBindingAction(k, o, c)
  if c == 9 then return PADCTX[k] or "" end
  if o and OVERRIDES[k] then return OVERRIDES[k] end
  return SAVED[k] or ""
end
LOADED.EasyController = nil
DISABLED = {}
C_AddOns.DisableAddOn = function(n) DISABLED[n] = true end
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
ex(r'''
SAVES = 0
function SetBinding(key, action, c) assert(not COMBAT)
  if c == 9 and action == "TOGGLEAUTORUN" then return false end   -- Forever refuses this one in its gamepad context
  if c == 9 then PADCTX[key] = action else SAVED[key] = action end
  return true
end
function SaveBindings() SAVES = SAVES + 1 end
''')
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

for btn, s in cp_profile.BINDINGS.items():
    for mod, b in s.items():
        L.eval('function(k, v) SAVED[k] = v end')(mod + btn, b)

STOCK = {"PAD1": "GAMEPADACTIONBUTTON8", "PAD2": "GAMEPADACTIONBUTTON7", "PAD3": "GAMEPADACTIONBUTTON5", "PAD4": "GAMEPADACTIONBUTTON6",
  "PADDUP": "GAMEPADACTIONBUTTON2", "PADDRIGHT": "GAMEPADACTIONBUTTON3", "PADDDOWN": "GAMEPADACTIONBUTTON4", "PADDLEFT": "GAMEPADACTIONBUTTON1",
  "PADLSHOULDER": "GAMEPADLEFTTARGETMODIFIER", "PADRSHOULDER": "GAMEPADRIGHTTARGETMODIFIER", "PADLTRIGGER": "GAMEPADLEFTMOD",
  "PADRTRIGGER": "GAMEPADRIGHTMOD", "PADLSTICK": "TOGGLEAUTORUN", "PADRSTICK": "TOGGLEPINGSYSTEM", "PADBACK": "TOGGLEUIFOCUS", "PADFORWARD": "OPENRADIAL"}
PRE = ["", "SHIFT-", "CTRL-", "ALT-", "CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "ALT-CTRL-SHIFT-"]

# 1. ConsolePort off, trace of its import: restored at login
ex('LOG = {}; FIRE("PLAYER_LOGIN"); ADVANCE(6)')
pad_saved = L.eval('function() local n = 0 for k, v in pairs(SAVED) do if k:match("PAD") and v and v ~= "TOGGLEAUTORUN" then n = n + 1 end end return n end')()
check(pad_saved == 0, "no ConsolePort pad key left in the normal context (%d)" % pad_saved)
check(all(L.eval('function(k) return SAVED[k] end')(p + "PADLSTICK") == "TOGGLEAUTORUN" for p in ["", "SHIFT-", "CTRL-", "ALT-", "CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "ALT-CTRL-SHIFT-"]),
      "autorun on L3 falls back to the normal context when Forever refuses it")
check(ev('SAVED.Q') == "ACTIONBUTTON1" and ev('SAVED["SHIFT-Q"]') == "MULTIACTIONBAR1BUTTON1", "keyboard keys untouched")
bad = [p + k for k, v in STOCK.items() for p in PRE if k != "PADLSTICK" and L.eval('function(k) return PADCTX[k] end')(p + k) != v]
check(not bad, "the 120 other stock gamepad keys are back %s" % bad[:3])
check(L.eval('function(yb) return #yb.CPX.Differences() end')(YB) == 0, "no differences left")
check(ev('PADSOCIAL') is None and ev('PADCTX.PADSOCIAL') in (None, ""), "nothing extra in the gamepad context (as on 22/11)")
check(ev('CVARS.GamePadEmulateShift') == "PADLTRIGGER" and ev('CVARS.GamePadEmulateCtrl') == "PADLSHOULDER"
      and ev('CVARS.GamePadEmulateAlt') == "none" and ev('CVARS.GamePadEmulateTapWindowMs') == "350", "stock modifiers")
check(ev('SAVES') == 1 and ev('LOGHAS("Forever de serie otra vez")'), "saved once and told")

# 2. next login: silent
ex('LOG = {}'); L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
check(ev('SAVES') == 1 and not ev('LOGHAS("Forever")'), "nothing to do: silent")

# 3. ConsolePort still on after asking: /yag forever disables it all and reloads
ex('LOADED.ConsolePort = true; LOG = {}')
L.eval('function(yb) SlashCmdList["YAGRIVERBINDS"]("forever") end')(YB)
check(ev('DISABLED.ConsolePort') and ev('DISABLED.ConsolePort_Rings') and ev('YagriverBindsDB.revertCP') == True, "/yag forever disables ConsolePort")
ex('LOG = {}'); L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
check(ev('LOGHAS("sigue activado")'), "warns if ConsolePort is still on")

# 4. a user without any ConsolePort trace is never touched
ex('LOADED.ConsolePort = nil; YagriverBindsDB.revertCP = nil; PADCTX.PAD1 = "SPELL Mine"; LOG = {}')
L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
check(ev('PADCTX.PAD1') == "SPELL Mine", "no ConsolePort trace: hands off")

print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
