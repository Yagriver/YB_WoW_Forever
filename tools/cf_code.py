"""Controller Forever share codes (CF1! / CF2!), as ControllerForever_Profiles.lua 3.9.68 makes them.
decode(code) -> dict ; encode(data) -> "CF2!R<sum>!<base64>" (raw mode, no compression).
"""
import base64, re

def _checksum(raw: bytes) -> str:
    a, b = 1, 0
    for c in raw:
        a = (a + c) % 65521
        b = (b + a) % 65521
    return "%08x" % (b * 65536 + a)

def _decompress(text: bytes) -> bytes:
    if len(text) % 2: raise ValueError("truncated")
    if not text: return b""
    d = {i: bytes([i]) for i in range(256)}
    nxt = 256
    code = lambda at: text[at] * 256 + text[at + 1]
    word = d[code(0)]
    out = [word]
    for i in range(2, len(text), 2):
        n = code(i)
        entry = d.get(n)
        if entry is None and n == nxt: entry = word + word[:1]
        if entry is None: raise ValueError("bad code")
        out.append(entry)
        if nxt < 65536: d[nxt] = word + entry[:1]; nxt += 1
        word = entry
    return b"".join(out)

def _num(s):
    v = float(s)
    return int(v) if v == int(v) and "e" not in s.lower() and "." not in s else v

def _parse(raw: bytes, at=0):
    c = raw[at:at + 1]
    if c == b"s":
        colon = raw.index(b":", at)
        n = int(raw[at + 1:colon])
        return raw[colon + 1:colon + 1 + n].decode("utf-8", "replace"), colon + 1 + n
    if c == b"n":
        semi = raw.index(b";", at)
        return _num(raw[at + 1:semi].decode()), semi + 1
    if c == b"T": return True, at + 1
    if c == b"F": return False, at + 1
    if c == b"{":
        t, at = {}, at + 1
        while raw[at:at + 1] != b"}":
            k, at = _parse(raw, at)
            v, at = _parse(raw, at)
            t[k] = v
        return t, at + 1
    raise ValueError("bad value at %d" % at)

def decode(code: str):
    code = re.sub(r"\s", "", code)
    if "CF2!" in code:
        m = re.search(r"CF2!([LR])([0-9a-fA-F]{8})!([A-Za-z0-9+/=]+)", code)
        mode, s, body = m.groups()
        packed = base64.b64decode(body + "=" * (-len(body) % 4))
        raw = _decompress(packed) if mode == "L" else packed
        assert _checksum(raw) == s.lower(), "checksum"
    else:
        body = re.search(r"CF1!([A-Za-z0-9+/=]+)", code).group(1)
        raw = base64.b64decode(body + "=" * (-len(body) % 4))
    value, end = _parse(raw)
    assert end == len(raw)
    return value

def _enc(v, out):
    if isinstance(v, bool): out.append(b"T" if v else b"F")
    elif isinstance(v, str):
        b = v.encode("utf-8"); out.append(b"s%d:" % len(b) + b)
    elif isinstance(v, (int, float)):
        out.append(("n%s;" % ("%.10g" % v)).encode())
    elif isinstance(v, dict):
        out.append(b"{")
        for k, x in v.items(): _enc(k, out); _enc(x, out)
        out.append(b"}")
    elif isinstance(v, list):
        _enc({i + 1: x for i, x in enumerate(v)}, out)
    else: out.append(b"F")

def encode(data) -> str:
    out = []; _enc(data, out); raw = b"".join(out)
    return "CF2!R" + _checksum(raw) + "!" + base64.b64encode(raw).decode()

if __name__ == "__main__":
    d = {"v": 1, "class": "DRUID", "binds": {"holdLb": {1: {"actionType": "spell", "spellID": 8921}}, "x": [1, 2.5, "ñ"]}}
    assert decode(encode(d)) == {"v": 1, "class": "DRUID", "binds": {"holdLb": {1: {"actionType": "spell", "spellID": 8921}}, "x": {1: 1, 2: 2.5, 3: "ñ"}}}
    print("ok")
