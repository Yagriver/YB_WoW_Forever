# YagriverBinds (YB)

Controller and keybind setup for WoW: Forever, built around a Night Elf druid.
Two editions, one per machine. They never share settings.

| Folder | What | Status |
| --- | --- | --- |
| `addon/` | **YagriverBinds 8**: one addon, device PC (PC / Moonlight) or Steam Deck (Deck / Dock); switches between Controller Forever and Easy Controller, Edit Mode layout and UI scale per screen; on the Deck, sets up the back buttons in Controller Forever | 8.0 |
| `deck/` | Steam Deck package: install.sh, Steam Input layout v7 (back buttons = keys for Controller Forever; v6.2 kept as a fallback), icons; installs YB, and Controller Forever and your settings when the package brings them | 8.0 |
| `pc/` | PC edition 1.1 and YB Probe (superseded by 6.0) | history |

## Layout

```
deck/     Deck edition: addon (YagriverBinds), Steam Input layout, menu icons, install.sh
pc/       PC edition: addon (YagriverBindsPC) and Windows installer, from phase 1
tools/    Test tools: Lua simulator, Steam layout generator and checker
docs/     Roadmap
```

## Rules

- Each edition has its own addon name and settings file, so nothing set on one machine reaches the other.
- Neither edition saves key bindings or creates macros that Blizzard would copy to the other machine
  (from Deck 6.0 and PC 1.0 on).
- Installers delete and replace only this project's own files.

## Releases

Since 7.0 there is one tag per version (`v7.0`) with the PC zip on the Releases page; the Deck package comes as its own zip.
Download the zip of your edition on that machine.
