# Pokerouge
Course topic — StepQuest. An independent student walking game. The package identifier stays com.jbraxton.stepquest for Firebase compatibility. See [graphic credits](CREDITS.md).
A Flutter walking RPG for Android • Jamison Braxton • Winter 2026 undergraduate project

![Moonvale](assets/vale.png)

Version 1.3 features a five-wave creature run with party switching, matchup bonuses, camp choices and a final boss. See [Wilds rules and winning route](docs/WILDS.md). For a quick desktop demo, download Pokerouge.html and open it locally. The browser version uses simulated activity. Use the Flutter app for the rubric demonstration.

## Try the practice build
Install the practice APK on Android 7.0 or newer. The testing key is for coursework. This build saves locally and can run without an account. It has no Firebase backend connection. Uninstalling erases practice data. The installable APK ships separately from Git. A prior test APK may use another signing key. Uninstalling that build deletes its local save.

1. Enter Rowan, select a class and tap **Begin journey**. Pick Piplup in Wilds and open Trail.
2. Tap **Simulate 100 steps** five times. Claim the 75 XP quest, return to Wilds and use Strike for 8 damage. Recruit Larvitar. Hero shows level 2, 100 XP, a Dawn key and a Moonstone.
3. Open Guild, enter **VALE** and join. The other two names are simulations. At 500 steps Rowan has 10 points. At 1,000 steps a guild seal grants 30 XP.
4. Reopen the app. Check the inventory. On a compatible phone, choose **Connect step counter** on the Trail tab and grant activity access. The first reading establishes a baseline. Walk with the app open. An emulator may have no step sensor.

## Build from the project root
Use Flutter 3.50.3 with Dart 3.14.3, JDK 17, Android SDK 34, 35 and 36, build tools 36, NDK 28.2.13676358 and CMake 3.22.1. Android Studio can install SDK components. Use Node 22 for deployed Functions. Local server tests ran under Node 24. The Firebase emulators used Java 21. Run flutter doctor first.

    flutter clean
    flutter pub get
    flutter analyze
    flutter test
    flutter build apk --release
    flutter run

The release build uses Android's debug signing key for sideloading. Find it at build/app/outputs/flutter-apk/app-release.apk. Use an independent signing key for a store release. If a previous installation uses another key, uninstall that test copy after preserving any needed local progress.

## Connect the cloud build
Use a dedicated test project with a configured billing plan for Functions and Storage. Review potential charges before deployment. No private keys, account credentials or Firebase project files ship with this repository.

1. Register Android package **com.jbraxton.stepquest** in Firebase. Add the signing certificate fingerprints for the machine building the app. Download google-services.json to android/app/google-services.json. Keep it untracked. The Gradle setup applies Google Services and Crashlytics when that file is present.
2. Enable Email/Password and GitHub under Authentication. In GitHub create an OAuth app with the callback URL shown by Firebase. Put its client ID and secret in the provider settings only. Create Firestore in Native mode and a default Storage bucket. Link Analytics and enable Crashlytics and Cloud Messaging. Use us-central1 for Functions.
3. Run the following from the repository root. Replace YOUR_PROJECT_ID with the actual project. Ensure the CLI account controls that project and review rules before replacing an existing deployment.

       npm install -g firebase-tools
       firebase login
       npm ci --prefix functions
       firebase deploy --project YOUR_PROJECT_ID --only firestore:rules,firestore:indexes,storage,functions
       flutter build apk --release --dart-define=CLOUD=true
       flutter run --dart-define=CLOUD=true

4. In Remote Config publish a Boolean named **winter**. Toggle it and tap **Refresh season** on Hero. The app keeps the previous theme if fetch fails.
5. For administrator-only actions use an authorized Admin SDK environment with Application Default Credentials. From functions run **node grant-admin.js YOUR_PROJECT_ID TEST_UID** for a dedicated test account. Verify both values before running. Sign out and back in. Player class is cosmetic and never grants privilege. Remove the claim with the same command plus **remove** when finished.
6. On one device opt into trail announcements. On a second, use the administrator action to send the fixed announcement. Check foreground navigation and tap the background notification. The trails topic is public, so messages contain no private data. Use a Google Play enabled device for FCM. Subscriptions are device-wide, and can be turned off in Hero.
7. For Analytics run **adb shell setprop debug.firebase.analytics.app com.jbraxton.stepquest**. In DebugView inspect quest_hero, quest_steps, quest_battle and quest_claim. In Analytics Explore create an open funnel with those events in order. Use **adb shell setprop debug.firebase.analytics.app .none.** for ordinary collection. Allow for processing time and show real console evidence.
8. For the crash exercise run **flutter run --release --dart-define=CLOUD=true --dart-define=QA=true**. Only the test admin sees the confirmation dialog. Crash the disposable test build, reopen and verify the report and readable frames in Crashlytics. The build uses no Dart obfuscation. Verify mapping uploads for the exact build before presenting. Keep QA off in submitted builds.

## Repeat the checks
From the root, use these commands. Emulator checks target the demo namespace and clear only that emulator's Firestore data. The suite calls the actual turn handler in process. It does not exercise deployed triggers, providers or push delivery.

    npm ci --prefix functions
    npm test --prefix functions
    node functions/evaluate.js
    npm ci --prefix verification
    npx --prefix verification firebase emulators:exec --only firestore,storage --project demo-stepquest "node verification/check.js"

For Windows PowerShell, the last line can also use **.\verification\node_modules\.bin\firebase.cmd** in place of **npx --prefix verification firebase**. Run all commands in the same folder as firebase.json. The workflow in .github/workflows builds a practice APK and runs checks on push or manual dispatch.

## Project materials
- [Practice walkthrough](docs/Pokerouge-Walkthrough.mp4) shows a captioned Flutter practice run. [Practice APK build notes](docs/android/BUILD.md) records the release check.
- [Presentation](docs/Presentation.html) opens offline after extraction. Keep the folder structure intact.
- [Demo guide](docs/DEMO.md) contains a 22-minute plan and practice answers. [Acceptance checks](docs/ACCEPTANCE.md) map each feature to verification.
- [Design and evaluation](docs/DESIGN.md) explains the data model, trade-offs and measured comparison. [AI usage log](AI_Usage_Log.md) discloses assistance.
- [Proposal and wireframes](docs/PROPOSAL.md) document the design. [Submission checklist](docs/SUBMISSION.md) identifies remaining live evidence.

This source snapshot excludes old commits containing discarded art. It does not establish prior student work, a submitted proposal, team participation, hosted issues, Firebase deployment or a presenter recording.
