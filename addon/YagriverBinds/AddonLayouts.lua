-- Yagriver Binds 7.1 - lo que Edit Mode no mueve, guardado por modo: Zygor (tamaño y sitio de la guía,
-- la flecha y su barra de objetos) y el rastreador de Questie (sitio y tamaño).
-- Cada addon guarda un solo tamaño y un solo sitio para todas las pantallas, y la escala del PC (0.64) y
-- la de la Switch (0.99) son muy distintas. YB guarda una copia por modo y la pone al empezar ese modo,
-- igual que la escala y el diseño. Se coloca cada cosa a mano en cada pantalla y se pulsa "Guardar".
-- Nunca en combate: la barra y la flecha de Zygor llevan botones seguros.
local ADDON, YB = ...
local AL = {}
YB.AL = AL

local ZGV_STEPS = { 0.625, 0.750, 0.875, 1.000, 1.125, 1.250, 1.375, 1.500, 1.625, 1.750 }
AL.ZGV_STEPS = ZGV_STEPS

local function copy(t)
  if type(t) ~= "table" then return t end
  local o = {}
  for k, v in pairs(t) do o[k] = copy(v) end
  return o
end
local function round(x) return x and math.floor(x * 10 + 0.5) / 10 end
local function anchorOf(frame)
  if not (frame and frame.GetPoint) then return nil end
  local p, rel, rp, x, y = frame:GetPoint(1)
  if not p then return nil end
  if rel and rel ~= UIParent then return nil end -- pegado a otra cosa: no se toca
  return { p, nil, rp or p, round(x) or 0, round(y) or 0 }
end
local function setAnchor(frame, a)
  if not (frame and a and a[1]) then return end
  frame:ClearAllPoints()
  frame:SetPoint(a[1], UIParent, a[3] or a[1], a[4] or 0, a[5] or 0)
end

---------------------------------------------------------------- Zygor
local function zgv()
  local z = rawget(_G, "ZGV")
  if type(z) == "table" and type(z.db) == "table" and type(z.db.profile) == "table" then return z end
end
function AL.ZygorLoaded() return zgv() ~= nil end
local function zgvRead()
  local z = zgv()
  if not z then return nil end
  local p = z.db.profile
  return {
    framescale = p.framescale, arrowscale = p.arrowscale, actionbar_scale = p.actionbar_scale,
    frame_anchor = copy(p.frame_anchor), anchor_arrow = copy(p.anchor_arrow),
    actionbar_anchor = copy(p.actionbar_anchor), actionbar_anchor_snapped = p.actionbar_anchor_snapped,
  }
end
-- Pone los valores en los ajustes de Zygor y, si sus ventanas ya existen, en las ventanas
local function zgvApply(s)
  local z = zgv()
  if not (z and s) then return false end
  local p = z.db.profile
  for _, k in ipairs({ "framescale", "arrowscale", "actionbar_scale", "actionbar_anchor_snapped" }) do
    if s[k] ~= nil then p[k] = s[k] end
  end
  for _, k in ipairs({ "frame_anchor", "anchor_arrow", "actionbar_anchor" }) do
    if s[k] then p[k] = copy(s[k]) end
  end
  if z.Frame and s.framescale then pcall(z.Frame.SetScale, z.Frame, s.framescale) end
  if z.Frame and s.frame_anchor and z.Frame.GetParent then pcall(setAnchor, z.Frame:GetParent(), s.frame_anchor) end
  if z.Pointer and z.Pointer.ArrowFrame and z.Pointer.SetupArrow then pcall(z.Pointer.SetupArrow, z.Pointer) end
  local ctrl = rawget(_G, "ZygorGuidesViewerPointer_ArrowCtrl")
  if ctrl and s.anchor_arrow then pcall(setAnchor, ctrl, s.anchor_arrow) end
  local bar = z.ActionBar
  if bar and bar.Frame then
    if bar.SetScale then pcall(bar.SetScale, bar) end
    if s.actionbar_anchor then
      pcall(setAnchor, bar.Frame, s.actionbar_anchor)
      bar.Frame.snapped = s.actionbar_anchor_snapped
    end
  end
  return z.Frame ~= nil
end
-- Botones − / + de YB: el tamaño de la ventana de guía, en los mismos pasos que las opciones de Zygor
function AL:ZygorStep(dir)
  if YB.InCombat() then return false, "Sal del combate primero." end
  local z = zgv()
  if not z then return false, "Zygor no está cargado." end
  local cur, idx = z.db.profile.framescale or 1, 4
  for i, v in ipairs(ZGV_STEPS) do if math.abs(v - cur) < 0.01 then idx = i end end
  idx = math.max(1, math.min(#ZGV_STEPS, idx + dir))
  local v = ZGV_STEPS[idx]
  zgvApply({ framescale = v })
  local mode = YB:Mode()
  mode.addons = mode.addons or {}
  mode.addons.zgv = mode.addons.zgv or zgvRead() or {}
  mode.addons.zgv.framescale = v
  return true, ("Guía de Zygor al %d%% (guardado para %s)."):format(v * 100 + 0.5, YB.MODE_NAMES[YB:ModeKey()])
end
function AL.ZygorScale() local z = zgv(); return z and (z.db.profile.framescale or 1) end

---------------------------------------------------------------- Questie
local function questie()
  local q = rawget(_G, "Questie")
  if type(q) == "table" and type(q.db) == "table" and type(q.db.profile) == "table" then return q end
end
function AL.QuestieLoaded() return questie() ~= nil end
local QKEYS = { "TrackerLocation", "trackerSetpoint", "TrackerWidth", "TrackerHeight" }
local function questieRead()
  local q = questie()
  if not q then return nil end
  local s = {}
  for _, k in ipairs(QKEYS) do s[k] = copy(q.db.profile[k]) end
  if not s.TrackerLocation then return nil end
  return s
end
local function questieApply(s)
  local q = questie()
  if not (q and s and s.TrackerLocation) then return false end
  for _, k in ipairs(QKEYS) do if s[k] ~= nil then q.db.profile[k] = copy(s[k]) end end
  local f = rawget(_G, "Questie_BaseFrame")
  if not f then return false end -- Questie aún no ha creado el rastreador: lo leerá de sus ajustes al crearlo
  local loc = s.TrackerLocation
  pcall(function()
    f:ClearAllPoints()
    f:SetPoint(loc[1], UIParent, loc[3] or loc[1], loc[4] or 0, loc[5] or 0)
  end)
  local loader = rawget(_G, "QuestieLoader")
  if loader and loader.ImportModule then
    local ok, tracker = pcall(loader.ImportModule, loader, "QuestieTracker")
    if ok and tracker and tracker.Update then pcall(tracker.Update, tracker) end
  end
  return true
end

---------------------------------------------------------------- guardar y poner, por modo
function AL:Save()
  if YB.InCombat() then return false, "Sal del combate primero." end
  local z, q = zgvRead(), questieRead()
  if not (z or q) then return false, "Ni Zygor ni Questie están cargados." end
  local mode = YB:Mode()
  mode.addons = { zgv = z, questie = q }
  local parts = {}
  if z then table.insert(parts, ("Zygor (guía al %d%%)"):format((z.framescale or 1) * 100 + 0.5)) end
  if q then table.insert(parts, "el rastreador de Questie") end
  return true, "Guardado para " .. YB.MODE_NAMES[YB:ModeKey()] .. ": " .. table.concat(parts, " y ") .. "."
end
function AL:Forget()
  YB:Mode().addons = nil
  return true, "Olvidado: en " .. YB.MODE_NAMES[YB:ModeKey()] .. " YB ya no toca Zygor ni Questie."
end
function AL.Saved() return YB:Mode().addons end

local retryTimer
function AL:Apply(tries)
  local s = YB:Mode().addons
  if not s then return true end
  if YB.InCombat() then YB.pendingAddons = true return false end
  local zOK = (not s.zgv) or zgvApply(s.zgv)
  local qOK = (not s.questie) or questieApply(s.questie)
  -- Zygor y Questie arrancan después que YB: se reintenta un rato hasta que tengan sus ventanas
  tries = tries or 15
  if (not zOK or not qOK) and tries > 0 and C_Timer and C_Timer.NewTimer then
    if retryTimer then retryTimer:Cancel() end
    retryTimer = C_Timer.NewTimer(2, function() retryTimer = nil; AL:Apply(tries - 1) end)
  end
  return true
end
