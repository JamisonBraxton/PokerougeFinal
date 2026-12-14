# Repeatable acceptance checks

Run automated suites using README.md. These are acceptance criteria. Only the separate test outputs record completed runs. Use two disposable accounts A and B for live checks.

| Area | Normal path and boundary | Failure and recovery | Evidence |
|---|---|---|---|
| Identity | Register A, reset email password, sign in through GitHub on a separate account. Save a 3-character name and then an 18-character one. | Reject blank, 19 characters and invalid class. B cannot get A. After reconnect A sees the saved crest. | Server and emulator tests. Providers need live verification. |
| Steps | Grant access, start at 200, then record 245. Repeat 245. Expect 45. Reboot, start at zero, then 10. Expect 55. | Deny motion, remove the sensor or send a sample 150 seconds late. No reward. Retry after authorization or a fresh sample. | Server tests. Hardware check pending. |
| Encounters | Choose Piplup. At 99 steps reject Strike. At 100 allow the first knockout once. Ten is the daily maximum. | Submit a forged reward and two identical turns. Expect only 25 XP on the first win. Disconnect, retry after refresh. | Server and Firestore concurrency tests. |
| Progress | Combine a first wave win with a daily claim. Expect level 2, power 6, key and stone after relaunch. | Edit XP directly as A. Expect denial. With no connection cached progress remains readable if already downloaded. | Widget, server and emulator tests. |
| Daily quest | Reach exactly the goal. Race two claims. Verify one award. | Submit yesterday’s day after UTC midnight. Expect rejection, refresh and check the new goal. | Server and emulator tests. |
| Guild | Create LUNA, join with B. Repeat the same counter, then try a tie. Verify equal rank. | Duplicate code, second membership and a nonmember read fail. After reconnection one member row remains. | Engine, widget and emulator tests. Live tie check pending. |
| AI | Compare all twelve goals with the CSV. Try the level and day controls on Hero. | Feed 99,999 in Quest Lab. Expect 500. No writes occur. In airplane mode the preview still works. | Flutter and server tests. |
| Portrait | Upload a small JPEG. Check progress and reload. | Reject a foreign read, wrong MIME and exactly 2 MiB. Interrupt the connection and retry after reconnecting. | Storage rules tested. UI upload pending. |
| Notifications and journal | Subscribe, create news as admin, open trail from a notification. Level up and read one journal entry. | Reject a player announcement. Deny permission and retry. Duplicate level delivery overwrites the same journal ID. | Admin rule tested. Deployed triggers pending. |
| Operations | Toggle winter. Compare Analytics events with the funnel. Confirm an admin QA crash appears after restart. | Offline config keeps the current theme. Standard players cannot open the test action. Check delayed console processing. | Live console checks pending. |

### Wilds checks
1. Try to start with the boss, recruit twice, switch to an absent teammate or use Pulse without two charges. Each command must fail without XP.
2. Run the two examples in WILDS.md. Reload in camp and after recruiting. Check saved HP, current wave and roster.
3. Interrupt a cloud turn. Refresh before retrying. The previous move sequence must be rejected if it committed. Confirm the opposing HP only changed once.
4. Check that a defeat resets the team without removing XP. Complete two five-wave runs. Reject an eleventh win. Rotate to tomorrow and verify the crown remains.
