# Enemies

Every enemy in Wick and its numbers. A new enemy gets a new row here.

| Enemy | Health | Speed | Beads | Attacks | Good to know |
| --- | --- | --- | --- | --- | --- |
| Drip | 3 | 70 | 2 | Walks into you | The first enemy you meet |
| Moth | 2 | 150 | 2 | Flies at your flame | Flies back a long way when hit |
| Water bear | 3 | 45 | 4 | Walks into you | Curls up for 1.3 seconds after a hit, and hits bounce off |
| Crystal spider | 3 | 80 | 5 | Pounces on the ground, shoots from walls and ceilings | Hit its shots back to knock it down |
| Thorn flower | 3 | Doesn't move | 4 | Spits seeds | A seed you hit back does 2 damage to it |
| Jelly | Can't be beaten | Only bobs | 0 | Stings if you touch it | Hold down and swing to bounce on it |
| Page bat | 2 | 170 | 3 | Folds into a paper plane and darts at you | Lives in the library. Step aside when it folds, then hit it |
| Biting book | 4 | 250 | 4 | Hops at you and bites | Looks like a normal closed book until you get close |
| Grabbing book | 4 | Does not move | 5 | Step on it and tentacles hold you for 2.8 seconds, then squeeze for one flame. Its shriek alerts every enemy in the room for 9 seconds | It lies on the floor, and its clasp is an eye. Jump over it, or hit it first. If it grabs you, jump 6 times or beat it to get free |
| Puffer | 3 | 85 | 4 | Puffs up, then shoots spikes all around | Lives in the drowned city. Hits bounce off while it is big, so back away and hit it after the spikes are gone |
| Anglerfish | 5 | 90, lunges at 640 | 6 | Opens its jaws and lunges | It hides, so look for its small light. Dodge, then hit it while it is out of breath |
| Magma slug | 5 | 60 | 5 | Leaves a burning trail behind it | Lives in the volcano. Jump over the glowing trail, then hit it from the front |
| Lava hopper | 2 | Only leaps | 4 | Leaps straight up out of the lava | Lives in the volcano. Wait for it to fall back, or hit it in the air |
| Candle keeper | 8 | 85 | 12 | Swings a fire net, or throws it | Hidden. Gives you one more flame |
| Mother Moth | 12 | 175 | 10 | Flies at your flame, and a purple orb circles her | Last wave in the Moth Nest. The orb rushes to the top if you get above her, so hit her from the side. Winning there pays 20 more beads |
| **Golem of Stone** | 24 | 120 | 25 | Punch, ground slam and rock throw. Below half health it also leaps, and roars rocks down from the roof | 7 damage stuns it for 2.6 seconds. Gives you Flare. A rematch pays 12 |
| **Thunder Golem** | 66 | 130 | 40 | Punch, ground slam, lightning bolts, and a charge across the room. Below half health it also leaps and roars more lightning | The ground glows where a bolt will hit. 16 damage stuns it for 1.8 seconds. Drops the Storm Staff, and guards the shaman who teaches Fire Breath. A rematch pays 20 |
| **Ice Golem** | 56 | 125 | 35 | Punch, ground slam, falling icicles, and a slide across the room. Below half health it also leaps | Optional, above The Frozen Hall. 14 damage stuns it for 1.8 seconds. Drops the Ice Staff. A rematch pays 17 |
| **Wind Golem** | 58 | 185 | 40 | Punch, ground slam, a gale that pushes you, tornadoes, and a leap | Optional, up in The Warm Winds. Jump over tornadoes or dash through them. 14 damage stuns it for 1.8 seconds. Drops the Wind Staff. A rematch pays 20 |
| **Fire Golem** | 80 | 135 | 50 | Punch, fire bursts from the ground, raining fireballs, and a charge. Below half health it also leaps and roars | Optional, in The Furnace, high up on the right of The Magma Chamber. Stand between the glowing spots. 18 damage stuns it for 1.7 seconds. Drops the Fire Staff. A rematch pays 25 |
| **Old Gulper** | 40 | 120, lunges at 680 | 45 | A long lunge, and a fan of bubbles. Below half health it lunges twice in a row and calls a puffer | Optional, in The Bell Tower. If it lunges into a wall it gets dizzy for 1.9 seconds. Touching it is safe while it is dizzy or out of breath. Guards the Coral Trident |
| **Magma Worm** | 60 | Hides in the lava | 50 | Spits fireballs, bites the ground, and leaps from one lava pool to the other. Below half health it is faster, leaps twice and drops fireballs | Optional, off The Burning Throat. Bubbles show which pool it comes out of. After a bite its head is stuck for a moment, so hit it then. 15 damage stuns it for 2.4 seconds. Leaves Magma Slam behind |

- **Health** is how many swings it takes with a plain match or a side weapon. The Blue-Hot Match does 2 damage a swing, so about half as many. The Coral Trident does 2 as well. The Storm Staff does 1, plus a zap of 2 on every third hit. The Fire Staff does 1, plus 3 more from burning. Flare does 3 damage, and Fire Breath about 4 a second.
- **The four other golems** can turn and punch twice in a row, or three times once they are angry. Below half health they are faster, and leap twice in a row. The Golem of Stone is the first boss, so it stays easier.
- **Speed** is in pixels per second. Wick runs at 330.
- **Beads** are for the first time you beat it. If the same one comes back, it pays half.
- **Damage:** every hit from any enemy costs Wick one flame.

To change a number, open the enemy's file in `enemies/` (Mother Moth is in `rooms/room_12.tscn`, and the Golem of Stone's file is `old_puddle.gd`, and the other golems build on it).
