"""YB 7.1: Zygor (guide size and place, arrow, item bar) and the Questie tracker saved per mode and put back
when that mode starts; Zygor size buttons; waits for late addons; never in combat.
Usage: python3 tools/yb71_addons_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 3440, 1440 }
CVARS.InputDeviceInterfaceStyle = "0"
YagriverBindsDB = { device = "pc", auto = false, mode = "pc", keys = {}, modes = { pc = { scale = 0.64 }, moonlight = { scale = 0.99 } } }
-- marcos falsos con lo justo
function FAKEFRAME(name)
  local f = { name = name, points = {}, scale = 1 }
  function f:SetScale(s) self.scale = s end
  function f:ClearAllPoints() self.points = {} end
  function f:SetPoint(p, rel, rp, x, y) self.points[1] = { p, rel, rp, x, y } end
  function f:GetPoint(i) local q = self.points[i or 1]; if q then return q[1], q[2], q[3], q[4], q[5] end end
  return f
end
ZGVMASTER = FAKEFRAME("master")
ZGVFRAME = FAKEFRAME("frame"); function ZGVFRAME:GetParent() return ZGVMASTER end
ZygorGuidesViewerPointer_ArrowCtrl = FAKEFRAME("arrow")
ARROWSETUPS = 0
ZGV = { db = { profile = { framescale = 0.75, arrowscale = 0.75, actionbar_scale = 1,
  frame_anchor = { "RIGHT", nil, "RIGHT", -431.7, 150 } } },
  Frame = ZGVFRAME,
  Pointer = { ArrowFrame = {}, SetupArrow = function() ARROWSETUPS = ARROWSETUPS + 1 end },
  ActionBar = { Frame = FAKEFRAME("bar"), SetScale = function(self) self.Frame:SetScale(ZGV.db.profile.actionbar_scale) end } }
QBASE = nil
TRACKERUPDATES = 0
Questie = { db = { profile = { TrackerLocation = { "TOPLEFT", "UIParent", "TOPLEFT", 2388.2, -343.3 }, trackerSetpoint = "TOPLEFT" } } }
QuestieLoader = { ImportModule = function(self, n) return { Update = function() TRACKERUPDATES = TRACKERUPDATES + 1 end } end }
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)
call = lambda code: L.eval('function(yb) ' + code + ' end')(YB)

# con Controller Forever cargado YB no cambia el estilo de interfaz (sin recargas en la prueba)
call('yb.StyleFor = function(self) return self:InterfaceStyle() end')
ex('FIRE("PLAYER_LOGIN"); ADVANCE(2)')
# 1. PC: save as it is
r = call('return yb.AL:Save()')
check(r[0] and ev('YagriverBindsDB.modes.pc.addons.zgv.framescale') == 0.75
      and ev('YagriverBindsDB.modes.pc.addons.questie.TrackerLocation[4]') == 2388.2, "PC: Save keeps Zygor 0.75 and Questie at x 2388")

# 2. Moonlight: make Zygor smaller with the − button, move Questie, save
call('yb:ApplyMode("moonlight")')
check(ev('ZGV.db.profile.framescale') == 0.75, "moonlight without saved values: Zygor untouched")
r = call('return yb.AL:ZygorStep(-1)')
check(r[0] and ev('ZGV.db.profile.framescale') == 0.625 and ev('ZGVFRAME.scale') == 0.625
      and ev('YagriverBindsDB.modes.moonlight.addons.zgv.framescale') == 0.625, "− button: 0.625 applied and saved for Moonlight")
ex('Questie.db.profile.TrackerLocation = { "TOPRIGHT", "UIParent", "TOPRIGHT", -40, -300 }; Questie.db.profile.trackerSetpoint = "TOPRIGHT"')
call('yb.AL:Save()')

# 3. back to PC: everything returns
call('yb:ApplyMode("pc")')
check(ev('ZGV.db.profile.framescale') == 0.75 and ev('ZGVFRAME.scale') == 0.75, "PC: Zygor back to 0.75")
check(ev('ZGVMASTER.points[1][1]') == "RIGHT" and ev('ZGVMASTER.points[1][4]') == -431.7, "PC: Zygor window back in its place")
check(ev('Questie.db.profile.TrackerLocation[4]') == 2388.2 and ev('Questie.db.profile.trackerSetpoint') == "TOPLEFT", "PC: Questie settings back")
check(ev('ARROWSETUPS') > 0, "arrow rebuilt with its scale")

# 4. Questie tracker not created yet: settings written now, frame moved when it appears
ex('TRACKERUPDATES = 0')
call('yb:ApplyMode("moonlight")')
check(ev('Questie.db.profile.TrackerLocation[1]') == "TOPRIGHT", "Moonlight: Questie settings written before its tracker exists")
ex('Questie_BaseFrame = FAKEFRAME("questie"); ADVANCE(2); ADVANCE(2)')
check(ev('Questie_BaseFrame.points[1] and Questie_BaseFrame.points[1][1]') == "TOPRIGHT" and ev('TRACKERUPDATES') > 0,
      "tracker moved once Questie creates it")

# 5. combat: waits
ex('COMBAT = true')
call('yb.AL:Apply()')
r = call('return yb.AL:ZygorStep(1)')
check(not r[0], "no changes in combat")
ex('COMBAT = false; FIRE("PLAYER_REGEN_ENABLED"); ADVANCE(1)')

# 6. forget
call('yb.AL:Forget()')
check(ev('YagriverBindsDB.modes.moonlight.addons') is None, "Olvidar clears this mode only")
check(ev('YagriverBindsDB.modes.pc.addons ~= nil'), "PC keeps its saved values")

# 7. Dispositivo tab
ex('LOG = {}')
call('yb:Toggle(true)')
ex('local o = FIND("Dispositivo"); o.scripts.OnClick(o)')
check(not ev('LOGHAS("Error")') and ev('FIND("Guardar como está") ~= nil') and ev('FIND("Olvidar") ~= nil'), "tab shows the Zygor/Questie row")
ex('local o = FIND("Guardar como está"); o.scripts.OnClick(o)')
check(ev('YagriverBindsDB.modes.moonlight.addons ~= nil'), "Guardar button saves")
print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
