"""Builds Yagri's Controller Forever codes (main and healer loadout) from his export of 11/12 00:25.
Usage: python3 tools/cf_yagri.py <export.txt> <out dir>
"""
import sys, os, copy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cf_code

S = lambda i, lock=False: dict({"actionType": "spell", "spellID": i}, **({"rankLock": True} if lock else {}))
M = lambda name, text: {"actionType": "macro", "macroName": name, "macroText": text}
HOLD = {"Left": 1, "Up": 2, "Right": 3, "Down": 4, "X": 5, "Y": 6, "B": 7, "A": 8, "L3": 9, "R3": 10}
# game bar slots: bare 177-184, LT 185-192, RT 193-200, LT+RT 201-208; in each: Left Up Right Down X Y B A
ORDER = ["Left", "Up", "Right", "Down", "X", "Y", "B", "A"]
BASE = {"bare": 177, "lt": 185, "rt": 193, "ltrt": 201}
def slot(layer, key): return BASE[layer] + ORDER.index(key)

PROWL = M("YB Cat Prowl", "#showtooltip Acechar\n/cast [noform:3] Forma felina; Acechar")
TRAVEL = M("YB Travel", "#showtooltip\n/cast [swimming] Forma acuática; Forma de viaje")
STUN = M("Stun", "#showtooltip\n/cast [noform:1] Forma de oso; Azote")
CHARGE = M("Carga", "#showtooltip\n/cancelform [noform:1/3]\n/cast [noform] Forma de oso\n/cast [form:1] Carga feral; [form:3] Carga feral (felino)\n")
AUTORUN = M("Auto Run", "/cr autorun")
PING = M("Ping", "/ping [@mouseover,exists][@target,exists]\n/stopmacro [@mouseover,exists][@target,exists]\n/ping")
CAT, BEAR, AQUA, STEALTH = "forma felina", "forma de oso", "forma acuática", "prowl"
BARKSKIN = 22812

def main_binds(b):
    b = copy.deepcopy(b)
    # L mantenido (todas las formas): formas en A B X Y, curas y equilibrio en cruceta y sticks
    lb = {"A": S(768), "B": S(5487), "X": PROWL, "Y": TRAVEL,
          "Up": S(3627), "Right": S(8941), "Down": S(6778), "Left": S(8928), "L3": S(5195), "R3": S(778)}
    b["holdLb"] = {HOLD[k]: v for k, v in lb.items()}
    # R mantenido: en las formas, lo de forma normal (se quitan los de cada forma)
    fs = b["formShoulders"]
    for form in list(fs):
        for key in list(fs[form]):
            if isinstance(fs[form][key], dict):
                fs[form][key].pop("rbhold", None)
    # L3 / R3: solos autocorrer y ping en todas las formas; con ZL, Stun y Carga (oso)
    for form in (STEALTH,):
        for key in ("L3", "R3"):
            if isinstance(fs.get(form, {}).get(key), dict):
                for layer in ("bare", "lt"): fs[form][key].pop(layer, None)
    sh = b["shoulders"]
    sh.setdefault("L3", {})["bare"] = AUTORUN
    sh.setdefault("R3", {})["bare"] = PING
    sh["L3"]["lt"] = STUN
    sh["R3"]["lt"] = CHARGE
    fs.setdefault(CAT, {}).setdefault("R3", {})["rt"] = S(5225)      # ZR + R3 en gato: Rastrear humanoides
    # ZR (R2) en cada forma: lo principal
    fb = b.setdefault("formBinds", {})
    fb[CAT] = {"rt": {"A": S(1082), "X": S(22568), "Y": S(1822), "B": S(1079),
                      "Up": S(5221), "Right": S(5217), "Down": S(8998), "Left": S(1850)},
               "bare": {"Left": S(BARKSKIN)}}
    fb[STEALTH] = {"rt": {"A": S(6785), "X": S(9005), "Y": S(5221)}}
    fb[BEAR] = {"rt": {"A": S(6807), "X": S(769), "Y": S(99), "B": S(6795),
                       "Up": S(5211), "Right": S(5229), "Down": S(22842), "Left": S(5209)},
                "bare": {"Left": S(BARKSKIN)}}
    fb[AQUA] = {"bare": {"Left": S(BARKSKIN)}}
    return b

def main_bars(bars):
    bars = copy.deepcopy(bars)
    bars[slot("lt", "Y")] = {"kind": "spell", "id": 5189}           # ZL + Y: Toque de sanación rango 5
    bars[slot("ltrt", "Y")] = {"kind": "spell", "id": 1126}         # ZL + ZR + Y: Marca de lo salvaje
    bars[slot("ltrt", "A")] = {"kind": "spell", "id": 467}          # ZL + ZR + A: Espinas
    return bars

def healer(b, bars):
    b, bars = copy.deepcopy(b), copy.deepcopy(bars)
    locks = {slot("lt", "Y"): 5189}
    rt = {"Left": 2782, "Up": 2090, "Right": 8939, "Down": 2893, "X": 3627, "Y": 8941, "B": 5188, "A": 6778}
    low = {"Up", "Right", "B"}                                      # rangos bajos, bloqueados
    for k, i in rt.items():
        bars[slot("rt", k)] = {"kind": "spell", "id": i}
        if k in low: locks[slot("rt", k)] = i
    b["__rankLockSlots"] = locks
    return b, bars

if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]
    d = cf_code.decode(open(src).read())
    mb, mbars = main_binds(d["binds"]), main_bars(d["bars"])
    mb["__rankLockSlots"] = {slot("lt", "Y"): 5189}
    hb, hbars = healer(mb, mbars)
    for name, binds, bars in (("yagri_cf_principal.txt", mb, mbars), ("yagri_cf_sanador.txt", hb, hbars)):
        code = cf_code.encode({"v": 1, "class": "DRUID", "binds": binds, "bars": bars})
        back = cf_code.decode(code)
        assert back["binds"]["holdLb"][8]["spellID"] == 768 and back["bars"][190]["id"] == 5189
        open(os.path.join(out, name), "w").write(code + "\n")
        print(name, len(code))
