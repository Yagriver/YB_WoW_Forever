#!/bin/bash
# Instalador de Yagriver Binds para la Steam Deck: iconos + plantilla de Steam + YB + Easy Controller
# (de reserva) + Controller Forever con tu configuración del PC.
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

echo "== 2/6 Plantilla de Steam (la misma v5 de siempre)"
TPL="$STEAM/controller_base/templates"
mkdir -p "$TPL"
rm -f "$TPL"/wow_forever_druida_neptune*.vdf "$TPL"/wow_forever_druid_neptune*.vdf
if cp "$HERE"/wow_forever_druid_neptune_v5.vdf "$TPL"/; then echo "   OK: plantilla copiada"; else echo "   FALLO"; FAIL=1; fi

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

echo "== 5/6 Controller Forever (la misma versión que en el PC)"
N=0
for d in "$HERE"/ControllerForever*/; do
  name="$(basename "$d")"
  rm -rf "$ADDONS/$name" && cp -r "$d" "$ADDONS/" && N=$((N+1)) || FAIL=1
done
CFV=$(grep -i "^## Version" "$ADDONS/ControllerForever/ControllerForever.toc" 2>/dev/null | sed 's/.*: *//' | tr -d '\r')
if [ "$N" -gt 0 ] && [ -n "$CFV" ]; then echo "   OK: Controller Forever $CFV ($N carpetas)"; else echo "   FALLO"; FAIL=1; fi

echo "== 6/6 Tu configuración de Controller Forever (la del PC)"
ACC=""
for a in "$WOW"/WTF/Account/*/; do
  [ -d "$a" ] || continue
  case "$(basename "$a")" in SavedVariables) continue;; esac
  if [ -d "$a/Gruezimoon/Yagri" ] || [ -d "$a/Gruezimoon" ]; then ACC="$a"; break; fi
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

echo
if [ "$FAIL" -eq 0 ]; then
  echo "Hecho. REINICIA STEAM y vuelve al modo juego. Luego sigue LEEME_DECK.txt (paso 4 en adelante)."
else
  echo "Terminado CON ERRORES (mira arriba). Mándame una foto de esta pantalla."
fi
