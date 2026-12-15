-- Yagriver Binds 8 - Steam Deck: las teclas que manda la plantilla de Steam (v7; también las de la v6.2).
-- Son "override bindings": existen solo mientras YB funciona en la Deck. WoW no las guarda y el
-- servidor de Blizzard no las copia al PC.
-- La 5.x las guardaba con SetBinding. En la Deck, y solo en la Deck, YB quita esas teclas guardadas
-- (solo si siguen siendo exactamente lo que puso la 5.x) y deja lo que había antes de la 5.x.
-- Así desaparecen también del PC.
local ADDON, YB = ...

-- { tecla, tipo, valor, texto, cuándo }
--   macro: nombre de macro YB | spell: clave de YB.SPELL | hold: clave de YB.SPELL (botón oculto) |
--   click: botón de otro addon (las frases de Easy Controller, como su propio atajo) |
--   cmd: comando de WoW
--   cuándo: nil siempre | "noCF" solo sin Controller Forever (de reserva, con Easy Controller)
-- 8.0, plantilla v7: los cuatro botones traseros los lleva Controller Forever, con sus capas (solo, L2,
-- R2, L2 + R2, L1 y R1 mantenidos) y su pulsación larga. Steam manda una tecla por botón:
--   L4 (arriba izq.) F9 · R4 (arriba der.) F10 · L5 (abajo izq.) F11 · R5 (abajo der.) F8
-- Controller Forever se queda esas cuatro teclas con TODOS los modificadores (Ctrl-F11, Alt-F9...):
-- YB no usa ninguna. Por eso Regeneración frenética de la rueda pasa de Ctrl+F11 a Ctrl+Mayús+F1.
YB.BACK_KEYS = { L4 = "F9", R4 = "F10", L5 = "F11", R5 = "F8" }
YB.DECK_BINDS = {
  -- R2 + pad derecho: rueda de emergencias (plantilla v7). También con Alt delante, por si el juego
  -- añade el Alt de R2 a las teclas de Steam.
  { "CTRL-F1", "spell", "innervate", "R2 + pad der.: Enervar" },
  { "CTRL-F2", "spell", "barkskin", "R2 + pad der.: Pielcorteza" },
  { "CTRL-F3", "spell", "grasp", "R2 + pad der.: Gracia de la naturaleza" },
  { "CTRL-F4", "spell", "tranquility", "R2 + pad der.: Tranquilidad" },
  { "CTRL-F5", "spell", "rebirth", "R2 + pad der.: Renacer" },
  { "CTRL-F6", "spell", "removeCurse", "R2 + pad der.: Deshacer maldición" },
  { "CTRL-F7", "spell", "poison", "R2 + pad der.: Suprimir veneno" },
  { "CTRL-SHIFT-F1", "macro", "YB Frenzied", "R2 + pad der.: Regeneración frenética" },
  { "CTRL-F12", "macro", "YB Heal Me", "R2 + pad der.: Toque de sanación en ti" },
  -- L2 + pad izquierdo: elegir del grupo
  { "CTRL-SHIFT-1", "cmd", "TARGETSELF", "L2 + pad izq.: yo" },
  { "CTRL-SHIFT-2", "cmd", "TARGETPARTYMEMBER1", "L2 + pad izq.: grupo 1" },
  { "CTRL-SHIFT-3", "cmd", "TARGETPARTYMEMBER2", "L2 + pad izq.: grupo 2" },
  { "CTRL-SHIFT-4", "cmd", "TARGETPARTYMEMBER3", "L2 + pad izq.: grupo 3" },
  { "CTRL-SHIFT-5", "cmd", "TARGETPARTYMEMBER4", "L2 + pad izq.: grupo 4" },
  -- Sin Controller Forever (de vuelta en Easy Controller): los traseros de la v7 siguen cambiando de forma
  { "F9", "macro", "YB Lechu Oso", "L4: Lechúcico (sin Controller Forever)", "noCF" },
  { "F10", "macro", "YB Bear", "R4: Oso (sin Controller Forever)", "noCF" },
  { "F11", "macro", "YB Travel", "L5: Viaje / Acuática (sin Controller Forever)", "noCF" },
  { "F8", "macro", "YB Cat", "R5: Gato (sin Controller Forever)", "noCF" },
  -- Plantilla v6.2 (la anterior), por si vuelves a ella: lo que mandaba, como en la 7.2.2. Menos lo que
  -- usaba F8, F10 u F11 (Ctrl+F8 Marca, Ctrl+F10 Piedra, Ctrl+Mayús+F11 frases): ahora son de Controller Forever.
  { "F1", "macro", "YB Travel", "v6.2 L5: Viaje / Acuática" },
  { "F2", "macro", "YB Lechu Oso", "v6.2 L4: Lechúcico lunar" },
  { "ALT-F2", "macro", "YB Bear", "v6.2 R2 + L4: Oso" },
  { "F3", "macro", "YB Cat", "v6.2 R5: Gato" },
  { "SHIFT-F1", "hold", "dash", "v6.2 L5 mantener: Carrera" },
  { "SHIFT-F2", "hold", "enrage", "v6.2 L4 mantener: Enfurecer" },
  { "SHIFT-F3", "hold", "prowl", "v6.2 R5 mantener: Acecho" },
  { "CTRL-SHIFT-F5", "macro", "YB Caster Set", "v6.2 R4 + cruceta izq.: arma de lanzador" },
  { "CTRL-SHIFT-F6", "macro", "YB Feral Set", "v6.2 R4 + cruceta der.: arma feral" },
  { "CTRL-SHIFT-F12", "macro", "YB Ajustes", "v6.2 R4 + pad izq.: menú YB" },
}
-- La rueda de emergencias, también con Alt (ALT-CTRL-F1...): R2 la abre y en la Deck R2 hace de Alt
do
  local extra = {}
  for _, d in ipairs(YB.DECK_BINDS) do
    if d[4]:find("^R2 %+ pad der") then
      extra[#extra + 1] = { "ALT-" .. d[1], d[2], d[3], d[4] .. " (con Alt)", d[5], alt = true }
    end
  end
  for _, d in ipairs(extra) do table.insert(YB.DECK_BINDS, d) end
end
-- Ctrl+F9 (montura) es tuyo: lo pusiste con Quick Keybind en tu barra. YB no lo toca. (En la Deck, con los
-- traseros de la v7, Controller Forever se queda F9 con todos los modificadores; la montura la tienes en
-- Controller Forever: cruceta arriba mantenida.)

-- Macros de las teclas. Las que la 5.x ya creó se dejan como estén (si no faltan).
local function spellName(key) local _, n = YB:Spell(key); return n or "?" end
YB.DECK_MACROS = {
  { "YB Cat",  function() return "#showtooltip\n/cast " .. spellName("cat") end, true, true },
  { "YB Bear", function() return "#showtooltip\n/cast " .. spellName("bear") end, true, true },
  { "YB Hearth", function() return "#showtooltip\n/use item:6948" end, false, true },
  -- L5: Lechúcico lunar; con R2 (que en la Deck hace de Alt): Oso. Sin Lechúcico, Oso siempre.
  { "YB Lechu Oso", function()
      local moon = select(3, YB:Spell("moonkin")) and spellName("moonkin")
      if not moon then return "#showtooltip\n/cast " .. spellName("bear") end
      return "#showtooltip\n/cast [mod:alt] " .. spellName("bear") .. "; " .. moon
    end, false, true },
  { "YB Frenzied", function()
      return "#showtooltip " .. spellName("frenzied") .. "\n/cast [noform:1] " .. spellName("bear") .. "; " .. spellName("frenzied")
    end, false, true },
  { "YB Heal Me", function() return "#showtooltip\n/cast [@player] " .. spellName("healingTouch") end, false, true },
}

---------------------------------------------------------------- botones ocultos (mantener)
-- Igual que en la 5.x: un botón de acción oculto sigue "lanzar al pulsar" como las barras, así el
-- hechizo sale en cuanto Steam llega al tiempo de mantener.
YB.holdButtons = {}
local HOLD_NAMES = { dash = "YBClickDash", enrage = "YBClickEnrage", prowl = "YBClickProwl" }
function YB:HoldButton(key)
  local name = HOLD_NAMES[key]
  local b = self.holdButtons[key]
  if not b then
    b = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:Hide()
    self.holdButtons[key] = b
  end
  if not YB.InCombat() then
    b:SetAttribute("type", "spell")
    b:SetAttribute("spell", spellName(key))
  end
  return b, name
end

---------------------------------------------------------------- poner las teclas (override)
-- Las macros aún no están cargadas justo al entrar: crear entonces duplicaría las tuyas
function YB.MacrosReady()
  if not GetNumMacros then return true end
  local a, c = GetNumMacros()
  return ((a or 0) + (c or 0)) > 0
end
function YB:ApplyDeckKeys(owner)
  if YB.MacrosReady() then
    for _, m in ipairs(YB.DECK_MACROS) do self:EnsureMacro(m[1], m[2](), m[3], m[4]) end
    self:EnsureDeckKeyMacros()
  else
    YB.macrosLater = true
  end
  local n = 0
  local cf = YB.IsLoaded("ControllerForever")
  for _, d in ipairs(YB.DECK_BINDS) do
    local key, kind, value = d[1], d[2], d[3]
    if d[5] == "noCF" and cf then
      -- (Controller Forever lleva esta tecla)
    elseif kind == "macro" then
      pcall(SetOverrideBindingMacro, owner, false, key, value)
    elseif kind == "spell" then
      SetOverrideBindingSpell(owner, false, key, spellName(value))
    elseif kind == "hold" then
      local _, name = self:HoldButton(value)
      SetOverrideBindingClick(owner, false, key, name, "LeftButton")
    elseif kind == "click" then
      SetOverrideBindingClick(owner, false, key, value, "LeftButton")
    elseif kind == "cmd" then
      SetOverrideBinding(owner, false, key, value)
    end
    if not (d[5] == "noCF" and cf) then n = n + 1 end
  end
  YB.deckKeyCount = n
  return n
end

---------------------------------------------------------------- limpiar las teclas guardadas de la 5.x
-- Lo que la 5.x guardaba en cada tecla (para reconocerlo y no tocar nada tuyo)
local OLD = {
  F1 = { "MACRO YB Travel" }, F2 = { "MACRO YB Bear" }, F3 = { "MACRO YB Cat" },
  ["SHIFT-F1"] = { "CLICK YBClickDash:LeftButton" }, ["SHIFT-F2"] = { "CLICK YBClickEnrage:LeftButton" },
  ["SHIFT-F3"] = { "CLICK YBClickProwl:LeftButton" },
  ["CTRL-F4"] = { "MACRO YB Rejuv Self" }, ["CTRL-F10"] = { "MACRO YB Hearth" },
  ["CTRL-SHIFT-F5"] = { "MACRO YB Caster Set" }, ["CTRL-SHIFT-F6"] = { "MACRO YB Feral Set" },
  ["CTRL-SHIFT-F11"] = { "MACRO YB Panel" }, ["CTRL-SHIFT-F12"] = { "MACRO YB Settings" },
  ["CTRL-SHIFT-1"] = { "TARGETSELF" }, ["CTRL-SHIFT-2"] = { "TARGETPARTYMEMBER1" }, ["CTRL-SHIFT-3"] = { "TARGETPARTYMEMBER2" },
  ["CTRL-SHIFT-4"] = { "TARGETPARTYMEMBER3" }, ["CTRL-SHIFT-5"] = { "TARGETPARTYMEMBER4" },
}
local OLD_SPELL = { ["CTRL-F1"] = "innervate", ["CTRL-F2"] = "barkskin", ["CTRL-F3"] = "grasp",
  ["CTRL-F5"] = "rebirth", ["CTRL-F6"] = "removeCurse", ["CTRL-F7"] = "poison", ["CTRL-F8"] = "motw" }

local function isOld(key, action)
  for _, a in ipairs(OLD[key] or {}) do if a == action then return true end end
  local sk = OLD_SPELL[key]
  if sk then
    local spell = action:match("^SPELL (.+)$")
    if spell then
      for _, id in ipairs(YB.SPELL[sk] or {}) do
        local n = YB.SpellName(id)
        if n and (spell == n or spell:sub(1, #n + 1) == n .. "(") then return true end
      end
    end
  end
  return false
end

-- Solo en la Deck. Devuelve cuántas teclas quitó.
function YB:CleanSavedDeckKeys()
  if self:Device() ~= "deck" then return 0 end
  if YB.InCombat() then YB.pendingClean = true return 0 end
  local backup = (YagriverBindsCharDB and YagriverBindsCharDB.backup) or {}
  local n = 0
  local keys, seen = {}, {}
  for _, d in ipairs(YB.DECK_BINDS) do if not seen[d[1]] then seen[d[1]] = true; keys[#keys + 1] = d[1] end end
  for k in pairs(OLD) do if not seen[k] then seen[k] = true; keys[#keys + 1] = k end end
  for k in pairs(OLD_SPELL) do if not seen[k] then seen[k] = true; keys[#keys + 1] = k end end
  table.sort(keys)
  for _, key in ipairs(keys) do
    local saved = GetBindingAction(key, false) or ""
    if saved ~= "" and isOld(key, saved) then
      local prev = backup[key]
      local m = prev and prev:match("^MACRO (.+)$")
      if m and GetMacroIndexByName(m) == 0 then prev = nil end
      if prev and prev ~= "" and not isOld(key, prev) then SetBinding(key, prev) else SetBinding(key) end
      n = n + 1
    end
  end
  if n > 0 then
    SaveBindings(GetCurrentBindingSet())
    local g = self:Global()
    g.cleaned = (g.cleaned or 0) + n
  end
  return n
end
