-- Yagriver Binds 8 - ventana: Inicio, Armas, Dispositivo, (Easy Controller), Mando, Comprobar y (en la Deck) Mapa Deck.
-- Se abre con la huella del minimapa, /yag o la rueda Utilidad de Easy Controller.
local ADDON, YB = ...

local W, H = 640, 620
local GOLD = { 1, 0.82, 0 }
local MEDIA = "Interface\\AddOns\\YagriverBinds\\Media\\"

local f = CreateFrame("Frame", "YagriverBindsFrame", UIParent, "BasicFrameTemplateWithInset")
f:SetSize(W, H)
f:SetPoint("CENTER")
f:SetFrameStrata("DIALOG")
f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", f.StopMovingOrSizing)
f:Hide()
tinsert(UISpecialFrames, "YagriverBindsFrame")

---------------------------------------------------------------- piezas
local function button(parent, text, w, h)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w or 120, h or 26); b:SetText(text)
  return b
end
local function label(parent, text, font, oneLine)
  local s = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
  s:SetJustifyH("LEFT"); s:SetText(text or "")
  if oneLine then s:SetWordWrap(false) end
  return s
end
local function rect(parent, r, g, b, a, layer)
  local t = parent:CreateTexture(nil, layer or "BACKGROUND")
  t:SetColorTexture(r, g, b, a)
  return t
end
local function check(parent, text, onClick)
  local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  c:SetSize(24, 24)
  local t = label(parent, text, "GameFontHighlight", true)
  t:SetPoint("LEFT", c, "RIGHT", 2, 0)
  c.text = t
  c:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
  return c
end
local function tip(widget, text)
  widget:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(text, 1, 1, 1, 1, true); GameTooltip:Show()
  end)
  widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

---------------------------------------------------------------- cabecera, pestañas, pie
local logo = f:CreateTexture(nil, "ARTWORK")
logo:SetTexture("Interface\\Icons\\Ability_Druid_Maul"); logo:SetSize(16, 16)
logo:SetPoint("TOPLEFT", 8, -4)
local title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
title:SetPoint("TOP", 0, -5)
title:SetText("|cffffd100Yagriver|r Binds  |cff888888v" .. YB.VERSION .. "|r")

local pages, tabs = {}, {}
local function page()
  local p = CreateFrame("Frame", nil, f)
  p:SetPoint("TOPLEFT", 14, -66); p:SetPoint("BOTTOMRIGHT", -14, 48)
  p:Hide()
  return p
end
-- { id, texto, ancho, solo en este dispositivo }
local tabDefs = { { "home", "Inicio", 78 }, { "weapons", "Armas", 70 }, { "device", "Dispositivo", 98 },
  { "ec", "Easy Controller", 122, function() return YB.IsLoaded("EasyController") end },
  { "cf", "Mando", 70 },
  { "checks", "Comprobar", 94 }, { "deckmap", "Mapa Deck", 96, "deck" } }
-- una pestaña con condición: dispositivo ("deck"/"pc") o una función
local function tabVisible(d)
  if d[4] == nil then return true end
  if type(d[4]) == "function" then local ok, v = pcall(d[4]); return ok and v and true or false end
  return d[4] == YB:Device()
end
for _, d in ipairs(tabDefs) do
  pages[d[1]] = page()
  tabs[d[1]] = button(f, d[2], d[3], 24)
end
-- Las pestañas visibles se reparten el ancho de la ventana: si no caben, se encogen todas por igual
local function placeTabs()
  local vis, total = {}, 0
  for _, d in ipairs(tabDefs) do
    if tabVisible(d) then table.insert(vis, d); total = total + d[3] else tabs[d[1]]:Hide() end
  end
  local room = W - 28 - 4 * math.max(0, #vis - 1)
  local k = (total > room) and (room / total) or 1
  local x = 14
  for _, d in ipairs(vis) do
    local b, w = tabs[d[1]], math.floor(d[3] * k)
    b:Show(); b:ClearAllPoints(); b:SetWidth(w); b:SetPoint("TOPLEFT", x, -30); x = x + w + 4
  end
end
local tabLine = rect(f, GOLD[1], GOLD[2], GOLD[3], 0.35, "ARTWORK")
tabLine:SetPoint("TOPLEFT", 12, -58); tabLine:SetPoint("TOPRIGHT", -12, -58); tabLine:SetHeight(1)

local footer = rect(f, 0, 0, 0, 0.45, "BORDER")
footer:SetPoint("BOTTOMLEFT", 8, 8); footer:SetPoint("BOTTOMRIGHT", -8, 8); footer:SetHeight(34)
local status = label(f, "", "GameFontHighlight")
status:SetPoint("BOTTOMLEFT", 16, 14); status:SetPoint("BOTTOMRIGHT", -16, 14); status:SetHeight(24)
status:SetJustifyV("MIDDLE")
local function say(msg, isError)
  if not msg or msg == "" then status:SetText("|cff888888Listo.|r"); return end
  status:SetText((isError and "|cffff5050" or "|cff40ff40") .. msg .. "|r")
  print("|cff88ccffYagriver Binds:|r " .. msg)
  if UIErrorsFrame then UIErrorsFrame:AddMessage(msg, isError and 1 or 0.3, isError and 0.3 or 1, 0.3) end
end
YB.Say = say
local function run(fn, after)
  local ok, res, msg = pcall(fn)
  if not ok then say("Error: " .. tostring(res), true)
  else say(msg or (res and "Hecho." or "Nada cambió."), not res) end
  if after then pcall(after) end
end
local function holder(p)
  p.widgets = p.widgets or {}
  for _, w in ipairs(p.widgets) do w:Hide(); w:ClearAllPoints() end
  wipe(p.widgets)
  return function(w) table.insert(p.widgets, w); w:Show(); return w end
end
local function section(add, p, text, y)
  local h = add(label(p, text, "GameFontNormal")); h:SetPoint("TOPLEFT", 0, y)
  local line = add(rect(p, GOLD[1], GOLD[2], GOLD[3], 0.25, "ARTWORK"))
  line:SetPoint("TOPLEFT", 0, y - 15); line:SetPoint("TOPRIGHT", 0, y - 15); line:SetHeight(1)
  return y - 22
end
local function para(add, p, text, y, font)
  local l = add(label(p, text, font or "GameFontHighlightSmall"))
  l:SetPoint("TOPLEFT", 4, y); l:SetWidth(W - 44)
  return y - (l.GetStringHeight and math.max(14, (l:GetStringHeight() or 14)) or 14) - 6
end

local show   -- forward

---------------------------------------------------------------- INICIO
local function buildHome()
  local p = pages.home
  local add = holder(p)
  local g = YB:Global()
  local y = 0
  y = section(add, p, "¿En qué máquina estás?", y)
  local defs = { { "pc", "PC", "Escritorio 21:9 y Moonlight a la Switch" },
                 { "deck", "Steam Deck", "Deck en mano y Dock" } }
  for i, d in ipairs(defs) do
    local b = add(button(p, d[2], 290, 44))
    b:SetPoint("TOPLEFT", (i - 1) * 310, y)
    if g.device == d[1] then b:LockHighlight() else b:UnlockHighlight() end
    local ic = add(b:CreateTexture(nil, "OVERLAY"))
    if d[1] == "pc" then ic:SetTexture(MEDIA .. "monitor"); ic:SetTexCoord(0, 1, 0, 1); ic:SetSize(30, 30)
    else ic:SetTexture(MEDIA .. "deck_front"); ic:SetTexCoord(0, 1, 0, 399 / 512); ic:SetSize(62, 24) end
    ic:SetPoint("LEFT", b, "LEFT", 12, 0)
    tip(b, d[3] .. ".\nSe guarda solo en esta máquina.")
    b:SetScript("OnClick", function() run(function() return YB:SetDevice(d[1]) end, function() placeTabs(); show("home") end) end)
    local sub = add(label(p, "|cff888888" .. d[3] .. "|r" .. (g.device == d[1] and "  |cff40ff40(esta máquina)|r" or ""),
      "GameFontHighlightSmall", true))
    sub:SetPoint("TOPLEFT", (i - 1) * 310 + 4, y - 48)
  end
  y = y - 76
  if not g.device then
    y = para(add, p, "Elige una para empezar. Puedes cambiarla luego aquí mismo.", y, "GameFontHighlight")
    return
  end
  y = section(add, p, "Ahora", y)
  local m = YB:ModeKey()
  local w, h = YB:ScreenSize()
  y = para(add, p, ("Modo |cffffffff%s|r, pantalla %s, escala %.2f."):format(YB.MODE_NAMES[m] or m,
    w and (w .. " x " .. h) or "?", YB:Scale()), y, "GameFontHighlight")
  local ecText
  local cur = YB.CF and YB.CF.Current and YB.CF.Current()
  if cur == "cf" then
    local v = YB.CF.Version and YB.CF:Version()
    ecText = "|cff40ff40Mando: Controller Forever" .. (v and (" " .. v) or "") .. ".|r Para volver a Easy Controller: pestaña Mando."
  elseif cur == "both" then ecText = "|cffff5050Controller Forever y Easy Controller están activados a la vez:|r pestaña Mando."
  elseif not YB.IsLoaded("EasyController") then ecText = "|cffff9040Ningún addon de mando activado.|r Pestaña Mando."
  elseif YB.EC:Applied() then ecText = "|cff40ff40Mando: Easy Controller, preparado por YB.|r"
  else ecText = "|cffffff00Easy Controller sin preparar:|r pestaña Easy Controller." end
  y = para(add, p, ecText, y, "GameFontHighlight")
  local cs = YB:Conflicts()
  if #cs > 0 then y = para(add, p, "|cffff5050" .. table.concat(cs, "\n") .. "|r", y) end
end

---------------------------------------------------------------- captura de teclas
local capture = CreateFrame("Frame", "YagriverBindsKeyCapture", UIParent)
capture:SetAllPoints(); capture:SetFrameStrata("FULLSCREEN_DIALOG"); capture:EnableKeyboard(false); capture:Hide()
local capBg = rect(capture, 0, 0, 0, 0.6); capBg:SetAllPoints()
local capText = label(capture, "", "GameFontNormalLarge"); capText:SetPoint("CENTER")
local MODIFIERS = { LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true }
local capturing, afterCapture
local function stopCapture() capture:EnableKeyboard(false); capture:Hide(); capturing = nil end
capture:SetScript("OnKeyDown", function(self, k)
  if MODIFIERS[k] then return end
  local id = capturing
  stopCapture()
  if k == "ESCAPE" then say("Tecla sin cambios.") return end
  local combo = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. k
  run(function() return YB:SetKey(id, combo) end, afterCapture)
end)
local function startCapture(id, text, after)
  if YB.InCombat() then say("Sal del combate primero.", true) return end
  capturing, afterCapture = id, after
  capText:SetText("Pulsa la tecla para: " .. text .. "\n|cff888888(con Mayús / Ctrl / Alt si quieres; Esc cancela)|r")
  capture:Show(); capture:EnableKeyboard(true)
  if capture.SetPropagateKeyboardInput then pcall(capture.SetPropagateKeyboardInput, capture, false) end
end

---------------------------------------------------------------- ARMAS
local buildWeapons
buildWeapons = function()
  local p = pages.weapons
  local add = holder(p)
  local db, g = YB:DB(), YB:Global()
  local y = 0
  local _, class = UnitClass("player")
  if class ~= "DRUID" then para(add, p, "Las armas por forma son para druidas.", y, "GameFontHighlight") return end
  y = section(add, p, "Conjuntos de armas", y)
  for _, which in ipairs({ "feral", "caster" }) do
    local l = add(label(p, (which == "feral" and "|cffffffffFeral:|r  " or "|cffffffffLanzador:|r ") .. YB:WeaponText(which),
      "GameFontHighlightSmall", true))
    l:SetPoint("TOPLEFT", 4, y - 6); l:SetWidth(380)
    local b = add(button(p, "Usar equipado", 120, 24)); b:SetPoint("TOPLEFT", 400, y)
    tip(b, "Ponte ese conjunto y pulsa. Actualiza la macro " .. (which == "feral" and "YB Feral Set" or "YB Caster Set") ..
      ", que también usa la Deck.")
    b:SetScript("OnClick", function() run(function() return YB:CaptureWeapons(which) end, buildWeapons) end)
    local cl = add(button(p, "Borrar", 70, 24)); cl:SetPoint("LEFT", b, "RIGHT", 4, 0)
    cl:SetScript("OnClick", function() run(function() return YB:ClearWeapons(which) end, buildWeapons) end)
    y = y - 26
  end
  local wh = add(check(p, "Aviso pequeño cuando el arma no va con la forma", function(v)
    db.weaponHint = v; if YB.UpdateWeaponHint then YB.UpdateWeaponHint() end
  end))
  add(wh.text); wh:SetPoint("TOPLEFT", 0, y); wh:SetChecked(db.weaponHint); y = y - 34

  if YB:Device() == "pc" then
    y = section(add, p, "Teclas en el teclado del PC", y)
    y = para(add, p, "|cff888888Solo mientras YB funciona: WoW no las guarda, así que nunca llegan a la Deck.|r", y)
    for _, a in ipairs(YB.KEY_ACTIONS) do
      local key = g.keys[a.id]
      local under = key and YB:KeyUnder(key)
      local l = add(label(p, "|cffffffff" .. a.label .. ":|r  " .. (key and YB:KeyText(key) or "|cff888888ninguna|r") ..
        (under and ("  |cffff9040(sustituye a " .. under .. ")|r") or ""), "GameFontHighlightSmall", true))
      l:SetPoint("TOPLEFT", 4, y - 6); l:SetWidth(380)
      local sb = add(button(p, "Elegir tecla", 110, 24)); sb:SetPoint("TOPLEFT", 400, y)
      sb:SetScript("OnClick", function() startCapture(a.id, a.label, buildWeapons) end)
      local cb = add(button(p, "Quitar", 70, 24)); cb:SetPoint("LEFT", sb, "RIGHT", 4, 0)
      cb:SetScript("OnClick", function() run(function() return YB:SetKey(a.id, nil) end, buildWeapons) end)
      y = y - 26
    end
    y = y - 6
  end
  y = section(add, p, "Con el mando", y)
  if YB:Device() == "deck" then
    y = para(add, p, "|cff888888Controller Forever: mantén cruceta izquierda = lanzador, mantén cruceta derecha = feral.|r", y)
    para(add, p, "|cff888888También en tu rueda Formas de Controller Forever.|r", y)
  else
    para(add, p, "|cff888888Los dos conjuntos están en la rueda Formas de Easy Controller (ZL + ZR + izquierda).|r", y)
  end
end

---------------------------------------------------------------- DISPOSITIVO
local buildDevice
buildDevice = function()
  local p = pages.device
  local add = holder(p)
  local g = YB:Global()
  local y = 0
  if not g.device then
    para(add, p, "Elige primero la máquina en Inicio.", y, "GameFontHighlight")
    return
  end
  local m, mode = YB:ModeKey(), YB:Mode()
  local deck = g.device == "deck"
  y = section(add, p, "Modo", y)
  local function styleText(x) return YB:StyleFor(x) == "1" and "interfaz de mando" or "teclado y ratón" end
  local defs = deck and {
      { "deck", "Deck (en mano)", "Pantalla de la Deck, " .. styleText("deck"), "deck_front", 62, 24, 399 / 512 },
      { "dock", "Dock (monitor)", "Monitor o tele, " .. styleText("dock"), "monitor", 30, 30 } }
    or { { "pc", "PC (escritorio)", "Teclado y ratón, monitor 21:9", "monitor", 30, 30 },
         { "moonlight", "Moonlight (Switch)", "Interfaz de mando, 16:9", "switch", 48, 24 } }
  for i, d in ipairs(defs) do
    local b = add(button(p, d[2], 290, 40))
    b:SetPoint("TOPLEFT", (i - 1) * 310, y)
    if m == d[1] then b:LockHighlight() else b:UnlockHighlight() end
    local ic = add(b:CreateTexture(nil, "OVERLAY"))
    ic:SetTexture(MEDIA .. d[4]); ic:SetTexCoord(0, 1, 0, d[7] or 1); ic:SetSize(d[5], d[6]); ic:SetPoint("LEFT", b, "LEFT", 12, 0)
    tip(b, d[3] .. ".\nCambiar el estilo de interfaz recarga la interfaz.")
    b:SetScript("OnClick", function() run(function() return YB:ApplyMode(d[1]) end, buildDevice) end)
    local sub = add(label(p, "|cff888888" .. d[3] .. "|r" .. (m == d[1] and "  |cff40ff40(activo)|r" or ""), "GameFontHighlightSmall", true))
    sub:SetPoint("TOPLEFT", (i - 1) * 310 + 4, y - 44)
  end
  y = y - 66
  local w, h = YB:ScreenSize()
  local au = add(check(p, deck and "Auto: el modo según la pantalla (1280 x 800 = Deck, otra = Dock)"
    or "Auto: el modo según la pantalla (21:9 = PC, 16:9 = Moonlight)", function(v)
    g.auto = v; say(v and "Auto activado." or "Auto desactivado: el modo se queda como lo pongas.")
  end))
  add(au.text); au:SetPoint("TOPLEFT", 0, y); au:SetChecked(g.auto)
  local sc = add(label(p, "|cff888888pantalla " .. (w and (w .. " x " .. h) or "?") .. "|r", "GameFontHighlightSmall"))
  sc:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, y - 6)
  y = y - 32

  y = section(add, p, "Escala de la interfaz  |cff888888(" .. YB.MODE_NAMES[m] .. ")|r", y)
  local minus = add(button(p, "-", 44, 30)); minus:SetPoint("TOPLEFT", 0, y)
  local val = add(label(p, ("%.2f"):format(YB:Scale()), "GameFontNormalLarge")); val:SetPoint("LEFT", minus, "RIGHT", 16, 0)
  local plus = add(button(p, "+", 44, 30)); plus:SetPoint("LEFT", minus, "RIGHT", 72, 0)
  local reset = add(button(p, "1.00", 60, 30)); reset:SetPoint("LEFT", plus, "RIGHT", 12, 0)
  minus:SetScript("OnClick", function() run(function() return YB:SetScale(YB:Scale() - 0.05) end, buildDevice) end)
  plus:SetScript("OnClick", function() run(function() return YB:SetScale(YB:Scale() + 0.05) end, buildDevice) end)
  reset:SetScript("OnClick", function() run(function() return YB:SetScale(1) end, buildDevice) end)
  y = y - 40

  local yh = y
  y = section(add, p, "Diseño de Edit Mode  |cff888888(" .. YB.MODE_NAMES[m] .. ")|r", y)
  local names = { false }
  for _, l in ipairs((YB:Layouts())) do table.insert(names, l.name) end
  local cols, bw = 4, 148
  for i, n in ipairs(names) do
    local b = add(button(p, n or "No cambiar", bw, 26))
    b:SetPoint("TOPLEFT", ((i - 1) % cols) * (bw + 6), y - math.floor((i - 1) / cols) * 30)
    if (mode.layout or false) == n then b:LockHighlight() else b:UnlockHighlight() end
    tip(b, n and ("Usar \"" .. n .. "\" en el modo " .. YB.MODE_NAMES[m] .. ". YB lo pone al empezar este modo.")
      or "YB no toca el diseño en este modo.")
    b:SetScript("OnClick", function() run(function() return YB:SetModeLayout(n or nil) end, buildDevice) end)
  end
  y = y - math.ceil(#names / cols) * 30
  local now = YB:ActiveLayoutName()
  local st = add(label(p, "|cff888888ahora en el juego: " .. (now or "?") .. "|r"
    .. ((#names == 1) and "  |cffff5050(diseños aún sin cargar)|r" or ""), "GameFontHighlightSmall", true))
  st:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, yh - 4)
  y = y - 6

  -- Zygor y Questie: lo que Edit Mode no mueve
  y = section(add, p, "Zygor y Questie  |cff888888(" .. YB.MODE_NAMES[m] .. ")|r", y)
  local AL = YB.AL
  local saved = AL.Saved()
  local zs = AL.ZygorScale()
  local info = add(label(p, (zs and ("Guía de Zygor al |cffffffff%d%%|r"):format(zs * 100 + 0.5) or "|cff888888Zygor no está cargado|r")
    .. "   " .. (saved and "|cff40ff40guardado para este modo|r" or "|cff888888nada guardado para este modo|r"),
    "GameFontHighlightSmall", true))
  info:SetPoint("TOPLEFT", 0, y - 6)
  local minus = add(button(p, "-", 30, 24)); minus:SetPoint("TOPLEFT", 300, y)
  tip(minus, "Guía de Zygor más pequeña (se guarda para este modo).")
  minus:SetScript("OnClick", function() run(function() return AL:ZygorStep(-1) end, buildDevice) end)
  local plus = add(button(p, "+", 30, 24)); plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
  tip(plus, "Guía de Zygor más grande (se guarda para este modo).")
  plus:SetScript("OnClick", function() run(function() return AL:ZygorStep(1) end, buildDevice) end)
  local save = add(button(p, "Guardar como está", 150, 24)); save:SetPoint("LEFT", plus, "RIGHT", 8, 0)
  tip(save, "Coloca Zygor (guía, flecha, barra) y el rastreador de Questie donde quieras en esta pantalla y pulsa aquí: YB los pondrá así cada vez que empiece este modo.")
  save:SetScript("OnClick", function() run(function() return AL:Save() end, buildDevice) end)
  local forget = add(button(p, "Olvidar", 70, 24)); forget:SetPoint("LEFT", save, "RIGHT", 4, 0)
  tip(forget, "YB deja de tocar Zygor y Questie en este modo.")
  forget:SetScript("OnClick", function() run(function() return AL:Forget() end, buildDevice) end)
  y = y - 32

  y = section(add, p, "Aviso de arma  |cff888888(" .. YB.MODE_NAMES[m] .. ")|r", y)
  local hm = add(button(p, "-", 44, 30)); hm:SetPoint("TOPLEFT", 0, y)
  local hv = add(label(p, ("%.1f"):format(mode.hint.scale), "GameFontNormalLarge")); hv:SetPoint("LEFT", hm, "RIGHT", 18, 0)
  local hp = add(button(p, "+", 44, 30)); hp:SetPoint("LEFT", hm, "RIGHT", 72, 0)
  hm:SetScript("OnClick", function() run(function() return YB:HintScale(-0.1) end, buildDevice) end)
  hp:SetScript("OnClick", function() run(function() return YB:HintScale(0.1) end, buildDevice) end)
  local mv = add(button(p, YB:HintMoving() and "Hecho" or "Mover", 90, 30)); mv:SetPoint("LEFT", hp, "RIGHT", 16, 0)
  if YB:HintMoving() then mv:LockHighlight() else mv:UnlockHighlight() end
  mv:SetScript("OnClick", function() run(function() return YB:HintMove(not YB:HintMoving()) end, buildDevice) end)
  local rr = add(button(p, "Por defecto", 100, 30)); rr:SetPoint("LEFT", mv, "RIGHT", 8, 0)
  rr:SetScript("OnClick", function() run(function() return YB:HintReset() end, buildDevice) end)
  y = y - 40

  if deck then
    y = section(add, p, "Interfaz  |cff888888(" .. YB.MODE_NAMES[m] .. ")|r", y)
    local pad = YB:StyleFor(m) == "1"
    local pb = add(button(p, pad and "Interfaz de mando: SÍ" or "Interfaz de mando: NO", 200, 26)); pb:SetPoint("TOPLEFT", 0, y)
    tip(pb, "La opción 'Activar interfaz de mando' de WoW, guardada para este modo.\nCambiarla recarga la interfaz.")
    pb:SetScript("OnClick", function() run(function() return YB:SetModeStyle(not pad) end, buildDevice) end)
    y = y - 34
  end
  if YB:StyleFor(m) == "1" then
    y = section(add, p, "Mando", y)
    local rs = add(check(p, "El stick derecho mueve siempre la cámara (el cursor de WoW no lo coge en los menús)", function(v)
      run(function() return YB:SetStickCamera(v) end, buildDevice)
    end))
    add(rs.text); rs:SetPoint("TOPLEFT", 0, y); rs:SetChecked(mode.stickCamera)
    y = y - 28
  end
  YB.deviceBottom = y   -- para las pruebas: lo que ocupa la pestaña
end

---------------------------------------------------------------- EASY CONTROLLER
local confirmUntil, buildEC = 0, nil
buildEC = function()
  local p = pages.ec
  local add = holder(p)
  local y = 0
  local ec = YB.EC
  y = section(add, p, "Estado", y)
  local v = ec:Version()
  local ready, why = ec:Ready()
  y = para(add, p, (YB.IsLoaded("EasyController") and ("Easy Controller " .. tostring(v) .. ". ") or "") ..
    (ready and "|cff40ff40Listo para preparar.|r" or ("|cffffff00" .. tostring(why) .. "|r")) ..
    (ec:Applied() and "  |cff40ff40Ya preparado por YB.|r" or ""), y, "GameFontHighlight")
  local warn = YB.IsLoaded("EasyController") and ec:VersionWarning()
  if warn then y = para(add, p, "|cffff9020" .. warn .. "|r", y) end

  y = section(add, p, "Lo que YB pondrá en tu perfil actual", y)
  for _, line in ipairs(ec:Preview()) do y = para(add, p, line, y) end
  y = y - 4
  local armed = GetTime() < confirmUntil
  local go = add(button(p, armed and "CONFIRMAR: preparar" or (ec:Applied() and "Preparar de nuevo" or "Preparar Easy Controller"), 230, 30))
  go:SetPoint("BOTTOMLEFT", 0, 2)
  tip(go, "Dos clics. Solo toca los botones de la lista y apunta lo que había, para Deshacer.\nFuera de combate y con la interfaz de mando.")
  if not ready then go:Disable() else go:Enable() end
  go:SetScript("OnClick", function()
    if GetTime() < confirmUntil then
      confirmUntil = 0
      run(function() return ec:Apply() end, buildEC)
    else
      confirmUntil = GetTime() + 15
      say("Pulsa CONFIRMAR antes de 15 s para preparar Easy Controller.", true)
      buildEC()
    end
  end)
  local un = add(button(p, "Deshacer", 120, 30)); un:SetPoint("LEFT", go, "RIGHT", 10, 0)
  if ec:Applied() then un:Enable() else un:Disable() end
  un:SetScript("OnClick", function() run(function() return ec:Undo() end, buildEC) end)
  local rl = add(button(p, "Recargar interfaz", 150, 30)); rl:SetPoint("BOTTOMRIGHT", 0, 2)
  tip(rl, "Después de preparar, recarga para que Easy Controller muestre todo.")
  rl:SetScript("OnClick", function() if not YB.InCombat() then ReloadUI() end end)
end

---------------------------------------------------------------- MANDO: Controller Forever o Easy Controller
local cfConfirm, buildCF = 0, nil
buildCF = function()
  local p = pages.cf
  local add = holder(p)
  local y = 0
  local cf = YB.CF
  local cur = cf.Current()
  y = section(add, p, "Ahora", y)
  local text = (cur == "cf" and "|cff40ff40Controller Forever|r " .. tostring(cf:Version() or ""))
    or (cur == "ec" and "|cff40ff40Easy Controller|r")
    or (cur == "both" and "|cffff5050Los dos a la vez: se pelean por los botones. Elige uno.|r")
    or "|cffffff00Ninguno de los dos activado.|r"
  y = para(add, p, text, y, "GameFontHighlight")
  y = section(add, p, "Qué hace cada botón", y)
  y = para(add, p, "Usar Controller Forever: activa todos sus módulos, desactiva Easy Controller y recarga. " ..
    "Tu configuración de Controller Forever está en su propio archivo y no se toca.", y)
  y = para(add, p, "Volver a Easy Controller: lo contrario, por si algo va mal. Las ruedas de Easy Controller " ..
    "siguen como las dejaste. Puedes ir y volver las veces que quieras.", y)
  if not cf.Installed() then y = para(add, p, "|cffffff00Controller Forever no está instalado.|r", y) end
  if not cf.ECInstalled() then y = para(add, p, "|cffffff00Easy Controller no está instalado.|r", y) end
  if YB:Device() == "deck" and YB.BB then
    local bb = YB.BB
    y = section(add, p, "Botones traseros de la Deck (plantilla de Steam v7)", y)
    local st = bb:Status()
    local okAll = st.paddles and st.keys and st.long and st.binds == st.total
    y = para(add, p, (okAll and "|cff40ff40Preparados en Controller Forever|r" or
      (bb:Applied() and "|cffffff00Preparados, falta recargar o algo cambió|r" or "|cffffff00Sin preparar|r")) ..
      ("  ·  traseros %s · teclas %s · pulsación larga %s · binds %d/%d"):format(
        st.paddles and "sí" or "no", st.keys and "F9 F10 F11 F8" or "no", st.long and "sí" or "no", st.binds, st.total), y)
    y = para(add, p, "Solo: formas (mantener: Diligencia, Enfurecer, Acechar). L2: defensa. R2: ataque de cada forma. " ..
      "L2 + R2: curas al foco. L1 mantenido: Renacer, Revivir, pociones. R1 mantenido: abalorios, comida, bebida. " ..
      "Todo en Mapa Deck.", y)
    local why = bb:Problem()
    if why and not YB.InCombat() then y = para(add, p, "|cffffff00" .. why .. "|r", y) end
    local prep = add(button(p, bb:Applied() and "Preparar otra vez" or "Preparar botones traseros", 220, 26))
    prep:SetPoint("TOPLEFT", 0, y)
    tip(prep, "Escribe en Controller Forever lo de los botones traseros (y Pielcorteza en la cruceta), guarda copia y recarga.")
    if why then prep:Disable() else prep:Enable() end
    prep:SetScript("OnClick", function()
      local ok, msg = bb:Apply()
      say(msg, not ok)
      if ok then C_Timer.After(1.5, function() if not YB.InCombat() then ReloadUI() end end) end
    end)
    local un = add(button(p, "Deshacer", 120, 26)); un:SetPoint("LEFT", prep, "RIGHT", 10, 0)
    tip(un, "Deja los botones traseros de Controller Forever como estaban antes de YB y recarga.")
    if bb:Saved() and not why then un:Enable() else un:Disable() end
    un:SetScript("OnClick", function()
      local ok, msg = bb:Undo()
      say(msg, not ok)
      if ok then C_Timer.After(1.5, function() if not YB.InCombat() then ReloadUI() end end) end
    end)
    y = y - 32
  end
  local go = add(button(p, "Usar Controller Forever", 220, 30)); go:SetPoint("BOTTOMLEFT", 0, 2)
  tip(go, "También con /yag cf")
  if cf.Installed() and cur ~= "cf" then go:Enable() else go:Disable() end
  go:SetScript("OnClick", function() run(function() return cf:Use("cf") end, buildCF) end)
  local back = add(button(p, "Volver a Easy Controller", 220, 30)); back:SetPoint("LEFT", go, "RIGHT", 10, 0)
  tip(back, "También con /yag ec")
  if cf.ECInstalled() and cur ~= "ec" then back:Enable() else back:Disable() end
  back:SetScript("OnClick", function() run(function() return cf:Use("ec") end, buildCF) end)
end

---------------------------------------------------------------- COMPROBAR
local function buildChecks()
  local p = pages.checks
  local add = holder(p)
  local y = 0
  y = section(add, p, "Addons que chocan", y)
  local cs = YB:Conflicts()
  y = para(add, p, #cs > 0 and ("|cffff5050" .. table.concat(cs, "\n") .. "|r") or "|cff40ff40Ninguno.|r", y)
  if YB:Device() == "deck" then
    y = section(add, p, "Teclas de la plantilla de Steam", y)
    y = para(add, p, ("|cffffffff%d|r teclas puestas por YB mientras funciona (no se guardan, no viajan al PC)."):format(YB.deckKeyCount or 0) ..
      ((YB:Global().cleaned or 0) > 0 and ("  Teclas guardadas de la 5.x quitadas: %d."):format(YB:Global().cleaned) or ""), y)
    if YB.BB and YB.IsLoaded("ControllerForever") then
      local st = YB.BB:Status()
      local good = st.paddles and st.keys and st.long and st.binds == st.total
      y = para(add, p, (good and "|cff40ff40" or "|cffff5050") .. ("Botones traseros en Controller Forever: encendidos %s, teclas %s, " ..
        "pulsación larga %s, binds %d de %d.|r"):format(st.paddles and "sí" or "NO", st.keys and "F9 F10 F11 F8" or "NO",
        st.long and "sí" or "NO", st.binds, st.total) .. (good and "" or "  Pestaña Mando > Preparar botones traseros."), y)
    end
    local cfOn = YB.IsLoaded("ControllerForever")
    local col = 0
    for _, d in ipairs(YB.DECK_BINDS) do
      if not d.alt and not (d[5] == "noCF" and cfOn) then
        local now = GetBindingAction(d[1], true) or ""
        local l = add(label(p, "|cffaad4ff" .. d[1] .. "|r  " .. d[4] .. (now == "" and "  |cffff5050(sin tecla)|r" or ""), "GameFontHighlightSmall", true))
        l:SetWidth(290); l:SetPoint("TOPLEFT", 4 + col * 305, y)
        if col == 1 then y = y - 14 end
        col = 1 - col
      end
    end
    return
  end
  y = section(add, p, "Teclas de la Deck en esta máquina", y)
  local left = YB:DeckLeftovers()
  y = para(add, p, ("|cffffffff%d de %d|r teclas guardadas por la Deck 5.x han llegado por el servidor de Blizzard. " ..
    "Desaparecen solas cuando la Deck arranque la 6.1 (allí YB las quita)."):format(#left, #YB.deckKeys), y)
  local col = 0
  for _, e in ipairs(left) do
    local l = add(label(p, "|cffaad4ff" .. e.key .. "|r  " .. e.action, "GameFontHighlightSmall", true))
    l:SetWidth(290); l:SetPoint("TOPLEFT", 4 + col * 305, y)
    if col == 1 then y = y - 14 end
    col = 1 - col
  end
end

---------------------------------------------------------------- cambiar de pestaña
local function buildDeckMap()
  YB:DeckMapBuild(pages.deckmap); YB:DeckMapShow()
end
local builders = { home = buildHome, weapons = function() buildWeapons() end, device = function() buildDevice() end,
  ec = function() buildEC() end, cf = function() buildCF() end, checks = buildChecks, deckmap = buildDeckMap }
local current = "home"
show = function(which)
  for _, d in ipairs(tabDefs) do if d[1] == which and not tabVisible(d) then which = "home" end end
  current = which
  placeTabs()
  if which == "deckmap" and YB.DeckMapSize then f:SetSize(YB.DeckMapSize[1], YB.DeckMapSize[2]) else f:SetSize(W, H) end
  for k, pg in pairs(pages) do if k == which then pg:Show() else pg:Hide() end end
  for k, b in pairs(tabs) do if k == which then b:LockHighlight() else b:UnlockHighlight() end end
  local ok, err = pcall(builders[which]); if not ok then say("Error: " .. tostring(err), true) end
end
for k, b in pairs(tabs) do b:SetScript("OnClick", function() show(k) end) end

-- abrir YB en una pestaña (para el aviso de "los dos a la vez")
function YB.ShowTab(which)
  if YB.InCombat() then return end
  f:Show(); show(which)
end

function YB:Toggle(open)
  if f:IsShown() and not open then f:Hide() return end
  say(""); confirmUntil = 0; cfConfirm = 0; f:Show()
  show(YB:Device() and current or "home")
end

SLASH_YAGRIVERBINDS1 = "/yag"
SLASH_YAGRIVERBINDS2 = "/yb"
SlashCmdList["YAGRIVERBINDS"] = function(msg)
  local arg = (msg or ""):lower():match("^%s*(%S*)")
  if arg ~= "" and YB.CPX and YB.CPX:Slash(arg) then return end
  if arg == "cf" then local ok, msg = YB.CF:Use("cf"); YB.Tell(msg or ""); return end
  if arg == "ec" then local ok, msg = YB.CF:Use("ec"); YB.Tell(msg or ""); return end
  YB:Toggle()
end

-- botón del minimapa
local mm = CreateFrame("Button", "YagriverBindsMinimapButton", Minimap)
mm:SetSize(31, 31); mm:SetFrameStrata("MEDIUM"); mm:SetFrameLevel(8)
mm:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -2, -40)
mm:RegisterForClicks("LeftButtonUp")
local icon = mm:CreateTexture(nil, "BACKGROUND")
icon:SetTexture("Interface\\Icons\\Ability_Druid_Maul"); icon:SetSize(20, 20); icon:SetPoint("CENTER", 0, 1)
local border = mm:CreateTexture(nil, "OVERLAY")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); border:SetSize(53, 53); border:SetPoint("TOPLEFT")
mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
mm:SetScript("OnClick", function() YB:Toggle() end)
mm:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:AddLine("Yagriver Binds")
  GameTooltip:AddLine("Clic: ajustes", 1, 1, 1); GameTooltip:Show()
end)
mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
