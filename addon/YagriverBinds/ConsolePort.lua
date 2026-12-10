-- Yagriver Binds 6.5 - volver de ConsolePort a la interfaz de mando de Forever.
--
-- ConsolePort (y su import) dejó teclas del mando en el contexto normal, cambió los modificadores
-- (ZL Mayús, ZR Ctrl, L Alt) y YB 6.4 pudo quitar teclas del contexto de mando de Forever.
-- Esto lo deja exactamente como estaba antes de ConsolePort, según tu YBProbe del 22/11:
--   * contexto normal: ninguna tecla del mando;
--   * contexto de mando (GamepadModeInGameCore): las 128 de serie de Forever;
--   * GamePadEmulateShift = ZL, GamePadEmulateCtrl = L, Alt nada, toque 350 ms.
-- Se hace solo al entrar, con ConsolePort ya desactivado, si queda rastro suyo (o si lo pides).
local ADDON, YB = ...
local REV = {}
YB.CPX = REV

local CP_ADDONS = { "ConsolePort", "ConsolePort_Bar", "ConsolePort_Cursor", "ConsolePort_Keyboard",
  "ConsolePort_Menu", "ConsolePort_Rings", "ConsolePort_Target", "ConsolePort_World", "ConsolePort_Config" }
local PAD_KEYS = { "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT",
  "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK",
  "PADBACK", "PADFORWARD", "PADSOCIAL", "PADSYSTEM", "PADPADDLE1", "PADPADDLE2", "PADPADDLE3", "PADPADDLE4" }
local PREFIXES = { "", "SHIFT-", "CTRL-", "ALT-", "CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "ALT-CTRL-SHIFT-" }
-- Forever de serie (YBProbe 22/11): cada botón hace lo mismo con cualquier modificador
YB.FOREVER_PAD = {
  PAD1 = "GAMEPADACTIONBUTTON8", PAD2 = "GAMEPADACTIONBUTTON7", PAD3 = "GAMEPADACTIONBUTTON5", PAD4 = "GAMEPADACTIONBUTTON6",
  PADDUP = "GAMEPADACTIONBUTTON2", PADDRIGHT = "GAMEPADACTIONBUTTON3", PADDDOWN = "GAMEPADACTIONBUTTON4", PADDLEFT = "GAMEPADACTIONBUTTON1",
  PADLSHOULDER = "GAMEPADLEFTTARGETMODIFIER", PADRSHOULDER = "GAMEPADRIGHTTARGETMODIFIER",
  PADLTRIGGER = "GAMEPADLEFTMOD", PADRTRIGGER = "GAMEPADRIGHTMOD",
  PADLSTICK = "TOGGLEAUTORUN", PADRSTICK = "TOGGLEPINGSYSTEM", PADBACK = "TOGGLEUIFOCUS", PADFORWARD = "OPENRADIAL",
}
YB.FOREVER_CVARS = { GamePadEmulateShift = "PADLTRIGGER", GamePadEmulateCtrl = "PADLSHOULDER",
  GamePadEmulateAlt = "none", GamePadEmulateTapWindowMs = "350" }

local function ctx() return Enum and Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore end
local function getCVar(n) local ok, v = pcall(YB.GetCVar, n) return ok and v or nil end

function REV.Loaded() return YB.IsLoaded("ConsolePort") and true or false end

-- Qué falta para estar como Forever de serie. Forever no deja poner algunas acciones (Correr auto. en L3)
-- en el contexto de mando desde un addon: entonces vale tenerla en el contexto normal, que hace lo mismo.
local function keyOK(k, want, c)
  local def = GetBindingAction(k, false) or ""
  local pad = c and (GetBindingAction(k, false, c) or "") or ""
  want = want or ""
  if want == "" then return def == "" and pad == "", def, pad end
  return (pad == want and def == "") or (pad == "" and def == want), def, pad
end

function REV.Differences()
  local c, out = ctx(), {}
  for _, key in ipairs(PAD_KEYS) do
    for _, pre in ipairs(PREFIXES) do
      local k = pre .. key
      local want = c and YB.FOREVER_PAD[key] or nil
      local ok, def, pad = keyOK(k, want, c)
      if not ok then
        out[#out + 1] = k .. " = " .. (pad ~= "" and pad or def ~= "" and def or "nada") .. (want and (" (de serie: " .. want .. ")") or "")
      end
    end
  end
  -- (con Controller Forever los modificadores son cosa suya: L deja de ser Ctrl)
  if not YB.IsLoaded("ControllerForever") then
    for n, v in pairs(YB.FOREVER_CVARS) do
      if getCVar(n) ~= nil and getCVar(n) ~= v then out[#out + 1] = n .. " = " .. tostring(getCVar(n)) end
    end
  end
  return out
end

function REV:Restore()
  if YB.InCombat() then return false, "Sal del combate primero." end
  if REV.Loaded() then return false, "ConsolePort sigue activado: /yag forever lo desactiva y recarga." end
  local c = ctx()
  local before = #REV.Differences()
  for _, key in ipairs(PAD_KEYS) do
    for _, pre in ipairs(PREFIXES) do
      local k = pre .. key
      local want = c and YB.FOREVER_PAD[key] or nil
      if c and (GetBindingAction(k, false, c) or "") ~= (want or "") then SetBinding(k, want, c) end
      -- si Forever no la acepta en el contexto de mando, al normal
      local inPad = c and want and GetBindingAction(k, false, c) == want
      local normal = (want and not inPad) and want or nil
      if (GetBindingAction(k, false) or "") ~= (normal or "") then SetBinding(k, normal) end
    end
  end
  if not YB.IsLoaded("ControllerForever") then
    for n, v in pairs(YB.FOREVER_CVARS) do if getCVar(n) ~= nil and getCVar(n) ~= v then pcall(YB.SetCVar, n, v) end end
  end
  if before > 0 then SaveBindings(GetCurrentBindingSet()) end
  YB:Global().revertCP = nil
  local left = REV.Differences()
  if #left > 0 then return false, ("Quedan %d cosas distintas de Forever de serie: %s"):format(#left, table.concat(left, "; ", 1, math.min(3, #left))) end
  return true, before > 0 and ("Mando como Forever de serie otra vez (%d cosas devueltas)."):format(before) or "El mando ya estaba como Forever de serie."
end

-- /yag forever: desactiva ConsolePort, recarga y al entrar lo devuelve todo
function REV:Start()
  if YB.InCombat() then return false, "Sal del combate primero." end
  YB:Global().revertCP = true
  if REV.Loaded() then
    if C_AddOns and C_AddOns.DisableAddOn then for _, n in ipairs(CP_ADDONS) do pcall(C_AddOns.DisableAddOn, n) end end
    if C_Timer and C_Timer.After then C_Timer.After(2, function() if not YB.InCombat() then ReloadUI() end end) end
    return true, "ConsolePort desactivado. Se recarga en 2 s y al entrar YB devuelve el mando a Forever de serie."
  end
  return self:Restore()
end

-- Al entrar: si ConsolePort ya no está y queda rastro suyo, devolverlo solo
function REV:OnLogin()
  local g = YB:Global()
  if REV.Loaded() then
    if g.revertCP then YB.Tell("|cffffff00ConsolePort sigue activado.|r Desactívalo en la lista de addons (o /yag forever) y entra otra vez.") end
    return
  end
  local trace = 0
  for k, v in pairs(YB.CP_PROFILE and YB.CP_PROFILE.binds or {}) do if GetBindingAction(k, false) == v then trace = trace + 1 end end
  if not g.revertCP and trace < 5 then return end
  local ok, msg = self:Restore()
  YB.Tell((ok and "" or "|cffffff00") .. msg .. (ok and "" or "|r"))
end

function REV:Slash(arg)
  if arg == "forever" then local _, msg = self:Start(); YB.Tell(msg); return true end
  return false
end
