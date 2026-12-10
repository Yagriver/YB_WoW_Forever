"""YB 6.3: ConsolePort test mode on the PC. Prepare (backup before ConsolePort exists), apply over a
fake ConsolePort whose first load wiped Forever's gamepad bar keys, then undo back to the exact start.
Usage: python3 tools/yb63_cp_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 3440, 1440 }
CVARS.InputDeviceInterfaceStyle = "0"
CVARS.synchronizeBindings = "1"
CVARS.GamePadEmulateShift = "none"; CVARS.GamePadEmulateCtrl = "none"; CVARS.GamePadEmulateAlt = "none"
CVARS.GamePadEmulateTapWindowMs = "350"
YagriverBindsDB = { device = "pc", auto = true, keys = {}, modes = {} }
-- binding contexts: SAVED = default, PADCTX = Forever's gamepad context
Enum = Enum or {}; Enum.BindingContext = { None = 0, GamepadModeInGameCore = 9 }
PADCTX = { PAD2 = "GAMEPADACTIONBUTTON2", PADLSHOULDER = "GAMEPADLEFTTARGETMODIFIER",
  PADRSHOULDER = "GAMEPADRIGHTTARGETMODIFIER", PADLTRIGGER = "GAMEPADLEFTMOD", PADRTRIGGER = "GAMEPADRIGHTMOD",
  PADLSTICK = "TOGGLEAUTORUN", PADRSTICK = "TOGGLEPINGSYSTEM" }
SAVED = { ["SHIFT-Q"] = "MULTIACTIONBAR1BUTTON1", F5 = "MACRO Mine" }
function GetBindingAction(k, o, c)
  if c == 9 then return PADCTX[k] or "" end
  if o and OVERRIDES[k] then return OVERRIDES[k] end
  return SAVED[k] or ""
end
C_KeyBindings = { GetBindingContextForAction = function(a) return (a and a:match("^GAMEPAD")) and 9 or 0 end }
LOADED.EasyController = true
DISABLED = {}
C_AddOns.DisableAddOn = function(n) DISABLED[n] = true end
C_AddOns.EnableAddOn = function(n) DISABLED[n] = nil end
C_AddOns.DoesAddOnExist = function(n) return n == "ConsolePort" and CP_INSTALLED or false end
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
# SetBinding with contexts (after the world's own stub)
ex(r'''
function SetBinding(key, action, c) assert(not COMBAT)
  if c == 9 then PADCTX[key] = action else SAVED[key] = action end
  return true
end
''')
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

ex('FIRE("PLAYER_LOGIN"); ADVANCE(3)')
cpt = L.eval('function(yb) return yb.CPT end')(YB)
def call(name, *a):
    r = L.eval('function(yb, n, ...) return yb.CPT[n](yb.CPT, ...) end')(YB, name, *a)
    return r

# Apply refused before step 1 and before ConsolePort
ok, msg = call("Apply")
check(not ok, "apply refused without ConsolePort: " + str(msg))

# step 1: prepare (ConsolePort not installed yet)
ok, msg = call("Prepare")
check(ok and "instala ConsolePort" in str(msg), "prepare: " + str(msg))
check(g.CVARS["synchronizeBindings"] == "0", "keys stop syncing to the server")
B = g.YagriverBindsDB.cpt
check(str(B.binds["PAD2"].pad) == "GAMEPADACTIONBUTTON2" and str(B.binds["PADLSHOULDER"].pad) == "GAMEPADLEFTTARGETMODIFIER", "Forever's gamepad keys backed up")
check(B.binds["SHIFT-PAD1"] == False, "empty keys recorded as empty")

# ConsolePort installed: its first load wipes Forever's bar keys and saves (like ClearGamepadBarBindings)
ex(r'''
CP_INSTALLED = true; LOADED.ConsolePort = true
PADCTX.PAD2 = nil; PADCTX.PADLTRIGGER = nil; PADCTX.PADRTRIGGER = nil
local db = setmetatable({}, { __call = function(self, path, v) CPSET[path] = v end })
CPSET = {}
db.Gamepad = {
  ReindexModifiers = function() REINDEXED = true end,
  GetDevice = function(self, name)
    return { ApplyPresetBindings = function(dev)
      SAVED.PAD1 = "JUMP"; SAVED.PAD2 = "ACTIONBUTTON5"; SAVED["SHIFT-PAD2"] = "ACTIONBUTTON8"
      SAVED.PADRTRIGGER = "TARGETNEARESTENEMY"; SAVED.PADLSHOULDER = "ACTIONBUTTON2"
    end }
  end,
}
RINGADD = {}
db.Rings = { AddUniqueAction = function(self, set, idx, info) table.insert(RINGADD, info) end }
db.ActionMap = { spellID = function(id) return { type = "spell", spell = id } end, item = function(id) return { type = "item", item = id } end }
ConsolePort = { GetData = function() return db end }
CPAPI = { SetBinding = function(key, action) PADCTX[key] = nil; SAVED[key] = action; return false end }  -- like the real one without saveAfter
''')
ok, msg = call("Apply")
check(ok, "apply: " + str(msg))
C = g.CVARS
check(C["GamePadEmulateShift"] == "PADLTRIGGER" and C["GamePadEmulateCtrl"] == "PADRTRIGGER" and C["GamePadEmulateAlt"] == "PADLSHOULDER", "ZL Shift, ZR Ctrl, L1 Alt")
check(C["GamePadEmulateTapWindowMs"] == "300" and g.REINDEXED == True, "tap window 0.3 s, ConsolePort reindexed")
S = g.SAVED
check(str(S["PADLSHOULDER"]) == "TARGETNEARESTFRIEND" and str(S["PADRSHOULDER"]) == "TARGETNEARESTENEMY", "tap L1 / R1 target")
check(g.PADCTX["PADLSHOULDER"] is None and g.PADCTX["PADRSHOULDER"] is None, "Forever's targeting modifiers cleared from L1/R1 for the test")
check(str(S["ALT-PAD1"]) == "SPELL Fuego lunar" and str(S["ALT-PAD2"]) == "MACRO YB Rejuv Self", "L1 + A Moonfire, L1 + B Rejuv on you")
check(str(S["CTRL-SHIFT-PAD4"]) == "CLICK ConsolePortUtilityToggle:LeftButton" and str(S["PAD1"]) == "JUMP", "ring on ZL+ZR+Y, ConsolePort base kept")
check(str(g.ConsolePortSettings.radialPrimaryStick) == "Camera" and g.ConsolePortSettings.ringPressAndHold == False
      and str(g.ConsolePortSettings.ringAcceptButton) == "PADRSHOULDER", "rings: right stick, tap to open, R1 confirms")
check(ev("#RINGADD") == 2, "Rejuvenation and hearthstone added to the ring")
check(g.DISABLED["EasyController"] == True, "Easy Controller off for the test")
ex('ADVANCE(3.5)')
check(g.RELOADS >= 1, "reloads")
check(g.YagriverBindsDB.cpt.applied == True, "test marked active")
# with ConsolePort loaded, YB never turns Forever's gamepad UI on (Moonlight mode included)
ok, msg = yb("ApplyMode", "moonlight")
check(g.CVARS["InputDeviceInterfaceStyle"] == "0", "ConsolePort on: Moonlight mode keeps the gamepad UI off")
ex('ADVANCE(4)')
# a second prepare must not overwrite the first backup
ok, msg = call("Prepare")
check(str(g.YagriverBindsDB.cpt.binds["PAD2"].pad) == "GAMEPADACTIONBUTTON2", "the first backup is never overwritten")

# undo via slash
r0 = g.RELOADS
ex('SlashCmdList["YAGRIVERBINDS"]("sincp")'); ex('ADVANCE(3.5)')
S = g.SAVED; P = g.PADCTX
check(str(P["PAD2"]) == "GAMEPADACTIONBUTTON2" and str(P["PADLTRIGGER"]) == "GAMEPADLEFTMOD" and str(P["PADLSHOULDER"]) == "GAMEPADLEFTTARGETMODIFIER",
      "Forever's gamepad keys back, also those ConsolePort wiped")
check(S["PAD1"] is None and S["PAD2"] is None and S["ALT-PAD1"] is None and S["CTRL-SHIFT-PAD4"] is None and S["SHIFT-PAD2"] is None,
      "ConsolePort's and the test's keys gone")
check(str(S["SHIFT-Q"]) == "MULTIACTIONBAR1BUTTON1" and str(S["F5"]) == "MACRO Mine", "keyboard keys untouched")
C = g.CVARS
check(C["GamePadEmulateShift"] == "none" and C["GamePadEmulateAlt"] == "none" and C["GamePadEmulateTapWindowMs"] == "350", "options back")
check(C["synchronizeBindings"] == "1", "sync back on, after restoring")
check(g.DISABLED["EasyController"] is None and g.DISABLED["ConsolePort"] == True and g.DISABLED["ConsolePort_Rings"] == True,
      "Easy Controller on, ConsolePort off")
check(g.YagriverBindsDB.cpt is None and g.RELOADS > r0, "test cleared, reload")

# window tab builds on the PC
ex('LOG = {}')
for t in ("Inicio", "Prueba CP", "Comprobar"):
    ex('local o = FIND("%s"); if o and o.scripts.OnClick then o.scripts.OnClick(o) end' % t)
check(ev('FIND("1. Preparar") ~= nil') and not ev('LOGHAS("Error:")'), "test tab builds")

print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
