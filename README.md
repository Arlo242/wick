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
| Heal (stand still, uses 3 embers) | Hold F or C |
| Pause | Esc |
| Start again | Esc, then R |

Every hit on an enemy gives you an ember. Three embers can heal one flame.

A game controller should work too.

## Easy things to change

Open the project in Godot, then:

- **How Wick moves:** open `player/player.tscn`, click **Player**, and change the numbers in the Inspector on the right. The healing numbers are there too.
- **The levels:** open any scene in the `rooms/` folder. Drag platforms around, press Ctrl+D to copy one, and change its `size` in the Inspector.
- **Enemies:** drag `drip`, `moth` or `water_bear` from the `enemies/` folder into a room. Tick **Floats** on a water bear to make it fly.

## What is where

- `main.gd` changes rooms and handles dying and restarting
- `player/` Wick
- `enemies/` Drips, moths, water bears and the boss, Old Puddle
- `world/` ground, water, doors, candles, the lantern
- `rooms/` the five levels
- `ui/` health flames and messages
- `sfx.gd` sound effects
