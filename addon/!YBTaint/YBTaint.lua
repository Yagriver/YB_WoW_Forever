-- !YB Taint: el "!" hace que cargue antes que los demás addons, así ve también lo que pasa al cargar.
-- Apunta cada acción que WoW bloquea (qué addon, qué función) y los errores Lua, en YBTaintLog.
-- /ybtaint muestra lo apuntado; /ybtaint borrar lo vacía.
local MAX = 40
local seen = {}
local function add(kind, a, b)
  YBTaintLog = YBTaintLog or {}
  local line = ("%s  %s: %s%s"):format(date("%H:%M:%S"), kind, tostring(a), b and (" -> " .. tostring(b)) or "")
  table.insert(YBTaintLog, line)
  while #YBTaintLog > MAX do table.remove(YBTaintLog, 1) end
  local key = kind .. tostring(a) .. tostring(b)
  if not seen[key] then
    seen[key] = true
    print("|cffff8040YB Taint:|r " .. kind .. ": |cffffffff" .. tostring(a) .. "|r" .. (b and (" -> |cffffff00" .. tostring(b) .. "|r") or ""))
  end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_ACTION_FORBIDDEN")
f:RegisterEvent("ADDON_ACTION_BLOCKED")
f:RegisterEvent("MACRO_ACTION_FORBIDDEN")
f:RegisterEvent("MACRO_ACTION_BLOCKED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, a, b)
  if event == "PLAYER_LOGIN" then
    YBTaintLog = YBTaintLog or {}
    table.insert(YBTaintLog, date("%Y-%m-%d %H:%M:%S") .. "  ---- entrada ----")
    return
  end
  local kind = (event:find("FORBIDDEN") and "PROHIBIDO" or "BLOQUEADO") .. (event:find("MACRO") and " (macro)" or "")
  add(kind, a, b)
end)

-- errores Lua: se apuntan y se pasan al gestor de siempre
local old = geterrorhandler and geterrorhandler()
if seterrorhandler and old then
  seterrorhandler(function(msg, ...)
    pcall(add, "ERROR LUA", (tostring(msg):gsub("\n.*", "")))
    return old(msg, ...)
  end)
end

SLASH_YBTAINT1 = "/ybtaint"
SlashCmdList["YBTAINT"] = function(arg)
  if arg == "borrar" then YBTaintLog = {} wipe(seen) print("YB Taint: registro vacío.") return end
  YBTaintLog = YBTaintLog or {}
  print("|cffff8040YB Taint:|r " .. #YBTaintLog .. " líneas:")
  for i = math.max(1, #YBTaintLog - 20), #YBTaintLog do print("  " .. YBTaintLog[i]) end
end
