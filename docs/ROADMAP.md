# Roadmap

The full plan lives in the doc "YagriverBinds: PC + Moonlight edition plan".

1. Repository and YB Probe (PC): what Forever does on each pad combination, whether YB can take it over,
   chat from secure buttons, Edit Mode layouts, screen sizes. Gate: final combinations fixed.
2. PC edition core: modes PC / Switch with Auto, per-mode settings, panel, weapon set keys, override
   bindings, Windows installer. Gate: clean mode switches, nothing changes on the Deck.
3. Switch wheels: mockup, then Forms (R1 + R2), Emergencies (L1 + R2), Utility and chat (R1 + L2), and a
   Pad map tab. Gate: wheels work in combat over Moonlight.
4. Deck edition 6.0: override bindings with clean-up, controller toggle via the interface-style setting,
   mode re-applied at login, named layouts. Installed in the same round as phase 2.

Rules kept: installers delete only this project's files; no mouseover on emergencies; no /cancelform;
weapon swaps manual; mockups first; restart Steam after a Deck install.

## Probe results (2026-11-22, PC desk and Switch over Moonlight)

- Screens: desk 3440x1440 (ratio 2.39), Switch stream 1920x1080 (1.78). WoW follows the virtual display.
- Both used UI scale 0.85: per-mode scale is needed.
- Sync is on (synchronizeBindings 1, synchronizeConfig 1): all 25 Deck keys and 25 YB macros are on the PC.
- Edit Mode: only the Deck's layouts exist; the Switch used "SteamDeck at dock 1080".
- Forever's pad bindings sit in their own context (GamepadModeInGameCore), the same on every modifier:
  face and D-pad = gamepad action buttons, LB/RB = target modifiers, LT/RT = bar modifiers,
  L3 = autorun, R3 = ping, Select = UI focus, Start = radial. PADSOCIAL arrived once and is unbound.
- With a trigger held, buttons arrive as the plain key (LT is not Shift in the gamepad UI).
  Overrides on SHIFT-/CTRL-/ALT- combinations never fire; RT as Alt changes nothing.
- A priority override on the plain key catches L1, R1, L3 and R3 on press and release, and the secure
  code sees which triggers are held, also in combat. Taking a button removes its own job.
- The trigger must be pressed first. Chat test: inconclusive (probe bug). Stick read: not tested yet.

## Estado 2026-11-23 (6.1)
- Hecho: dispositivo Steam Deck en el addon único (teclas de la plantilla v5 como override, limpieza de
  las teclas guardadas de la 5.5 desde la Deck, mapa de la Deck), arreglo de Acecho/Carrera/Enfurecer,
  ping con `/aviso`, sin rojo fuera de alcance. La 5.5 queda en la etiqueta `deck-5.5`.
- Pendiente: pestaña "Mapa del mando" (maqueta esperando visto bueno), comprobar A/B en Moonlight y la
  montura de la barra 5 botón 12, subir a GitHub (falta la app de Claude en el repositorio).

## Pendiente: perfiles de pantalla (pedido 2026-12-11)
Hoy YB guarda por modo (PC / Moonlight / Deck / Dock) la escala y el diseño de Edit Mode, con Auto según la
pantalla. Falta:
- Auto apagado de serie: Yago elige el perfil a mano en la pestaña Dispositivo.
- Cuatro perfiles, uno por diseño de Edit Mode: PC 21:9, Switch 16:9, Deck en mano y Deck en el dock.
- Guardar y poner también lo que Edit Mode no mueve: tracker de Questie (TrackerLocation), ventana, barra y
  flecha de Zygor, y qué perfil de Controller Forever ("Mis perfiles": aspecto y posiciones, sin binds;
  cargarlo recarga la interfaz).
- Botón "Guardar como está ahora" por perfil, y la pantalla detectada solo como sugerencia.
- Estado visto en su WTF del 11-12: Moonlight apunta al diseño "Easy Controller" (debería ser "Switch 1080");
  el tracker de Questie (x 2388) y la barra de Zygor (x 2395) están medidos desde la izquierda en el 21:9 y
  en 16:9 quedan fuera de la pantalla.
- Estética: perfil Xaryu en BetterBlizzFrames/Plates; lo de druida (puntos de combo frente a DoTs y sangrados)
  con estilo clásico, nada de perfiles de streamers druidas. Zygor (principal) y Questie conviven, sin solaparse.

### Estado 2026-12-11 (7.1)
- Hecho: diseños de Edit Mode por nombre (7.0), Zygor y rastreador de Questie guardados por modo (7.1).
- Falta: perfil de Controller Forever por pantalla, Auto apagado de serie, botón para borrar diseños,
  y actualizar la pestaña Mapa Deck a los controles de Controller Forever.
