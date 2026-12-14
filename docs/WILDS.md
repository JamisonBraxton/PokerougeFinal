# Moonvale Wilds

The Wilds tab replaces the original one-tap encounter. The party shares a health pool. A five-wave attempt can end in victory or defeat. Hero progression, steps and inventory outlast each attempt. This short run uses original game rules and the twelve supplied sprites.

## First run
Choose Piplup for the opening matchup. Go to Trail. In practice, press Simulate 100 steps five times and claim the daily quest. In cloud mode, use the physical activity counter and real walking. The app never transfers practice steps to a cloud account. Return to Wilds. On a fresh save, the first foe is Larvitar.

| Starter | Special matchups with +3 damage |
|---|---|
| Chimchar | Hisuian Zoroark and Jirachi |
| Piplup | Larvitar, Chandelure, Regirock and Heatran |
| Turtwig | Larvitar and Regirock |

These bonuses are custom game rules. The type labels describe the sprites. The full bonus table is in functions/run.js and lib/practice.dart. Both use the supplied order, starting at index zero.

Every 100 steps unlocks one additional win, up to ten per UTC day. One unlocked wave allows as many turns as combat requires. After a loss, a new attempt can retry the unused win. Previous wins count toward the cap. A run started with fewer than five available wins cannot reach the boss that day. The interface warns about this. Midnight UTC clears the run, sequence, steps and daily wins on the next refresh or turn.

## Combat rules
The party starts with 28 HP. Strike deals 5 plus camp bonuses and 3 more in a favorable matchup. Two strikes charge a pulse. Pulse adds 7 damage and consumes both charges. Charge survives a camp. A knockout prevents the counterattack. Switching between recruited companions is free. The party shares damage and charge, so switching never restores health.

| Wave | Role | HP | Counter | First run | Second run |
|---|---|---:|---:|---|---|
| 1 | Wild | 8 | 3 | Larvitar | Chandelure |
| 2 | Wild | 13 | 4 | Hisuian Zoroark | Garchomp |
| 3 | Rare | 17 | 5 | Regirock | Jirachi |
| 4 | Mini-boss | 22 | 6 | Heatran | Rayquaza |
| 5 | Final boss | 35 | 8 | Eternatus | Eternatus |

Regular rivals rotate on subsequent attempts. After waves one through four, choose exactly one reward. Recruit is available with fewer than three party members. It adds a new species and makes it the lead. Recruiting also adds 1 attack for this run and restores up to 5 HP. Sharpen adds 2 damage to every attack for this run. Rest restores up to 10 party HP. Defeat removes party perks. A victory also gives a permanent Prism crown. Hero power still determines XP, while the run boost changes damage.

## Two demonstrations
- **Recruitment.** Start with Piplup. A single strike defeats Larvitar. Recruit Larvitar and demonstrate the advantage over Hisuian Zoroark. Restart the app and verify the same party. Switch back to Piplup to see damage fall from 9 to 6.
- **Crown route on a fresh day.** Start with Piplup. Use Pulse whenever ready. Pick Sharpen at the first three camps and Rest at the fourth. Facing Eternatus with 23 HP, strike for 11, pulse for 18 and strike for 11. Seven HP remain. The test trace includes a second run, a recruitment and a switch.

## Evidence and persistence
The authenticated callable reads the saved hero. Each battle command carries its UTC day, expected daily win index, turn sequence, move and optional teammate ID. The server derives damage, charge, camp eligibility, roster, victory and rewards. Every accepted battle command advances the sequence. A delayed command with a stale sequence fails even if no foe has fallen yet. Clients cannot write hero or guild documents directly.

Hero fields run, seq, attempt and crowns are additional server-owned fields. A missing run on a previous save opens starter selection. The preview uses a separate browser save. Cloud movement checks can reject duplicates and implausible changes, but a compromised device can still forge plausible readings. The cloud project, platform permissions and real walking need the live checks in ACCEPTANCE.md.

Recreate the parity fixture from the project root with **node functions/trace.js**. Compare the output to test/cloud_turns.json. Run **flutter test** to replay every recorded move in Dart and compare all saved turn fields, XP and the bag. The test also replays each previous command to confirm rejection. The browser demo embeds the same JavaScript as the server, with no Firebase calls. Run **node preview/build.cjs** to regenerate Pokerouge.html.

## Balance checks
Run **node functions/routes.js** for six combinations of starting Pokémon and route. Each simulation starts with 500 steps. It branches at every legal attack and camp decision while automatically switching to a favorable teammate when available. It omits full-health rests. These are counts of distinct sequences under that policy, not estimates of player victory rates.

| Route | Starter | Sequences | Victories | Victories with recruits |
|---|---|---:|---:|---:|
| 1 | Chimchar | 3448 | 1498 | 1364 |
| 1 | Piplup | 1402 | 1058 | 891 |
| 1 | Turtwig | 1459 | 990 | 859 |
| 2 | Chimchar | 3478 | 1885 | 1716 |
| 2 | Piplup | 1538 | 998 | 884 |
| 2 | Turtwig | 3671 | 1794 | 1677 |

Each combination has wins with and without recruitment. The script exits with an error if either kind disappears. See routes.txt for an example sequence from each combination.

Version 1.3 resets an older in-progress lineup because its IDs have changed. It retains stored hero progression and daily step credit when the previous save is accessible. The browser and app use separate saves.
