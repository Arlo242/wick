# Wick

Arlo's first game: a small 2D platformer about a living candle who fights
cave water with a matchstick. Made with Godot 4.8.

## Play

Double-click `Play Wick.bat`. It expects Godot in a `Godot` folder next to this one.

Or open Godot, click **Import**, choose `project.godot` in this folder, then press **F5**.

| Do this | Keys |
| --- | --- |
| Run | Arrow keys, or A / D |
| Jump (hold for higher) | Space or Z |
| Swing the match | X, J or left mouse button |
| Swing up or down | Hold up or down while swinging (down works in the air) |
| Dash (after you find it in room 3) | V, K or right mouse button |
| Flare spell (after you beat the Golem of Stone, uses 3 embers) | E, L or B (E talks instead when you stand by someone) |
| Heal (stand still, uses 3 embers) | Hold F or C |
| Talk to someone, or change gear at a lit lantern | E, Enter, Up or W |
| Pause | Esc |
| Start again | Esc, then R |

Every hit on an enemy gives you an ember. Three embers can heal one flame.

A game controller should work too.

## Put a new version on itch.io

On GitHub, open **Actions**, click **Build and upload to itch.io**, then **Run workflow**.
It builds the browser and Windows versions and uploads only what changed.
Nothing is uploaded unless someone presses that button.

It needs a repository **secret** named `BUTLER_API_KEY`, which is an itch.io API key.
Save it on GitHub under **Settings > Secrets and variables > Actions**, never in a file
or a chat. The itch.io page it uploads to is `ITCH_GAME` in `.github/workflows/itch.yml`.

Browser games on itch.io can have at most 1,000 files, 500 MB in total and 200 MB in
one file. Downloads can be much bigger.

## Easy things to change

Open the project in Godot, then:

- **How Wick moves:** open `player/player.tscn`, click **Player**, and change the numbers in the Inspector on the right. The healing numbers are there too.
- **The levels:** open any scene in the `rooms/` folder. Drag platforms around, press Ctrl+D to copy one, and change its `size` in the Inspector.
- **Villagers:** open `rooms/room_7.tscn` (or `room_9.tscn` for the fox), click a villager, and change their name, words and colors in the Inspector.
- **Enemies:** drag `drip`, `moth`, `water_bear` or `jelly` from the `enemies/` folder into a room.

## What is where

- `main.gd` changes rooms and handles dying and restarting
- `player/` Wick, and `gear.gd` with everything the smith and the fox sell
- `enemies/` Drips, moths, water bears, bouncy jellies and the boss, Golem of Stone (its files are named `old_puddle`)
- `world/` ground, water, doors, candles, ice, braziers, the lantern
- `rooms/` the eight levels, and a hidden ninth room
- `ui/` health flames and messages
- `sfx.gd` sound effects
