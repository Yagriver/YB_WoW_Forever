-- Yagriver Binds 6.6 - "Preparar Controller Forever".
-- La misma base que tenías con Easy Controller, montada con las funciones del propio Controller Forever
-- (las que usa su menú; leídas en su versión 3.9.68):
--   * tus cuatro ruedas en sus Ruedas personalizadas 1-4 (Emergencias, Formas, Utilidad, Habilidades),
--     con su nombre; cada hechizo por su nombre, que lanza el rango más alto que conoces;
--   * ZL + ZR + A / X / Y / B: esas cuatro ruedas (el mismo sitio que con Easy Controller);
--   * ZL + ZR + cruceta: abajo consumibles, izquierda chat rápido, arriba la rueda de ventanas.
-- Todo lo demás es Controller Forever de serie (encima de la barra de mando de Forever).
-- Antes de tocar nada apunta lo que había: "Deshacer" lo deja como estaba.
local ADDON, YB = ...
local CF = {}
YB.CF = CF

local function CFG() return _G.ControllerForever end
local function W() local c = CFG(); return c and c.Wheel end
local function SH() local c = CFG(); return c and c.Shoulders end
local function RB() local c = CFG(); return c and c.RuleBar end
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
  if not (w and w.syncMyWheel and sh and sh.pickupEntry and sh.nativeComboAction and rb and type(rb.gameActions) == "table") then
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

function CF:Preview()
  local lines, LAB = {}, { A = "A", B = "B", X = "X", Y = "Y" }
  for i, w in ipairs(YB.EC_WHEELS) do
    local names = {}
    for _, s in ipairs(w.slots) do local e = self:Entry(s); table.insert(names, e and e.label or "?") end
    table.insert(lines, ("ZL + ZR + %s  %s (rueda personalizada %d): %s"):format(LAB[w.input] or w.input,
      w.name:gsub("^YB ", ""), i, table.concat(names, ", ")))
  end
  local DIR = { Down = "abajo", Left = "izquierda", Up = "arriba", Right = "derecha" }
  for _, d in ipairs(YB.CF_DPAD) do table.insert(lines, ("ZL + ZR + cruceta %s  %s"):format(DIR[d.label], d.name)) end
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

function CF:Backup()
  local db = YB:DB()
  db.cf = db.cf or {}
  local b = db.cf
  b.wheels, b.names, b.slots = b.wheels or {}, b.names or {}, b.slots or {}
  return b
end
function CF:Applied() local db = YB:DB(); return (db.cf and db.cf.at ~= nil) and true or false end

local function copy(t)
  if type(t) ~= "table" then return t end
  local o = {}
  for k, v in pairs(t) do o[k] = copy(v) end
  return o
end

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
  b.at = time()
  refreshCF()
  local msg = ("Controller Forever preparado: 4 ruedas y %d botones de ZL + ZR."):format(placed)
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

local ev = CreateFrame("Frame")
ev:RegisterEvent("SPELLS_CHANGED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event)
  if event == "SPELLS_CHANGED" or CF.syncPending then CF.syncPending = nil; CF:SyncSoon() end
end)
