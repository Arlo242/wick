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
| Heal (stand still, uses 3 embers) | Hold F or C |
| Pause | Esc |
| Start again | R |

Every hit on an enemy gives you an ember. Three embers can heal one flame.

A game controller should work too.

## Easy things to change

Open the project in Godot, then:

- **How Wick moves:** open `player/player.tscn`, click **Player**, and change the numbers in the Inspector on the right. The healing numbers are there too.
- **The levels:** open `rooms/room_1.tscn` or `rooms/room_2.tscn`. Drag platforms around, press Ctrl+D to copy one, and change its `size` in the Inspector.
- **Enemies:** drag `enemies/drip.tscn` into a room to add one.

## What is where

- `main.gd` changes rooms and handles dying and restarting
- `player/` Wick
- `enemies/` the Drips
- `world/` ground, water, doors, candles, the lantern
- `rooms/` the two levels
- `ui/` health flames and messages
- `sfx.gd` sound effects
