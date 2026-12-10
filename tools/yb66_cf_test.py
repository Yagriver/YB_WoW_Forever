"""YB 6.6: "Preparar Controller Forever" over a fake Controller Forever 3.9.68 built from its real API:
four custom wheels filled and named, ZL+ZR face buttons and D-pad given the wheels / consumables / quick
chat / window wheel through CF's own pickupEntry, everything backed up and undone, new spells synced.
Usage: python3 tools/yb66_cf_test.py addon/YagriverBinds
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base = sys.argv[1]
BEFORE = r'''
SCREEN = { 1920, 1080 }
CVARS.InputDeviceInterfaceStyle = "1"
YagriverBindsDB = { device = "pc", auto = true, keys = {}, modes = {} }
InputUtil = { IsGamepadUIEnabled = function() return true end }
LOADED.EasyController = nil
LOADED.ControllerForever = true
C_AddOns.GetAddOnMetadata = function(a, f) if a == "ControllerForever" and f == "Version" then return "3.9.68" end end
-- game bar: LT+RT slots 61-68 (A B X Y Up Down Left Right)
LTRT = { A = 61, B = 62, X = 63, Y = 64, Up = 65, Down = 66, Left = 67, Right = 68 }
ACTIONS = { [61] = { "spell", 5185 }, [65] = { "item", 6948 } }
CURSOR = nil
function GetActionInfo(slot) local a = ACTIONS[slot]; if a then return a[1], a[2] end end
function ClearCursor() CURSOR = nil end
function GetCursorInfo() return CURSOR and CURSOR[1] end
function PlaceAction(slot) assert(not COMBAT); ACTIONS[slot] = CURSOR; CURSOR = nil end
function PickupAction(slot) CURSOR = ACTIONS[slot]; ACTIONS[slot] = nil end
C_Spell.PickupSpell = function(id) CURSOR = { "spell", id } end
C_Item.PickupItem = function(id) CURSOR = { "item", id } end
function PickupMacro(i) CURSOR = { "macro", i } end
C_Spell.GetSpellTexture = function(id) return 1000 + id end
-- fake Controller Forever (the functions YB uses, as in 3.9.68)
local games = {}
for _, k in ipairs({ "mywheel", "mywheel2", "mywheel3", "mywheel4", "mywheel5", "mywheel6", "consumables", "quickchat", "wheel" }) do
  games[#games + 1] = { key = k, name = k, macroName = "CF " .. k }
end
SYNCED = 0
ControllerForever = {
  Wheel = { syncMyWheel = function() SYNCED = SYNCED + 1 end, applyCustomNames = function() end, refreshIconMacros = function() end },
  Shoulders = {
    nativeComboAction = function(layer, label, normalBar) assert(layer == "ltrt" and normalBar) return LTRT[label] end,
    pickupEntry = function(e) assert(e.kind == "game") CURSOR = { "macro", e.game.macroName } return true end,
    getFormAction = function(key, layer, form) local t = HOLD[layer] and HOLD[layer][form]; return t and t[key] end,
    setFormAction = function(key, layer, form, action) assert(not COMBAT)
      HOLD[layer] = HOLD[layer] or {}; HOLD[layer][form] = HOLD[layer][form] or {}; HOLD[layer][form][key] = action end,
    apply = function() end, refresh = function() end },
  Forms = { PROWL = "prowl", list = function() return { { key = "forma de oso", spellID = 5487 }, { key = "forma acuática", spellID = 1066 },
    { key = "forma felina", spellID = 768 }, { key = "prowl", spellID = 5215 } } end },
  RuleBar = { gameActions = games, applyBindings = function() end },
}
HOLD = { rbhold = { ["forma felina"] = { B = { actionType = "spell", spellID = 9999 } } } }
ControllerForeverDB = { myWheel5 = { { label = "Mine", macro = "/say hi" } }, customWheelNames = { [5] = "Mía" } }
'''
L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
ex(r'''
for id, n in pairs({ [1082] = "Garra", [1822] = "Arañazo", [6785] = "Devastar", [9005] = "Abalanzarse", [6807] = "Vapulear",
  [9999] = "Mío", [22568] = "Mordedura feroz", [5225] = "Rastrear humanoides", [2637] = "Hibernar", [2908] = "Calmar animal", [16914] = "Huracán", [437138] = "Revivir" }) do NAMES[id] = n end
KNOWN[2637] = true; KNOWN[1082] = true; KNOWN[1822] = true; KNOWN[6785] = true; KNOWN[6807] = true; KNOWN[5225] = true; KNOWN[22568] = true
for _, n in ipairs({ "YB Ping", "YB Regrowth Self", "YB Cat Prowl", "YB Cat Dash", "YB Bear Enrage", "YB Caster Set", "YB Feral Set", "YB Ajustes" }) do
  if GetMacroIndexByName(n) == 0 then CreateMacro(n, "icon", "/say " .. n, false) end
end
''')
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

ex('FIRE("PLAYER_LOGIN"); ADVANCE(6)')
cf = lambda name, *a: L.eval('function(yb, n, ...) local r = { yb.CF[n](yb.CF, ...) } return r[1], r[2] end')(YB, name, *a)

ok, why = cf("Ready")
check(ok, "ready with CF loaded and the gamepad UI on: " + str(why))
lines = list(L.eval("function(yb) return yb.CF:Preview() end")(YB).values())
check(any("Emergencias" in l and "Enervar" in l for l in lines) and any("consumibles" in l for l in lines), "preview lists the wheels")

ok, msg = cf("Apply")
check(ok and "4 ruedas, 7 botones de ZL + ZR" in str(msg) and "1 ya ten" in str(msg) and "entrar" in str(msg), "apply: " + str(msg))
H = lambda layer, form, key: L.eval('function(l, f, k) local t = HOLD[l] and HOLD[l][f] and HOLD[l][f][k]; return t and t.spellID end')(layer, form, key)
check(H("rbhold", "forma felina", "A") == 1082 and H("rbhold", "forma felina", "X") == 1822, "cat: R held + A Claw, + X Rake")
check(H("rbhold", "forma felina", "B") == 9999, "cat: R held + B already yours: kept")
check(H("rbhold", "prowl", "A") == 6785 and H("rbhold", "prowl", "X") is None, "Prowl: Ravage; Pounce not known yet: empty (falls back to Rake)")
check(H("rbhold", "forma de oso", "A") == 6807 and H("rbhold", "none", "A") == 5176, "bear Maul, caster Wrath")
check(H("lbhold", "none", "X") == 1058 and H("lbhold", "none", "B") == 22812, "L held: Rejuvenation (top rank), Barkskin (every form)")
check(H("rbhold", "forma acuática", "A") is None, "aquatic untouched")
w1 = ev('ControllerForeverDB.myWheel')
check(ev('ControllerForeverDB.myWheel[1].macro') == "#showtooltip Enervar\n/cast Enervar", "wheel 1 slot 1: Innervate by name (top rank)")
check(ev('ControllerForeverDB.myWheel[4].macro') == ev('MACROS["YB Ping"].body') and ev('ControllerForeverDB.myWheel[4].label') == "Ping", "macro slot: YB Ping's body")
check(ev('ControllerForeverDB.myWheel3[3].label') == "Ping", "Utilidad: Ping until Hurricane is learned")
check(ev('ControllerForeverDB.myWheel4[6].label') == "Hibernar", "Habilidades: Hibernate until Soothe Animal is bought")
check(ev('ControllerForeverDB.myWheel3[1].macro') == "#showtooltip item:1710\n/use item:1710", "items as /use item:ID")
check(ev('ControllerForeverDB.customWheelNames[1]') == "Emergencias" and ev('ControllerForeverDB.customWheelNames[4]') == "Habilidades", "wheels named")
check(ev('ControllerForeverDB.myWheel5[1].label') == "Mine" and ev('ControllerForeverDB.customWheelNames[5]') == "Mía", "wheel 5 (yours) untouched")
check(ev('ACTIONS[61][2]') == "CF mywheel" and ev('ACTIONS[63][2]') == "CF mywheel2" and ev('ACTIONS[64][2]') == "CF mywheel3" and ev('ACTIONS[62][2]') == "CF mywheel4",
      "ZL+ZR A/X/Y/B = Emergencias/Formas/Utilidad/Habilidades")
check(ev('ACTIONS[66][2]') == "CF consumables" and ev('ACTIONS[67][2]') == "CF quickchat" and ev('ACTIONS[65][2]') == "CF wheel" and ev('ACTIONS[68]') is None,
      "ZL+ZR D-pad: down consumables, left quick chat, up window wheel, right untouched")
check(ev('SYNCED') >= 1, "CF told to rebuild its wheels")

# new spells: Hurricane learned -> Ping replaced; a slot changed by hand stays
ex('ControllerForeverDB.myWheel[2] = { label = "Mío", macro = "/say mine" }; KNOWN[16914] = true; SYNCED = 0')
ex('FIRE("SPELLS_CHANGED"); ADVANCE(3)')
check(ev('ControllerForeverDB.myWheel3[3].label') == "Huracán", "Hurricane learned: on Utilidad")
check(ev('ControllerForeverDB.myWheel[2].label') == "Mío", "a slot changed by hand is kept")

# Pounce learned: goes on Prowl + X
ex('KNOWN[9005] = true; FIRE("SPELLS_CHANGED"); ADVANCE(3)')
check(H("rbhold", "prowl", "X") == 9005, "Pounce learned: on Prowl, R held + X")

# YB macros rewritten (forms): the wheel copy follows
ex('ControllerForeverDB.myWheel2[2].macro = "/cast old prowl"')
L.eval('function(yb) yb:RefreshMacros() end')(YB)
ex('ADVANCE(3)')
check(ev('ControllerForeverDB.myWheel2[2].macro') == ev('MACROS["YB Cat Prowl"].body'), "YB macro rewritten: wheel follows")

# apply twice keeps the first backup
cf("Apply")
ok, msg = cf("Undo")
check(ok, "undo: " + str(msg))
check(ev('ControllerForeverDB.myWheel') is None and ev('ControllerForeverDB.myWheel4') is None, "wheels 1-4 back to empty")
check(ev('ControllerForeverDB.myWheel5[1].label') == "Mine" and ev('ControllerForeverDB.customWheelNames[5]') == "Mía"
      and ev('ControllerForeverDB.customWheelNames[1]') is None, "names back (yours kept)")
check(ev('ACTIONS[61][1]') == "spell" and ev('ACTIONS[61][2]') == 5185 and ev('ACTIONS[65][1]') == "item" and ev('ACTIONS[62]') is None
      and ev('ACTIONS[66]') is None, "bar slots back as before (Healing Touch, Hearthstone, empty ones empty)")
check(ev('YagriverBindsCharDB.cf') is None, "backup forgotten")
check(H("rbhold", "forma felina", "A") is None and H("rbhold", "prowl", "X") is None and H("rbhold", "forma felina", "B") == 9999,
      "hold pages back as before (yours kept)")
full = list(L.eval("function(yb) return yb.CF:Preview(true) end")(YB).values())
check(any("Acechar" in l and "Devastar" in l for l in full), "/yag cfver lists the form pages")

# refusals
ex('LOADED.EasyController = true')
ok, why = cf("Ready"); check(not ok and "Easy Controller" in why, "refused with Easy Controller on")
ex('LOADED.EasyController = nil; InputUtil.IsGamepadUIEnabled = function() return false end')
ok, why = cf("Ready"); check(not ok and "IU para mandos" in why, "refused with the gamepad UI off")
ex('InputUtil.IsGamepadUIEnabled = function() return true end; COMBAT = true')
ok, why = cf("Ready"); check(not ok and "combate" in why, "refused in combat")
ex('COMBAT = false')

# L's Ctrl (put back by YB 6.5): given back to Controller Forever at login
ex('CVARS.GamePadEmulateCtrl = "PADLSHOULDER"; LOG = {}; FIRE("PLAYER_LOGIN"); ADVANCE(6)')
check(ev('CVARS.GamePadEmulateCtrl') == "none" and ev('LOGHAS("/reload")'), "L's Ctrl taken off for Controller Forever")
ex('LOG = {}')
L.eval('function(yb) yb:ConsolePortLogin() end')(YB)
check(ev('CVARS.GamePadEmulateCtrl') == "none", "the ConsolePort revert never puts it back while Controller Forever is on")

# with Controller Forever on, the gamepad UI stays on in every mode (PC desk included)
ex('CVARS.InputDeviceInterfaceStyle = "1"')
check(L.eval('function(yb) return yb:StyleFor("pc") end')(YB) == "1", "CF on: YB keeps whatever style you have (on)")
ex('CVARS.InputDeviceInterfaceStyle = "0"')
check(L.eval('function(yb) return yb:StyleFor("moonlight") end')(YB) == "0", "CF on: YB keeps whatever style you have (off)")
ex('CVARS.InputDeviceInterfaceStyle = "1"')

# the tab builds
ex('LOG = {}'); L.eval('function(yb) yb:Toggle(true) end')(YB)
ex('local o = FIND("C. Forever"); o.scripts.OnClick(o)')
check(not ev('LOGHAS("Error:")'), "Controller Forever tab builds")

print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
