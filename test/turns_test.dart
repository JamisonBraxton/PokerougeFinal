import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepquest/practice.dart';

void main() {
  test(
    'Practice matches server through a crown, restart, recruit and switch',
    () {
      Data p = initial()..addAll({'name': 'Rowan', 'steps': 1000});
      final List cases = jsonDecode(
        File('test/cloud_turns.json').readAsStringSync(),
      );
      for (final row in cases) {
        final Data request = {
          'kind': 'battle',
          'day': today(),
          ...Map<String, dynamic>.from(row['command']),
        };
        practice(p, request);
        p = jsonDecode(jsonEncode(p));
        final Data expected = row['expected'];
        for (final field in expected.keys) {
          expect(
            p[field],
            expected[field],
            reason: 'Move ${p["seq"]} field $field',
          );
        }
        expect(() => practice(p, request), throwsFormatException);
      }
      expect(p['crowns'], 1);
    },
  );
  test('Yesterday’s active run expires but earned items remain', () {
    final p = initial()
      ..addAll({
        'day': '2020-01-01',
        'steps': 900,
        'wins': 2,
        'seq': 8,
        'run': {'wave': 3},
        'bag': {'Moonstone': 1},
      });
    rotate(p);
    expect(p['run'], isNull);
    expect(p['wins'], 0);
    expect(p['seq'], 0);
    expect(p['bag']['Moonstone'], 1);
  });
}
