"""YB 7.2 on the Steam Deck: L5 is Moonkin and R2 + L5 (Alt) Dire Bear; the R5 emergency radial keys
(Tranquility, Frenzied Regeneration, Healing Touch on me); macros naming Bear Form move to Dire Bear Form.
Usage: python3 tools/yb72_deck_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 1280, 800 }
CVARS.InputDeviceInterfaceStyle = "1"
YagriverBindsDB = { device = "deck", mode = "deck", keys = {}, modes = { deck = { scale = 0.85 }, dock = { scale = 0.65 } } }
NAMES[9634] = "Forma de oso nefasto"; NAMES[24858] = "Forma de lechúcico lunar"; NAMES[22842] = "Regeneración frenética"
NAMES[740] = "Tranquilidad"
KNOWN[5487] = nil; KNOWN[9634] = true; KNOWN[22842] = true; KNOWN[740] = true
-- macros as the game numbers them: yours 1-120 (account), 121-138 (character)
MACROS, MACRO_ORDER = {}, {}
local nextAcc, nextChar = 1, 121
function CreateMacro(n, icon, body, perChar)
  assert(not COMBAT) assert(#n <= 16, "name too long " .. n) assert(#body <= 255)
  local idx = perChar and nextChar or nextAcc
  if perChar then nextChar = nextChar + 1 else nextAcc = nextAcc + 1 end
  MACROS[n] = { idx = idx, body = body, perChar = perChar }; MACRO_ORDER[idx] = n
  return idx
end
CreateMacro("YB Travel", "x", "#showtooltip\n/cast [swimming] Forma acuática; Forma de viaje", true)
CreateMacro("Bear", "x", "#showtooltip Forma de oso\n/equip [noform] ARMA_FERAL; ARMA_CURA\n/cast [noform] !Forma de oso\n/cancelform [form]", false)
CreateMacro("Stun", "x", "#showtooltip\n/cast [noform:1] Forma de oso; Azote", true)
CreateMacro("YB Enrage", "x", "#showtooltip Enfurecer\n/cast [noform:1] Forma de oso nefasto; Enfurecer", false)
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

ex('FIRE("PLAYER_LOGIN"); ADVANCE(3)')
O = g.OVERRIDES
M = lambda n: ev('MACROS["%s"] and MACROS["%s"].body' % (n, n))

# 1. L5 before Moonkin is learned: Dire Bear always
check(str(O["F2"]) == "MACRO YB Lechu Oso" and str(O["ALT-F2"]) == "MACRO YB Bear" and ev('MACROS["YB Bear"].body') == "#showtooltip\n/cast Forma de oso nefasto", "L5 on YB Lechu Oso, R2 + L5 straight on YB Bear (Dire Bear)")
check(M("YB Lechu Oso") == "#showtooltip\n/cast Forma de oso nefasto", "without Moonkin: Dire Bear (got %r)" % M("YB Lechu Oso"))
# 2. Moonkin learned: L5 Moonkin, with Alt (R2) Dire Bear
ex('KNOWN[24858] = true; FIRE("SPELLS_CHANGED"); ADVANCE(3)')
check(M("YB Lechu Oso") == "#showtooltip\n/cast [mod:alt] Forma de oso nefasto; Forma de lechúcico lunar", "with Moonkin: [mod:alt] bear; moonkin (got %r)" % M("YB Lechu Oso"))
# 3. emergency radial keys
check(str(O["CTRL-F4"]) == "SPELL Tranquilidad", "R5 radial: Tranquility on Ctrl+F4 (was Rejuv on me)")
check(str(O["CTRL-SHIFT-F1"]) == "MACRO YB Frenzied" and O["CTRL-F11"] is None and M("YB Frenzied") == "#showtooltip Regeneración frenética\n/cast [noform:1] Forma de oso nefasto; Regeneración frenética", "R5 radial: Frenzied Regeneration (bear first)")
check(str(O["CTRL-F12"]) == "MACRO YB Heal Me" and M("YB Heal Me") == "#showtooltip\n/cast [@player] Toque de sanación", "R5 radial: Healing Touch on me, no /cancelform")
check(str(O["CTRL-F1"]) == "SPELL Enervar" and str(O["CTRL-F5"]) == "SPELL Renacer", "Innervate and Rebirth stay plain spells (no mouseover)")
check(not ev('MACROS["YB Lechu Oso"].perChar') and not ev('MACROS["YB Heal Me"].perChar'), "new macros are account macros (character slots are nearly full)")
# 4. macros naming Bear Form, account and character
check(M("Bear") == "#showtooltip Forma de oso nefasto\n/equip [noform] ARMA_FERAL; ARMA_CURA\n/cast [noform] !Forma de oso nefasto\n/cancelform [form]", "account macro Bear moved to Dire Bear")
check(M("Stun") == "#showtooltip\n/cast [noform:1] Forma de oso nefasto; Azote", "character macro Stun moved to Dire Bear")
check(M("YB Enrage") == "#showtooltip Enfurecer\n/cast [noform:1] Forma de oso nefasto; Enfurecer", "already right: not doubled")
check(ev('LOGHAS("macros pasadas a Forma de oso nefasto")') and ev('LOGHAS("Bear")') and ev('LOGHAS("Stun")'), "tells which macros changed")
ex('LOG = {}')
n = L.eval('function(yb) return yb:FixBearMacros() end')(YB)
check(n == 0 and not ev('LOGHAS("macros pasadas")'), "second time: nothing left to change, nothing said")
# 5. before level 40 nothing is touched
ex('KNOWN[9634] = nil; KNOWN[5487] = true; MACROS["Stun"].body = "#showtooltip\\n/cast [noform:1] Forma de oso; Azote"')
L.eval('function(yb) yb:FixBearMacros() end')(YB)
check(M("Stun") == "#showtooltip\n/cast [noform:1] Forma de oso; Azote", "without Dire Bear: macros untouched")
# 6. combat waits
ex('KNOWN[9634] = true; KNOWN[5487] = nil; COMBAT = true')
L.eval('function(yb) yb:FixBearMacros() end')(YB)
check(M("Stun").endswith("Forma de oso; Azote"), "in combat: waits")
ex('COMBAT = false; FIRE("PLAYER_REGEN_ENABLED"); ADVANCE(1)')
check(M("Stun") == "#showtooltip\n/cast [noform:1] Forma de oso nefasto; Azote", "after combat: done")
print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
