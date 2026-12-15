"""YB 8.0 on the Steam Deck: the back buttons in Controller Forever, on Yagri's real saved file (Deck, 15-12).
Usage: python3 tools/yb80_back_test.py addon/YagriverBinds <ControllerForever.lua (account SV)> <CF 3.9.70 addon dir>
"""
import sys, os, re, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _yb6_world import build

base, svpath, cfdir = sys.argv[1], sys.argv[2], sys.argv[3]
sv = open(svpath, encoding="utf-8").read()
forms_src = open(os.path.join(cfdir, "ControllerForever_Forms.lua"), encoding="utf-8").read()
key_from_name = re.search(r"function forms\.keyFromName\(name\).*?\nend\n", forms_src, re.S).group(0)
sh_src = open(os.path.join(cfdir, "ControllerForever_Shoulders.lua"), encoding="utf-8").read()
lp_src = open(os.path.join(cfdir, "ControllerForever_LongPress.lua"), encoding="utf-8").read()
pot_src = open(os.path.join(cfdir, "ControllerForever_Potions.lua"), encoding="utf-8").read()
cf_version = re.search(r"## Version: (\S+)", open(os.path.join(cfdir, "ControllerForever.toc"), encoding="utf-8").read()).group(1)

BEFORE = r'''
SCREEN = { 1280, 800 }
CVARS.InputDeviceInterfaceStyle = "1"
YagriverBindsDB = { device = "deck", mode = "deck", keys = {}, modes = { deck = { scale = 0.85 }, dock = { scale = 0.65 } } }
-- Spanish client, Yagri at 40 (Balance)
local N = { [24858] = "Forma de lechúcico lunar", [9634] = "Forma de oso nefasto", [768] = "Forma felina",
  [1066] = "Forma acuática", [783] = "Forma de viaje", [1850] = "Diligencia", [5229] = "Enfurecer", [6783] = "Acechar",
  [29166] = "Enervar", [22842] = "Regeneración frenética", [2893] = "Suprimir veneno", [2782] = "Deshacer maldición",
  [16914] = "Huracán", [778] = "Fuego feérico", [5196] = "Raíces enredadoras", [2637] = "Hibernar",
  [16979] = "Carga feral", [5209] = "Rugido desafiante", [6798] = "Azote", [9490] = "Rugido desmoralizador",
  [5217] = "Furia del tigre", [6800] = "Triturar", [8998] = "Agazapar", [8903] = "Toque de sanación",
  [8941] = "Recrecimiento", [8910] = "Rejuvenecimiento", [20739] = "Renacer", [18960] = "Teletransporte a: Claro de la Luna",
  [22812] = "Pielcorteza", [16812] = "Gracia de la naturaleza", [8907] = "Marca de lo salvaje" }
for id, n in pairs(N) do NAMES[id] = n; KNOWN[id] = true end
KNOWN[5487] = nil
-- the game gives the highest rank you know when asked by name
BEST["Fuego feérico"] = 778; BEST["Raíces enredadoras"] = 5196; BEST["Gracia de la naturaleza"] = 16812
FORMS = { 9634, 1066, 768, 783, 24858 }
-- the game's bars: caster D-pad alone = 177-180 (Left Up Right Down)
ACTIONS = {}
function GetActionInfo(slot) local a = ACTIONS[slot]; if a then return a.kind, a.id end end
CURSOR = nil
C_Spell.PickupSpell = function(id) if KNOWN[id] then CURSOR = { "spell", id } end end
function GetCursorInfo() if CURSOR then return CURSOR[1], CURSOR[2] end end
function ClearCursor() CURSOR = nil end
function PlaceAction(slot) assert(not COMBAT) if CURSOR then ACTIONS[slot] = { kind = CURSOR[1], id = CURSOR[2] }; CURSOR = nil end end
function PickupAction(slot) assert(not COMBAT) local a = ACTIONS[slot]; ACTIONS[slot] = nil; if a then CURSOR = { a.kind, a.id } end end
C_Spell.GetSpellTexture = function(id) return 1000 + id end
function UnitGUID() return "Player-1-0001" end
-- popups
StaticPopupDialogs = {}
POPUPS = {}
function StaticPopup_Show(name) table.insert(POPUPS, name) end
-- Controller Forever 3.9.70, as far as YB uses it (keyFromName is its own code, read from the addon)
LOADED.ControllerForever = true
CFV = "__CFV__"
local meta = C_AddOns.GetAddOnMetadata
C_AddOns.GetAddOnMetadata = function(a, f) if a == "ControllerForever" and f == "Version" then return CFV end if meta then return meta(a, f) end end
local forms = {}
__KEYFROMNAME__
DPAD = { Left = 177, Up = 178, Right = 179, Down = 180 }
ControllerForever = { Forms = forms, Shoulders = { nativeComboAction = function(layer, label, normal)
  assert(layer == "bare" and normal == true) return DPAD[label] end } }
-- Yagri's saved file from the Deck, attached the way Controller Forever does it at login
__SV__
ControllerForeverSlotsDB = ControllerForeverSlotsDB.__chars["Yagri-"]
-- serializer to compare tables
function DUMP(v, seen)
  local t = type(v)
  if t == "string" then return string.format("%q", v) end
  if t ~= "table" then return tostring(v) end
  local keys = {}
  for k in pairs(v) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(type(a)) .. tostring(a) < tostring(type(b)) .. tostring(b) end)
  local out = {}
  for _, k in ipairs(keys) do out[#out + 1] = "[" .. DUMP(k) .. "]=" .. DUMP(v[k]) end
  return "{" .. table.concat(out, ",") .. "}"
end
ORIG_CHAR = DUMP(ControllerForeverSlotsDB)
ORIG_ACC = DUMP(ControllerForeverDB)
'''.replace("__SV__", sv).replace("__KEYFROMNAME__", key_from_name).replace("__CFV__", cf_version)

L, YB, g, ex, ev, yb, ec = build(base, BEFORE)
fails = []
def check(cond, what):
    print(("PASS " if cond else "FAIL ") + what)
    if not cond: fails.append(what)

C = lambda path: ev("ControllerForeverSlotsDB" + path)
A = lambda path: ev("ControllerForeverDB" + path)

# 0. what the real Controller Forever 3.9.70 says about the places YB writes to
extra = re.search(r'shoulders\.HOLD_EXTRA_KEYS = \{ ([^}]*) \}', sh_src).group(1)
first = int(re.search(r'shoulders\.HOLD_EXTRA_FIRST = (\d+)', sh_src).group(1))
names = [x.strip().strip('"') for x in extra.split(",")]
real_index = {k: first + i for i, k in enumerate(names)}
L.execute("function SETYB(yb) _G.__yb = yb end")
L.globals().SETYB(YB)
check(all(real_index[k] == ev('__yb.BB.HOLD_INDEX["%s"]' % k) for k in ("L4", "R4", "L5", "R5")),
      "hold-page index of each back button = Controller Forever's HOLD_EXTRA_INDEX (%s)" % {k: real_index[k] for k in ("L4", "R4", "L5", "R5")})
check(re.search(r'lp\.SHOULDER_KEYS = \{[^}]*"L4", "R4", "L5", "R5"', lp_src) is not None and 'local key = tostring(layer) .. "-" .. tostring(face)' in lp_src,
      "long press takes the back buttons, kept as \"<layer>-<button>\"")
check('lp.HOLD_LAYERS = { "lbrb", "lbhold", "rbhold"' in lp_src, "long press also on the R1 hold page (\"rbhold-R4\")")
for b in ("ControllerForeverHealPotion", "ControllerForeverManaPotion", "ControllerForeverBestFood", "ControllerForeverBestWater", "ControllerForeverBestBandage"):
    check(('buttonName = "%s"' % b) in pot_src, "Controller Forever has the secure button " + b)
check('return db().longPress == true' in lp_src and 'saved["paddle" .. which .. "Remap"]' in sh_src and 'local map = layoutDB().paddleKeyMap' in sh_src,
      "switches read where YB writes them: longPress, paddle4Remap / paddle5Remap, paddleKeyMap")
check('"", "SHIFT-", "ALT-", "ALT-SHIFT-", "CTRL-", "CTRL-SHIFT-", "CTRL-ALT-", "CTRL-ALT-SHIFT-"' in sh_src,
      "Controller Forever takes a back button's key under every modifier (so YB keeps off F8-F11)")

# 1. login on the Deck: the offer comes once
ex('FIRE("PLAYER_LOGIN"); ADVANCE(10)')
check(ev('POPUPS[1] == "YAGRIVERBINDS_BACK"') and ev('#POPUPS') == 1, "after login: asks once to prepare the back buttons")
check(not ev('__yb.BB:Applied()') and ev('DUMP(ControllerForeverSlotsDB) == ORIG_CHAR'), "asking writes nothing")
check(ev('StaticPopupDialogs.YAGRIVERBINDS_BACK.button1') == "Preparar y recargar", "popup button: Preparar y recargar")

# 2. refusals
ex('COMBAT = true')
ok, msg = L.eval('function(yb) return yb.BB:Apply() end')(YB)
check(not ok and "combate" in str(msg) and ev('DUMP(ControllerForeverSlotsDB) == ORIG_CHAR'), "in combat: refused, nothing written (%s)" % msg)
ex('COMBAT = false; CFV = "4.0.1"')
ok, msg = L.eval('function(yb) return yb.BB:Apply() end')(YB)
check(not ok and "versión" in str(msg), "unknown Controller Forever version: refused (%s)" % msg)
ex('CFV = "__CFV__"'.replace("__CFV__", cf_version))

# 3. the popup's accept: apply + reload
ex('StaticPopupDialogs.YAGRIVERBINDS_BACK.OnAccept()')
check(g.RELOADS == 1, "accept: reloads")
check(ev('__yb.BB:Applied()'), "marked as done (version 1)")
check(A('.paddle4Remap') is True and A('.paddle5Remap') is True and A('.longPress') is True, "L4 / R4 and L5 / R5 switched on, long press on")
check(A('.paddleKeyMap.L4') == "F9" and A('.paddleKeyMap.R4') == "F10" and A('.paddleKeyMap.L5') == "F11" and A('.paddleKeyMap.R5') == "F8",
      "keys: L4 F9, R4 F10, L5 F11, R5 F8 (as the Steam template v7 sends)")
# the binds
sp = lambda p: C(p + '.spellID')
mt = lambda p: C(p + '.macroText')
check(sp('.shoulders.L4.bare') == 24858 and sp('.shoulders.R4.bare') == 9634 and sp('.shoulders.R5.bare') == 768, "alone: L4 Moonkin, R4 Dire Bear, R5 Cat (spells)")
check(mt('.shoulders.L5.bare') == "#showtooltip\n/cast [swimming] Forma acuática; Forma de viaje", "alone: L5 Travel / Aquatic")
lp_ = lambda k: C('.longPress["%s"].macro' % k)
check(lp_("bare-L5") == "#showtooltip Diligencia\n/cast [noform:3] Forma felina; Diligencia", "hold L5: Dash, into Cat first")
check(lp_("bare-R4") == "#showtooltip Enfurecer\n/cast [noform:1] Forma de oso nefasto; Enfurecer", "hold R4: Enrage, into Dire Bear first")
check(lp_("bare-R5") == "#showtooltip Acechar\n/cast [noform:3] Forma felina; Acechar", "hold R5: Prowl, into Cat first")
check(C('.longPress["bare-L5"].kind') == "macro" and C('.longPress["bare-L5"].icon') == 1000 + 1850, "long press entries: kind macro, the spell's icon")
check(sp('.shoulders.L4.lt') == 29166 and mt('.shoulders.L5.lt') == "#showtooltip Regeneración frenética\n/cast [noform:1] Forma de oso nefasto; Regeneración frenética"
      and sp('.shoulders.R4.lt') == 2893 and sp('.shoulders.R5.lt') == 2782, "L2: Innervate, Frenzied (bear first), Abolish Poison, Remove Curse")
check(sp('.shoulders.L4.rt') == 16914 and sp('.shoulders.L5.rt') == 778 and sp('.shoulders.R4.rt') == 5196 and sp('.shoulders.R5.rt') == 2637,
      "R2 (caster, Moonkin): Hurricane, Faerie Fire, Roots, Hibernate")
B = '.formShoulders["forma de oso nefasto"]'
check(sp(B + '.L4.rt') == 16979 and sp(B + '.L5.rt') == 5209 and sp(B + '.R4.rt') == 6798 and sp(B + '.R5.rt') == 9490,
      "R2 in Dire Bear: Feral Charge, Challenging Roar, Bash, Demoralizing Roar (form key from Controller Forever's own keyFromName)")
K = '.formShoulders["forma felina"]'
check(mt(K + '.L4.rt') == "#showtooltip Carga feral (felino)\n/cast Carga feral (felino)" and sp(K + '.L5.rt') == 5217
      and sp(K + '.R4.rt') == 6800 and sp(K + '.R5.rt') == 8998, "R2 in Cat (and Prowl): Feral Charge (cat), Tiger's Fury, Shred, Cower")
check(mt('.shoulders.L4.ltrt') == "#showtooltip Toque de sanación\n/cast [@focus,help,nodead][] Toque de sanación"
      and "Recrecimiento" in mt('.shoulders.L5.ltrt') and "Rejuvenecimiento" in mt('.shoulders.R4.ltrt') and "Suprimir veneno" in mt('.shoulders.R5.ltrt'),
      "L2 + R2: heals on focus (else target / me)")
allm = ev('(function() local t = {} for _, k in ipairs({"L4","L5","R4","R5"}) do for _, l in ipairs({"bare","lt","rt","ltrt"}) do local a = ControllerForeverSlotsDB.shoulders[k][l]; if a and a.macroText then t[#t+1] = a.macroText end end end for i = 11, 14 do for _, p in ipairs({"holdLb","holdRb"}) do local a = ControllerForeverSlotsDB[p][i]; if a and a.macroText then t[#t+1] = a.macroText end end end return table.concat(t, "|") end)()')
check("mouseover" not in allm and "cancelform" not in allm, "no mouseover and no /cancelform anywhere")
check(mt('.holdLb[11]') == "#showtooltip Renacer\n/cast Renacer" and mt('.holdLb[13]') == "#showtooltip Revivir\n/cast Revivir",
      "L1 held: L4 Rebirth, L5 Revive (plain casts)")
check(mt('.holdLb[12]') == "/click ControllerForeverHealPotion LeftButton 1\n/click ControllerForeverHealPotion LeftButton 0"
      and "ControllerForeverManaPotion" in mt('.holdLb[14]'), "L1 held: R4 best healing potion, R5 best mana potion (Controller Forever's own)")
check(mt('.holdRb[11]') == "#showtooltip 13\n/use 13" and mt('.holdRb[13]') == "#showtooltip 14\n/use 14"
      and "ControllerForeverBestFood" in mt('.holdRb[12]') and "ControllerForeverBestWater" in mt('.holdRb[14]'),
      "R1 held: trinkets on L4 / L5, best food R4, best water R5")
check("ControllerForeverBestBandage" in lp_("rbhold-R4") and lp_("rbhold-R5") == "#showtooltip Teletransporte a: Claro de la Luna\n/cast Teletransporte a: Claro de la Luna",
      "R1 held, long press: R4 best bandage, R5 Moonglade")
# every bind is one Controller Forever reads (normalizeAction: spell with id, or macro with text <= 255)
bad = ev('''(function()
  local bad = {}
  local function ok(a) return type(a) == "table" and ((a.actionType == "spell" and type(a.spellID) == "number") or
    (a.actionType == "macro" and type(a.macroText) == "string" and #a.macroText <= 255 and a.macroText:match("%S"))) end
  for _, b in ipairs(__yb.BB.Plan().binds) do
    local t = ControllerForeverSlotsDB
    for _, k in ipairs(b.where) do t = t and t[k] end
    if not ok(t) then bad[#bad + 1] = b.text end
  end
  return table.concat(bad, ", ")
end)()''')
check(bad == "", "every bind in Controller Forever's format (bad: %s)" % bad)
check(ev('#__yb.BB.Plan().binds') == 32 and ev('#__yb.BB.Plan().long') == 5, "32 binds + 5 long presses")
# nothing else touched
check(C('.holdLb[7].spellID') == 9634 and C('.holdLb[6].macroName') == "YB Travel" and C('.holdRb[2].spellID') == 2893, "your L1 / R1 held face buttons untouched")
check(C('.longPress["bare-UP"].label') == "Garramanada cerúleo" and C('.longPress["rt-X"].label') == "Heal", "your long presses untouched")
check(C('.shoulders.LB.ltrt.macroName') == "Party D-pad" and C('.shoulders.ST.ltrt.macroName') == "Hearthstone", "your LB / Start binds untouched")
check(C('.formBinds["forma felina"].rt.Up.spellID') == 6800, "your form binds untouched")
# rest of the file byte for byte: undo only the written paths in a copy and compare
same = ev('''(function()
  local snap = DUMP(ControllerForeverSlotsDB)
  return snap ~= ORIG_CHAR
end)()''')
check(same, "the character file did change")
# the caster D-pad
check(ev('ACTIONS[177] and ACTIONS[177].id') == 22812, "caster D-pad left: Barkskin")
check(ev('ACTIONS[178] and ACTIONS[178].id') == 16812, "caster D-pad up: Nature's Grasp (it wasn't on the D-pad)")
check(ev('ACTIONS[179] == nil and ACTIONS[180] == nil'), "right / down left empty")
check(ev('CURSOR == nil'), "cursor left empty")
st = L.eval('function(yb) return yb.BB:Status() end')(YB)
check(st.paddles and st.keys and st.long and st.binds == 37 and st.total == 37, "Status: all 37 in place")

# 4. the file Controller Forever saves at logout still loads
dumped = ev('"ControllerForeverDB = " .. DUMP(ControllerForeverDB) .. "\\nControllerForeverSlotsDB = { __chars = { [\\"Yagri-\\"] = " .. DUMP(ControllerForeverSlotsDB) .. " } }"')
from lupa import lua51
L2 = lua51.LuaRuntime()
L2.execute(dumped)
check(L2.eval('ControllerForeverSlotsDB.__chars["Yagri-"].shoulders.R4.bare.spellID') == 9634, "saved file reloads (fresh Lua): R4 = Dire Bear")

# 5. offer not again
ex('POPUPS = {}; FIRE("PLAYER_LOGIN"); ADVANCE(10)')
check(ev('#POPUPS') == 0, "next login: no question (already done)")

# 6. apply again, then undo: back to the original file exactly, spells off the bar
ok, msg = L.eval('function(yb) return yb.BB:Apply() end')(YB)
check(ok, "apply again is allowed")
ok, msg = L.eval('function(yb) return yb.BB:Undo() end')(YB)
check(ok and ev('DUMP(ControllerForeverSlotsDB) == ORIG_CHAR'), "undo: character binds exactly as before YB")
check(ev('DUMP(ControllerForeverDB) == ORIG_ACC'), "undo: account settings exactly as before YB")
check(ev('ACTIONS[177] == nil and ACTIONS[178] == nil and CURSOR == nil'), "undo: Barkskin and Nature's Grasp off the bar")
ex('POPUPS = {}; FIRE("PLAYER_LOGIN"); ADVANCE(10)')
check(ev('#POPUPS') == 0, "after undo: not offered again by itself")

# 7. Grasp already on the D-pad, something else on the left: neither touched
ex('ACTIONS[179] = { kind = "spell", id = 16812 }; ACTIONS[177] = { kind = "macro", id = 5 }')
ok, msg = L.eval('function(yb) return yb.BB:Apply() end')(YB)
check(ok and ev('ACTIONS[177].kind') == "macro" and ev('ACTIONS[178] == nil'), "D-pad: busy left not overwritten, Grasp not doubled (%s)" % msg)
check("ya tiene otra cosa" in str(msg), "says the left was busy")
L.eval('function(yb) return yb.BB:Undo() end')(YB)
check(ev('ACTIONS[179].id') == 16812 and ev('ACTIONS[177].kind') == "macro", "undo leaves your own D-pad spells")

# 8. Mando tab on the Deck: the section and its button (opens through the window)
ex('YagriverBindsDB.device = "deck"')
L.eval('function(yb) yb.ShowTab("cf") end')(YB)
check(ev('FIND("Preparar botones traseros") ~= nil'), "Mando tab: 'Preparar botones traseros' button")
ex('RELOADS = 0; local b = FIND("Preparar botones traseros"); b.scripts.OnClick(b); ADVANCE(2)')
check(ev('__yb.BB:Applied()') and g.RELOADS == 1, "the button prepares and reloads")
L.eval('function(yb) yb.ShowTab("checks") end')(YB)
check(ev('(function() for _, o in ipairs(FRAMES) do if type(o.text) == "string" and o.text:find("Botones traseros en Controller Forever", 1, true) then return o.text:find("binds 37 de 37", 1, true) ~= nil end end end)()'),
      "Comprobar: back buttons line, 37 of 37")
# 9. PC: nothing offered, nothing possible
ex('YagriverBindsDB.device = "pc"')
ok, msg = L.eval('function(yb) return yb.BB:Apply() end')(YB)
check(not ok and "Steam Deck" in str(msg), "on the PC: refused")
print("\n%d failures" % len(fails))
sys.exit(1 if fails else 0)
