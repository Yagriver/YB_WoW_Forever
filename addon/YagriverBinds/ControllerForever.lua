-- Yagriver Binds 6.8 - qué addon de mando usas: Controller Forever o Easy Controller.
-- Tu configuración de Controller Forever vive en su propio archivo (WTF/.../SavedVariables/ControllerForever.lua):
-- YB ya no le pone ni le quita nada. Solo cambia de un addon al otro, para volver atrás si algo va mal:
--   "Usar Controller Forever"   activa todos sus módulos, desactiva Easy Controller y recarga;
--   "Volver a Easy Controller"  lo contrario. Tus ajustes de los dos se quedan guardados.
local ADDON, YB = ...
local CF = {}
YB.CF = CF

local function allAddons()
  local out = {}
  local n = (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()) or (GetNumAddOns and GetNumAddOns()) or 0
  for i = 1, n do
    local name = (C_AddOns and C_AddOns.GetAddOnInfo and C_AddOns.GetAddOnInfo(i)) or (GetAddOnInfo and GetAddOnInfo(i))
    if type(name) == "string" then out[#out + 1] = name end
  end
  return out
end
-- Controller Forever y sus módulos (ControllerForever_Bags, _Quests...): los que tengas instalados
function CF.Modules()
  local out = {}
  for _, name in ipairs(allAddons()) do if name:match("^ControllerForever") then out[#out + 1] = name end end
  return out
end
function CF.Installed() return #CF.Modules() > 0 end
function CF.ECInstalled()
  for _, name in ipairs(allAddons()) do if name == "EasyController" then return true end end
  return false
end
function CF:Version()
  local fn = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  local ok, v = pcall(fn or error, "ControllerForever", "Version")
  return ok and v or nil
end
-- Cuál está funcionando ahora: "cf", "ec", "both" o nil
function CF.Current()
  local cf, ec = YB.IsLoaded("ControllerForever"), YB.IsLoaded("EasyController")
  if cf and ec then return "both" end
  return (cf and "cf") or (ec and "ec") or nil
end

local function setAddon(name, on)
  local fn = C_AddOns and (on and C_AddOns.EnableAddOn or C_AddOns.DisableAddOn) or (on and EnableAddOn or DisableAddOn)
  if not fn then return end
  pcall(fn, name)
  local me = UnitName and UnitName("player")
  if me then pcall(fn, name, me) end
end

function CF:Use(which)
  if YB.InCombat() then return false, "Sal del combate primero." end
  if which == "cf" then
    if not CF.Installed() then return false, "Controller Forever no está instalado." end
    for _, n in ipairs(CF.Modules()) do setAddon(n, true) end
    setAddon("EasyController", false)
  else
    if not CF.ECInstalled() then return false, "Easy Controller no está instalado." end
    setAddon("EasyController", true)
    for _, n in ipairs(CF.Modules()) do setAddon(n, false) end
  end
  YB:Global().controller = which
  if C_Timer and C_Timer.After then C_Timer.After(2, function() if not YB.InCombat() then ReloadUI() end end) end
  return true, (which == "cf" and "Controller Forever activado, Easy Controller desactivado."
    or "Easy Controller activado, Controller Forever desactivado.") .. " Se recarga en 2 s."
end

-- L tiene que ser de Controller Forever: él le quita el "Ctrl" del juego. Si algo se lo devuelve, YB se lo quita.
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

function CF:OnLogin()
  -- (la 6.6 / 6.7 ponía cosas en Controller Forever y guardaba copias: ya no se usan)
  YB:DB().cf = nil
  self:FixLeftCtrl()
  if CF.Current() == "both" then
    YB.Tell("|cffffff00Easy Controller y Controller Forever están activados a la vez|r: se pelean por los botones. " ..
      "Elige uno en /yag > Mando.")
    if YB.ShowTab then pcall(YB.ShowTab, "cf") end
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
  if C_Timer and C_Timer.After then C_Timer.After(5, function() CF:OnLogin() end) else CF:OnLogin() end
end)
