-- Yagriver Binds 6 - prueba de ConsolePort (solo PC, de quita y pon).
-- "Aplicar prueba" deja ConsolePort listo para comprobar tres cosas:
--   1. L1/R1: toque = apuntar a aliado / enemigo; L1 mantenido = una capa entera (ALT-).
--   2. Una rueda (anillo) apuntada con el stick derecho mientras andas con el izquierdo.
--   3. Fuego lunar fijo en L1 + A, también en gato.
-- Antes apunta TODO lo que toca (teclas del mando en los dos contextos, opciones de WoW) en
-- YagriverBindsDB.cpt, y "Deshacer prueba" lo devuelve tal cual, con Easy Controller otra vez.
-- Mientras dura, las teclas no se sincronizan con el servidor: la Deck no se entera.
local ADDON, YB = ...
local CPT = {}
YB.CPT = CPT

local CP_ADDONS = { "ConsolePort", "ConsolePort_Bar", "ConsolePort_Cursor", "ConsolePort_Keyboard",
  "ConsolePort_Menu", "ConsolePort_Rings", "ConsolePort_Target", "ConsolePort_World", "ConsolePort_Config" }
local PAD_KEYS = { "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT",
  "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK",
  "PADBACK", "PADFORWARD", "PADSOCIAL", "PADSYSTEM", "PADPADDLE1", "PADPADDLE2", "PADPADDLE3", "PADPADDLE4" }
local PREFIXES = { "", "SHIFT-", "CTRL-", "ALT-", "CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "ALT-CTRL-SHIFT-" }
local CVARS = { "synchronizeBindings", "GamePadEmulateShift", "GamePadEmulateCtrl", "GamePadEmulateAlt",
  "GamePadEmulateTapWindowMs" }
-- Ajustes de ConsolePort para la prueba (ConsolePortSettings)
local CP_SETTINGS = {
  radialPrimaryStick = "Camera",     -- las ruedas se apuntan con el stick derecho: el izquierdo sigue andando
  ringPressAndHold   = false,        -- toque para abrir, apuntar, confirmar (sin mantener el botón)
  ringStickySelect   = true,         -- lo apuntado se queda al soltar el stick
  ringAcceptButton   = "PADRSHOULDER", -- confirmar con R1 (el dedo índice; el pulgar sigue en el stick)
  ringRemoveButton   = "PAD3",
  ringHoldToEdit     = false,
}

local function ctx() return Enum and Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore end
local function getCVar(n) local ok, v = pcall(YB.GetCVar, n) return ok and v or nil end
local function SetCVar(n, v) return YB.SetCVar(n, v) end
local function data() return YB:Global() end
local backup   -- más abajo

function CPT.Installed()
  if YB.IsLoaded("ConsolePort") then return true end
  local ok, yes = pcall(function() return C_AddOns.DoesAddOnExist("ConsolePort") end)
  return ok and yes or false
end
function CPT.Loaded() return YB.IsLoaded("ConsolePort") and ConsolePort and ConsolePort.GetData and true or false end
function CPT.Active() return data().cpt ~= nil and data().cpt.applied == true end
function CPT.Prepared() return data().cpt ~= nil and data().cpt.binds ~= nil end

-- Paso 1, ANTES de instalar ConsolePort: al cargar por primera vez borra las teclas de la barra de
-- mando de Forever, así que la copia tiene que estar hecha antes.
function CPT:Prepare()
  if YB.InCombat() then return false, "Sal del combate primero." end
  if YB:Device() ~= "pc" then return false, "La prueba es solo para el PC." end
  local b = backup()
  b.cpLoaded = CPT.Loaded()
  SetCVar("synchronizeBindings", "0")
  if b.cpLoaded then
    return true, "Copia hecha, pero ConsolePort ya estaba cargado: tus teclas de la barra de mando de Forever ya no estaban. " ..
      "Al deshacer, si faltan, usa 'Restablecer' en las teclas de mando de las opciones de WoW."
  end
  return true, "Copia hecha y teclas sin sincronizar. Ahora sal del juego, instala ConsolePort y vuelve a entrar."
end

---------------------------------------------------------------- copia de seguridad
backup = function()
  local g = data()
  if g.cpt and g.cpt.binds then return g.cpt end   -- la primera copia es la buena: no se pisa
  local c, b = ctx(), {}
  for _, key in ipairs(PAD_KEYS) do
    for _, pre in ipairs(PREFIXES) do
      local k = pre .. key
      local def = GetBindingAction(k, false) or ""
      local pad = c and (GetBindingAction(k, false, c) or "") or ""
      if def ~= "" or pad ~= "" then b[k] = { def = def, pad = pad } else b[k] = false end
    end
  end
  local cv = {}
  for _, n in ipairs(CVARS) do cv[n] = getCVar(n) or "" end
  g.cpt = { binds = b, cvars = cv, set = GetCurrentBindingSet(), at = time() }
  return g.cpt
end

-- (CPAPI.SetBinding devuelve "falso" cuando no se le pide guardar aunque la tecla quede puesta:
-- se comprueba mirando la tecla)
local function setBind(key, action)
  if CPAPI and CPAPI.SetBinding then
    pcall(CPAPI.SetBinding, key, action, false)
  else
    local c = action and C_KeyBindings and C_KeyBindings.GetBindingContextForAction and C_KeyBindings.GetBindingContextForAction(action)
    SetBinding(key, action, c)
  end
  return (GetBindingAction(key, false) or "") == action
end

---------------------------------------------------------------- aplicar
function CPT:Apply()
  if YB.InCombat() then return false, "Sal del combate primero." end
  if YB:Device() ~= "pc" then return false, "La prueba es solo para el PC (luego vendrá la Deck)." end
  if not CPT.Loaded() then return false, "ConsolePort no está cargado: instálalo desde CurseForge y entra al juego." end
  if not CPT.Prepared() then return false, "Primero el paso 1 (Preparar), antes de instalar ConsolePort." end
  local cp = ConsolePort:GetData()
  local b = backup()
  local notes = {}

  -- 1. las teclas dejan de viajar al servidor mientras dura la prueba
  SetCVar("synchronizeBindings", "0")
  -- 2. modificadores: ZL = Mayús, ZR = Ctrl (tus capas de gatillos de siempre), L1 = Alt (capa nueva)
  --    (la base "Triggers" de ConsolePort solo se reconoce con Mayús y Ctrl; Alt se pone después)
  local function reindex() if cp.Gamepad and cp.Gamepad.ReindexModifiers then pcall(cp.Gamepad.ReindexModifiers, cp.Gamepad) end end
  SetCVar("GamePadEmulateShift", "PADLTRIGGER")
  SetCVar("GamePadEmulateCtrl", "PADRTRIGGER")
  SetCVar("GamePadEmulateAlt", "none")
  SetCVar("GamePadEmulateTapWindowMs", "300")   -- soltar L1 antes de 0,3 s = toque
  reindex()
  -- 3. la base de ConsolePort con modificadores en los gatillos ("Triggers")
  local dev = cp.Gamepad and cp.Gamepad.GetDevice and select(2, pcall(cp.Gamepad.GetDevice, cp.Gamepad, "Xbox"))
  if type(dev) == "table" and dev.ApplyPresetBindings then
    local ok, err = pcall(dev.ApplyPresetBindings, dev)
    if not ok then table.insert(notes, "base de ConsolePort: " .. tostring(err)) end
  else
    table.insert(notes, "no encontré la base 'Xbox' de ConsolePort")
  end
  SetCVar("GamePadEmulateAlt", "PADLSHOULDER")
  reindex()
  -- 4. lo que se prueba
  local _, moon = YB:Spell("moonfire")
  local tests = {
    { "PADLSHOULDER", "TARGETNEARESTFRIEND" },            -- toque de L1
    { "PADRSHOULDER", "TARGETNEARESTENEMY" },             -- toque de R1
    { "ALT-PAD1", "SPELL " .. (moon or "Moonfire") },     -- L1 + A: Fuego lunar (también en gato)
    { "ALT-PAD2", "MACRO YB Rejuv Self" },                -- L1 + B: Rejuvenecimiento en ti
    { "CTRL-SHIFT-PAD4", "CLICK ConsolePortUtilityToggle:LeftButton" },   -- ZL + ZR + Y: anillo
  }
  if GetMacroIndexByName("YB Rejuv Self") == 0 then YB:EnsureDeckKeyMacros() end
  for _, t in ipairs(tests) do
    if not setBind(t[1], t[2]) then table.insert(notes, "no pude poner " .. t[1]) end
  end
  SaveBindings(GetCurrentBindingSet())
  -- 5. ajustes de ConsolePort (en su tabla guardada; se leen al recargar)
  ConsolePortSettings = ConsolePortSettings or {}
  for k, v in pairs(CP_SETTINGS) do ConsolePortSettings[k] = v end   -- solo la tabla: ConsolePort la lee al recargar
  -- 6. el anillo: Rejuvenecimiento y la piedra de hogar, para probar a lanzar andando
  local rings, map = cp.Rings, cp.ActionMap
  if rings and rings.AddUniqueAction and map then
    pcall(function()
      if map.spellID then rings:AddUniqueAction(1, 1, map.spellID(select(1, YB:Spell("rejuv")))) end
      if map.item then rings:AddUniqueAction(1, 2, map.item(6948)) end
    end)
  end
  -- 7. Easy Controller fuera mientras dura (se pelearían por los botones)
  if C_AddOns and C_AddOns.DisableAddOn then pcall(C_AddOns.DisableAddOn, "EasyController") end
  b.applied = true
  local msg = "Prueba de ConsolePort aplicada. Se recarga la interfaz en 3 s."
  if #notes > 0 then msg = msg .. " |cffffff00Avisos: " .. table.concat(notes, "; ") .. "|r" end
  if C_Timer and C_Timer.After then C_Timer.After(3, function() if not YB.InCombat() then ReloadUI() end end) end
  return true, msg
end

---------------------------------------------------------------- deshacer
function CPT:Undo()
  if YB.InCombat() then return false, "Sal del combate primero." end
  local g = data()
  local b = g.cpt
  if not (b and b.binds) then return false, "No hay ninguna prueba que deshacer." end
  local c = ctx()
  for k in pairs(b.binds) do
    SetBinding(k, nil)
    if c then SetBinding(k, nil, c) end
  end
  for k, rec in pairs(b.binds) do
    if rec then
      if rec.def ~= "" then
        local dc = C_KeyBindings and C_KeyBindings.GetBindingContextForAction and C_KeyBindings.GetBindingContextForAction(rec.def)
        SetBinding(k, rec.def, dc)
      end
      if rec.pad ~= "" and c then SetBinding(k, rec.pad, c) end
    end
  end
  for n, v in pairs(b.cvars or {}) do if n ~= "synchronizeBindings" then pcall(YB.SetCVar, n, v) end end
  SaveBindings(b.set or GetCurrentBindingSet())
  -- la sincronización vuelve al final, con tus teclas de antes ya guardadas
  pcall(YB.SetCVar, "synchronizeBindings", (b.cvars and b.cvars.synchronizeBindings ~= "") and b.cvars.synchronizeBindings or "1")
  if C_AddOns then
    if C_AddOns.EnableAddOn then pcall(C_AddOns.EnableAddOn, "EasyController") end
    if C_AddOns.DisableAddOn then for _, n in ipairs(CP_ADDONS) do pcall(C_AddOns.DisableAddOn, n) end end
  end
  g.cpt = nil
  if C_Timer and C_Timer.After then C_Timer.After(3, function() if not YB.InCombat() then ReloadUI() end end) end
  return true, "Todo como antes de la prueba: tus teclas, Easy Controller activado y ConsolePort desactivado. Se recarga en 3 s."
end

-- /yag cp  y  /yag sincp  (por si la ventana no se puede abrir)
function CPT:Slash(arg)
  local ok, msg
  if arg == "cpprep" then ok, msg = self:Prepare() elseif arg == "cp" then ok, msg = self:Apply() elseif arg == "sincp" then ok, msg = self:Undo() else return false end
  YB.Tell(msg or "")
  return true
end
