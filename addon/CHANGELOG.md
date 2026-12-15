# Yagriver Binds (un addon para PC y Steam Deck)

## 8.0 — 2026-12-15
Steam Deck: los cuatro botones traseros pasan a Controller Forever, con sus capas.
- Plantilla de Steam v7: cada trasero manda una tecla y nada más (L4 F9, R4 F10, L5 F11, R5 F8). Fuera la capa
  R5 y la capa R2 de Steam: Controller Forever lee él mismo L2, R2, L1 y R1, y hace la pulsación larga. Así se
  acaba el problema de R2 + trasero. R2 + tocar el pad derecho = rueda de emergencias (como L2 + pad
  izquierdo = grupo). Regeneración frenética de la rueda pasa de Ctrl+F11 a Ctrl+Mayús+F1 (F8-F11 son de
  Controller Forever con cualquier modificador).
- YB lo prepara en tu Controller Forever una sola vez (ventana al entrar en la Deck, o /yag > Mando >
  Preparar botones traseros), guarda copia y recarga. Deshacer lo deja todo como estaba. Solo toca los
  traseros: tus otros botones, formas, ruedas y pulsaciones largas se quedan igual.
  · Solo: L4 Lechúcico, L5 Viaje / Acuática, R4 Oso nefasto, R5 Gato. Mantener: L5 Diligencia, R4
    Enfurecer, R5 Acechar (te pasa a la forma si no estás en ella).
  · L2: Enervar, Regeneración frenética, Suprimir veneno, Deshacer maldición.
  · R2: lanzador y Lechúcico Huracán, Fuego feérico, Raíces, Hibernar; oso Carga feral, Rugido desafiante,
    Azote, Rugido desmoralizador; gato (y acechando) Carga feral (felino), Furia del tigre, Triturar, Agazapar.
  · L2 + R2: Toque de sanación, Recrecimiento, Rejuvenecimiento y Suprimir veneno al foco (sin foco, a tu
    objetivo o a ti). Sin mouseover ni /cancelform.
  · L1 mantenido: Renacer, Revivir, mejor poción de vida, mejor poción de maná.
  · R1 mantenido: abalorio 1, abalorio 2, mejor comida (mantener: mejor venda), mejor bebida (mantener:
    Claro de la Luna). Las "mejores" son las de Controller Forever: cogen lo mejor que lleves.
  · Hechizos que aún no tienes: ya en su sitio, como macro con su nombre; funcionan al aprenderlos.
- Pielcorteza en la cruceta izquierda del lanzador, sin modificador (y Gracia de la naturaleza en otra
  flecha si no la tenías en la cruceta). Solo en huecos vacíos.
- Mapa Deck: una vista por capa de los traseros (Normal, L2, R2, L2 + R2, L1, R1, Ciudad). Comprobar dice si
  los traseros están listos en Controller Forever (37 de 37).
- Las teclas de la plantilla v6.2 siguen funcionando (por si vuelves a ella), menos las que usaban F8, F10 u
  F11. Sin Controller Forever (Easy Controller de reserva), los traseros de la v7 siguen cambiando de forma.

## 7.2.2 — 2026-12-14
- R2 + L5 seguía poniendo Lechúcico: la capa R2 de la plantilla no se activaba. Plantilla v6.2: R2 activa la
  capa igual que L2 activa la del grupo (que sí funciona), al apretar a medias y a fondo.
- Y por si el juego ya pone Alt solo con R2: Alt+F2 va directo a la macro del Oso (YB Bear), sin depender
  de que la macro de L5 vea el Alt.

## 7.2.1 — 2026-12-14
- Steam Deck, plantilla v6.1: R2 + L5 no ponía el Oso (el Alt que hace R2 dentro del juego no llega a las
  teclas de la plantilla). Ahora R2 a medio apretar activa en Steam una capa "R2" donde L5 manda Alt+F2 de
  verdad. R2 sigue llegando al juego igual (capa R2 de Controller Forever).
- Stick derecho: la plantilla le decía a Steam que saliera por otra salida y movía el ratón. Ahora va
  igual que en la plantilla de mando de Steam: stick derecho de verdad, con R3.

## 7.2 — 2026-12-14
Nivel 40 y equilibrio.
- Steam Deck, L5: Forma de lechúcico lunar; con R2 + L5, Forma de oso nefasto (en la Deck R2 hace de Alt).
  Sin Lechúcico aprendido, L5 sigue siendo Oso. Mantener L5: Enfurecer, como antes.
- Steam Deck, R5 + pad derecho: rueda de emergencias (plantilla de Steam v6) con Estimular, Renacer,
  Piel de corteza, Tranquilidad, Regeneración frenética (pasa a oso primero), Toque de sanación en ti,
  Suprimir veneno, quitar maldición y Nature's Grasp. Fuera Rejuvenecimiento en ti. Estimular y
  Renacer siguen sin mouseover.
- Oso nefasto: al aprenderlo, la Forma de oso desaparece del libro de hechizos. YB cambia "Forma de oso" por
  "Forma de oso nefasto" en tus macros (Bear, Carga, Heal, Stun...), solo ese texto, y te dice cuáles.
- Controller Forever guarda los botones de cada forma con el nombre de la forma y solo reconoce el "Dire"
  inglés: en español, el oso nefasto era otra forma, vacía. El paquete de la Deck trae tu configuración de
  Controller Forever con los botones de oso copiados al oso nefasto, Bear Form cambiada por Dire Bear Form
  en L1 + B y en las barras, y las macros que Controller Forever guarda por dentro corregidas
  (herramienta: tools/cf_direbear.py).

## 7.1 — 2026-12-11
- Zygor y Questie por pantalla. Edit Mode no los mueve y cada uno guarda un solo tamaño y un solo sitio:
  con la escala del PC (0.64) Zygor salía pequeño y con la de la Switch (0.99), enorme. Ahora YB guarda
  por modo el tamaño y el sitio de la guía de Zygor, su flecha y su barra de objetos, y el sitio y
  tamaño del rastreador de Questie, y los pone al empezar ese modo, igual que la escala y el diseño.
- Pestaña Dispositivo, sección "Zygor y Questie": botones − y + para el tamaño de la guía de Zygor
  (se guarda solo), "Guardar como está" (colócalo todo a mano en esa pantalla y pulsa) y "Olvidar".
- Si Zygor o Questie arrancan después que YB, YB espera hasta que tengan sus ventanas. Nunca en combate.
- La ventana de YB es un poco más alta para que quepa todo en la Deck.

## 7.0.1 — 2026-12-11
- Ventana: las pestañas ya no se salen por la derecha. Se reparten el ancho y, si no caben, se encogen.
  "Mapa de la Deck" pasa a "Mapa Deck", y la pestaña Easy Controller solo sale si Easy Controller está
  activado (para volver a él: pestaña Mando).
- Inicio dice qué addon de mando está funcionando (Controller Forever y su versión), en vez de
  "Easy Controller no está activado".

## 7.0 — 2026-12-11
Primera versión de la etapa Controller Forever. Desde la 6.5: fuera ConsolePort; Controller Forever lleva los
botones con tu configuración (perfil principal y de sanador, formas en L1, ataques de cada forma en R2,
rangos bajos fijados), YB deja de tocar la interfaz de mando y la pestaña "Mando" cambia entre Controller
Forever y Easy Controller. Lo nuevo de esta versión:
- Diseños de Edit Mode arreglados. YB suponía 2 diseños predefinidos delante de los tuyos, pero Forever
  tiene más: pedía al juego el diseño de al lado y decía "hecho" aunque no lo estuviera. Ahora busca el
  diseño por su nombre en la lista del propio Edit Mode y lo cambia igual que el desplegable del juego,
  con lo que los marcos se mueven al momento.
- YB comprueba después que el juego lo ha puesto. Si no, lo intenta otra vez y, si sigue sin ponerse, te
  lo dice en el chat.
- Al entrar, si el juego carga sus diseños tarde (y pondría el suyo encima), YB vuelve a poner el del modo.
- Pestaña Dispositivo: un botón por diseño (más "No cambiar") en vez de ir pasándolos uno a uno, y
  arriba a la derecha el diseño que el juego tiene puesto de verdad.
- Con Edit Mode abierto o en combate YB no cambia el diseño: espera a que cierres o acabe el combate.
- Steam Deck, install.sh: si el paquete no trae Controller Forever o su configuración, se quedan los que
  tienes (antes daba FALLO). Encuentra tu cuenta con la carpeta de Forever (<servidor>/Yagri-<reino>),
  también con dos cuentas en WTF.

## 6.8 — 2026-12-11
- Pestaña "Mando": "Usar Controller Forever" / "Volver a Easy Controller" (o /yag cf, /yag ec). Activa los
  módulos de uno, desactiva el otro y recarga; los ajustes de los dos se quedan guardados. Si los dos
  están activados a la vez, YB avisa al entrar y abre la pestaña.
- YB ya no pone ni quita nada en Controller Forever: tu configuración vive en su propio archivo.
  Fuera "Preparar Controller Forever" y su puesta al día (volvía a meter ataques en R1 mantenido).
- Hechizos con todos sus rangos (de Controller Forever, leídos del cliente): Forever da por no
  aprendido el rango 1 cuando ya tienes uno más alto, y YB no encontraba Garra, Cólera...
- Steam Deck: install.sh instala Controller Forever 3.9.68 y tu configuración del PC (con copia de la
  que hubiera), comprueba que WoW esté cerrado y deja Easy Controller de reserva.

## 6.7.3 — 2026-12-11
- Con Controller Forever activado YB ya no toca la interfaz de mando (la 6.7.2 la forzaba y no dejaba
  activarla bien). La enciendes y apagas tú en las opciones del juego.

## 6.7.2 — 2026-12-11
- Con Controller Forever activado, YB deja siempre encendida la interfaz de mando de Forever (también
  en el modo PC del escritorio). Antes, al recargar en el modo PC, YB la apagaba.

## 6.7.1 — 2026-12-11
- L mantenido abría el apuntado a aliados de Forever en vez de la página de Controller Forever:
  la vuelta de ConsolePort (6.5) devolvió a L el "Ctrl" del juego (GamePadEmulateCtrl), que
  Controller Forever le quita. Con Controller Forever activado YB se lo quita al entrar y la vuelta
  de ConsolePort ya no toca los modificadores.

## 6.7 — 2026-12-11
- Controller Forever por formas, en sus páginas de mantener L / R (las barras del juego no se tocan):
  R mantenido = ataque de cada forma (normal: Cólera, Fuego lunar, Fuego estelar, Raíces...; gato:
  Garra, Arañazo, Destripar, Mordedura feroz...; Acechar: Devastar, Abalanzarse, Triturar, Carrera;
  oso: Vapulear, Flagelo, Rugido desmoralizador, Gruñido...). L mantenido = equilibrio y curas en
  todas las formas. Lista entera: /yag cfver.
- Solo pone donde no hay nada tuyo. Los hechizos que aún no tienes entran solos al aprenderlos;
  rangos nuevos al día. Deshacer devuelve también estas páginas.

## 6.6 — 2026-12-11
- "Preparar Controller Forever" (pestaña "C. Forever", /yag cf, deshacer con /yag sincf): con las
  funciones del propio Controller Forever 3.9 monta la base de Easy Controller:
  Ruedas personalizadas 1-4 = Emergencias, Formas, Utilidad, Habilidades (con nombre; hechizos por su
  nombre = rango más alto); ZL + ZR + A / X / Y / B = esas ruedas; ZL + ZR + cruceta: abajo
  consumibles, izquierda chat rápido, arriba rueda de ventanas.
- Apunta lo que había en esos botones y ruedas; Deshacer lo deja igual. Las ruedas 5-6 y lo que
  cambies a mano no se tocan.
- Al aprender Huracán o Calmar animal, y cuando YB reescribe sus macros, las ruedas se ponen al día.
- Las pestañas Easy Controller y C. Forever solo salen si ese addon está activado (o preparado).

## 6.5.1 — 2026-12-10
- Forever no deja que un addon ponga "Correr auto." en L3 dentro de su contexto de mando: YB la pone
  en el contexto normal, que hace lo mismo, y ya no avisa de "8 cosas distintas".

## 6.5 — 2026-12-10
- Adiós a ConsolePort: con ConsolePort desactivado, YB deja el mando como Forever de serie al entrar
  (según el YBProbe del 22/11): ninguna tecla del mando en el contexto normal, las 128 teclas de serie
  en el contexto de mando y los modificadores de serie (ZL Mayús, L Ctrl, toque 350 ms).
  Tus teclas del teclado no se tocan. Solo actúa si queda rastro del perfil de ConsolePort.
- /yag forever desactiva todos los módulos de ConsolePort, recarga y hace lo anterior.
- Fuera la pestaña ConsolePort y la limpieza de la 6.4.

## 6.4 — 2026-12-10
- ConsolePort en Forever (PC y Deck): fuera la prueba de quita y pon; nueva pestaña "ConsolePort".
- Al entrar, con ConsolePort cargado y la IU para mandos apagada, YB quita las teclas del modo mando
  de Blizzard que chocan: las que pulsan su barra de mando (GAMEPADACTIONBUTTON, ZL/ZR de Blizzard,
  OPENRADIAL, TOGGLEUIFOCUS) y las que caen en una combinación tuya. Eran las que daban
  "ConsolePort se ha bloqueado de una acción" (UseAction). Las demás (talentos en Home) se quedan.
- Con la IU para mandos encendida no toca nada y avisa de que hay que apagarla.
- /yag cp comprueba: IU para mandos, teclas de Blizzard, modificadores y las 46 combinaciones del
  perfil importado. /yag cplimpiar quita las teclas de Blizzard a mano.
- Texto para importar en ConsolePort (tools/cp_profile.py): − abre el cursor de ConsolePort para los
  menús e "Interactuar" queda activado sin la IU para mandos.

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
