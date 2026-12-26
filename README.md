# Cave Master

**v0.5.316a — Stone Age 3:16 Edition**

Pauj is a small cave person. The mountain is not small. Walk the sunny surface, drop into the old dark, and keep going until the rooms run out.

This is a Godot 4 side-scroller proof of concept: six stages, a real inventory, Fang currency, hidden time rifts, and a cave that remembers high scores.

## Play on Windows

Double-click **`RUN_FIRST.bat`**.

That menu finds a standalone `.exe` if one is already on the machine, launches the **PC build** (widescreen 16:9) or the **Mobile Tester** (portrait phone window), runs or builds from **Godot 4**, or prints the one-line WinGet install if Godot is missing:

```bat
winget install --id GodotEngine.GodotEngine -e --accept-package-agreements --accept-source-agreements
```

Open **`Cave_Master_Players_Manual.pdf`** from the same menu, or from this folder. The manual is spoiler-free.

## Where we are

**v0.5.316a Stone Age 3:16 Edition** is the holiday limited six-stage prototype: 316 Mode wrestling, Christmas menu, PDF biome props, Psychic Powers, and a short RGNz.ca splash. The official illustrated field guide is `Cave_Master_Players_Manual.pdf`. Play the browser slice at https://synchronizityx.github.io/cave-master/cave-master-316/ and standalone Last Warhead at https://synchronizityx.github.io/cave-master/last-warhead/. The v0.5.314 slice stays at https://synchronizityx.github.io/cave-master/.

## Roadmap

- Tighter boss fights and more readable tells
- More hidden rooms off the main path
- A public HTML5 build that keeps the portrait phone layout
- Keep the native PC window widescreen, with no touch deck

## Quick controls (PC)

| Action | Keys |
| --- | --- |
| Move | A D / Left Stick |
| Jump | Space / A |
| Duck | S / Down |
| Attack | J / X |
| Throw | K / B |
| Arrow | L |
| Breath | U / Right Trigger, or E / Y away from a rift |
| Interact | E / Y at a rift or campfire |
| Skip card | Q, or tap the stage card |
| Inventory | Tab / View |
| Auto-run | R / Left Trigger |
| Retry | 0 |
| Pause | P |
| Save | Esc / Menu |
| Mute | M |

Title screen: **Space / Enter** starts, **S** opens Stage Select, **7** opens Last Warhead credits, and waiting starts the demo.

## What to look for

No spoilers. Hunt anyway.

- Purple time rifts tucked off the main path
- Quiet rooms that do not play like the rest of the cave
- Relics that change how Pauj moves, fights, or remembers
- Cameos. If a room feels like it belongs to another game, stay a minute
- The credits. Stay after the last room

The full spoiler-free tour is in **`Cave_Master_Players_Manual.pdf`**.

## From source

Godot 4.8, GL Compatibility. Open the project folder, or:

```bat
godot --path .
```

Windows standalone exports (PC + Mobile Tester + Last Warhead) come from:

```powershell
powershell -File tools/export_windows_build.ps1
```

RGN Studioz · [RGNz.ca](https://rgnz.ca)
