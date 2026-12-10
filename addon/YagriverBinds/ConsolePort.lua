-- Yagriver Binds 6.4 - ConsolePort en Forever: limpiar lo que choca y comprobar el perfil.
--
-- Lo que hay debajo (leído en el código de ConsolePort 3.3.22):
--  * Forever guarda las teclas de su modo mando en un contexto aparte (GamepadModeInGameCore).
--    ConsolePort activa ese contexto siempre, también con la "IU para mandos" apagada.
--  * Las teclas de ese contexto (GAMEPADACTIONBUTTON1-8, GAMEPADLEFTMOD, OPENRADIAL...) pulsan la
--    barra de mando de Blizzard, que ConsolePort_Bar esconde desde un addon. Pulsar una barra escondida
--    así acaba en "ConsolePort se ha bloqueado de una acción..." (UseAction, SetPreferredGamepadInteractTarget).
--  * Encender la IU para mandos vuelve a poner esas teclas de Blizzard en los botones sin modificador.
-- Por eso, con ConsolePort cargado y la IU para mandos apagada, YB quita al entrar las de ese contexto
-- que chocan: las que pulsan la barra de Blizzard y las que caen en una combinación que ya es tuya.
local ADDON, YB = ...
local CPX = {}
YB.CPX = CPX

local PAD_KEYS = { "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT",
  "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK",
  "PADBACK", "PADFORWARD", "PADSOCIAL", "PADSYSTEM", "PADPADDLE1", "PADPADDLE2", "PADPADDLE3", "PADPADDLE4" }
local PREFIXES = { "", "SHIFT-", "CTRL-", "ALT-", "CTRL-SHIFT-", "ALT-SHIFT-", "ALT-CTRL-", "ALT-CTRL-SHIFT-" }

local function ctx() return Enum and Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore end
local function getCVar(n) local ok, v = pcall(YB.GetCVar, n) return ok and v or nil end

function CPX.Loaded() return YB.IsLoaded("ConsolePort") and true or false end

-- ¿Está encendida la "Habilitar IU para mandos (beta)" de Forever?
function CPX.NativeUI()
  if InputUtil and InputUtil.IsGamepadUIEnabled then
    local ok, on = pcall(InputUtil.IsGamepadUIEnabled)
    if ok then return on and true or false end
  end
  return YB:InterfaceStyle() == "1"
end

-- Acciones que solo funcionan con la IU para mandos (pulsan la barra de mando de Blizzard)
local UI_ONLY = { GAMEPADLEFTMOD = true, GAMEPADRIGHTMOD = true, OPENRADIAL = true, TOGGLEUIFOCUS = true }
local function clashes(key, action)
  if not action or action == "" then return false end
  if action:match("^GAMEPADACTIONBUTTON") or UI_ONLY[action] then return true end
  local mine = GetBindingAction(key, false)          -- la misma combinación ya tiene una tecla tuya
  return mine ~= nil and mine ~= ""
end

-- Teclas de Blizzard en el contexto del modo mando que chocan con ConsolePort
-- (las demás, como el panel de talentos en el botón Home, se quedan)
function CPX.Leftovers()
  local c, out = ctx(), {}
  if not c then return out end
  for _, key in ipairs(PAD_KEYS) do
    for _, pre in ipairs(PREFIXES) do
      local k = pre .. key
      if clashes(k, GetBindingAction(k, false, c)) then out[#out + 1] = k end
    end
  end
  return out
end

-- Quitar las que chocan. Solo con ConsolePort cargado, la IU para mandos apagada y fuera de combate.
function CPX:Sweep()
  if YB.InCombat() then return false, "Sal del combate primero." end
  if not CPX.Loaded() then return false, "ConsolePort no está cargado." end
  if CPX.NativeUI() then return false, "Apaga antes 'Habilitar IU para mandos (beta)' (Esc > Opciones > Mando)." end
  local c = ctx()
  if not c then return true, "Este cliente no tiene contexto de mando: nada que quitar.", 0 end
  local keys = CPX.Leftovers()
  for _, k in ipairs(keys) do SetBinding(k, nil, c) end
  if #keys > 0 then SaveBindings(GetCurrentBindingSet()) end
  local left = #CPX.Leftovers()
  if left > 0 then return false, ("Quedan %d teclas de Blizzard que no he podido quitar."):format(left), #keys - left end
  return true, ("Quitadas %d teclas del modo mando de Blizzard."):format(#keys), #keys
end

-- Comprobación completa. Devuelve líneas para la ventana y el chat.
function CPX:Check()
  local P, lines, bad = YB.CP_PROFILE, {}, 0
  local function add(ok, text) lines[#lines + 1] = (ok and "|cff40ff40OK|r  " or "|cffff4040MAL|r  ") .. text; if not ok then bad = bad + 1 end end
  add(CPX.Loaded(), "ConsolePort cargado")
  local native = CPX.NativeUI()
  add(not native, native and "IU para mandos (beta) ENCENDIDA: apágala en Esc > Opciones > Mando" or "IU para mandos (beta) apagada")
  local left = CPX.Leftovers()
  add(#left == 0, #left == 0 and "Sin teclas de Blizzard por encima" or
    ("%d teclas de Blizzard por encima (%s...): botón 'Quitar teclas de Blizzard'"):format(#left, table.concat(left, ", ", 1, math.min(3, #left))))
  local cvBad = {}
  for n, v in pairs(P.cvars) do
    if n ~= "SoftTargetInteract" and getCVar(n) ~= v then cvBad[#cvBad + 1] = n .. "=" .. tostring(getCVar(n)) end
  end
  add(#cvBad == 0, #cvBad == 0 and "ZL = Mayús, ZR = Ctrl, L = Alt, toque 0,3 s" or ("Modificadores distintos: " .. table.concat(cvBad, ", ")))
  local n, ok, wrong = 0, 0, {}
  for k, v in pairs(P.binds) do
    n = n + 1
    local a = GetBindingAction(k, false) or ""
    if a == v then ok = ok + 1 else wrong[#wrong + 1] = k .. " = " .. (a == "" and "nada" or a) end
  end
  table.sort(wrong)
  add(ok == n, ("Perfil: %d de %d combinaciones como el import"):format(ok, n) ..
    (#wrong > 0 and (" (distintas: " .. table.concat(wrong, "; ", 1, math.min(4, #wrong)) .. (#wrong > 4 and "; ..." or "") .. ")") or ""))
  return bad == 0, lines, wrong
end

function CPX:Report()
  local allOK, lines, wrong = self:Check()
  YB.Tell(allOK and "ConsolePort: todo en orden." or "ConsolePort: hay cosas que no cuadran:")
  for _, l in ipairs(lines) do print("   " .. l) end
  if #wrong > 4 then for i = 5, #wrong do print("      " .. wrong[i]) end end
  return allOK
end

-- Al entrar: si ConsolePort está y la IU para mandos está apagada, fuera las teclas de Blizzard.
function CPX:OnLogin()
  if not CPX.Loaded() then return end
  if CPX.NativeUI() then
    YB.Tell("|cffffff00ConsolePort necesita 'Habilitar IU para mandos (beta)' APAGADA|r (Esc > Opciones > Mando). " ..
      "Con ella encendida salen los avisos de 'bloqueado'.")
    return
  end
  local ok, msg, n = self:Sweep()
  if (n or 0) > 0 or not ok then YB.Tell("ConsolePort: " .. msg) end
end

function CPX:Slash(arg)
  if arg == "cp" then self:Report() return true end
  if arg == "cplimpiar" then local _, msg = self:Sweep(); YB.Tell(msg); return true end
  return false
end
