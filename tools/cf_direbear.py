"""Controller Forever after learning Dire Bear Form (level 40), on Yago's ControllerForever.lua.

Controller Forever keys per-form binds by the form's name and only strips the English "Dire ", so in Spanish
"Forma de oso nefasto" is a new, empty set and every bear bind stops working. This:
  1. copies every ["forma de oso"] block inside formBinds / formShoulders to ["forma de oso nefasto"]
     (only where that key is missing), in the live binds and in every saved loadout;
  2. turns Bear Form (5487) into Dire Bear Form (9634) wherever a bind or bar names the spell id;
  3. fixes macro texts stored inside Controller Forever ("Forma de oso" -> "Forma de oso nefasto"),
     because Controller Forever runs its own copy of the text, not the game's macro.
Usage: python3 -I tools/cf_direbear.py <in ControllerForever.lua> <out ControllerForever.lua>
"""
import re, sys

BEAR, DIRE = "forma de oso", "forma de oso nefasto"
BEAR_SPELL, DIRE_SPELL = "Forma de oso", "Forma de oso nefasto"


def block_end(lines, start):
    """Index of the line closing the table opened on lines[start] (which ends with '{')."""
    depth = 0
    for i in range(start, len(lines)):
        s = lines[i].strip()
        depth += s.count("{") - s.count("}")
        if depth == 0:
            return i
    raise ValueError("unbalanced table at line %d" % (start + 1))


def copy_bear_sets(lines):
    out, i, copies = [], 0, 0
    while i < len(lines):
        s = lines[i].strip()
        out.append(lines[i])
        if s in ('["formBinds"] = {', '["formShoulders"] = {'):
            end = block_end(lines, i)
            body = lines[i + 1:end]
            # children at depth 1 of this table
            children, j = {}, 0
            while j < len(body):
                m = re.match(r'^\["(.*?)"\] = \{$', body[j].strip())
                if m:
                    e = block_end(body, j)
                    children[m.group(1)] = (j, e)
                    j = e + 1
                else:
                    j += 1
            new_body = list(body)
            if BEAR in children and DIRE not in children:
                a, b = children[BEAR]
                dup = list(body[a:b + 1])
                dup[0] = dup[0].replace('["%s"]' % BEAR, '["%s"]' % DIRE, 1)
                new_body = body[:b + 1] + dup + body[b + 1:]
                copies += 1
            out.extend(new_body)
            out.append(lines[end])
            i = end + 1
            continue
        i += 1
    return out, copies




def main(src, dst):
    text = open(src, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in text else "\n"
    lines = text.replace("\r\n", "\n").split("\n")
    lines, copies = copy_bear_sets(lines)
    text = "\n".join(lines)
    # 2. spell ids
    text, ids = re.subn(r'(\["(?:spellID|id)"\] = )5487,', r'\g<1>9634,', text)
    # 3. stored macro texts: "Forma de oso" not already followed by " nefasto"
    text, macros = re.subn(re.escape(BEAR_SPELL) + r'(?! nefasto)', DIRE_SPELL, text)
    open(dst, "w", encoding="utf-8", newline="").write(text.replace("\n", nl))
    print("bear sets copied to dire bear: %d, spell ids 5487->9634: %d, macro texts fixed: %d" % (copies, ids, macros))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
