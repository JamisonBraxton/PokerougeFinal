import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stepquest/main.dart';
import 'package:stepquest/practice.dart';

void main() {
  test('All twelve synthetic goals match server output', () {
    for (final row in File('docs/scenarios.csv').readAsLinesSync().skip(1)) {
      final cols = row.split(',');
      expect(
        preview(
          cols[1].isEmpty ? [] : cols[1].split('|').map(int.parse).toList(),
          int.parse(cols[2]),
        ),
        int.parse(cols[4]),
      );
    }
  });
  test('Practice rejects invalid hero and replayed encounter', () {
    final p = initial();
    expect(
      () => practice(p, {'kind': 'hero', 'name': 'X', 'role': 'Scout'}),
      throwsFormatException,
    );
    p.addAll({'name': 'Iris', 'steps': 100});
    practice(p, {
      'kind': 'battle',
      'day': today(),
      'index': 0,
      'seq': 0,
      'move': 'start',
      'pick': 1,
    });
    final a = {
      'kind': 'battle',
      'day': today(),
      'index': 0,
      'move': 'strike',
      'seq': 1,
    };
    practice(p, a);
    expect(() => practice(p, a), throwsFormatException);
    expect(p['xp'], 25);
  });
  testWidgets('Start, walk, claim, fight, join and reload inventory', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    const font = String.fromEnvironment('SCREEN_FONT');
    if (font.isNotEmpty) {
      for (final pair in {
        'Roboto': font,
        'MaterialIcons':
            '../sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      }.entries) {
        final loader = FontLoader(pair.key)
          ..addFont(
            Future.value(
              ByteData.sublistView(File(pair.value).readAsBytesSync()),
            ),
          );
        await loader.load();
      }
    }
    final key = GlobalKey();
    Future<void> render() async {
      await t.pumpWidget(RepaintBoundary(key: key, child: const QuestApp()));
      await t.pumpAndSettle();
    }

    Future<void> snap(String name) async {
      if (font.isEmpty) return;
      if (find.byType(Image).evaluate().isNotEmpty) {
        await t.runAsync(() async {
          for (int i = 0; i < 12; i++)
            await precacheImage(
              AssetImage("assets/roster/$i.png"),
              t.element(find.byType(Image).first),
            );
          await precacheImage(
            const AssetImage('assets/vale.png'),
            t.element(find.byType(Image).first),
          );
        });
      }
      t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await t.pump(const Duration(seconds: 4));
      await t.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('docs/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> tap(String text) async {
      final f = find.text(text);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await render();
    await t.enterText(find.byType(TextField).first, 'Rowan');
    await t.pumpAndSettle();
    await snap('welcome');
    await tap('Begin journey');
    await snap('starters');
    await tap('Piplup');
    await tap('Trail');
    for (int i = 0; i < 5; i++) {
      await tap('Simulate 100 steps');
      if (i == 2) await snap('trail');
    }
    await tap('Claim 75 XP');
    await tap('Wilds');
    await snap('duel');
    await tap('Strike  •  8 damage');
    await snap('camp');
    await tap('Recruit Larvitar');
    await snap('party');
    expect(find.text('WAVE 02   /   05'), findsOneWidget);
    await tap('Guild');
    await t.enterText(find.byType(TextField).first, 'VALE');
    await tap('Join guild');
    await snap('guild');
    await tap('Hero');
    expect(find.textContaining('100 total XP'), findsOneWidget);
    await snap('hero');
    expect(find.text("4200 adaptive / 5000 fixed"), findsOneWidget);
    await tap("Send an unusual reading");
    expect(find.text("500 adaptive / 5000 fixed"), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await render();
    expect(find.text('WAVE 02   /   05'), findsOneWidget);
    await tap('Hero');
    expect(find.textContaining('Moonstone'), findsOneWidget);
    expect(find.textContaining('Dawn key'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
