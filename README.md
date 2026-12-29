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
| Magma Slam (after the Magma Worm) | In the air, hold down and press dash |
| Flare spell (after you beat the Golem of Stone, uses 3 embers) | E, L or B (E talks instead when you stand by someone) |
| Heal (stand still, uses 3 embers) | Hold F or C |
| Breathe fire, once you learn it | Hold G |
| Swing on the Wick Rope, once you find it | Hold R near a brass hook, let go to fly (hold up for a higher hook) |
| Swim, once you have the Air Bubble | Arrow keys or WASD, jump at the top to leap out |
| Glide, with the Paper Wings on | Hold jump while you fall |
| Switch between main and side weapon | Q |
| Talk to someone, or change gear at a lit lantern | E, Enter, Up or W |
| Save | Hit a lit lantern |
| Firegate (after you talk to Umber in Emberhold, inside the volcano) | T at a lit lantern |
| Double jump (won from the moths) | Jump again in the air |
| Map (fills in as you explore) | M or Tab |
| Put a torch pin on the map, or take it out | X or click, while the map is open |
| Pause, volume and all the keys | Esc |
| Start again (erases your save) | Esc, then **Start again** |

Lit lanterns are the only places that save the game: just hit one. That also fills
your flames, and opens your inventory: a main weapon, a side
weapon, armor and 2 accessories.
That is the only place to change them. If you run out of flames, you wake up at the last lantern you used.

Every hit on an enemy gives you an ember. Three embers can heal one flame.

A game controller should work too.

## Put a new version on itch.io

Uploads are started from [Publish a game](https://github.com/Arlo242/game-publisher/actions/workflows/publish.yml):
click **Run workflow**, pick **wick from wick**, and tick **Upload**. Nothing is
uploaded unless someone does that. It uses the `Web` and `Windows` presets in
`export_presets.cfg`, so keep those names.

Every push to this repository only checks that the game still builds.

## Easy things to change

Open the project in Godot, then:

- **How Wick moves:** open `player/player.tscn`, click **Player**, and change the numbers in the Inspector on the right. The healing numbers are there too.
- **The levels:** open any scene in the `rooms/` folder. Drag platforms around, press Ctrl+D to copy one, and change its `size` in the Inspector.
- **Villagers:** open `rooms/room_7.tscn` (or `room_9.tscn` for the fox), click a villager, and change their name, words and colors in the Inspector.
- **The music:** open `music.gd`. The top explains how to write a tune, and every note is there to change.
- **Hidden accessories:** drag `world/treasure.tscn` into a room and pick what is in it in the Inspector.
- **Enemies:** drag `drip`, `moth`, `water_bear`, `crystal_spider`, `thorn_flower`, `jelly`, `page_bat`, `biting_book`, `grab_book`, `puffer` or `anglerfish` from the `enemies/` folder into a room.

## What is where

- `main.gd` changes rooms and handles saving, dying and restarting
- `player/` Wick, and `gear.gd` with all the gear: what the smith and the fox sell, and the hidden accessories
- `ENEMIES.md` a chart of every enemy and its numbers
- `enemies/` Drips, moths, water bears, crystal spiders (they climb walls and ceilings), thorn flowers, candle keepers (beat one for an extra flame), bouncy jellies, the page bats, biting books and grabbing books of the library, the puffers, anglerfish and Old Gulper (`big_angler`) of the drowned city, the magma slugs, lava hoppers and Magma Worm of the volcano, and the boss, Golem of Stone (its files are named `old_puddle`), and the Thunder, Ice, Wind and Fire Golems
- `world/` ground, water, doors, candles, ice, braziers, warm winds, melting ledges, the moth nest, cracked walls with secrets behind them (`weak_wall`), cracked floors that only a Magma Slam breaks (`weak_floor`), singing crystals and their bridges, springy mushrooms, turning cogs, lifts, lasers and their levers, lava (it is `water.gd` with **Lava** ticked), fire vents, rising lava, the signpost, brass hooks for the rope, the lantern
- `world/decor.gd` and `world/motes.gd` plants, crystals and dust; pick a room's **Theme** in the Inspector
- `world/piece.gd` the pieces of coral hidden in the drowned city, and of obsidian and magma hidden in the volcano. Five of a kind make armor, or the Magma Scythe, at a shop. The magma is at the bottom of lava pools, and Wick can swim in lava once he wears Obsidian Armor. To make armor from something else, add it to `player/gear.gd` with `made_of` and `pieces`, like `coral_armor`.
- `rooms/` all the levels. After the village (`room_7`) comes `crossroads`, where one way goes to `room_8` and the other to `garden_1` and `garden_2`. After `room_8` come `crystal_1`, `crystal_2`, `mountain_1`, `mountain_2` (with `mountain_3`, the Thunder Golem's summit, up a wall you need claws for) and then `room_10`. The low way out on the left of the crossroads goes to `library_1`, `library_2` and `library_3`, and on to the drowned city: `city_1`, `city_2` and `city_3`. A shaft in the ground of `mountain_1` goes down into the volcano: `volcano_1`, `volcano_2`, the village `emberhold` and `volcano_3` (with `worm_den`, the Magma Worm's room, off `volcano_1`, and the Fire Golem's `fire_den`, off `volcano_2`), which climbs back up to `mountain_1`. The moth fight (`room_12`) is an extra room off `garden_2`
- `ui/` health flames, messages and the map (`map.gd` has a list saying where each room goes)
- `sfx.gd` sound effects
- `music.gd` the music. Each area has its own tune, written as notes you can change
