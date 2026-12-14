import 'dart:math';

typedef Data = Map<String, dynamic>;
String today() => DateTime.now().toUtc().toIso8601String().split('T').first;
Data initial() => {
  'name': '',
  'role': 'Scout',
  'day': today(),
  'xp': 0,
  'level': 1,
  'power': 5,
  'steps': 0,
  'wins': 0,
  'bag': <String, dynamic>{},
  'claimed': false,
  'guild': '',
  'goal': 500,
  'reason': 'Starter quest • fewer than three active days.',
  'history': [],
};

int preview(List<int> h, int level) {
  if (h.length < 3 || h.any((n) => n < 1 || n > 30000)) return 500;
  final sorted = [...h]..sort();
  final m = sorted[(h.length - 1) ~/ 2];
  final ratio = h.last < m * .6 || h.last > m * 1.6
      ? 0.65
      : min(1.05, .9 + .025 * (level - 1));
  return ((m * ratio / 50).floor() * 50).clamp(100, 8000);
}

void upgradeRoster(Data p) {
  if (p['run'] != null && p['run']['roster'] != 12) {
    p['run'] = null;
    p['attempt'] = 0;
    p['seq'] = (p['seq'] ?? 0) + 1;
  }
}

void rotate(Data p) {
  upgradeRoster(p);
  if (p['day'] == today()) return;
  final h = p['history'] as List;
  if (p['steps'] > 0) h.add({'day': p['day'], 'n': p['steps']});
  h.removeWhere(
    (x) =>
        DateTime.parse(today()).difference(DateTime.parse(x['day'])).inDays > 7,
  );
  p.addAll({
    'history': h,
    'goal': preview([for (final e in h) e['n'] as int], p['level']),
    'day': today(),
    'steps': 0,
    'claimed': false,
    'wins': 0,
    'run': null,
    'seq': 0,
    'attempt': 0,
    'reading': null,
    'reason': 'Based on up to seven recent active days.',
  });
}

String practice(Data p, Data a) {
  rotate(p);
  void require(bool valid, String msg) {
    if (!valid) throw FormatException(msg);
  }

  void award(int xp, String item) {
    p['xp'] += xp;
    p['level'] = 1 + p['xp'] ~/ 100;
    p['power'] = 4 + p['level'];
    p['bag'][item] = (p['bag'][item] ?? 0) + 1;
  }

  final kind = a['kind'];
  if (kind == 'refresh') return '';
  if (kind == 'hero') {
    require(
      RegExp(r'^[a-zA-Z0-9 _-]{3,18}$').hasMatch(a['name']) &&
          ['Scout', 'Mage', 'Keeper'].contains(a['role']),
      'Use 3–18 letters, digits, spaces, _ or -',
    );
    p['name'] = a['name'];
    p['role'] = a['role'];
    return 'Hero saved';
  }
  require(p['name'] != '' && p['day'] == a['day'], 'Refresh your hero first.');
  var message = '';
  switch (kind) {
    case 'simulate':
      p['steps'] = min<int>(30000, p['steps'] + 100);
    case 'steps':
      final prev = p['reading'];
      final int raw = a['raw'], at = a['at'], boot = a['boot'];
      final lag = DateTime.now().millisecondsSinceEpoch - at;
      require(
        lag >= -5000 &&
            lag <= 120000 &&
            raw >= 0 &&
            DateTime.fromMillisecondsSinceEpoch(
              at,
              isUtc: true,
            ).toIso8601String().startsWith(today()),
        'Stale reading ignored.',
      );
      if (prev != null) {
        if (at <= prev['at'] || boot < prev['boot']) return '';
        if (boot == prev['boot']) {
          if (raw <= prev['raw']) return '';
          final int delta = raw - (prev["raw"] as int);
          require(
            delta <= (at - prev['at']) * .004 + 5,
            'Unusual pace. Waiting for a new reading.',
          );
          p['steps'] = min<int>(30000, p['steps'] + delta);
        }
      }
      p['reading'] = a;
    case 'battle':
      message = runMove(p, a, award);
    case 'claim':
      require(
        p['steps'] >= p['goal'] && !p['claimed'],
        'Quest locked or already claimed.',
      );
      award(75, 'Dawn key');
      p['claimed'] = true;
      message = '+75 XP • Dawn key';
    case 'join':
    case 'create':
      require(
        p['guild'] == '' && RegExp(r'^[A-Z0-9]{4,12}$').hasMatch(a['code']),
        'Use 4–12 letters or digits.',
      );
      require(
        kind == 'join' ? a['code'] == 'VALE' : a['code'] != 'VALE',
        'Join VALE or create a different code.',
      );
      p['guild'] = a['code'];
      message = 'Guild joined';
    default:
      throw const FormatException('Unknown move');
  }
  if (p['guild'] != '' && p['steps'] >= 1000 && p['bonusDay'] != today()) {
    award(30, 'Guild seal');
    p['bonusDay'] = today();
    message = 'Guild seal earned • +30 XP';
  }
  return message;
}

const spirits = [
  "Chimchar",
  "Piplup",
  "Turtwig",
  "Larvitar",
  "Hisuian Zoroark",
  "Chandelure",
  "Garchomp",
  "Regirock",
  "Jirachi",
  "Heatran",
  "Rayquaza",
  "Eternatus",
];
const types = [
  "Fire",
  "Water",
  "Grass",
  "Rock / Ground",
  "Normal / Ghost",
  "Ghost / Fire",
  "Dragon / Ground",
  "Rock",
  "Steel / Psychic",
  "Fire / Steel",
  "Dragon / Flying",
  "Poison / Dragon",
];
const paths = [
  [3, 4, 7, 9, 11],
  [5, 6, 8, 10, 11],
];
const edges = [
  [4, 8],
  [3, 5, 7, 9],
  [3, 7],
  [4, 5, 8, 9],
  [7, 8],
  [6, 8],
  [8, 10, 11],
  [9, 10],
  [10, 11],
  [11],
  [11],
  [],
];
const zoom = [1.75, 2.16, 1.9, 1.28, 0.96, 1.25, 1.14, 1.16, 1.57, 1.08, 1, 1];

const foeHealth = [8, 13, 17, 22, 35];
const counters = [3, 4, 5, 6, 8];
int damage(Data r) =>
    5 + (r['boost'] as int) + (edges[r['lead']].contains(r['enemy']) ? 3 : 0);
String runMove(Data p, Data a, void Function(int, String) award) {
  void check(bool ok, String msg) {
    if (!ok) throw FormatException(msg);
  }

  check(
    a['index'] == p['wins'] && a['seq'] == (p['seq'] ?? 0),
    'Stale turn. Refresh the trail.',
  );
  check(p['wins'] < 10, 'Daily limit reached');
  final Data? r = p['run'];
  final move = a['move'], pick = a['pick'];
  String next(String msg) {
    p['seq'] = a['seq'] + 1;
    return msg;
  }

  if (r == null || r['over'] != '') {
    check(move == 'start' && [0, 1, 2].contains(pick), 'Choose a starter');
    final seed = (p['attempt'] ?? 0) % 2;
    p['attempt'] = seed + 1;
    p['run'] = {
      'roster': 12,
      'wave': 1,
      'seed': seed,
      'team': [pick],
      'lead': pick,
      'hp': 28,
      'enemy': paths[seed][0],
      'left': 8,
      'charge': 0,
      'boost': 0,
      'camp': false,
      'over': '',
    };
    return next('${spirits[pick]} joined the party');
  }
  if (r['camp']) {
    if (move == 'recruit') {
      check(
        !r['team'].contains(r['enemy']) && r['team'].length < 3,
        'Already recruited',
      );
      r['team'].add(r['enemy']);
      r['lead'] = r['enemy'];
      r['boost'] += 1;
      r['hp'] = min<int>(28, r['hp'] + 5);
    } else if (move == 'heal') {
      r['hp'] = min<int>(28, r['hp'] + 10);
    } else if (move == 'boost') {
      r['boost'] += 2;
    } else {
      throw const FormatException('Choose one camp reward');
    }
    r['camp'] = false;
    r['wave']++;
    r['enemy'] = paths[r['seed']][r['wave'] - 1];
    r['left'] = foeHealth[r['wave'] - 1];
    return next("Wave ${r['wave']} • ${spirits[r['enemy']]}");
  }
  if (move == 'switch') {
    check(r['team'].contains(pick) && pick != r['lead'], 'Choose a teammate');
    r['lead'] = pick;
    return next('${spirits[pick]} takes the lead');
  }
  final pulse = move == 'pulse';
  check(move == 'strike' || (pulse && r['charge'] == 2), 'Move unavailable');
  check(p['steps'] >= (p['wins'] + 1) * 100, 'Walk to unlock this wave');
  final hit = damage(r) + (pulse ? 7 : 0);
  r['charge'] = pulse ? 0 : min<int>(2, r['charge'] + 1);
  r['left'] = max<int>(0, r['left'] - hit);
  if (r['left'] == 0) {
    final item = r['wave'] == 5
        ? 'Prism crown'
        : ['Moonstone', 'Sun leaf', 'Star relic'][p['wins'] % 3];
    final xp = 20 + min<int>(10, p['power']);
    p['wins']++;
    award(xp, item);
    if (r['wave'] == 5) {
      r['over'] = 'victory';
      p['crowns'] = (p['crowns'] ?? 0) + 1;
    } else if (p['wins'] == 10) {
      r['over'] = 'limit';
    } else {
      r['camp'] = true;
    }
    return next('Wave cleared • +$xp XP • $item');
  }
  final counter = counters[r['wave'] - 1];
  r['hp'] = max<int>(0, r['hp'] - counter);
  if (r['hp'] == 0) {
    r['over'] = 'defeat';
    return next('Party exhausted. Start a fresh run.');
  }
  return next('$hit damage • Your party lost $counter HP');
}
