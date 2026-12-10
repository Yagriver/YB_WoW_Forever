-- Yagriver Binds 6 - datos: dispositivos, hechizos, teclas de la Deck, ruedas de Easy Controller.
local _, YB = ...

-- Dispositivos y sus modos. Cada máquina guarda el suyo en sus propios archivos.
YB.DEVICES = {
  pc   = { name = "PC",         modes = { "pc", "moonlight" } },
  deck = { name = "Steam Deck", modes = { "deck", "dock" } },
}
YB.MODE_NAMES = { pc = "PC", moonlight = "Moonlight", deck = "Deck", dock = "Dock" }
-- InputDeviceInterfaceStyle: 0 teclado y ratón, 1 interfaz de mando
YB.MODE_STYLE = { pc = "0", moonlight = "1", deck = "1", dock = "0" }
YB.HINT_DEFAULTS = {
  pc = { scale = 1.0, x = 0.5, y = 5 / 6 }, moonlight = { scale = 1.3, x = 0.5, y = 5 / 6 },
  deck = { scale = 1.7, x = 0.5, y = 5 / 6 }, dock = { scale = 1.2, x = 0.5, y = 5 / 6 },
}

-- Hechizos (ids: mejor versión primero; el rango más alto que conozcas se busca por el nombre)
YB.SPELL = {
  cat = { 768 }, bear = { 9634, 5487 }, aquatic = { 1066 }, travel = { 783 },
  prowl = { 5215 }, dash = { 1850 }, enrage = { 5229 },
  innervate = { 29166 }, barkskin = { 22812 }, grasp = { 16689 }, rejuv = { 774 }, rebirth = { 20484 },
  removeCurse = { 2782 }, poison = { 2893, 8946 }, motw = { 1126 },
  regrowth = { 8936 }, healingTouch = { 5185 },
  wrath = { 5176 }, moonfire = { 8921 }, roots = { 339 }, faerieFire = { 770 }, thorns = { 467 }, moonglade = { 18960 },
  hibernate = { 2637 }, soothe = { 2908 }, hurricane = { 16914 }, revive = { 437138 },
  -- gato
  claw = { 1082 }, rake = { 1822 }, shred = { 5221 }, rip = { 1079 }, bite = { 22568 }, tigersFury = { 5217 },
  cower = { 8998 }, ravage = { 6785 }, pounce = { 9005 }, trackHumanoids = { 5225 }, faerieFeral = { 16857 },
  -- oso
  maul = { 6807 }, swipe = { 779 }, growl = { 6795 }, demoRoar = { 99 }, bash = { 5211 },
  frenziedRegen = { 22842 }, challengingRoar = { 5209 }, feralCharge = { 16979 },
  -- forma normal
  starfire = { 2912 }, insectSwarm = { 5570 }, tranquility = { 740 },
}
-- Formas donde va el arma feral (Oso, Oso temible, Gato): para el aviso de arma
YB.feralForms = { 5487, 9634, 768 }

-- Teclas que la Deck 5.x guardaba y que el servidor de Blizzard copia al PC (pestaña Comprobar)
YB.deckKeys = {
  "F1", "F2", "F3", "SHIFT-F1", "SHIFT-F2", "SHIFT-F3",
  "CTRL-F1", "CTRL-F2", "CTRL-F3", "CTRL-F4", "CTRL-F5", "CTRL-F6", "CTRL-F7", "CTRL-F8", "CTRL-F9", "CTRL-F10",
  "CTRL-SHIFT-F5", "CTRL-SHIFT-F6", "CTRL-SHIFT-F11", "CTRL-SHIFT-F12",
  "CTRL-SHIFT-1", "CTRL-SHIFT-2", "CTRL-SHIFT-3", "CTRL-SHIFT-4", "CTRL-SHIFT-5",
}
-- Addons de mando que se pelearían con Easy Controller por los mismos botones
YB.controllerAddons = { "ControllerForever", "ForeverControllerTweaks", "ImprovedForever", "ConsolePort" }

-- Ruedas de Easy Controller (ver EasyController.lua). Botones por posición en la barra del mando:
-- A abajo, X izquierda, Y arriba, B derecha (los nombres de la Deck).
-- Huecos en el orden de Easy Controller: 1 arriba y luego en el sentido de las agujas del reloj
-- (arriba-der., der., abajo-der., abajo, abajo-izq., izq., arriba-izq.).
--   { "spell", clave de YB.SPELL } | { "macro", nombre } | { "item", id } | { "mount" }
--   { "first", opción, opción... }: la primera que conozcas (para hechizos que aún no tienes)
-- Los hechizos van siempre al rango más alto que conozcas.
YB.EC_WHEELS = {
  { name = "YB Emergencias", input = "A", layer = "LTRT", style = "stick", slots = {
    { "spell", "innervate" }, { "spell", "barkskin" }, { "spell", "grasp" }, { "macro", "YB Ping" },
    { "macro", "YB Regrowth Self" }, { "spell", "removeCurse" }, { "spell", "poison" }, { "spell", "hibernate" } } },
  { name = "YB Formas", input = "X", layer = "LTRT", style = "stick", slots = {
    { "spell", "cat" }, { "macro", "YB Cat Prowl" }, { "macro", "YB Cat Dash" }, { "spell", "bear" },
    { "macro", "YB Bear Enrage" }, { "macro", "YB Travel" }, { "macro", "YB Caster Set" }, { "macro", "YB Feral Set" } } },
  { name = "YB Utilidad", input = "Y", layer = "LTRT", style = "stick", slots = {
    { "item", 1710 },                                  -- Poción de curación superior
    { "spell", "moonglade" },
    { "first", { "spell", "hurricane" }, { "macro", "YB Ping" } },   -- Huracán cuando lo aprendas
    { "item", 3531 },                                  -- Venda de lana pesada
    { "item", 3385 },                                  -- Poción de maná inferior
    { "macro", "YB Ajustes" },
    { "item", 2459 },                                  -- Poción de velocidad
    { "item", 6948 } } },                              -- Piedra de hogar
  { name = "YB Habilidades", input = "B", layer = "LTRT", style = "stick", slots = {
    { "spell", "motw" }, { "spell", "revive" }, { "item", 1708 },       -- Néctar dulce
    { "spell", "rebirth" }, { "spell", "thorns" },
    { "first", { "spell", "soothe" }, { "spell", "hibernate" } },        -- Calmar animal cuando lo compres
    { "item", 2687 },                                                    -- Costillas de cerdo secas
    { "spell", "hibernate" } } },
}
-- Ruedas de serie de Easy Controller en L2 + R2 + cruceta
YB.EC_BUILTIN = {
  { input = "UP", layer = "LTRT", action = "wheel:usable", name = "Rueda de objetos utilizables" },
  { input = "DOWN", layer = "LTRT", action = "wheel:consumables", name = "Rueda de consumibles" },
  { input = "LEFT", layer = "LTRT", action = "wheel:phrases", name = "Frases típicas" },
}
-- Modo sanador en R3: cada capa abre la rueda del grupo con ese hechizo
YB.EC_PARTY = {
  { input = "R3", layer = "",     spell = "rejuv" },
  { input = "R3", layer = "LT",   spell = "regrowth" },
  { input = "R3", layer = "RT",   spell = "healingTouch" },
  { input = "R3", layer = "LTRT", spell = "rebirth" },
}
YB.EC_TESTED = { ["1.24"] = true, ["1.27"] = true }   -- versiones de Easy Controller cuyo código he leído

-- Perfil de ConsolePort (6.4): lo mismo que trae el texto para importar (tools/cp_profile.py).
-- '' solo · SHIFT- = ZL · CTRL- = ZR · CTRL-SHIFT- = ZL + ZR · ALT- = L (mantenido; un toque de L apunta)
-- Los botones repiten tus teclas del teclado: A = Q, X = E, cruceta = 1-4, ZL + B = 5...
do
  local AB = function(i) return "ACTIONBUTTON" .. i end
  local M1 = function(i) return "MULTIACTIONBAR1BUTTON" .. i end
  local M2 = function(i) return "MULTIACTIONBAR2BUTTON" .. i end
  local RING = function(n) return "CLICK ConsolePortUtilityToggle:" .. n end
  local rows = {
    PAD1      = { "JUMP",           AB(7),  M1(3),  RING("Emergencias"), M1(11) },
    PAD3      = { "INTERACTTARGET", AB(8),  M1(4),  RING("Formas"),      M1(12) },
    PAD4      = { AB(2),            AB(9),  M1(5),  RING("Utilidad"),    M2(1) },
    PAD2      = { AB(1),            AB(10), M1(6),  RING("Habilidades"), M2(2) },
    PADDUP    = { AB(3),            AB(11), M1(7),  RING("LeftButton"),  M2(3) },
    PADDRIGHT = { AB(4),            AB(12), M1(8),  M2(7),               M2(4) },
    PADDDOWN  = { AB(5),            M1(1),  M1(9),  M2(8),               M2(5) },
    PADDLEFT  = { AB(6),            M1(2),  M1(10), M2(10),              M2(6) },
  }
  local pre = { "", "SHIFT-", "CTRL-", "CTRL-SHIFT-", "ALT-" }
  local binds = {
    PADLSHOULDER = "TARGETNEARESTFRIEND", PADRSHOULDER = "TARGETNEARESTENEMY",
    PADLSTICK = "TOGGLEAUTORUN", PADRSTICK = "CLICK ConsolePortRaidCursorToggle:LeftButton",
    PADFORWARD = "TOGGLEGAMEMENU", PADBACK = "CLICK ConsolePortCursor:LeftButton",
  }
  for btn, row in pairs(rows) do for i, p in ipairs(pre) do binds[p .. btn] = row[i] end end
  YB.CP_PROFILE = {
    binds = binds,
    cvars = { GamePadEmulateShift = "PADLTRIGGER", GamePadEmulateCtrl = "PADRTRIGGER",
      GamePadEmulateAlt = "PADLSHOULDER", GamePadEmulateTapWindowMs = "300", SoftTargetInteract = "3" },
    rings = { "Emergencias", "Formas", "Utilidad", "Habilidades" },
  }
end

-- Controller Forever (6.7): R mantenido = ataque de cada forma; L mantenido = equilibrio y curas en todas.
-- Páginas de "mantener" de Controller Forever: botones A (abajo) B (derecha) X (izquierda) Y (arriba),
-- cruceta Up / Right / Down / Left, L3, R3. "none" = forma normal, y lo que una forma deja vacío.
-- Acechar (prowl) deja vacío lo que no pone: usa lo de gato.
YB.CF_HOLD = {
  rbhold = {
    none  = { A = "wrath", X = "moonfire", Y = "starfire", B = "roots",
              Up = "faerieFire", Right = "hibernate", Down = "insectSwarm", Left = "soothe" },
    cat   = { A = "claw", X = "rake", Y = "rip", B = "bite",
              Up = "shred", Right = "tigersFury", Down = "cower", Left = "faerieFeral", L3 = "dash", R3 = "trackHumanoids" },
    prowl = { A = "ravage", X = "pounce", Y = "shred", B = "dash" },
    bear  = { A = "maul", X = "swipe", Y = "demoRoar", B = "growl",
              Up = "bash", Right = "enrage", Down = "frenziedRegen", Left = "challengingRoar", L3 = "feralCharge" },
  },
  lbhold = {
    none  = { A = "healingTouch", X = "rejuv", Y = "regrowth", B = "barkskin",
              Up = "moonfire", Right = "faerieFire", Left = "roots", Down = "innervate", L3 = "tranquility", R3 = "removeCurse" },
  },
}
