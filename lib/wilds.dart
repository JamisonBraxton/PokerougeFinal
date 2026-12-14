part of 'main.dart';

const colors = [Color(0xffff9869), Color(0xff8dcaff), mint];
Widget sprite(int i, double size, {bool flip = false}) => Semantics(
  label: spirits[i],
  child: ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: SizedBox.square(
      dimension: size,
      child: Transform.flip(
        flipX: flip,
        child: Transform.scale(
          scale: zoom[i].toDouble(),
          child: Image.asset(
            'assets/roster/$i.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
          ),
        ),
      ),
    ),
  ),
);

extension Wilds on _JourneyState {
  void act(String move, [int? pick]) {
    turn('battle', {
      'index': p['wins'],
      'seq': p['seq'] ?? 0,
      'move': move,
      'pick': pick,
    });
  }

  Widget fighter(int id, int hp, int cap, bool player) => LayoutBuilder(
    builder: (context, b) {
      final width = min<double>(152, b.maxWidth);
      return Column(
        spacing: 7,
        children: [
          FittedBox(child: title(spirits[id], 19)),
          label(types[id].toUpperCase(), id < 3 ? colors[id] : gold),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: KeyedSubtree(
              key: ValueKey('$id-$hp'),
              child: sprite(id, width, flip: player),
            ),
          ),
          track(hp, cap),
          Text(
            '${player ? "Party" : "Foe"}  $hp / $cap HP',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      );
    },
  );
  List<Widget> wilds() {
    final Data? r = p['run'];
    final int wins = p['wins'], steps = p['steps'], cost = (wins + 1) * 100;
    final bool ready = steps >= cost;
    if (wins >= 10)
      return [
        scene(),
        title('Daily trail complete', 28),
        note(
          'You cleared ten waves. Your items and levels stay with you. A fresh trail opens at midnight UTC.',
        ),
        button('View rewards', () => update(() => tab = 3)),
      ];
    if (r == null || r['over'] != '') {
      final int first = paths[(p['attempt'] ?? 0) % 2][0];
      return [
        label('MOONVALE   /   ${p["crowns"] ?? 0} CROWNS', gold),
        title(
          r == null
              ? 'Choose your companion'
              : r['over'] == 'victory'
              ? 'Eternatus defeated!'
              : 'Your party needs rest',
          27,
        ),
        if (r != null)
          note(
            'XP and loot carry over. A new run starts at wave one with full health.',
          ),
        note(
          'Five waves. One shared health bar. Every 100 steps unlocks a wave. First rival: ${spirits[first]}.',
        ),
        for (int i = 0; i < 3; i++)
          Material(
            color: panel,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: busy ? null : () => act('start', i),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    sprite(i, 86, flip: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 5,
                        children: [
                          label(types[i].toUpperCase(), colors[i]),
                          title(spirits[i], 21),
                          note(
                            edges[i].contains(first)
                                ? '+3 against ${spirits[first]}'
                                : 'First strike: 5 damage',
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: mint),
                  ],
                ),
              ),
            ),
          ),
        note(
          'Clear up to 10 waves per UTC day. Defeat resets your team and upgrades.',
        ),
        if (10 - wins < 5)
          note(
            'Only ${10 - wins} wins remain today. A full boss run needs five.',
          ),
      ];
    }
    final int foe = r['enemy'], lead = r['lead'], wave = r['wave'];
    final List team = r['team'];
    if (r['camp'] == true)
      return [
        label('CAMP   /   WAVE $wave CLEARED', gold),
        title('Choose one reward', 27),
        card([
          Center(child: sprite(foe, 140)),
          title(spirits[foe], 20),
          note("Party ${r['hp']} / 28 HP     •     Attack +${r['boost']}"),
          if (team.length < 3 && !team.contains(foe))
            button('Recruit ${spirits[foe]}', () => act('recruit'))
          else
            note('Party full or already recruited.'),
          button('Sharpen  •  +2 attack', () => act('boost')),
          button('Rest  •  +10 HP', r['hp'] < 28 ? () => act('heal') : null),
        ]),
        note(
          'Next up: ${spirits[paths[r['seed']][wave]]}. Recruit gains +1 attack and heals up to 5 HP. Recruits take the lead. Switch teammates freely before you attack.',
        ),
      ];
    return [
      Row(
        children: [
          Expanded(
            child: label(
              wave == 5
                  ? 'BOSS  /  ETERNATUS'
                  : wave == 4
                  ? '04  /  MINI-BOSS'
                  : wave == 3
                  ? '03  /  RARE'
                  : 'WAVE 0$wave   /   05',
              gold,
            ),
          ),
          Text('$steps steps'),
        ],
      ),
      Row(
        children: [
          for (int i = 1; i <= 5; i++)
            Expanded(
              child: Container(
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i < wave
                      ? mint
                      : i == wave
                      ? gold
                      : panel,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      ),
      card([
        Row(
          children: [
            Expanded(child: fighter(lead, r['hp'], 28, true)),
            const SizedBox(width: 16),
            Expanded(
              child: fighter(foe, r['left'], foeHealth[wave - 1], false),
            ),
          ],
        ),
        note(
          edges[lead].contains(foe)
              ? 'Strong matchup! +3 damage included.'
              : '${spirits[foe]} counters for ${counters[wave - 1]} HP if it survives.',
        ),
        if (ready) ...[
          button('Strike  •  ${damage(r)} damage', () => act('strike')),
          button(
            r['charge'] == 2
                ? 'Pulse  •  ${damage(r) + 7} damage'
                : "Pulse  •  ${r['charge']}/2 strikes",
            r['charge'] == 2 ? () => act('pulse') : null,
          ),
        ] else ...[
          track(steps, cost),
          note('${cost - steps} more steps unlock this wave.'),
          if (!online)
            button('Simulate 100 steps', () => turn('simulate'))
          else
            button('Open step counter', () => update(() => tab = 1)),
        ],
      ]),
      label('YOUR PARTY   /   ${team.length} OF 3'),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final id in team)
            ChoiceChip(
              selected: lead == id,
              label: Text(spirits[id]),
              onSelected: busy || lead == id ? null : (_) => act('switch', id),
            ),
        ],
      ),
      note(
        'Switch for free. +3 against ${spirits[foe]}: ${team.where((i) => edges[i].contains(foe)).map((i) => spirits[i]).join(', ').isEmpty ? 'none' : team.where((i) => edges[i].contains(foe)).map((i) => spirits[i]).join(', ')}. Two strikes charge a pulse.',
      ),
      note(
        'Today: $wins of 10 wins. A surviving foe hits back for ${counters[wave - 1]} HP.',
      ),
    ];
  }
}
