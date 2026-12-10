# Yagriver Binds 6 (un addon para PC y Steam Deck)

## 6.3 — 2026-12-10
- Prueba de ConsolePort (solo PC, pestaña "Prueba CP", /yag cpprep, /yag cp, /yag sincp):
  copia de todas las teclas del mando (contexto normal y de mando de Forever) y de las opciones antes
  de instalar ConsolePort; sincronización de teclas apagada; ZL = Mayús, ZR = Ctrl, L1 = Alt con toque
  (0,3 s) = aliado, R1 = enemigo, L1 + A Fuego lunar, L1 + B Rejuvenecimiento en ti, anillo en ZL + ZR + Y
  apuntado con el stick derecho, R1 confirma. Deshacer lo devuelve todo y vuelve a Easy Controller.
- "Addons que chocan" solo avisa si un addon de mando y Easy Controller están activados a la vez.

## 6.2 — 2026-11-30
- Ruedas según lo que Yago montó a mano (IDs sacados de su EasyController.lua):
  Emergencias con Ping, Recrecimiento en ti (nueva macro YB Regrowth Self) e Hibernar;
  Utilidad mini de stick con pociones fijas, Claro de la Luna, Ping → Huracán, venda, menú YB y piedra;
  Habilidades con Marca de lo salvaje, Revivir, bebida, Renacer, Espinas, Hibernar → Calmar animal, comida, Hibernar.
- Huecos "first": la primera opción que conozcas (Huracán, Calmar animal), puesta sola al aprenderla.
- La sincronización de rangos solo toca huecos que siguen siendo de YB: lo cambiado a mano se queda.
- L2 + R2 + cruceta: utilizables (arriba), consumibles (abajo), frases típicas (izquierda).
- Borradas las macros YB EC Frases / Consum / Usables / Ajustes. En la Deck, "Chat + Prof." pulsa
  directamente el botón de frases de Easy Controller.
- Easy Controller 1.25+: ocultar errores son dos opciones (texto y voz); 1.27 leída.

## 6.1.1 — 2026-11-25
- Easy Controller de otra versión: ya no bloquea "Preparar", solo avisa (en naranja en la pestaña y
  en el mensaje). Si Easy Controller falla a medias, YB lo dice y deja Deshacer disponible.
- Solo se niega si faltan las funciones que usa YB.
- En la Deck la vista previa nombra los botones de la Deck (L2 + R2 + A...).

## 6.1 — 2026-11-23
- Steam Deck como dispositivo: modos Deck y Dock (escala, diseño, aviso e interfaz de mando por modo),
  las 24 teclas de la plantilla de Steam v5 como override bindings (no se guardan ni viajan al PC),
  pestaña "Mapa de la Deck" (Normal, Mantener R5, L2 + R2, Juego Ciudad).
- En la Deck, una vez: quita las teclas que guardaba la 5.5 (solo si siguen siendo de la 5.5) y deja
  lo que había antes. Ajustes de la 5.5 copiados a Deck/Dock (los originales se quedan).
- "Chat + Prof." de la plantilla abre las frases de Easy Controller; "YB menu" abre YB.
- Macros Gato + Acecho, Gato + Carrera, Oso + Enfurecer: `/cast [noform:N] Forma; Extra`
  (en Forever `!Forma` volvía a lanzar la forma). Se reescriben al cambiar las formas.
- Ping con el comando del idioma del cliente (`/aviso` en español).
- Easy Controller: sin rojo fuera de alcance (se apaga otra vez al entrar); punto OLED también en la Deck.

## 6.0 — 2026-11-22
- Un solo addon; dispositivo PC con modos PC y Moonlight; armas; "Preparar Easy Controller".
