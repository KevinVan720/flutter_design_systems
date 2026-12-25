import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

import 'support.dart';

void _none() {}

const _table = BacklitTable(
  semanticLabel: 'Plans',
  columns: [
    BacklitTableColumn(label: Text('Plan')),
    BacklitTableColumn(label: Text('Seats'), numeric: true),
    BacklitTableColumn(label: Text('A month'), numeric: true),
  ],
  rows: [
    [Text('Studio'), Text('4'), Text('24')],
    [Text('Workshop'), Text('12'), Text('60')],
  ],
);

const _timeline = BacklitTimeline(
  entries: [
    BacklitTimelineEntry(title: Text('Packed'), time: Text('09:10')),
    BacklitTimelineEntry(
      title: Text('On its way'),
      time: Text('11:42'),
      details: Text('With the courier, two stops before yours.'),
      status: BacklitTimelineStatus.current,
      semanticStatus: 'Now',
    ),
    BacklitTimelineEntry(
      title: Text('Delivered'),
      status: BacklitTimelineStatus.upcoming,
    ),
  ],
);

BacklitAccordion<String> _accordion({
  bool multiple = true,
  ValueChanged<Set<String>>? onChanged,
}) => BacklitAccordion<String>(
  multiple: multiple,
  onExpansionChanged: onChanged,
  children: const [
    BacklitDisclosure(
      value: 'returns',
      title: Text('Can I send it back?'),
      child: Text('Within thirty days.'),
    ),
    BacklitDisclosure(
      value: 'repairs',
      title: Text('Do you repair it?'),
      child: Text('Bring it to the workshop.'),
    ),
  ],
);

final Map<String, Widget Function()> _quiet = {
  'section header': () => const BacklitSectionHeader(
    title: Text('Conversations this week'),
    trailing: Text('12 of 40'),
  ),
  'list group': () => const BacklitListGroup(
    divided: true,
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      BacklitListTile(title: Text('Every day'), onTap: _none),
      BacklitListTile(
        title: Text('Every week'),
        trailing: Text('Monday'),
        onTap: _none,
      ),
    ],
  ),
  'disclosure': () => const BacklitDisclosure(
    initiallyExpanded: true,
    leading: BacklitIcon(BacklitIcons.home),
    title: Text('Where to pick it up'),
    trailing: Text('Until six'),
    child: Text('At the desk by the door.'),
  ),
  'accordion': _accordion,
  'badge': () => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      BacklitBadge(label: '3'),
      BacklitBadge(label: '128'),
      BacklitBadge(semanticLabel: 'New'),
      BacklitBadge(
        label: '12',
        child: BacklitIconButton(
          icon: BacklitIcon(BacklitIcons.bell),
          semanticLabel: 'Messages',
          onPressed: _none,
        ),
      ),
    ],
  ),
  'tag': () => const BacklitTag(
    icon: BacklitIcon(BacklitIcons.edit),
    label: Text('Draft for the autumn issue'),
  ),
  'media': () => const BacklitMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The harbour',
    caption: Text('The harbour at dawn'),
  ),
  'status view': () => const BacklitStatusView(
    icon: BacklitIcons.folder,
    title: Text('No projects yet'),
    message: Text('Start one, or bring one in from a file.'),
    actions: [
      BacklitButton(onPressed: _none, child: Text('New project')),
      BacklitButton.text(onPressed: _none, child: Text('Bring one in')),
    ],
  ),
  'description list': () => const BacklitDescriptionList(
    items: [
      BacklitDescription(term: Text('Room'), details: Text('Studio B')),
      BacklitDescription(
        term: Text('Booked by'),
        details: Text('alexandra.montgomery@northwind-traders.com'),
      ),
    ],
  ),
  'table': () => _table,
};

final Map<String, Widget Function()> _lit = {
  'badge': () => const BacklitBadge(label: '3', active: true),
  'tag': () => const BacklitTag(label: Text('Running'), active: true),
  'timeline': () => _timeline,
  'avatar group': () => const BacklitAvatarGroup(
    max: 2,
    children: [
      BacklitAvatar(initials: 'MR', active: true),
      BacklitAvatar(initials: 'SO'),
      BacklitAvatar(initials: 'JT'),
      BacklitAvatar(initials: 'KL'),
    ],
  ),
};

final Map<String, Widget Function()> _wrong = {
  'badge': () => const BacklitBadge(label: '3', tone: BacklitTone.danger),
  'tag': () =>
      const BacklitTag(label: Text('Overdue'), tone: BacklitTone.danger),
  'timeline': () => const BacklitTimeline(
    entries: [
      BacklitTimelineEntry(
        title: Text('Nobody was in'),
        status: BacklitTimelineStatus.error,
      ),
    ],
  ),
  'status view': () => const BacklitStatusView(
    tone: BacklitTone.danger,
    title: Text('The list did not load'),
  ),
};

double _shown(WidgetTester tester, Finder of) => tester
    .widget<BacklitSurface>(
      find.descendant(of: of, matching: find.byType(BacklitSurface)).first,
    )
    .face
    .opacity;

void main() {
  loadTheLight();

  buildsEverywhere({
    ..._quiet,
    for (final MapEntry(:key, :value) in _lit.entries) 'lit $key': value,
    for (final MapEntry(:key, :value) in _wrong.entries) 'wrong $key': value,
  });

  for (final MapEntry(key: name, value: build) in _quiet.entries) {
    testWidgets('$name is grey at rest', (tester) async {
      await show(tester, build());
      expect((await colour(tester)).most, lessThan(12));
    });
  }

  for (final MapEntry(key: name, value: build) in _lit.entries) {
    testWidgets('$name has its light, and none when the light is off', (
      tester,
    ) async {
      await show(tester, build());
      expect((await colour(tester)).most, greaterThan(50));
      await show(
        tester,
        build(),
        theme: BacklitThemeData.dark(effects: BacklitEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });
  }

  for (final MapEntry(key: name, value: build) in _wrong.entries) {
    testWidgets('$name is red when it is wrong, without the light too', (
      tester,
    ) async {
      await show(
        tester,
        build(),
        theme: BacklitThemeData.dark(effects: BacklitEffects.plain),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });
  }

  testWidgets('a part takes the levers from its own style', (tester) async {
    await show(
      tester,
      BacklitTag(
        label: const Text('Running'),
        active: true,
        style: BacklitEffects.plain.asStyle(),
      ),
    );
    expect((await colour(tester)).most, lessThan(12));
  });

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
    const row = BacklitDisclosure(
      title: Text('Where to pick it up'),
      child: Text('At the desk.'),
    );

    testWidgets('opens and closes under a mouse', (tester) async {
      await show(tester, row);
      expect(find.text('At the desk.'), findsNothing);
      expect(_shown(tester, find.byType(BacklitDisclosure)), 0);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Where to pick it up')));
      await tester.pumpAndSettle();
      expect(_shown(tester, find.byType(BacklitDisclosure)), 1);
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
      expect(_shown(tester, find.byType(BacklitDisclosure)), 1);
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
        const BacklitDisclosure(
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
        const BacklitBadge(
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
      BacklitBadge(
        label: '3',
        semanticLabel: '3 unread messages',
        child: BacklitIconButton(
          icon: const BacklitIcon(BacklitIcons.bell),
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
        const BacklitAvatarGroup(
          max: 2,
          semanticLabel: 'Maya Reed, Sam Okafor and 2 more',
          children: [
            BacklitAvatar(initials: 'MR'),
            BacklitAvatar(initials: 'SO'),
            BacklitAvatar(initials: 'JT'),
            BacklitAvatar(initials: 'KL'),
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
