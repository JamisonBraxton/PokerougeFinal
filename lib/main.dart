import 'dart:async';
import 'dart:convert';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'practice.dart';
part 'wilds.dart';

const mint = Color(0xff78efd1),
    gold = Color(0xffffcc78),
    ink = Color(0xff101125),
    panel = Color(0xff20213e),
    soft = Color(0xffc2c4df);
const cloud = bool.fromEnvironment('CLOUD');
final messenger = GlobalKey<ScaffoldMessengerState>();
void say(String text) {
  if (text.isEmpty) return;
  messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
    );
}

String errorText(Object e) {
  if (e is FirebaseException) return e.message ?? e.code;
  if (e is FormatException) return e.message;
  if (e is PlatformException) return e.message ?? e.code;
  return 'Service unavailable. Check connectivity and retry.';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool ready = false;
  if (cloud) {
    try {
      await Firebase.initializeApp();
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      ready = true;
    } catch (_) {}
  }
  runApp(QuestApp(ready: ready));
}

class QuestApp extends StatelessWidget {
  final bool ready;
  const QuestApp({super.key, this.ready = false});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    scaffoldMessengerKey: messenger,
    title: 'Pokerouge',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
      ).copyWith(primary: mint, surface: panel, onPrimary: ink),
      appBarTheme: const AppBarTheme(
        backgroundColor: ink,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xff191a33),
        indicatorColor: Color(0xff36575a),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ink,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    home: ready
        ? StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (c, s) => s.data == null
                ? const Login()
                : Journey(key: ValueKey(s.data!.uid), uid: s.data!.uid),
          )
        : cloud
        ? const Scaffold(
            body: Center(
              child: Text(
                'Firebase setup failed. Check Android configuration.',
              ),
            ),
          )
        : const Journey(),
  );
}

Widget scene() => ClipRRect(
  borderRadius: BorderRadius.circular(20),
  child: Image.asset(
    'assets/vale.png',
    width: double.infinity,
    fit: BoxFit.cover,
  ),
);
Widget label(String text, [Color color = mint]) => Text(
  text,
  style: TextStyle(
    fontSize: 12,
    letterSpacing: 1.5,
    fontWeight: FontWeight.w800,
    color: color,
  ),
);
Widget title(String s, [double size = 24]) => Text(
  s,
  style: TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    letterSpacing: -.6,
    height: 1.2,
  ),
);
Widget note(String text) =>
    Text(text, style: const TextStyle(color: soft, height: 1.5));
Widget stack(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 12,
  children: children,
);
Widget card(List<Widget> children) => Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: panel,
    borderRadius: BorderRadius.circular(22),
  ),
  child: Material(type: MaterialType.transparency, child: stack(children)),
);
Widget page(List<Widget> children) => SafeArea(
  child: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 580),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
        children: [stack(children)],
      ),
    ),
  ),
);

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String email = '', password = '';
  bool busy = false;
  Future<void> auth(String mode) async {
    setState(() => busy = true);
    try {
      final f = FirebaseAuth.instance;
      if (mode != 'github' && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email))
        throw const FormatException('Enter a valid email.');
      switch (mode) {
        case 'reset':
          await f.sendPasswordResetEmail(email: email);
          say('Check your inbox for a reset link.');
        case 'github':
          await f.signInWithProvider(GithubAuthProvider());
        case 'new':
          await f.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        default:
          await f.signInWithEmailAndPassword(email: email, password: password);
      }
    } catch (e) {
      say(errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: page([
      const SizedBox(height: 14),
      scene(),
      title('Pokerouge', 36),
      note('Walk the Moonvale trail. Build a hero with every step.'),
      TextField(
        onChanged: (v) => email = v.trim(),
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email'),
      ),
      TextField(
        onChanged: (v) => password = v,
        obscureText: true,
        decoration: const InputDecoration(labelText: 'Password'),
      ),
      FilledButton(
        onPressed: busy ? null : () => auth('login'),
        child: const Text('Sign in'),
      ),
      OutlinedButton(
        onPressed: busy ? null : () => auth('github'),
        child: const Text('Continue with GitHub'),
      ),
      TextButton(
        onPressed: busy ? null : () => auth('new'),
        child: const Text('Create account'),
      ),
      TextButton(
        onPressed: busy ? null : () => auth('reset'),
        child: const Text('Reset password'),
      ),
      if (busy) const LinearProgressIndicator(),
    ]),
  );
}

class Journey extends StatefulWidget {
  final String? uid;
  const Journey({super.key, this.uid});
  @override
  State<Journey> createState() => _JourneyState();
}

class _JourneyState extends State<Journey> with WidgetsBindingObserver {
  Data p = initial();
  bool get online => widget.uid != null;
  bool busy = false,
      loaded = false,
      admin = false,
      winter = false,
      cache = false,
      subscribed = false;
  String status = 'Counter off',
      fault = '',
      code = '',
      draft = '',
      role = 'Scout';
  int tab = 0;
  double? progress;
  Uint8List? avatar;
  final subs = <StreamSubscription>[];
  StreamSubscription? counter;
  Timer? timer;
  Data? pending;
  int lastSend = 0;
  DocumentReference<Data> get hero =>
      FirebaseFirestore.instance.collection('heroes').doc(widget.uid);
  Reference get portrait =>
      FirebaseStorage.instance.ref('portraits/${widget.uid}/hero.jpg');
  void update(VoidCallback f) {
    if (mounted) setState(f);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!loaded || busy) return;
      if (p['day'] != today()) {
        turn('refresh');
        return;
      }
      flush();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    counter?.cancel();
    for (final s in subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && loaded && !busy) turn('refresh');
  }

  void accept(Data next) {
    upgradeRoster(next);
    if (!loaded || p['name'] != next['name'] || p['role'] != next['role']) {
      draft = next['name'];
      role = next['role'];
    }
    update(() {
      p = next;
      loaded = true;
      fault = '';
    });
    if (online && p['avatar'] == true && avatar == null) download();
  }

  Future<void> start() async {
    try {
      if (!online) {
        final store = await SharedPreferences.getInstance();
        final raw = store.getString('practice');
        final Data next = raw == null ? initial() : jsonDecode(raw);
        rotate(next);
        accept(next);
        return;
      }
      subs.add(
        hero.snapshots(includeMetadataChanges: true).listen((snap) {
          update(() => cache = snap.metadata.isFromCache);
          if (snap.exists) accept(snap.data()!);
        }, onError: (Object e) => update(() => fault = errorText(e))),
      );
      subs.add(
        FirebaseMessaging.onMessage.listen((m) {
          say(m.notification?.body ?? 'Quest update');
          route(m);
        }),
      );
      subs.add(FirebaseMessaging.onMessageOpenedApp.listen(route));
      configure();
      await turn('refresh');
    } catch (e) {
      update(() => fault = errorText(e));
    }
  }

  void route(RemoteMessage? m) {
    if (m?.data['route'] == 'quest') update(() => tab = 1);
  }

  Future<void> configure() async {
    try {
      final token = await FirebaseAuth.instance.currentUser!.getIdTokenResult(
        true,
      );
      final prefs = await SharedPreferences.getInstance();
      update(() {
        admin = token.claims?['admin'] == true;
        subscribed = prefs.getBool('alerts') ?? false;
      });
      route(await FirebaseMessaging.instance.getInitialMessage());
      await season();
    } catch (e) {
      say(errorText(e));
    }
  }

  Future<void> season() async {
    try {
      final r = FirebaseRemoteConfig.instance;
      await r.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 8),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await r.fetchAndActivate();
      update(() => winter = r.getBool('winter'));
    } catch (_) {
      say('Season unavailable. Keeping current theme.');
    }
  }

  Future<void> alerts() async {
    try {
      final m = FirebaseMessaging.instance;
      if (!subscribed) {
        final settings = await m.requestPermission();
        if (settings.authorizationStatus != AuthorizationStatus.authorized)
          throw const FormatException('Notifications are off.');
        await m.subscribeToTopic('trails');
      } else {
        await m.unsubscribeFromTopic('trails');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('alerts', !subscribed);
      update(() => subscribed = !subscribed);
    } catch (e) {
      say(errorText(e));
    }
  }

  Future<void> turn(String kind, [Data args = const {}]) async {
    if (busy || !mounted) return;
    update(() => busy = true);
    try {
      final a = {'kind': kind, 'day': p['day'], ...args};
      String result;
      if (online) {
        final res = await FirebaseFunctions.instance
            .httpsCallable('turn')
            .call(a)
            .timeout(const Duration(seconds: 18));
        result = res.data.toString();
        if ([
          'hero',
          'battle',
          'claim',
          'join',
          'create',
          'steps',
        ].contains(kind)) {
          unawaited(
            FirebaseAnalytics.instance
                .logEvent(name: 'quest_$kind')
                .catchError((_) {}),
          );
        }
      } else {
        final Data copy = jsonDecode(jsonEncode(p));
        result = practice(copy, a);
        final prefs = await SharedPreferences.getInstance();
        if (!await prefs.setString('practice', jsonEncode(copy)))
          throw const FormatException('Could not save progress.');
        accept(copy);
      }
      if (kind != 'refresh' && kind != 'steps') say(result);
      update(() {
        fault = '';
        if (kind == 'steps') status = 'Counter active';
        if (kind == 'hero') tab = 0;
      });
    } catch (e) {
      if (kind == 'steps') update(() => status = errorText(e));
      if (kind == 'refresh')
        update(() => fault = errorText(e));
      else
        say(errorText(e));
    } finally {
      update(() => busy = false);
    }
  }

  void flush() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (pending == null || busy || now - lastSend < 8000) return;
    final sample = pending!;
    pending = null;
    lastSend = now;
    turn('steps', sample);
  }

  void motion() {
    if (counter != null) {
      counter?.cancel();
      counter = null;
      pending = null;
      update(() => status = 'Counter off');
      return;
    }
    update(() => status = 'Waiting for movement…');
    counter = const EventChannel('quest/steps').receiveBroadcastStream().listen(
      (event) {
        pending = Data.from(event as Map);
        flush();
      },
      onError: (Object e) {
        counter?.cancel();
        counter = null;
        update(() => status = errorText(e));
      },
    );
  }

  Future<void> download() async {
    try {
      final bytes = await portrait.getData(2097152);
      update(() => avatar = bytes);
    } catch (_) {
      say('Portrait unavailable. Retry from Hero.');
    }
  }

  Future<void> upload() async {
    try {
      final pick = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        imageQuality: 80,
      );
      if (pick == null) return;
      final bytes = await pick.readAsBytes();
      if (bytes.length < 3 ||
          bytes.length >= 2097152 ||
          bytes[0] != 255 ||
          bytes[1] != 216)
        throw const FormatException('Choose a JPEG under 2 MB.');
      update(() => progress = 0);
      final task = portrait.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final sub = task.snapshotEvents.listen(
        (e) => update(() => progress = e.bytesTransferred / bytes.length),
        onError: (_) {},
      );
      try {
        await task;
      } finally {
        await sub.cancel();
      }
      await turn('avatar');
      await download();
    } catch (e) {
      say(errorText(e));
    } finally {
      update(() => progress = null);
    }
  }

  Widget button(String text, VoidCallback? action) =>
      FilledButton(onPressed: busy ? null : action, child: Text(text));
  Widget identity() => card([
    label(p['name'] == '' ? 'CREATE YOUR HERO' : 'CUSTOMIZE'),
    TextFormField(
      initialValue: draft,
      maxLength: 18,
      onChanged: (s) => draft = s.trim(),
      decoration: const InputDecoration(
        labelText: 'Hero name',
        hintText: '3–18 characters',
      ),
    ),
    Wrap(
      spacing: 8,
      children: [
        for (final r in ['Scout', 'Mage', 'Keeper'])
          ChoiceChip(
            label: Text(r),
            selected: role == r,
            onSelected: (_) => setState(() => role = r),
          ),
      ],
    ),
    note('Class changes your crest. All classes earn the same rewards.'),
    button(
      p['name'] == '' ? 'Begin journey' : 'Save hero',
      () => turn('hero', {'name': draft, 'role': role}),
    ),
  ]);
  Widget crest() => CircleAvatar(
    radius: 24,
    backgroundColor: const Color(0xff443668),
    foregroundImage: avatar == null ? null : MemoryImage(avatar!),
    child: Icon(
      p['role'] == 'Mage'
          ? Icons.auto_awesome
          : p['role'] == 'Keeper'
          ? Icons.shield_outlined
          : Icons.explore_outlined,
      color: gold,
    ),
  );
  Widget track(int value, int goal) => TweenAnimationBuilder<double>(
    tween: Tween(end: min(1.0, value / goal)),
    duration: const Duration(milliseconds: 400),
    builder: (_, v, child) => LinearProgressIndicator(
      value: v,
      minHeight: 10,
      borderRadius: BorderRadius.circular(8),
      backgroundColor: ink,
    ),
  );
  List<Widget> trail() {
    final int s = p['steps'], goal = p['goal'], w = p['wins'];
    final bool claimed = p['claimed'];
    final area = [
      'Moonvale',
      'Ember Ridge',
      'Starfall Keep',
    ][(p['level'] - 1) % 3];
    return [
      Row(
        children: [
          crest(),
          const SizedBox(width: 12),
          Expanded(child: title(p['name'], 21)),
          label("LV ${p['level']}", gold),
        ],
      ),
      scene(),
      label(
        winter
            ? '❄  WINTER TRAIL'
            : 'CHAPTER  ${p['level']}    /    $area'.toUpperCase(),
        winter ? Colors.lightBlueAccent : gold,
      ),
      title(
        [
          'Cross the silver river',
          'Wake the hill beacons',
          'Open the moon gate',
        ][(p['level'] - 1) % 3],
        26,
      ),
      card([
        label('DAILY QUEST    /    UTC'),
        title('$s / $goal steps', 27),
        track(s, goal),
        note(p['reason']),
        if (!online)
          OutlinedButton.icon(
            onPressed: busy ? null : () => turn('simulate'),
            icon: const Icon(Icons.directions_walk),
            label: const Text('Simulate 100 steps'),
          ),
        button(
          claimed
              ? 'Dawn key collected'
              : s >= goal
              ? 'Claim 75 XP'
              : '${goal - s} steps to go',
          !claimed && s >= goal ? () => turn('claim') : null,
        ),
      ]),
      button('Wilds  •  $w of 10 wins', () => update(() => tab = 0)),
      card([
        label('MOTION'),
        Text(status),
        note(
          'Start before walking. The first reading sets your starting point. Tap stop to pause listening.',
        ),
        OutlinedButton(
          onPressed: motion,
          child: Text(
            counter == null ? 'Connect step counter' : 'Stop listening',
          ),
        ),
      ]),
      note(
        'Quests reset at midnight UTC. Rest whenever you need to. There is no penalty for missing a day.',
      ),
    ];
  }

  Widget board(List rows) {
    rows.sort((a, b) => (b['points'] as int).compareTo(a['points']));
    final sum = rows.fold<int>(0, (v, r) => v + (r['points'] as int));
    return card([
      label('TODAY   /   $sum POINTS'),
      for (final row in rows)
        Row(
          children: [
            Text(
              '#${1 + rows.indexWhere((r) => r['points'] == row['points'])}   ',
              style: const TextStyle(color: gold),
            ),
            Expanded(child: Text(row['name'])),
            Text("${row['points']} pts"),
          ],
        ),
    ]);
  }

  List<Widget> guild() {
    final g = p['guild'];
    return [
      title('Guild hall', 30),
      note(
        'One point per 50 steps, capped at 100 per day. Ties share rank. Earn 30 XP and a seal at 20 points once per day.',
      ),
      if (g == '')
        card([
          label('FIND YOUR PARTY'),
          note(
            'Share a code to invite others. Membership is permanent in this version. Joining shares your hero name, account ID and daily points with members.',
          ),
          if (!online) note('Practice guild VALE has two simulated members.'),
          TextField(
            textCapitalization: TextCapitalization.characters,
            maxLength: 12,
            onChanged: (v) => code = v.trim().toUpperCase(),
            decoration: const InputDecoration(labelText: 'Guild code'),
          ),
          button('Join guild', () => turn('join', {'code': code})),
          OutlinedButton(
            onPressed: busy ? null : () => turn('create', {'code': code}),
            child: const Text('Create guild'),
          ),
        ])
      else ...[
        title(g),
        if (online)
          StreamBuilder<DocumentSnapshot<Data>>(
            stream: FirebaseFirestore.instance
                .collection('guilds')
                .doc(g)
                .snapshots(),
            builder: (_, s) {
              if (s.hasError)
                return note('Board unavailable. Refresh to retry.');
              if (!s.hasData) return const LinearProgressIndicator();
              final data = s.data!.data();
              return board(
                data?['day'] == today() ? List.of(data!['board']) : [],
              );
            },
          )
        else
          board([
            {'name': p['name'], 'points': min<int>(100, p['steps'] ~/ 50)},
            if (g == 'VALE') ...[
              {'name': 'Iris • simulated', 'points': 14},
              {'name': 'Lux • simulated', 'points': 6},
            ],
          ]),
        note(
          p['bonusDay'] == today()
              ? 'Guild seal collected today.'
              : 'Reach 1,000 steps to earn a guild seal.',
        ),
      ],
    ];
  }

  Future<void> broadcast() async {
    try {
      await FirebaseFirestore.instance.collection('news').add({
        'title': 'A new trail awaits you',
        'created': FieldValue.serverTimestamp(),
      });
      say('Announcement queued');
    } catch (e) {
      say(errorText(e));
    }
  }

  Future<void> crash() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Crash this test build?'),
        content: const Text(
          'The app will close. Reopen it to submit the test report.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Crash test'),
          ),
        ],
      ),
    );
    if (yes == true) FirebaseCrashlytics.instance.crash();
  }

  List<Widget> profile() => [
    Row(
      children: [
        crest(),
        const SizedBox(width: 12),
        Expanded(child: title(p['name'])),
      ],
    ),
    card([
      label("LEVEL ${p['level']}    /    POWER ${p['power']}", gold),
      track(p['xp'] % 100, 100),
      note("${p['xp']} total XP • ${100 - p['xp'] % 100} to next level"),
      title('Inventory', 20),
      if (p['bag'].isEmpty) note('Clear a wave to find your first relic.'),
      for (final e in (p['bag'] as Map).entries)
        Text('+   ${e.key}   × ${e.value}'),
    ]),
    identity(),
    const GoalLab(),
    note(
      'Twemoji graphics © Twitter and contributors. CC BY 4.0. Icons arranged for this game. github.com/twitter/twemoji • creativecommons.org/licenses/by/4.0/',
    ),
    if (online) ...[
      card([
        label('PORTRAIT'),
        if (progress != null) LinearProgressIndicator(value: progress),
        button('Upload JPEG', progress == null ? upload : null),
        TextButton(onPressed: download, child: const Text('Reload portrait')),
      ]),
      StreamBuilder<QuerySnapshot<Data>>(
        stream: hero
            .collection('journal')
            .where('level', isGreaterThanOrEqualTo: 2)
            .orderBy('level', descending: true)
            .orderBy('when', descending: true)
            .limit(5)
            .snapshots(),
        builder: (_, s) => card([
          label('CHRONICLE'),
          if (s.hasError)
            note('Journal unavailable. Check connection and index.')
          else if (s.data?.docs.isNotEmpty != true)
            note('New levels appear here.')
          else
            for (final entry in s.data!.docs) Text(entry['text']),
        ]),
      ),
      card([
        label('TRAIL SETTINGS'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Trail announcements'),
          value: subscribed,
          onChanged: (_) => alerts(),
        ),
        OutlinedButton(
          onPressed: season,
          child: Text(winter ? 'Winter active • Refresh' : 'Refresh season'),
        ),
        if (admin) button('Send trail announcement', broadcast),
        if (admin && const bool.fromEnvironment('QA'))
          TextButton(onPressed: crash, child: const Text('Crashlytics test')),
      ]),
    ] else
      note(
        'Practice saves stay on this device. Simulated steps and guild scores never transfer to Firebase.',
      ),
  ];
  @override
  Widget build(BuildContext context) {
    final active = loaded && p['name'] != '';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          winter ? '❄ Pokerouge' : 'Pokerouge',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: -.9,
          ),
        ),
        actions: [
          if (!online)
            const Padding(
              padding: EdgeInsets.only(right: 18),
              child: Text(
                'PRACTICE',
                style: TextStyle(
                  color: gold,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (online)
            IconButton(
              tooltip: 'Refresh',
              onPressed: busy ? null : () => turn('refresh'),
              icon: const Icon(Icons.refresh),
            ),
          if (online)
            IconButton(
              tooltip: 'Sign out',
              onPressed: () => FirebaseAuth.instance.signOut(),
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: KeyedSubtree(
        key: ValueKey(tab),
        child: page([
          if (busy) const LinearProgressIndicator(),
          if (cache) note('Cached save • reconnect to confirm rewards.'),
          if (fault != '') ...[
            note(fault),
            button('Retry', () => online ? turn('refresh') : start()),
          ],
          if (!loaded && fault == '')
            const Center(child: CircularProgressIndicator())
          else if (loaded && !active) ...[
            scene(),
            title('Welcome to Moonvale', 28),
            note('Build a party of wild spirits and face Eternatus.'),
            identity(),
          ] else if (active)
            ...(tab == 0
                ? wilds()
                : tab == 1
                ? trail()
                : tab == 2
                ? guild()
                : profile()),
        ]),
      ),
      bottomNavigationBar: active
          ? NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (v) => setState(() => tab = v),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.pets_outlined),
                  label: "Wilds",
                ),
                NavigationDestination(
                  icon: Icon(Icons.landscape_outlined),
                  label: 'Trail',
                ),
                NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  label: 'Guild',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Hero',
                ),
              ],
            )
          : null,
    );
  }
}

// Synthetic examples are isolated from the saved character and analytics.
class GoalLab extends StatefulWidget {
  const GoalLab({super.key});
  @override
  State<GoalLab> createState() => _GoalLabState();
}

class _GoalLabState extends State<GoalLab> {
  int last = 2100, level = 6;
  bool unusual = false;
  @override
  Widget build(BuildContext context) {
    final history = [6500, 6600, unusual ? 99999 : last];
    final goal = preview(history, level);
    return card([
      label('QUEST LAB'),
      title('Try a different day', 21),
      note(
        'Synthetic history • ${history.join(", ")} steps. This preview never changes your quest.',
      ),
      Text('Latest day: $last steps'),
      Slider(
        min: 100,
        max: 12100,
        divisions: 120,
        value: last.toDouble(),
        onChanged: unusual ? null : (v) => setState(() => last = v.round()),
      ),
      Text('Level $level'),
      Slider(
        min: 1,
        max: 10,
        divisions: 9,
        value: level.toDouble(),
        onChanged: (v) => setState(() => level = v.round()),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Send an unusual reading'),
        value: unusual,
        onChanged: (v) => setState(() => unusual = v),
      ),
      title('$goal adaptive / 5000 fixed', 20),
      note(
        unusual
            ? 'Invalid input • optional starter goal.'
            : last < 3900 || last > 10560
            ? 'Lighter quest after a sharp change.'
            : 'Steady pace • recent median adjusted by level.',
      ),
    ]);
  }
}
