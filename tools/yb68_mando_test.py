"""YB 6.8: the Mando tab switches between Controller Forever and Easy Controller (enable / disable their
addons and reload), warns when both are on, keeps L for Controller Forever, and YB:Spell finds the highest
rank you know even when Forever reports rank 1 as unknown.
Usage: python3 tools/yb68_mando_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 1280, 800 }
CVARS.InputDeviceInterfaceStyle = "1"
CVARS.GamePadEmulateCtrl = "PADLSHOULDER"
YagriverBindsDB = { device = "deck", auto = true, keys = {}, modes = {} }
YagriverBindsCharDB = { cf = { at = 1, hold = {} } }
ADDONS = { "YagriverBinds", "EasyController", "ControllerForever", "ControllerForever_Bags", "ControllerForever_Quests", "Questie" }
ENABLED = { EasyController = true, ControllerForever = true, ControllerForever_Bags = true, ControllerForever_Quests = true }
LOADED.EasyController = true
LOADED.ControllerForever = true
C_AddOns.GetNumAddOns = function() return #ADDONS end
C_AddOns.GetAddOnInfo = function(i) return ADDONS[i] end
C_AddOns.EnableAddOn = function(n, who) ENABLED[n] = true end
C_AddOns.DisableAddOn = function(n, who) ENABLED[n] = false end
C_AddOns.GetAddOnMetadata = function(a, f) if a == "ControllerForever" and f == "Version" then return "3.9.68" end end
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)
ex('''for id, n in pairs({ [3029] = "Zarpa", [1082] = "Zarpa", [9849] = "Zarpa", [5180] = "Cólera", [5176] = "Cólera" }) do NAMES[id] = n end
KNOWN[1082] = nil; KNOWN[3029] = true; KNOWN[5176] = nil; KNOWN[5180] = true''')
ex('LOG = {}; FIRE("PLAYER_LOGIN"); ADVANCE(8)')
check(ev('LOGHAS("a la vez")'), "both on: warned at login")
check(ev('YagriverBindsCharDB.cf') is None, "the 6.6/6.7 copies are forgotten")
check(ev('CVARS.GamePadEmulateCtrl') == "none", "L given back to Controller Forever")
use = lambda w: L.eval('function(yb, w) local r = { yb.CF:Use(w) } return r[1], r[2] end')(YB, w)
ok, msg = use("ec")
check(ok and ev('ENABLED.EasyController') and not ev('ENABLED.ControllerForever') and not ev('ENABLED.ControllerForever_Bags')
      and not ev('ENABLED.ControllerForever_Quests') and ev('ENABLED.Questie') is None, "back to Easy Controller: CF modules off, others untouched")
ok, msg = use("cf")
check(ok and not ev('ENABLED.EasyController') and ev('ENABLED.ControllerForever_Bags'), "Controller Forever: all its modules on, EC off")
ex('COMBAT = true'); ok, msg = use("ec"); ex('COMBAT = false')
check(not ok, "refused in combat")
spell = lambda k: L.eval('function(yb, k) local id, n, known = yb:Spell(k) return id, known end')(YB, k)
id_, known = spell("wrath")
check(id_ == 5180 and known, "Wrath: rank 5 found although Forever says rank 1 is unknown (%s)" % id_)
ex('LOG = {}'); L.eval('function(yb) yb:Toggle(true) end')(YB)
ex('local o = FIND("Mando"); o.scripts.OnClick(o)')
check(not ev('LOGHAS("Error:")') and ev('FIND("Usar Controller Forever") ~= nil') and ev('FIND("Volver a Easy Controller") ~= nil'), "Mando tab with both buttons")
print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
