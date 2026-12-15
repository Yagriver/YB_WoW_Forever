#!/bin/bash
# Instalador de Yagriver Binds para la Steam Deck: iconos + plantilla de Steam + YB + Easy Controller
# (de reserva) + Controller Forever y tu configuración del PC, solo si el paquete los trae (si no, se
# quedan los que tienes).
# Ejecuta con WoW CERRADO:  bash install.sh
# Solo reemplaza cosas de este proyecto: YagriverBinds, ControllerForever*, wow_forever_druid*_neptune*.vdf,
# yb_*.png y el archivo de ajustes de Controller Forever (del que antes guarda una copia).
# Easy Controller solo se copia si no lo tienes; si ya está, no se toca.
HERE="$(cd "$(dirname "$0")" && pwd)"
STEAM="$HOME/.steam/steam"
WOW="$HOME/Games/prefixes/battlenet/wow/drive_c/Program Files (x86)/World of Warcraft/_forever_"
ADDONS="$WOW/Interface/AddOns"
YBV=$(grep -i "^## Version" "$HERE/YagriverBinds/YagriverBinds.toc" | sed 's/.*: *//' | tr -d '\r')
FAIL=0

echo "== 0/6 Comprobaciones"
if pgrep -fi 'wow[a-z]*\.exe' >/dev/null 2>&1; then
  echo "   FALLO: WoW está abierto. Ciérralo del todo y vuelve a ejecutar: bash install.sh"
  exit 1
fi
if [ ! -d "$ADDONS" ]; then
  echo "   FALLO: no encuentro la carpeta AddOns:"; echo "     $ADDONS"
  echo "   No he tocado nada."
  exit 1
fi
echo "   OK: WoW cerrado y carpeta de AddOns encontrada"

echo "== 1/6 Iconos"
ICONS="$STEAM/tenfoot/resource/images/library/controller/binding_icons"
mkdir -p "$ICONS" && rm -f "$ICONS"/yb_*.png
if cp "$HERE"/icons/yb_*.png "$ICONS"/; then echo "   OK: $(ls "$HERE"/icons | wc -l) iconos"; else echo "   FALLO"; FAIL=1; fi

echo "== 2/6 Plantillas de Steam (v7: traseros para Controller Forever; y la v6.2 de reserva)"
TPL="$STEAM/controller_base/templates"
mkdir -p "$TPL"
rm -f "$TPL"/wow_forever_druida_neptune*.vdf "$TPL"/wow_forever_druid_neptune*.vdf
if cp "$HERE"/wow_forever_druid_neptune_v7.vdf "$TPL"/ && cp "$HERE"/wow_forever_druid_neptune_v6.vdf "$TPL"/; then
  echo "   OK: plantillas v7 y v6.2 copiadas"
else
  echo "   FALLO"; FAIL=1
fi

echo "== 3/6 Addon Yagriver Binds"
if rm -rf "$ADDONS/YagriverBinds" && cp -r "$HERE/YagriverBinds" "$ADDONS/"; then echo "   OK: YagriverBinds $YBV instalado"; else echo "   FALLO"; FAIL=1; fi

echo "== 4/6 Easy Controller (de reserva: /yag > Mando > Volver a Easy Controller)"
if [ -d "$ADDONS/EasyController" ]; then
  V=$(grep -i "^## Version" "$ADDONS/EasyController/EasyController.toc" 2>/dev/null | sed 's/.*: *//' | tr -d '\r')
  echo "   Ya lo tienes (versión ${V:-?}): no lo toco."
elif [ -d "$HERE/EasyController" ]; then
  if cp -r "$HERE/EasyController" "$ADDONS/"; then echo "   OK: Easy Controller instalado (el del paquete)"; else echo "   FALLO"; FAIL=1; fi
else
  echo "   Aviso: no tienes Easy Controller y no viene en el paquete (solo hace falta para volver atrás)."
fi

echo "== 5/6 Controller Forever"
CFV_OLD=$(grep -i "^## Version" "$ADDONS/ControllerForever/ControllerForever.toc" 2>/dev/null | sed 's/.*: *//' | tr -d '\r')
if ls -d "$HERE"/ControllerForever*/ >/dev/null 2>&1; then
  N=0
  for d in "$HERE"/ControllerForever*/; do
    name="$(basename "$d")"
    rm -rf "$ADDONS/$name" && cp -r "$d" "$ADDONS/" && N=$((N+1)) || FAIL=1
  done
  CFV=$(grep -i "^## Version" "$ADDONS/ControllerForever/ControllerForever.toc" 2>/dev/null | sed 's/.*: *//' | tr -d '\r')
  if [ "$N" -gt 0 ] && [ -n "$CFV" ]; then echo "   OK: Controller Forever $CFV ($N carpetas)"; else echo "   FALLO"; FAIL=1; fi
elif [ -n "$CFV_OLD" ]; then
  echo "   OK: este paquete no trae Controller Forever: se queda el que tienes ($CFV_OLD)"
else
  echo "   FALLO: no tienes Controller Forever y este paquete no lo trae"; FAIL=1
fi

echo "== 6/6 Tu configuración de Controller Forever"
if [ ! -f "$HERE/ControllerForever.lua" ]; then
  echo "   OK: este paquete no trae configuración: la tuya se queda como está"
else
  # Forever guarda los personajes en WTF/Account/<CUENTA>/<servidor>/<Nombre>-<Reino>: la cuenta es la que tiene a Yagri
  ACC=""
  for a in "$WOW"/WTF/Account/*/; do
    [ -d "$a" ] || continue
    case "$(basename "$a")" in SavedVariables) continue;; esac
    if ls -d "$a"*/Yagri-* >/dev/null 2>&1 || [ -d "$a/Gruezimoon/Yagri" ]; then ACC="$a"; break; fi
  done
  if [ -z "$ACC" ]; then
    COUNT=$(find "$WOW/WTF/Account" -mindepth 1 -maxdepth 1 -type d ! -name SavedVariables 2>/dev/null | wc -l)
    [ "$COUNT" -eq 1 ] && ACC="$(find "$WOW/WTF/Account" -mindepth 1 -maxdepth 1 -type d ! -name SavedVariables)/"
  fi
  if [ -z "$ACC" ]; then
    echo "   FALLO: no encuentro tu cuenta en WTF/Account. Copia a mano ControllerForever.lua (de este paquete) en"
    echo "     WTF/Account/<TU CUENTA>/SavedVariables/"
    FAIL=1
  else
    SV="$ACC/SavedVariables"
    mkdir -p "$SV"
    if [ -f "$SV/ControllerForever.lua" ]; then
      cp "$SV/ControllerForever.lua" "$SV/ControllerForever.lua.antes_YB_$(date +%Y%m%d_%H%M%S)"
      echo "   Copia de la que había: ControllerForever.lua.antes_YB_..."
    fi
    if cp "$HERE/ControllerForever.lua" "$SV/ControllerForever.lua"; then
      echo "   OK: configuración copiada en $(basename "$ACC")"
    else
      echo "   FALLO"; FAIL=1
    fi
  fi
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "Hecho: YagriverBinds $YBV. REINICIA STEAM y vuelve al modo juego. Luego sigue LEEME_DECK.txt."
else
  echo "Terminado CON ERRORES (mira arriba). Mándame una foto de esta pantalla."
fi
