# Design and evaluation

Read [Wilds rules](WILDS.md) for the turn engine, party state and crown route.

## From Android to a saved turn
MainActivity checks activity permission before registering TYPE_STEP_COUNTER. Each EventChannel sample carries the cumulative count, a UTC millisecond timestamp derived from elapsed real time, and the Android boot count. Flutter keeps the latest unsent sample and spaces sends by about eight seconds. A rejected sample never awards progress. A later cumulative reading can recover a gap within the same boot and day.

In a cloud build, Firebase Auth supplies the identity. Journey.turn sends the action, day and relevant inputs to the callable function. The function chooses the hero path from the verified user ID, reads the state and runs the engine inside a Firestore transaction. It commits the hero and any affected guild together. A Firestore listener redraws the UI. The client cannot assign XP or submit a practice total. Practice uses SharedPreferences and a separate Dart implementation. There is no import from practice to a real account.

## Firestore and Storage
| Path | Main fields and permissions |
|---|---|
| heroes/{uid} | Private name, role, avatar flag, XP, level, power, inventory bag, UTC day, wins, steps, last sample, daily goal, reason, claim flag, guild, bonus day current party and battle state, turn sequence, attempt rotation, crowns and up to seven recent active daily totals. Only the owner can get it. The server writes. |
| heroes/{uid}/levels/{level} | Server-only event. The chronicle trigger uses the level as its stable journal ID. |
| heroes/{uid}/journal/{level} | Owner-readable level, text and time. The level and time descending composite index supports the recent journal query. |
| guilds/{code} | Server writes day, members, board and total. Members can read their guild. Entries contain UID, name and points. |
| news/{id} | Admin-only create with a fixed title and server time. The broadcast trigger sends an FCM topic notification with a quest route. |
| portraits/{uid}/hero.jpg | Private Storage object below 2 MiB. MIME must be image/jpeg. Flutter checks the initial JPEG bytes. Metadata alone cannot establish file safety. |

The admin custom claim controls announcements. Users choose a cosmetic class separately. Analytics events have fixed names with no step count, hero name or email parameter. No location or external AI service is used. Firebase SDKs can collect identifiers and diagnostics. Use throwaway accounts and synthetic portraits. Hero data remains until administrative deletion, and a dormant account retains its last data until refresh. Production would need explicit retention, deletion and consent controls.

## Four implementation challenges
1. **Sensor and game state.** Adding cumulative totals directly would count earlier steps again. The first sample each day or after a new boot sets a baseline. Older boot IDs, repeats and decreasing counts earn nothing. Reject samples over two minutes old, over five seconds ahead, outside the UTC day or above four steps per second plus five steps of slack. A reset without a boot change can undercount until the previous high-water mark returns. Only use one tracking device per account. Motion data still comes from an untrusted client. Server checks cannot detect every plausible forgery.
2. **Balance.** Every 100 steps unlocks one deterministic encounter, up to ten per UTC day. The server checks the UTC day, win index and move sequence. Ordinary wins cycle through Moonstone, Sun leaf and Star relic. The boss drops a Prism crown. XP equals 20 plus power capped at 10 extra. Every 100 total XP adds a level. Power equals level plus four. Each daily goal earns 75 XP and a key once. The count caps at 30,000 and quests never subtract from it. No streak penalties apply.
3. **Persistence.** UTC midnight expires quests, even if local clocks change. The next turn rotates the day. The daily goal locks until rollover. Yesterday’s quest cannot be claimed today. XP, levels and items persist. The app checks for rollover periodically and on resume. A cloud cache may be stale. Reconnect and refresh before retrying. An offline turn is never credited speculatively. Stopping the listener does not erase a sensor baseline, so later readings can include steps taken during the gap.
4. **Guild fairness.** Up to 50 members share a code. One account can join one guild. Each user has one row per day. Replace its value with the current total divided by 50, rounded down and capped at 100. Recompute the sum instead of incrementing it. Ties share rank. A 20-point contribution grants 30 XP and a seal once daily. Earlier steps that day count on joining. The cap limits domination but does not offset every mobility difference. One guild document keeps transactions simple and can become a write bottleneck.

## Daily challenge logic
This rule-based recommender uses level and the previous seven UTC days with positive activity. Sort the counts and take the lower median. With at least three valid counts, multiply by 0.90 plus 0.025 for each level above one, capped at 1.05. If the latest count falls below 60% or exceeds 160% of the median, use 0.65 instead. Round down to a multiple of 50 and constrain to 100–8,000. Missing history or any invalid count outside 1–30,000 yields a low-confidence 500-step starter quest. Live input validation rejects bad samples before they enter the history. Quest Lab allows a synthetic variation without changing rewards.

## Fixed evaluation
Run node functions/evaluate.js. Each row in scenarios.csv contains synthetic history, level, a hypothetical end-of-day total, both goals and a game effort limit. Completion means the total reaches the goal. The overexertion guardrail is a design proxy, never a medical measure. A violation means the proposed goal exceeds 110% of the lower median, bounded to 100–8,000, or exceeds 500 for sparse or invalid inputs.

| Metric | Adaptive | Fixed 5,000 |
|---|---:|---:|
| Completion | 8/12 (66.7%) | 3/12 (25.0%) |
| Above effort limit | 0/12 | 8/12 |
| Invalid histories with a starter fallback | 2/2 | 0/2 |

The rest-day scenario reaches 5,100 but misses 6,000. The active case misses 7,950 by 50. The corrupt case misses even the fallback by 100. The guardrail favors the adaptive rule by construction. A small hand-designed dataset cannot estimate population benefit or medical risk. A larger evaluation should track opt-outs, user preferences and performance across activity bands. A manual lighter-day choice would address unobserved fatigue.
