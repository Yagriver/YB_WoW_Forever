-- Yagriver Binds 8 - Steam Deck: los cuatro botones traseros en Controller Forever.
--
-- La plantilla de Steam v7 manda una tecla por botón trasero (YB.BACK_KEYS: L4 F9, R4 F10, L5 F11, R5 F8)
-- y Controller Forever hace el resto: lee él mismo L2 / R2 / L1 / R1 y la pulsación larga.
--
-- Una sola vez (con copia para deshacer), y solo en la Deck, YB escribe en la configuración de
-- Controller Forever de este personaje:
--   * los traseros encendidos (L4 / R4 y L5 / R5) en esas cuatro teclas, y la pulsación larga encendida;
--   * lo que hace cada trasero: solo, con L2, R2, L2 + R2, y con L1 o R1 mantenidos (BB.Plan);
--   * en el lanzador, cruceta sin modificador: Pielcorteza a la izquierda y Gracia de la naturaleza
--     (si no la tienes ya en la cruceta), solo en huecos vacíos.
-- Nada más: el resto de tu Controller Forever se queda como está. Después hay que recargar.
-- Formato de los datos: el de Controller Forever 3.9.70 (Shoulders.lua, LongPress.lua), el mismo que
-- ya tienen tus binds.
local ADDON, YB = ...
local BB = {}
YB.BB = BB
BB.VERSION = 1            -- sube si cambia el reparto: entonces se ofrece otra vez
BB.HOLD_INDEX = { L4 = 11, R4 = 12, L5 = 13, R5 = 14 }   -- Shoulders.HOLD_EXTRA_INDEX (3.9.70)
local NIL = "__nil__"     -- en la copia: "ahí no había nada"

local function CF() return rawget(_G, "ControllerForever") end
local function charDB() return rawget(_G, "ControllerForeverSlotsDB") end
local function accountDB() return rawget(_G, "ControllerForeverDB") end

---------------------------------------------------------------- piezas de los binds
local function N(key, fallback) local _, n = YB:Spell(key); return n or fallback end
local function macro(name, text) return { actionType = "macro", macroName = name, macroText = text } end
local function castNamed(n) return macro(n, "#showtooltip " .. n .. "\n/cast " .. n) end
-- El hechizo si lo conoces (Controller Forever le sube el rango); si aún no, una macro con su nombre,
-- que funciona en cuanto lo aprendas.
local function spell(key, fallback)
  local id, n, known = YB:Spell(key)
  if known and id then return { actionType = "spell", spellID = id } end
  return castNamed(n or fallback)
end
local function onFocus(key, fallback)
  local n = N(key, fallback)
  return macro(n .. " (foco)", "#showtooltip " .. n .. "\n/cast [@focus,help,nodead][] " .. n)
end
-- Las acciones de juego de Controller Forever (lo mejor que llevas en la bolsa): sus botones seguros
local function cfButton(name, button)
  return macro(name, ("/click %s LeftButton 1\n/click %s LeftButton 0"):format(button, button))
end
local function formMacro(form, extra)
  local text = YB.FormExtra and YB.FormExtra(form, extra) or ("#showtooltip " .. N(extra) .. "\n/cast " .. N(extra))
  return macro(N(extra), text)
end
local function travel() return macro("YB Travel", "#showtooltip\n/cast [swimming] " .. N("aquatic") .. "; " .. N("travel")) end
local function frenzied()
  return macro("YB Frenzied", "#showtooltip " .. N("frenzied") .. "\n/cast [noform:1] " .. N("bear") .. "; " .. N("frenzied"))
end
-- La clave con la que Controller Forever guarda una forma ("forma de oso nefasto", "forma felina")
function BB.FormKey(spellKey)
  local _, n = YB:Spell(spellKey)
  if not n then return nil end
  local forms = CF() and CF().Forms
  if forms and forms.keyFromName then
    local ok, k = pcall(forms.keyFromName, n)
    if ok and k then return k end
  end
  return n:lower()
end
local function icon(action)
  if type(action) ~= "table" then return nil end
  local id = action.spellID
  if not id and action.macroText then
    local n = action.macroText:match("^#showtooltip ([^\n]+)")
    if n and C_Spell and C_Spell.GetSpellInfo then
      local ok, info = pcall(C_Spell.GetSpellInfo, n); id = ok and type(info) == "table" and info.spellID or nil
    end
  end
  if id then
    if C_Spell and C_Spell.GetSpellTexture then local ok, t = pcall(C_Spell.GetSpellTexture, id); if ok and t then return t end end
    if GetSpellTexture then local ok, t = pcall(GetSpellTexture, id); if ok and t then return t end end
  end
  return "Interface\\Icons\\INV_Misc_QuestionMark"
end

---------------------------------------------------------------- el reparto
-- Cada entrada: where = { tabla, claves... } dentro de los binds del personaje, y text para enseñarlo.
function BB.Plan()
  local bear, cat = BB.FormKey("bear"), BB.FormKey("cat")
  local P = { binds = {}, long = {} }
  local function put(where, action, text) table.insert(P.binds, { where = where, action = action, text = text }) end
  local function all(key, layer, action, text) put({ "shoulders", key, layer }, action, text) end
  local function form(f, key, layer, action, text) if f then put({ "formShoulders", f, key, layer }, action, text) end end
  local function hold(page, key, action, text) put({ page, BB.HOLD_INDEX[key] }, action, text) end
  local function long(id, action, text)
    table.insert(P.long, { id = id, text = text,
      entry = { label = action.macroName or text, icon = icon(action), macro = action.macroText, kind = "macro" } })
  end
  -- solo: las formas (todas las formas)
  all("L4", "bare", spell("moonkin", "Forma de lechúcico lunar"), "L4: Lechúcico lunar")
  all("L5", "bare", travel(), "L5: Viaje / Acuática")
  all("R4", "bare", spell("bear", "Forma de oso nefasto"), "R4: Oso nefasto")
  all("R5", "bare", spell("cat", "Forma felina"), "R5: Gato")
  -- mantener (pulsación larga): te pasa a la forma si no estás en ella
  long("bare-L5", formMacro("cat", "dash"), "L5 mantener: Diligencia")
  long("bare-R4", formMacro("bear", "enrage"), "R4 mantener: Enfurecer")
  long("bare-R5", formMacro("cat", "prowl"), "R5 mantener: Acechar")
  -- L2: defensa (todas las formas)
  all("L4", "lt", spell("innervate", "Enervar"), "L2 + L4: Enervar")
  all("L5", "lt", frenzied(), "L2 + L5: Regeneración frenética")
  all("R4", "lt", spell("poison", "Suprimir veneno"), "L2 + R4: Suprimir veneno")
  all("R5", "lt", spell("removeCurse", "Deshacer maldición"), "L2 + R5: Deshacer maldición")
  -- R2: ataque, distinto en cada forma (Lechúcico, Viaje... usan el del lanzador; Acechar el del gato)
  all("L4", "rt", spell("hurricane", "Huracán"), "R2 + L4: Huracán")
  all("L5", "rt", spell("faerieFire", "Fuego feérico"), "R2 + L5: Fuego feérico")
  all("R4", "rt", spell("roots", "Raíces enredadoras"), "R2 + R4: Raíces enredadoras")
  all("R5", "rt", spell("hibernate", "Hibernar"), "R2 + R5: Hibernar")
  form(bear, "L4", "rt", spell("feralCharge", "Carga feral"), "Oso, R2 + L4: Carga feral")
  form(bear, "L5", "rt", spell("challengingRoar", "Rugido desafiante"), "Oso, R2 + L5: Rugido desafiante")
  form(bear, "R4", "rt", spell("bash", "Azote"), "Oso, R2 + R4: Azote")
  form(bear, "R5", "rt", spell("demoRoar", "Rugido desmoralizador"), "Oso, R2 + R5: Rugido desmoralizador")
  form(cat, "L4", "rt", castNamed("Carga feral (felino)"), "Gato, R2 + L4: Carga feral (felino)")
  form(cat, "L5", "rt", spell("tigersFury", "Furia del tigre"), "Gato, R2 + L5: Furia del tigre")
  form(cat, "R4", "rt", spell("shred", "Triturar"), "Gato, R2 + R4: Triturar")
  form(cat, "R5", "rt", spell("cower", "Agazapar"), "Gato, R2 + R5: Agazapar")
  -- L2 + R2: curas al foco (o a tu objetivo, o a ti, si no hay foco). Sin /cancelform ni mouseover.
  all("L4", "ltrt", onFocus("healingTouch", "Toque de sanación"), "L2 + R2 + L4: Toque de sanación al foco")
  all("L5", "ltrt", onFocus("regrowth", "Recrecimiento"), "L2 + R2 + L5: Recrecimiento al foco")
  all("R4", "ltrt", onFocus("rejuv", "Rejuvenecimiento"), "L2 + R2 + R4: Rejuvenecimiento al foco")
  all("R5", "ltrt", onFocus("poison", "Suprimir veneno"), "L2 + R2 + R5: Suprimir veneno al foco")
  -- L1 mantenido: Renacer y Revivir (macros: sin mouseover ni la rueda de grupo), pociones
  hold("holdLb", "L4", castNamed(N("rebirth", "Renacer")), "L1 + L4: Renacer")
  hold("holdLb", "L5", castNamed("Revivir"), "L1 + L5: Revivir")
  hold("holdLb", "R4", cfButton("Healthstone or Potion", "ControllerForeverHealPotion"), "L1 + R4: mejor poción de vida")
  hold("holdLb", "R5", cfButton("Mana Gem or Potion", "ControllerForeverManaPotion"), "L1 + R5: mejor poción de maná")
  -- R1 mantenido: abalorios, comida y bebida; mantener: venda y Claro de la Luna
  hold("holdRb", "L4", macro("Abalorio 1", "#showtooltip 13\n/use 13"), "R1 + L4: abalorio 1")
  hold("holdRb", "L5", macro("Abalorio 2", "#showtooltip 14\n/use 14"), "R1 + L5: abalorio 2")
  hold("holdRb", "R4", cfButton("Best Food", "ControllerForeverBestFood"), "R1 + R4: mejor comida")
  hold("holdRb", "R5", cfButton("Best Water", "ControllerForeverBestWater"), "R1 + R5: mejor bebida")
  long("rbhold-R4", cfButton("Best Bandage", "ControllerForeverBestBandage"), "R1 + R4 mantener: mejor venda")
  long("rbhold-R5", castNamed(N("moonglade", "Teletransporte a: Claro de la Luna")), "R1 + R5 mantener: Claro de la Luna")
  return P
end

---------------------------------------------------------------- leer y escribir dentro de una tabla
local function copy(v)
  if type(v) ~= "table" then return v end
  local t = {}
  for k, x in pairs(v) do t[k] = copy(x) end
  return t
end
local function get(root, path)
  local t = root
  for i = 1, #path do
    if type(t) ~= "table" then return nil end
    t = t[path[i]]
  end
  return t
end
local function set(root, path, value)
  local t = root
  for i = 1, #path - 1 do
    if type(t[path[i]]) ~= "table" then t[path[i]] = {} end
    t = t[path[i]]
  end
  t[path[#path]] = value
end

---------------------------------------------------------------- la cruceta del lanzador (barras del juego)
-- El hueco de la barra del juego para un botón de la cruceta, sin modificador, en el lanzador
local function dpadSlot(label)
  local sh = CF() and CF().Shoulders
  if not (sh and sh.nativeComboAction) then return nil end
  local ok, slot = pcall(sh.nativeComboAction, "bare", label, true)
  return ok and tonumber(slot) or nil
end
local function slotSpell(slot)
  if not (slot and GetActionInfo) then return nil end
  local kind, id = GetActionInfo(slot)
  if kind == "spell" then return id end
  return kind and true or nil
end
local function isOneOf(id, key)
  if type(id) ~= "number" then return false end
  local name = YB.SpellName(id)
  for _, x in ipairs(YB.SPELL[key] or {}) do
    if x == id or (name and YB.SpellName(x) == name) then return true end
  end
  return false
end
local function placeSpell(slot, id)
  if not (slot and id and PlaceAction) or GetActionInfo(slot) then return false end
  local pick = (C_Spell and C_Spell.PickupSpell) or PickupSpell
  if not pick then return false end
  if ClearCursor then ClearCursor() end
  pcall(pick, id)
  if GetCursorInfo and not GetCursorInfo() then return false end
  PlaceAction(slot)
  if ClearCursor then ClearCursor() end
  return GetActionInfo(slot) == "spell"
end
-- Pielcorteza a la izquierda; Gracia de la naturaleza arriba (si no, derecha o abajo), si no está ya
function BB.DpadPlan()
  local out = {}
  local slots = {}
  for _, l in ipairs({ "Left", "Up", "Right", "Down" }) do slots[l] = dpadSlot(l) end
  local function has(key)
    for _, l in ipairs({ "Left", "Up", "Right", "Down" }) do if isOneOf(slotSpell(slots[l]), key) then return l end end
  end
  if slots.Left and not has("barkskin") then
    if not slotSpell(slots.Left) then table.insert(out, { label = "Left", slot = slots.Left, key = "barkskin", text = "cruceta izq.: Pielcorteza" })
    else out.busy = "Pielcorteza: la izquierda de la cruceta ya tiene otra cosa, no la toco." end
  end
  if not has("grasp") then
    for _, l in ipairs({ "Up", "Right", "Down" }) do
      if slots[l] and not slotSpell(slots[l]) then
        table.insert(out, { label = l, slot = slots[l], key = "grasp", text = "cruceta " .. ({ Up = "arriba", Right = "der.", Down = "abajo" })[l] .. ": Gracia de la naturaleza" })
        break
      end
    end
  end
  out.found = slots.Left ~= nil
  return out
end

---------------------------------------------------------------- estado
function BB:Saved() return YB:DB().bb end
function BB:Applied() local s = self:Saved(); return s and s.version == BB.VERSION end
-- Por qué no se puede ahora (nil = se puede)
function BB:Problem()
  if YB:Device() ~= "deck" then return "Esto es solo para la Steam Deck." end
  if not YB.IsLoaded("ControllerForever") then return "Controller Forever no está activado (pestaña Mando)." end
  local v = YB.CF and YB.CF:Version() or ""
  if not tostring(v):match("^3%.9%.") then return "No conozco esta versión de Controller Forever (" .. tostring(v) .. "): no toco nada." end
  local db = charDB()
  if type(db) ~= "table" or db.__chars ~= nil or type(accountDB()) ~= "table" then
    return "Controller Forever aún no ha cargado tus botones: prueba en unos segundos."
  end
  if YB.InCombat() then return "Sal del combate primero." end
  return nil
end
-- Lo que hay ahora en Controller Forever (para Comprobar)
function BB:Status()
  local acc, db = accountDB(), charDB()
  local s = { paddles = false, keys = false, long = false, binds = 0, total = 0 }
  if type(acc) ~= "table" or type(db) ~= "table" or db.__chars then return s end
  s.paddles = acc.paddle4Remap == true and acc.paddle5Remap == true
  local map, ok = type(acc.paddleKeyMap) == "table" and acc.paddleKeyMap or {}, true
  for k, key in pairs(YB.BACK_KEYS) do if map[k] ~= key then ok = false end end
  s.keys = ok
  s.long = acc.longPress == true
  local P = BB.Plan()
  for _, b in ipairs(P.binds) do
    s.total = s.total + 1
    local v = get(db, b.where)
    if type(v) == "table" and (v.spellID or v.macroText) then s.binds = s.binds + 1 end
  end
  for _, l in ipairs(P.long) do
    s.total = s.total + 1
    local v = type(db.longPress) == "table" and db.longPress[l.id]
    if type(v) == "table" and v.macro then s.binds = s.binds + 1 end
  end
  return s
end

---------------------------------------------------------------- preparar y deshacer
function BB:Apply()
  local why = self:Problem()
  if why then return false, why end
  local acc, db = accountDB(), charDB()
  local P = BB.Plan()
  local backup = { char = {}, account = {}, slots = {} }
  local function keep(list, root, path)
    local v = get(root, path)
    table.insert(list, { path = path, value = (v == nil) and NIL or copy(v) })
  end
  -- si ya lo hiciste antes, la copia buena es la primera (lo que tenías antes de YB)
  local old = self:Saved()
  -- cuenta: traseros encendidos en sus teclas, pulsación larga encendida
  for _, k in ipairs({ "paddle4Remap", "paddle5Remap", "paddleKeyMap", "longPress" }) do keep(backup.account, acc, { k }) end
  acc.paddle4Remap, acc.paddle5Remap, acc.longPress = true, true, true
  if type(acc.paddleKeyMap) ~= "table" then acc.paddleKeyMap = {} end
  for k, key in pairs(YB.BACK_KEYS) do acc.paddleKeyMap[k] = key end
  -- personaje: cada bind
  local n = 0
  for _, b in ipairs(P.binds) do
    keep(backup.char, db, b.where)
    set(db, b.where, copy(b.action))
    n = n + 1
  end
  if type(db.longPress) ~= "table" then db.longPress = {} end
  for _, l in ipairs(P.long) do
    keep(backup.char, db, { "longPress", l.id })
    db.longPress[l.id] = copy(l.entry)
    n = n + 1
  end
  -- cruceta del lanzador
  local dp = BB.DpadPlan()
  local placed = {}
  for _, d in ipairs(dp) do
    local id = select(1, YB:Spell(d.key))
    if placeSpell(d.slot, id) then
      table.insert(backup.slots, { slot = d.slot, id = id })
      table.insert(placed, d.text)
    end
  end
  if old and old.backup then backup = old.backup end     -- (la primera copia es la que vale)
  YB:DB().bb = { version = BB.VERSION, at = time and time() or 0, backup = backup, placed = placed }
  local msg = ("Botones traseros listos en Controller Forever (%d cosas)."):format(n)
  if #placed > 0 then msg = msg .. " " .. table.concat(placed, ", ") .. "." end
  if dp.busy then msg = msg .. " " .. dp.busy end
  if not dp.found then msg = msg .. " (No encontré la cruceta del lanzador: Pielcorteza no la he puesto.)" end
  return true, msg .. " Recarga para que funcionen."
end

function BB:Undo()
  local s = self:Saved()
  if not (s and s.backup) then return false, "No hay nada que deshacer." end
  local why = self:Problem()
  if why then return false, why end
  local acc, db = accountDB(), charDB()
  for _, e in ipairs(s.backup.account or {}) do set(acc, e.path, (e.value ~= NIL) and copy(e.value) or nil) end
  for _, e in ipairs(s.backup.char or {}) do set(db, e.path, (e.value ~= NIL) and copy(e.value) or nil) end
  for _, e in ipairs(s.backup.slots or {}) do
    if slotSpell(e.slot) == e.id and PickupAction then
      PickupAction(e.slot)
      if ClearCursor then ClearCursor() end
    end
  end
  YB:DB().bb = nil
  YB:DB().bbDeclined = BB.VERSION     -- (no volver a ofrecerlo solo)
  return true, "Botones traseros devueltos a como estaban. Recarga para que se note."
end

---------------------------------------------------------------- ofrecerlo al entrar (una vez)
if StaticPopupDialogs then
  StaticPopupDialogs["YAGRIVERBINDS_BACK"] = {
    text = "|cffffd100Yagriver Binds 8|r\n\n¿Preparo los botones traseros de la Deck en Controller Forever?\n\n" ..
      "Solo los traseros (y Pielcorteza en la cruceta). Guardo copia: se deshace en /yag > Mando.",
    button1 = "Preparar y recargar", button2 = "Ahora no",
    OnAccept = function()
      local ok, msg = BB:Apply()
      YB.Tell(msg or "")
      if ok then ReloadUI() end
    end,
    OnCancel = function() YB:DB().bbDeclined = BB.VERSION; YB.Tell("Vale. Cuando quieras: /yag > Mando > Preparar botones traseros.") end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
  }
end
function BB:Offer()
  if self:Applied() or YB:DB().bbDeclined == BB.VERSION then return false end
  if YB.InCombat() then YB.pendingBack = true return false end
  if self:Problem() then return false end
  if StaticPopup_Show then StaticPopup_Show("YAGRIVERBINDS_BACK") end
  return true
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    if C_Timer and C_Timer.After then C_Timer.After(8, function() BB:Offer() end) else BB:Offer() end
  elseif YB.pendingBack then
    YB.pendingBack = nil
    BB:Offer()
  end
end)
