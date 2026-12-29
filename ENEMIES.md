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
| Candle keeper | 8 | 85 | 12 | Swings a fire net, or throws it | Hidden. Gives you one more flame |
| Mother Moth | 12 | 175 | 10 | Flies at your flame, and a purple orb circles her | Last wave in the Moth Nest. The orb rushes to the top if you get above her, so hit her from the side. Winning there pays 20 more beads |
| **Golem of Stone** | 24 | 120 | 25 | Punch, ground slam, rock throw, and a leap below half health | 7 damage stuns it for 2.6 seconds. Gives you Flare. A rematch pays 12 |

- **Health** is how many swings it takes with a plain match or a side weapon. The Blue-Hot Match does 2 damage a swing, so about half as many. Flare does 3 damage.
- **Speed** is in pixels per second. Wick runs at 330.
- **Beads** are for the first time you beat it. If the same one comes back, it pays half.
- **Damage:** every hit from any enemy costs Wick one flame.

To change a number, open the enemy's file in `enemies/` (Mother Moth is in `rooms/room_12.tscn`, and the golem's file is `old_puddle.gd`).
