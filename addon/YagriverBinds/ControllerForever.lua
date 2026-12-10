-- Yagriver Binds 6.7 - "Preparar Controller Forever".
-- La misma base que tenías con Easy Controller, montada con las funciones del propio Controller Forever
-- (las que usa su menú; leídas en su versión 3.9.68):
--   * tus cuatro ruedas en sus Ruedas personalizadas 1-4 (Emergencias, Formas, Utilidad, Habilidades),
--     con su nombre; cada hechizo por su nombre, que lanza el rango más alto que conoces;
--   * ZL + ZR + A / X / Y / B: esas cuatro ruedas (el mismo sitio que con Easy Controller);
--   * ZL + ZR + cruceta: abajo consumibles, izquierda chat rápido, arriba la rueda de ventanas;
--   * (6.7) R mantenido: el ataque de cada forma (normal, gato, Acechar, oso); L mantenido: equilibrio
--     y curas, en todas las formas (YB.CF_HOLD). Son las páginas propias de Controller Forever:
--     las barras del juego (ZL, ZR, solo) no se tocan.
-- Todo lo demás es Controller Forever de serie (encima de la barra de mando de Forever).
-- Antes de tocar nada apunta lo que había: "Deshacer" lo deja como estaba.
local ADDON, YB = ...
local CF = {}
YB.CF = CF

local function CFG() return _G.ControllerForever end
local function W() local c = CFG(); return c and c.Wheel end
local function SH() local c = CFG(); return c and c.Shoulders end
local function RB() local c = CFG(); return c and c.RuleBar end
local function copy(t)
  if type(t) ~= "table" then return t end
  local o = {}
  for k, v in pairs(t) do o[k] = copy(v) end
  return o
end
local function wheelKey(i) return i == 1 and "myWheel" or ("myWheel" .. i) end
local function gameKey(i) return i == 1 and "mywheel" or ("mywheel" .. i) end

-- ZL + ZR + cruceta (las etiquetas de Controller Forever: Up / Down / Left / Right)
YB.CF_DPAD = {
  { label = "Down", game = "consumables", name = "Rueda de consumibles" },
  { label = "Left", game = "quickchat", name = "Chat rápido" },
  { label = "Up", game = "wheel", name = "Rueda de ventanas" },
}
YB.CF_TESTED = { ["3.9"] = true }

function CF:Version()
  local fn = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if not fn then return nil end
  local ok, v = pcall(fn, "ControllerForever", "Version")
  return ok and v or nil
end
function CF:VersionWarning()
  local v = self:Version()
  if YB.CF_TESTED[(v or ""):match("^(%d+%.%d+)") or ""] then return nil end
  return ("Controller Forever %s: YB está hecho para la 3.9. Lo intenta igual; si algo no sale, puede ser la versión."):format(tostring(v))
end

local function gamepadUI()
  if InputUtil and InputUtil.IsGamepadUIEnabled then
    local ok, on = pcall(InputUtil.IsGamepadUIEnabled)
    if ok then return on and true or false end
  end
  return YB:InterfaceStyle() == "1"
end

function CF:Ready()
  if not YB.IsLoaded("ControllerForever") then return false, "Controller Forever no está activado." end
  local w, sh, rb = W(), SH(), RB()
  if not (w and w.syncMyWheel and sh and sh.pickupEntry and sh.nativeComboAction and sh.setFormAction and sh.getFormAction
          and rb and type(rb.gameActions) == "table") then
    return false, "Controller Forever " .. tostring(self:Version()) .. " no tiene las funciones que usa YB (han cambiado). No toco nada."
  end
  if YB.InCombat() then return false, "Sal del combate primero." end
  if not gamepadUI() then return false, "Controller Forever necesita la IU para mandos encendida (modo Moonlight o Deck)." end
  if not sh.nativeComboAction("ltrt", "A", true) then return false, "La barra de mando de Forever aún no está: espera unos segundos." end
  if YB.IsLoaded("EasyController") then return false, "Desactiva Easy Controller primero: los dos se pelean por los botones." end
  return true
end

---------------------------------------------------------------- qué va en cada hueco
local function spellIcon(id)
  if C_Spell and C_Spell.GetSpellTexture then local ok, t = pcall(C_Spell.GetSpellTexture, id); if ok and t then return t end end
  if GetSpellTexture then local ok, t = pcall(GetSpellTexture, id); if ok then return t end end
end
local function itemIcon(id)
  if C_Item and C_Item.GetItemIconByID then local ok, t = pcall(C_Item.GetItemIconByID, id); if ok and t then return t end end
  if GetItemIcon then local ok, t = pcall(GetItemIcon, id); if ok then return t end end
end

-- Un hueco de YB.EC_WHEELS como hueco de rueda de Controller Forever: { label, icon, macro }
function CF:Entry(s)
  local kind, v = s[1], s[2]
  if kind == "first" then
    for i = 2, #s do
      local o = s[i]
      if o[1] ~= "spell" or select(3, YB:Spell(o[2])) or i == #s then return self:Entry(o) end
    end
  end
  if kind == "spell" then
    local id, name = YB:Spell(v)
    if not name then return nil end
    -- (el nombre solo lanza el rango más alto que conoces, como hace Controller Forever)
    return { label = name, icon = spellIcon(id), macro = "#showtooltip " .. name .. "\n/cast " .. name }
  end
  if kind == "macro" then
    if not GetMacroInfo then return nil end
    local name, icon, body = GetMacroInfo(v)
    if not body or body == "" or #body > 255 then return nil end
    return { label = (v:gsub("^YB ", "")), icon = icon, macro = body }
  end
  if kind == "item" then
    return { label = YB.ItemName(v) or ("Objeto " .. v), icon = itemIcon(v),
      macro = "#showtooltip item:" .. v .. "\n/use item:" .. v }
  end
  return nil
end
-- ¿Es lo que hay en ese hueco algo que puso YB (cualquier opción del hueco)? Lo tuyo no se toca.
function CF:IsOurs(s, cur)
  if type(cur) ~= "table" or type(cur.macro) ~= "string" then return false end
  local opts = s[1] == "first" and { select(2, unpack(s)) } or { s }
  for _, o in ipairs(opts) do
    local e = self:Entry(o)
    if e and e.macro == cur.macro then return true end
    if o[1] == "macro" and cur.label == (o[2]:gsub("^YB ", "")) then return true end
  end
  return false
end

function CF:Preview(full)
  local lines, LAB = {}, { A = "A", B = "B", X = "X", Y = "Y" }
  for i, w in ipairs(YB.EC_WHEELS) do
    local names = {}
    for _, s in ipairs(w.slots) do local e = self:Entry(s); table.insert(names, e and e.label or "?") end
    table.insert(lines, ("ZL + ZR + %s  %s (rueda personalizada %d): %s"):format(LAB[w.input] or w.input,
      w.name:gsub("^YB ", ""), i, table.concat(names, ", ")))
  end
  local DIR = { Down = "abajo", Left = "izquierda", Up = "arriba", Right = "derecha" }
  for _, d in ipairs(YB.CF_DPAD) do table.insert(lines, ("ZL + ZR + cruceta %s  %s"):format(DIR[d.label], d.name)) end
  if full then
    local ok, hold = pcall(CF.HoldPreview, CF)
    if ok then for _, l in ipairs(hold) do table.insert(lines, l) end end
  else
    table.insert(lines, "R mantenido: el ataque de cada forma (normal, gato, Acechar, oso). " ..
      "L mantenido: equilibrio y curas, en todas las formas. Lista entera en el chat: /yag cfver")
  end
  return lines
end

---------------------------------------------------------------- huecos de la barra de mando
local function readSlot(slot)
  if not GetActionInfo then return false end
  local kind, id = GetActionInfo(slot)
  if not kind then return false end
  local rec = { kind = kind, id = id }
  if kind == "macro" and GetMacroInfo then rec.name = GetMacroInfo(id) end
  return rec
end
local function putBack(slot, rec)
  ClearCursor()
  if rec then
    if rec.kind == "spell" then
      if C_Spell and C_Spell.PickupSpell then pcall(C_Spell.PickupSpell, rec.id) elseif PickupSpell then pcall(PickupSpell, rec.id) end
    elseif rec.kind == "item" then
      if C_Item and C_Item.PickupItem then pcall(C_Item.PickupItem, rec.id) elseif PickupItem then pcall(PickupItem, rec.id) end
    elseif rec.kind == "macro" then
      local idx = rec.name and GetMacroIndexByName(rec.name) or 0
      if idx and idx > 0 then pcall(PickupMacro, idx) end
    end
    if GetCursorInfo() then pcall(PlaceAction, slot) end
  elseif GetActionInfo(slot) then
    pcall(PickupAction, slot)   -- estaba vacío: se vacía
  end
  ClearCursor()
end
local function findGame(key)
  for _, g in ipairs(RB().gameActions) do if g.key == key then return g end end
end
local function place(slot, game)
  ClearCursor()
  local ok = SH().pickupEntry({ kind = "game", game = game, name = game.name }) and GetCursorInfo() and pcall(PlaceAction, slot)
  ClearCursor()
  return ok and true or false
end


---------------------------------------------------------------- páginas de mantener L / R por forma
local FORM_NAMES = { none = "forma normal", cat = "gato", prowl = "Acechar", bear = "oso" }
local KEY_TEXT = { A = "A", B = "B", X = "X", Y = "Y", Up = "cruceta arriba", Right = "cruceta derecha",
  Down = "cruceta abajo", Left = "cruceta izquierda", L3 = "L3", R3 = "R3" }
local KEY_ORDER = { "A", "X", "Y", "B", "Up", "Right", "Down", "Left", "L3", "R3" }
-- Las claves de forma de Controller Forever (salen del nombre de la forma en tu idioma)
function CF:FormKeys()
  local out = { none = "none" }
  local fm = CFG() and CFG().Forms
  local list = fm and fm.list and select(2, pcall(fm.list)) or {}
  if type(list) ~= "table" then return out end
  local function isOf(id, key) for _, x in ipairs(YB.SPELL[key] or {}) do if x == id then return true end end end
  for _, f in ipairs(list) do
    if f.key == (fm.PROWL or "prowl") then out.prowl = f.key
    elseif isOf(f.spellID, "cat") then out.cat = f.key
    elseif isOf(f.spellID, "bear") then out.bear = f.key end
  end
  return out
end
local function holdSpell(spellKey)
  local id, name, known = YB:Spell(spellKey)
  if not known then return nil, name end
  return { actionType = "spell", spellID = id }, name
end
local function sameSpell(a, b)
  return type(a) == "table" and type(b) == "table" and a.spellID and b.spellID
    and (a.spellID == b.spellID or YB.SpellName(a.spellID) == YB.SpellName(b.spellID))
end
local function hid(layer, form, key) return layer .. ":" .. form .. ":" .. key end

function CF:HoldPreview()
  local lines = {}
  for _, layer in ipairs({ "rbhold", "lbhold" }) do
    for _, form in ipairs({ "none", "cat", "prowl", "bear" }) do
      local page = YB.CF_HOLD[layer][form]
      if page then
        local parts = {}
        for _, k in ipairs(KEY_ORDER) do
          if page[k] then
            local _, name, known = YB:Spell(page[k])
            table.insert(parts, KEY_TEXT[k] .. " " .. (name or page[k]) .. (known and "" or " (aún no)"))
          end
        end
        table.insert(lines, ("%s mantenido, %s: %s"):format(layer == "rbhold" and "R" or "L", FORM_NAMES[form], table.concat(parts, ", ")))
      end
    end
  end
  return lines
end

-- Pone las páginas: solo donde no hay nada, o donde lo que hay lo puso YB.
function CF:ApplyHold(b)
  local sh, fk = SH(), self:FormKeys()
  b.hold, b.holdOurs, b.holdPending = b.hold or {}, b.holdOurs or {}, b.holdPending or {}
  local put, skipped, later = 0, 0, 0
  for layer, forms in pairs(YB.CF_HOLD) do
    for form, page in pairs(forms) do
      local formKey = fk[form]
      if formKey then
        for key, spellKey in pairs(page) do
          local id = hid(layer, form, key)
          local cur = sh.getFormAction(key, layer, formKey)
          if b.hold[id] == nil then b.hold[id] = cur and copy(cur) or false end
          local want = holdSpell(spellKey)
          if not want then
            b.holdPending[id] = true; later = later + 1
          elseif cur == nil or sameSpell(cur, b.holdOurs[id]) or sameSpell(cur, want) then
            sh.setFormAction(key, layer, formKey, want)
            b.holdOurs[id], b.holdPending[id] = want, nil
            put = put + 1
          else
            skipped = skipped + 1
          end
        end
      else
        later = later + 1
      end
    end
  end
  return put, skipped, later
end

function CF:UndoHold(b)
  local sh, fk = SH(), self:FormKeys()
  for id, prev in pairs(b.hold or {}) do
    local layer, form, key = id:match("^([^:]+):([^:]+):(.+)$")
    local formKey = fk[form]
    if formKey then
      local cur = sh.getFormAction(key, layer, formKey)
      -- (solo si sigue siendo lo de YB: lo que cambiaste a mano se queda)
      if cur == nil or sameSpell(cur, (b.holdOurs or {})[id]) then sh.setFormAction(key, layer, formKey, prev or nil) end
    end
  end
end

-- Hechizos aprendidos después (Abalanzarse, Regeneración frenética...): a su sitio si sigue vacío;
-- rangos nuevos en lo que es de YB.
function CF:SyncHold()
  local b = YB:DB().cf
  if not (b and b.hold) then return 0 end
  local sh, fk, n = SH(), self:FormKeys(), 0
  for layer, forms in pairs(YB.CF_HOLD) do
    for form, page in pairs(forms) do
      local formKey = fk[form]
      for key, spellKey in pairs(page) do
        local id = hid(layer, form, key)
        local want = formKey and holdSpell(spellKey)
        if want then
          local cur = sh.getFormAction(key, layer, formKey)
          if (cur == nil and b.holdPending[id]) or (sameSpell(cur, b.holdOurs[id]) and cur.spellID ~= want.spellID) then
            if b.hold[id] == nil then b.hold[id] = false end
            sh.setFormAction(key, layer, formKey, want)
            b.holdOurs[id], b.holdPending[id] = want, nil
            n = n + 1
          end
        end
      end
    end
  end
  return n
end

function CF:Backup()
  local db = YB:DB()
  db.cf = db.cf or {}
  local b = db.cf
  b.wheels, b.names, b.slots = b.wheels or {}, b.names or {}, b.slots or {}
  return b
end
function CF:Applied() local db = YB:DB(); return (db.cf and db.cf.at ~= nil) and true or false end


local function refreshCF()
  local w, sh, rb = W(), SH(), RB()
  pcall(function() if w.applyCustomNames then w.applyCustomNames() end end)
  pcall(function() w.syncMyWheel() end)
  pcall(function() if w.refreshIconMacros then w.refreshIconMacros() end end)
  pcall(function() if sh.apply then sh.apply() end end)
  pcall(function() if sh.refresh then sh.refresh() end end)
  pcall(function() if rb.applyBindings then rb.applyBindings() end end)
end

---------------------------------------------------------------- preparar
function CF:Apply()
  local ok, why = self:Ready()
  if not ok then return false, why end
  ControllerForeverDB = ControllerForeverDB or {}
  local db, b = ControllerForeverDB, self:Backup()
  local notes = {}
  -- 1. las ruedas
  db.customWheelNames = type(db.customWheelNames) == "table" and db.customWheelNames or {}
  for i, w in ipairs(YB.EC_WHEELS) do
    if b.wheels[i] == nil then b.wheels[i] = copy(db[wheelKey(i)]) or false end
    if b.names[i] == nil then b.names[i] = db.customWheelNames[i] or false end
    local t = {}
    for j, s in ipairs(w.slots) do
      local e = self:Entry(s)
      if e then t[j] = e else table.insert(notes, w.name:gsub("^YB ", "") .. " " .. j) end
    end
    db[wheelKey(i)] = t
    db.customWheelNames[i] = (w.name:gsub("^YB ", ""))
  end
  -- 2. los botones: ZL + ZR + A / X / Y / B y la cruceta
  local places = {}
  for i, w in ipairs(YB.EC_WHEELS) do table.insert(places, { label = w.input, game = gameKey(i), name = w.name }) end
  for _, d in ipairs(YB.CF_DPAD) do table.insert(places, d) end
  local placed = 0
  for _, p in ipairs(places) do
    local slot = SH().nativeComboAction("ltrt", p.label, true)
    local game = findGame(p.game)
    if slot and game then
      if b.slots[slot] == nil then b.slots[slot] = readSlot(slot) end
      if place(slot, game) then placed = placed + 1 else table.insert(notes, p.name or p.game) end
    else
      table.insert(notes, (p.name or p.game) .. (slot and "" or " (sin hueco)"))
    end
  end
  local hp, hs, hl = self:ApplyHold(b)
  b.at = time()
  refreshCF()
  local msg = ("Controller Forever preparado: 4 ruedas, %d botones de ZL + ZR y %d de L / R mantenidos."):format(placed, hp)
  if hs > 0 then msg = msg .. (" %d ya tenían algo tuyo y no los toqué."):format(hs) end
  if hl > 0 then msg = msg .. (" %d hechizos entrarán solos cuando los aprendas."):format(hl) end
  if #notes > 0 then msg = msg .. " |cffffff00No pude: " .. table.concat(notes, ", ") .. ".|r" end
  local warn = self:VersionWarning()
  if warn then msg = msg .. " |cffff9020" .. warn .. "|r" end
  return true, msg
end

---------------------------------------------------------------- deshacer
function CF:Undo()
  if not YB.IsLoaded("ControllerForever") or not SH() then return false, "Controller Forever no está activado." end
  if YB.InCombat() then return false, "Sal del combate primero." end
  local db = YB:DB()
  local b = db.cf
  if not b then return false, "No hay nada que deshacer." end
  ControllerForeverDB = ControllerForeverDB or {}
  local cfdb = ControllerForeverDB
  for i, prev in pairs(b.wheels or {}) do cfdb[wheelKey(i)] = prev or nil end
  if type(cfdb.customWheelNames) == "table" then
    for i, prev in pairs(b.names or {}) do cfdb.customWheelNames[i] = prev or nil end
    if next(cfdb.customWheelNames) == nil then cfdb.customWheelNames = nil end
  end
  for slot, rec in pairs(b.slots or {}) do putBack(slot, rec or nil) end
  pcall(CF.UndoHold, CF, b)
  db.cf = nil
  refreshCF()
  return true, "Controller Forever como estaba antes de YB."
end

---------------------------------------------------------------- al día
-- Hechizos nuevos (Huracán, Calmar animal) y macros de YB reescritas (formas, idioma): en sus ruedas.
-- Solo los huecos que siguen siendo de YB.
function CF:Sync()
  if not self:Applied() or YB.InCombat() or not YB.IsLoaded("ControllerForever") or not W() then return end
  local db = ControllerForeverDB
  if type(db) ~= "table" then return end
  local changed = 0
  for i, w in ipairs(YB.EC_WHEELS) do
    local t = db[wheelKey(i)]
    if type(t) == "table" then
      for j, s in ipairs(w.slots) do
        local want, cur = self:Entry(s), t[j]
        if want and cur and cur.macro ~= want.macro and self:IsOurs(s, cur) then t[j] = want; changed = changed + 1 end
      end
    end
  end
  if changed > 0 then pcall(function() W().syncMyWheel() end) end
  local ok, n = pcall(CF.SyncHold, CF)
  if ok and n and n > 0 then
    refreshCF()
    YB.Tell(("Controller Forever: %d hechizos nuevos en L / R mantenidos."):format(n))
  end
  return changed
end

local syncTimer
function CF:SyncSoon()
  if not self:Applied() then return end
  if YB.InCombat() then CF.syncPending = true return end
  if syncTimer then syncTimer:Cancel() end
  local function go() pcall(CF.Sync, CF) end
  if C_Timer and C_Timer.NewTimer then syncTimer = C_Timer.NewTimer(2, go) else go() end
end
-- Las macros de YB cambian al cambiar las formas: después, las ruedas
local refreshMacros = YB.RefreshMacros
function YB:RefreshMacros(...)
  local r = refreshMacros(self, ...)
  CF:SyncSoon()
  return r
end

-- L mantenido: Controller Forever quita a L su "Ctrl" del juego (GamePadEmulateCtrl) para que L sea suyo.
-- YB 6.5 lo devolvió a L al volver de ConsolePort, y entonces mantener L abría el apuntado de Forever.
function CF:FixLeftCtrl()
  if not YB.IsLoaded("ControllerForever") or YB.InCombat() then return false end
  local ok, cur = pcall(YB.GetCVar, "GamePadEmulateCtrl")
  if ok and cur == "PADLSHOULDER" then
    pcall(YB.SetCVar, "GamePadEmulateCtrl", "none")
    YB.Tell("L vuelve a ser de Controller Forever (le quito el Ctrl del juego). Escribe /reload.")
    return true
  end
  return false
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("SPELLS_CHANGED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    if C_Timer and C_Timer.After then C_Timer.After(5, function() CF:FixLeftCtrl() end) else CF:FixLeftCtrl() end
    return
  end
  if event == "SPELLS_CHANGED" or CF.syncPending then CF.syncPending = nil; CF:SyncSoon() end
end)
