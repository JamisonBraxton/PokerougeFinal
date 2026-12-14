# Pokerouge • 22-minute presentation plan
Jamison Braxton • undergraduate track

This is a rehearsal guide. Record a real walkthrough with each presenter speaking and making a change. The assignment screenshots omit the two exact required presentation prompts and curated lifecycle questions. Match the following practice answers against those prompts before recording.

## Before recording
Open Presentation.html in a browser, press Full screen and use the arrow keys. Keep the assets and docs folders together. Start the cloud build from a clean checkout. Prepare a separate Firebase test project, two throwaway player accounts, one admin account, a small synthetic JPEG, and an Android phone with a step counter. Keep private tokens and console user details out of frame. Arrange one user with enough credited steps to demonstrate a quest. Show the practice label whenever using synthetic steps.

| Time | Slides | What to show and explain |
|---|---|---|
| 0–2 min | 1–2 | Introduce the walking game. Sign in, show a failed name, set the class and upload a portrait. Reload it. Point out the difference between a cloud character and a practice save. |
| 2–5 min | 3 | Deny physical activity, then allow it. Establish a baseline and take a short walk. Compare the sensor delta with the displayed total. Run the duplicate, reset and delay tests. |
| 5–8 min | 4 | Select Piplup. Show Strike locked below 100 steps, then defeat Larvitar. Recruit it, switch leads and explain the damage preview. Claim a quest and inspect the inventory and level journal after a restart. Show the two concurrent requests in verification/check.js. |
| 8–10 min | 5 | Create a guild and join from a second account. Explain the point sum and cap. Repeat a reading. Check the total and bonus. |
| 10–13 min | 6–8 | Run the evaluation, change the last synthetic input as shown below and compare both goals. Discuss the rest-day failure, the fallback and what the guardrail cannot measure. |
| 13–16 min | 9 | Follow a tap through the callable transaction to the Firestore listener. Show cross-account denial and a direct XP write denial. Disconnect, reopen the cache, try a move, then reconnect and refresh. |
| 16–19 min | 10 | Trigger a trail announcement. Show the foreground alert and tap a background notification. Publish winter and refresh the season. Show Analytics events and the funnel. Trigger a QA crash, reopen the app and show the console report when available. |
| 19–22 min | 11 | Run tests and explain a live change. Discuss AI assistance, limitations and next steps. Each presenter answers an owned lifecycle question and shows attributable evidence. |

## Practice question 1
**How can repeated sensor events or repeated taps affect fairness?**

The server stores the last accepted counter and timestamp for the UTC day. If a reading moves from 200 to 245, only the difference of 45 counts. A second 245 adds nothing. The server also checks the next encounter number and turn sequence before paying XP. If two requests race, Firestore retries the conflicting transaction against the new state. The second request can no longer satisfy the original conditions. Show the concurrency test and the final 100 XP after one battle and one claim.

## Practice question 2
**Why choose an adaptive quest instead of 5,000 steps for everyone?**

The same target can be out of reach for one player and trivial for another. The lower median limits the effect of a single unusually high day. In 12 synthetic cases, 8 reached the adaptive goal and 3 reached the fixed goal. At 5,100 steps on an unexpected rest day the adaptive goal missed by 900. The engine cannot infer fatigue, and a completed quest does not establish a fitness benefit.

## Lifecycle practice and live modification
**What happens after a tap if the connection fails?**

Flutter sends the day and current encounter index plus the turn sequence through turn. The authenticated function reads the hero and checks all three values. A timeout can occur after the commit. Refresh first, then compare wins and inventory before retrying. The server rejects stale requests. A Firestore cache can show the previous state until reconnection.

On Hero, scroll to Quest Lab. Change the latest day, move the level slider, then send an unusual reading to see the 500-step fallback. From functions, run the following command. The outputs are 4,200 and 6,500. Change the level and discuss the cap.

    node -e "const {target}=require('./engine'); for(const n of [2100,6400]) console.log(target([6500,6600,n],6))"

For a live code change, change the guild cap from 100 to 80 in contribute on a disposable branch. Predict a total of 100 instead of 120 in the two-member test. Run npm test, explain the failing assertion, then update the test and mirror the cap in the Flutter practice board if retaining the change. Restore the original rules for the demo.

## Recording handoff
Record the actual app and live explanation. Upload the video to an approved host, allow grader access, and check playback in a signed-out window. Include the repository URL, tested APK or release link, slide link or deck, and video URL in the submission. Do not substitute test screenshots for the recording.
