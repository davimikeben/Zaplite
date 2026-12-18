# Funkin (Friday Night Funkin) — Roblox Studio port (Luau)

Simplified port of the [Friday Night Funkin'](https://ninja-muffin24.itch.io/funkin) game, rewritten in Luau so it runs inside Roblox Studio. The original is Haxe/OpenFL and cannot be dropped into Roblox Studio; this port recreates the core gameplay: arrow-key prompts, health, score and miss/fail/win states.

## Files

- `LocalScript.lua` — the whole game. Paste its contents into a LocalScript.

## How to install in Roblox Studio

1. Open your place in Roblox Studio.
2. In the **Explorer**, open **StarterPlayerScripts**.
3. Right-click **StarterPlayerScripts** → **Insert Object** → **LocalScript** (make sure it is a *LocalScript*, not a Script).
4. Name it e.g. `FunkinPort`.
5. Paste the contents of `LocalScript.lua` into that LocalScript.
6. Play the place (Test > Play). Press any key (or click) to start.

## Controls (same as the original)

- **W / A / S / D** or **← / ↑ / ↓ / →** select the arrows.
- A note appears; press the matching arrow within the press window (HIT_WINDOW after the note time) to hit it.
- Missing a note, or pressing the wrong arrow during a note's window, costs health.
- Health reaching 0 ends the game (Game Over).
- Health is restored by hits; each hit gives +10 health and +10 score.

## Customizing the song

Edit the `SONG` table at the top of the script: a list of arrows, one note per beat (`BEAT` seconds). Arrows: `Up`, `Down`, `Left`, `Right`.

## Notes

- This is a faithful-in-spirit simplified port; it does not include the original assets (sprites, music, all songs).
- The real game and its source are available at https://github.com/FunkinCrew/funkin (Apache 2.0; assets are rights-reserved).
