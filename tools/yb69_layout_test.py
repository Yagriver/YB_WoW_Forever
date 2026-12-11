"""YB 6.9: Edit Mode layouts are found by name in the game's own list (presets first, however many Forever has),
switched with EditModeManagerFrame:SelectLayout, checked afterwards, re-applied when the game loads its layouts
late, and picked from a list in the Dispositivo tab.
Usage: python3 tools/yb69_layout_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 1920, 1080 }
CVARS.InputDeviceInterfaceStyle = "1"
Enum = Enum or {}
Enum.EditModeLayoutType = { Preset = 0, Account = 1, Character = 2 }
YagriverBindsDB = { device = "pc", auto = true, keys = {}, modes = {
  pc = { scale = 0.64, layout = "PC Rog" }, moonlight = { scale = 0.99, layout = "Switch 1080" } } }
-- Forever: 3 predefinidos delante de los tuyos (la sonda del 22-11 vio el activo en el 5 con 2 propios)
PRESETS = { { layoutName = "Moderno", layoutType = 0 }, { layoutName = "Clásico", layoutType = 0 }, { layoutName = "Mando", layoutType = 0 } }
CUSTOM = { { layoutName = "Deck", layoutType = 1 }, { layoutName = "SteamDeck at dock 1080", layoutType = 1 },
  { layoutName = "Switch 1080", layoutType = 1 }, { layoutName = "PC Rog", layoutType = 1 } }
SELECTED = {}
WORKS = true
EditModeManagerFrame = { shown = false }
function EditModeManagerFrame:IsShown() return self.shown end
function EditModeManagerFrame:SelectLayout(i) table.insert(SELECTED, i); if WORKS then self.layoutInfo.activeLayout = i end end
function LOAD_LAYOUTS(active)
  local all = {}
  for _, l in ipairs(PRESETS) do all[#all + 1] = l end
  for _, l in ipairs(CUSTOM) do all[#all + 1] = l end
  EditModeManagerFrame.layoutInfo = { activeLayout = active, layouts = all }
end
C_EditMode = { GetLayouts = function() return { activeLayout = 7, layouts = CUSTOM } end,
  SetActiveLayout = function(i) table.insert(SELECTED, "api" .. i) end }
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

# 1. layouts not loaded at login: YB waits, then applies when the game loads them
ex('LOG = {}; FIRE("PLAYER_LOGIN"); ADVANCE(2)')
check(ev('#SELECTED') == 0, "nothing switched before the game loads its layouts")
ex('LOAD_LAYOUTS(7); FIRE("EDIT_MODE_LAYOUTS_UPDATED"); ADVANCE(1)')
check(ev('SELECTED[1]') == 6, "Moonlight: Switch 1080 is index 6 with 3 presets (got %s)" % ev('SELECTED[1]'))
check(L.eval('function(y) return y:ActiveLayoutName() end')(YB) == "Switch 1080", "the game reports Switch 1080 active")
ex('ADVANCE(3)')
check(not ev('LOGHAS("sigue con el diseño")'), "no false alarm when it worked")

# 2. PC mode picks PC Rog (index 7), from the list in the Dispositivo tab
ex('SELECTED = {}')
ok = L.eval('function(yb) local r = { yb:SetModeLayout("PC Rog") } return r[1] end')(YB)
check(ok and ev('SELECTED[1]') == 7, "PC Rog -> index 7")
ex('SELECTED = {}')
L.eval('function(yb) yb:SetModeLayout("PC Rog") end')(YB)
check(ev('#SELECTED') == 0, "already active: not switched again")

# 3. the game ignores the switch: YB retries once, then says so honestly
ex('WORKS = false; SELECTED = {}; LOG = {}')
L.eval('function(yb) yb:SetModeLayout("Deck") end')(YB)
ex('ADVANCE(2); ADVANCE(2); ADVANCE(2)')
check(ev('#SELECTED') == 2 and ev('LOGHAS("sigue con el diseño")'), "retried once, then a warning in chat")
ex('WORKS = true')

# 4. Edit Mode open, combat
ex('EditModeManagerFrame.shown = true')
ok = L.eval('function(yb) local r = { yb:SetModeLayout("Switch 1080") } return r[1] end')(YB)
check(not ok, "refused while Edit Mode is open")
ex('EditModeManagerFrame.shown = false; COMBAT = true; SELECTED = {}')
L.eval('function(yb) yb:ApplyLayout() end')(YB)
ex('COMBAT = false; FIRE("PLAYER_REGEN_ENABLED"); ADVANCE(1)')
check(ev('SELECTED[1]') == 6, "in combat: applied when the fight ends")

# 5. only presets known through the API: no guessing
ex('EditModeManagerFrame = nil; EditModePresetLayoutManager = nil')
n = L.eval('function(yb) local l, a, how = yb:Layouts() return how end')(YB)
check(n is None, "without the frame or the preset count YB does not guess indexes")
ex('EditModePresetLayoutManager = { GetCopyOfPresetLayouts = function() return PRESETS end }')
idx = L.eval('function(yb) for _, l in ipairs((yb:Layouts())) do if l.name == "Switch 1080" then return l.index end end end')(YB)
check(idx == 6, "API fallback counts the presets: Switch 1080 -> 6")

# 6. the tab lists the layouts as buttons
ex('''EditModeManagerFrame = { shown = false, IsShown = function(s) return s.shown end,
  SelectLayout = function(s, i) table.insert(SELECTED, i); s.layoutInfo.activeLayout = i end }
LOAD_LAYOUTS(6); LOG = {}''')
L.eval('function(yb) yb:Toggle(true) end')(YB)
ex('local o = FIND("Dispositivo"); o.scripts.OnClick(o)')
check(not ev('LOGHAS("Error:")') and ev('FIND("Switch 1080") ~= nil') and ev('FIND("PC Rog") ~= nil')
      and ev('FIND("No cambiar") ~= nil'), "Dispositivo tab: one button per layout plus No cambiar")
ex('SELECTED = {}; local o = FIND("PC Rog"); o.scripts.OnClick(o)')
check(ev('SELECTED[1]') == 7 and ev('YagriverBindsDB.modes.moonlight.layout') == "PC Rog", "clicking a layout saves and applies it")
print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
