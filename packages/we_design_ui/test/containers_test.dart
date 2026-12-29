import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

void _none() {}

const _table = WeTable(
  semanticLabel: 'Plans',
  columns: [
    WeTableColumn(label: Text('Plan')),
    WeTableColumn(label: Text('Seats'), numeric: true),
    WeTableColumn(label: Text('A month'), numeric: true),
  ],
  rows: [
    [Text('Studio'), Text('4'), Text('24')],
    [Text('Workshop'), Text('12'), Text('60')],
  ],
);

const _timeline = WeTimeline(
  entries: [
    WeTimelineEntry(title: Text('Packed'), time: Text('09:10')),
    WeTimelineEntry(
      title: Text('On its way'),
      time: Text('11:42'),
      details: Text('With the courier, two stops before yours.'),
      status: WeTimelineStatus.current,
      semanticStatus: 'Now',
    ),
    WeTimelineEntry(
      title: Text('Delivered'),
      status: WeTimelineStatus.upcoming,
    ),
  ],
);

WeAccordion<String> _accordion({
  bool multiple = true,
  ValueChanged<Set<String>>? onChanged,
}) => WeAccordion<String>(
  multiple: multiple,
  onExpansionChanged: onChanged,
  children: const [
    WeDisclosure(
      value: 'returns',
      title: Text('Can I send it back?'),
      child: Text('Within thirty days.'),
    ),
    WeDisclosure(
      value: 'repairs',
      title: Text('Do you repair it?'),
      child: Text('Bring it to the workshop.'),
    ),
  ],
);

final Map<String, Widget Function()> _quiet = {
  'section header': () => const WeSectionHeader(
    title: Text('Conversations this week'),
    trailing: Text('12 of 40'),
  ),
  'list group': () => const WeListGroup(
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      WeListTile(title: Text('Every day'), onTap: _none),
      WeListTile(
        title: Text('Every week'),
        trailing: Text('Monday'),
        onTap: _none,
      ),
    ],
  ),
  'disclosure': () => const WeDisclosure(
    initiallyExpanded: true,
    leading: WeIcon(WeIcons.home),
    title: Text('Where to pick it up'),
    trailing: Text('Until six'),
    child: Text('At the desk by the door.'),
  ),
  'accordion': _accordion,
  'badge': () => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      WeBadge(label: '3'),
      WeBadge(label: '128'),
      WeBadge(semanticLabel: 'New'),
      WeBadge(
        label: '12',
        child: WeIconButton(
          icon: WeIcon(WeIcons.bellringOn),
          semanticLabel: 'Messages',
          onPressed: _none,
        ),
      ),
    ],
  ),
  'tag': () => const WeTag(
    icon: WeIcon(WeIcons.pencil),
    label: Text('Draft for the autumn issue'),
  ),
  'media': () => const WeMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The harbour',
    caption: Text('The harbour at dawn'),
  ),
  'status view': () => const WeStatusView(
    icon: WeIcon(WeIcons.folder),
    title: Text('No projects yet'),
    message: Text('Start one, or bring one in from a file.'),
    actions: [
      WeButton(onPressed: _none, child: Text('New project')),
      WeButton.text(onPressed: _none, child: Text('Bring one in')),
    ],
  ),
  'description list': () => const WeDescriptionList(
    items: [
      WeDescription(term: Text('Room'), details: Text('Studio B')),
      WeDescription(
        term: Text('Booked by'),
        details: Text('alexandra.montgomery@northwind-traders.com'),
      ),
    ],
  ),
  'table': () => _table,
};

final Map<String, Widget Function()> _now = {
  'badge': () => const WeBadge(label: '3', tone: WeTone.success),
  'tag': () => const WeTag(label: Text('Running'), tone: WeTone.success),
  'timeline': () => _timeline,
  'avatar group': () => const WeAvatarGroup(
    max: 2,
    children: [
      WeAvatar(initials: 'MR', active: true),
      WeAvatar(initials: 'SO'),
      WeAvatar(initials: 'JT'),
      WeAvatar(initials: 'KL'),
    ],
  ),
};

final Map<String, Widget Function()> _wrong = {
  'badge': () => const WeBadge(label: '3', tone: WeTone.danger),
  'tag': () => const WeTag(label: Text('Overdue'), tone: WeTone.danger),
  'timeline': () => const WeTimeline(
    entries: [
      WeTimelineEntry(
        title: Text('Nobody was in'),
        status: WeTimelineStatus.error,
      ),
    ],
  ),
  'status view': () => const WeStatusView(
    tone: WeTone.danger,
    title: Text('The list did not load'),
  ),
};

WeFace _row(WidgetTester tester, Finder of) => tester
    .widget<WeSurface>(
      find.descendant(of: of, matching: find.byType(WeSurface)).first,
    )
    .face;

void main() {
  buildsEverywhere({
    ..._quiet,
    for (final MapEntry(:key, :value) in _now.entries) '$key now': value,
    for (final MapEntry(:key, :value) in _wrong.entries) 'wrong $key': value,
  });

  for (final MapEntry(key: name, value: build) in _quiet.entries) {
    // A count is red, and words that are pressed are blue.
    if (const {'badge', 'status view'}.contains(name)) continue;
    testWidgets('$name is grey at rest', (tester) async {
      await show(tester, build());
      expect((await colour(tester)).most, lessThan(12));
    });
  }

  for (final name in ['badge', 'timeline']) {
    testWidgets('$name has the accent for what goes on now', (tester) async {
      await show(tester, _now[name]!());
      expect((await colour(tester)).most, greaterThan(100));
    });
  }

  for (final MapEntry(key: name, value: build) in _wrong.entries) {
    testWidgets('$name is red when it is wrong', (tester) async {
      await show(tester, build());
      expect((await colour(tester)).most, greaterThan(60));
    });
  }

  testWidgets('a section header is a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, _quiet['section header']!());
    expect(
      tester.getSemantics(find.text('Conversations this week')),
      isSemantics(isHeader: true, label: 'Conversations this week'),
    );
    handle.dispose();
  });

  group('disclosure', () {
    const row = WeDisclosure(
      title: Text('Where to pick it up'),
      child: Text('At the desk.'),
    );

    for (final direction in TextDirection.values) {
      testWidgets('what it opens keeps the sides an app gives it, '
          '${direction.name}', (tester) async {
        await show(
          tester,
          const WeDisclosure(
            title: Text('Where to pick it up'),
            initiallyExpanded: true,
            style: WeStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.fromSTEB(4, 7, 12, 7),
              ),
            ),
            child: Text('At the desk.'),
          ),
          direction: direction,
        );
        final title = tester.getRect(find.text('Where to pick it up'));
        final body = tester.getRect(find.text('At the desk.'));
        final box = tester.getRect(find.byType(WeDisclosure));
        final ltr = direction == TextDirection.ltr;
        expect(
          ltr ? body.left - box.left : box.right - body.right,
          closeTo(4, 0.1),
        );
        expect(
          ltr ? title.left : title.right,
          closeTo(ltr ? body.left : body.right, 0.1),
        );
      });
    }

    testWidgets('opens and closes under a mouse', (tester) async {
      await show(tester, row);
      expect(find.text('At the desk.'), findsNothing);
      expect(_row(tester, find.byType(WeDisclosure)).veil, isNull);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Where to pick it up')));
      await tester.pumpAndSettle();
      expect(_row(tester, find.byType(WeDisclosure)).veil, isNotNull);
      await mouse.down(tester.getCenter(find.text('Where to pick it up')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('At the desk.'), findsOneWidget);
      await mouse.down(tester.getCenter(find.text('Where to pick it up')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('At the desk.'), findsNothing);
    });

    testWidgets('opens under a finger', (tester) async {
      await show(tester, row);
      await tester.tap(find.text('Where to pick it up'));
      await tester.pumpAndSettle();
      expect(find.text('At the desk.'), findsOneWidget);
    });

    testWidgets('opens by the keyboard, and shows the focus', (tester) async {
      await show(tester, row);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_row(tester, find.byType(WeDisclosure)).focus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('At the desk.'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.text('At the desk.'), findsNothing);
    });

    testWidgets('says whether it is open', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, row);
      final words = find.bySemanticsLabel('Where to pick it up');
      expect(
        tester.getSemantics(words),
        isSemantics(hasExpandedState: true, isExpanded: false, isButton: true),
      );
      await tester.tap(words);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(words), isSemantics(isExpanded: true));
      handle.dispose();
    });

    testWidgets('does nothing when it is off', (tester) async {
      await show(
        tester,
        const WeDisclosure(
          enabled: false,
          title: Text('Closed today'),
          child: Text('At the desk.'),
        ),
      );
      await tester.tap(find.text('Closed today'));
      await tester.pumpAndSettle();
      expect(find.text('At the desk.'), findsNothing);
    });
  });

  group('accordion', () {
    testWidgets('keeps one open where only one can be', (tester) async {
      Set<String>? open;
      await show(
        tester,
        _accordion(multiple: false, onChanged: (value) => open = value),
      );
      await tester.tap(find.text('Can I send it back?'));
      await tester.pumpAndSettle();
      expect(open, {'returns'});
      await tester.tap(find.text('Do you repair it?'));
      await tester.pumpAndSettle();
      expect(open, {'repairs'});
      expect(find.text('Within thirty days.'), findsNothing);
      expect(find.text('Bring it to the workshop.'), findsOneWidget);
    });

    testWidgets('goes from row to row with the arrow keys', (tester) async {
      await show(tester, _accordion());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Bring it to the workshop.'), findsOneWidget);
      expect(find.text('Within thirty days.'), findsNothing);
    });
  });

  testWidgets('a badge stands on the reading end of its child', (tester) async {
    for (final direction in TextDirection.values) {
      await show(
        tester,
        const WeBadge(
          label: '128',
          child: SizedBox.square(dimension: 40, key: Key('host')),
        ),
        direction: direction,
      );
      final host = tester.getRect(find.byKey(const Key('host')));
      final badge = tester.getRect(find.text('128'));
      expect(host.size, const Size.square(40));
      expect(badge.top, lessThan(host.top + 6));
      if (direction == TextDirection.ltr) {
        expect(badge.right, greaterThan(host.right));
        expect(badge.left, greaterThan(host.center.dx));
      } else {
        expect(badge.left, lessThan(host.left));
        expect(badge.right, lessThan(host.center.dx));
      }
    }
  });

  testWidgets('a badge leaves the press to its child', (tester) async {
    var presses = 0;
    await show(
      tester,
      WeBadge(
        label: '3',
        semanticLabel: '3 unread messages',
        child: WeIconButton(
          icon: const WeIcon(WeIcons.bellringOn),
          semanticLabel: 'Messages',
          onPressed: () => presses++,
        ),
      ),
    );
    await tester.tapAt(tester.getCenter(find.text('3')) + const Offset(-4, 4));
    expect(presses, 1);
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('3 unread messages'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('an avatar group counts the rest and says who they are', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      await show(
        tester,
        const WeAvatarGroup(
          max: 2,
          semanticLabel: 'Maya Reed, Sam Okafor and 2 more',
          children: [
            WeAvatar(initials: 'MR'),
            WeAvatar(initials: 'SO'),
            WeAvatar(initials: 'JT'),
            WeAvatar(initials: 'KL'),
          ],
        ),
        direction: direction,
      );
      expect(find.text('+2'), findsOneWidget);
      expect(find.text('JT'), findsNothing);
      expect(
        find.bySemanticsLabel('Maya Reed, Sam Okafor and 2 more'),
        findsOneWidget,
      );
      expect(
        tester.getCenter(find.text('MR')).dx <
            tester.getCenter(find.text('+2')).dx,
        direction == TextDirection.ltr,
      );
    }
    handle.dispose();
  });

  testWidgets('a gap parts the avatars of a group, and no letter is covered', (
    tester,
  ) async {
    const names = ['MR', 'IL', 'WM', 'SO', 'NH'];
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final size in [24.0, 28.0, 32.0, 36.0, 40.0]) {
          await show(
            tester,
            WeAvatarGroup(
              max: 5,
              size: size,
              children: [
                for (final name in [...names, 'KL', 'JT'])
                  WeAvatar(initials: name, size: size),
              ],
            ),
            direction: direction,
            scale: scale,
          );
          final group = tester.getRect(find.byType(WeAvatarGroup));
          final discs = [
            for (final name in [...names, '+2'])
              tester.getRect(find.widgetWithText(WeAvatar, name)),
          ];
          final letters = [
            for (final name in [...names, '+2'])
              tester.getRect(find.text(name)),
          ];
          final ltr = direction == TextDirection.ltr;
          final step = discs[1].center.dx - discs[0].center.dx;
          for (var i = 0; i < discs.length; i++) {
            expect(group.inflate(0.1).contains(discs[i].topLeft), isTrue);
            expect(group.inflate(0.1).contains(discs[i].bottomRight), isTrue);
            if (i == 0) continue;
            expect(
              discs[i].center.dx - discs[i - 1].center.dx,
              moreOrLessEquals(step, epsilon: 0.01),
            );
            expect(
              ltr
                  ? letters[i].left - discs[i - 1].right
                  : discs[i - 1].left - letters[i].right,
              greaterThanOrEqualTo(2.99),
              reason: '${names[i - 1]}, $size wide, $direction',
            );
          }
        }
      }
    }
  });

  testWidgets('what lies behind a group shows between its avatars', (
    tester,
  ) async {
    const behind = Color(0xff204060);
    for (final direction in TextDirection.values) {
      await show(
        tester,
        const ColoredBox(
          color: behind,
          child: WeAvatarGroup(
            size: 40,
            children: [
              WeAvatar(initials: 'MR', size: 40),
              WeAvatar(initials: 'SO', size: 40),
            ],
          ),
        ),
        direction: direction,
      );
      final first = tester.getRect(find.widgetWithText(WeAvatar, 'MR'));
      final side = direction == TextDirection.ltr ? 1 : -1;
      final edge = side == 1 ? first.right : first.left;
      Future<Color> at(double x) =>
          pixel(tester, Offset(edge + side * x, first.center.dy));
      expect(await at(1), behind);
      expect(await at(-3), isNot(behind));
      expect(await at(3.5), isNot(behind));
    }
  });

  testWidgets('a long value goes under its name', (tester) async {
    await show(tester, _quiet['description list']!());
    expect(
      tester.getTopLeft(find.text('Studio B')).dy,
      tester.getTopLeft(find.text('Room')).dy,
    );
    expect(
      tester
          .getTopLeft(find.text('alexandra.montgomery@northwind-traders.com'))
          .dy,
      greaterThan(tester.getBottomLeft(find.text('Booked by')).dy - 1),
    );
  });

  testWidgets('a timeline says how far each entry has come', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, _timeline);
    final now = tester.getSemantics(find.text('On its way'));
    expect(now.label, contains('On its way'));
    expect(now.value, 'Now');
    handle.dispose();
  });

  testWidgets('a timeline has words for its states, or none', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      const WeTimeline(
        entries: [
          WeTimelineEntry(title: Text('Packed')),
          WeTimelineEntry(
            title: Text('Nobody was in'),
            status: WeTimelineStatus.error,
          ),
          WeTimelineEntry(
            title: Text('Delivered'),
            status: WeTimelineStatus.upcoming,
            semanticStatus: '',
          ),
        ],
      ),
    );
    String heard(String title) => tester.getSemantics(find.text(title)).value;
    expect(heard('Packed'), isEmpty);
    expect(heard('Nobody was in'), 'Failed');
    expect(heard('Delivered'), isEmpty);
    handle.dispose();
  });

  testWidgets('a table is one to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, _table);
    final roles = <SemanticsRole>[];
    void visit(SemanticsNode node) {
      roles.add(node.role);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.bySemanticsLabel('Plans')));
    expect(roles, contains(SemanticsRole.table));
    expect(
      roles.where((role) => role == SemanticsRole.columnHeader),
      hasLength(3),
    );
    expect(roles.where((role) => role == SemanticsRole.row), hasLength(3));
    expect(roles.where((role) => role == SemanticsRole.cell), hasLength(6));
    handle.dispose();
  });

  testWidgets('a table without room goes sideways and breaks no word', (
    tester,
  ) async {
    await show(tester, _table, width: 200, scale: 2);
    final word = tester.renderObject<RenderParagraph>(find.text('Workshop'));
    expect(word.size.width, greaterThan(word.getMinIntrinsicWidth(100) - 1));
    final before = tester.getTopLeft(find.text('A month')).dx;
    await tester.drag(find.text('Plan'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('A month')).dx, lessThan(before));
  });

  testWidgets('figures stand at the end of their column', (tester) async {
    for (final direction in TextDirection.values) {
      await show(tester, _table, direction: direction);
      final four = tester.getRect(find.text('4'));
      final twelve = tester.getRect(find.text('12'));
      if (direction == TextDirection.ltr) {
        expect(four.right, moreOrLessEquals(twelve.right, epsilon: 0.5));
      } else {
        expect(four.left, moreOrLessEquals(twelve.left, epsilon: 0.5));
      }
    }
  });

  testWidgets('a status view says what happened as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, _quiet['status view']!());
    expect(
      tester.getSemantics(find.text('No projects yet')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });
}
