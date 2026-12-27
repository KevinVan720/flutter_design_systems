import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void _none() {}

const _table = SpectrumTable(
  semanticLabel: 'Plans',
  columns: [
    SpectrumTableColumn(label: Text('Plan')),
    SpectrumTableColumn(label: Text('Seats'), numeric: true),
    SpectrumTableColumn(label: Text('A month'), numeric: true),
  ],
  rows: [
    [Text('Studio'), Text('4'), Text('24')],
    [Text('Workshop'), Text('12'), Text('60')],
  ],
);

const _timeline = SpectrumTimeline(
  entries: [
    SpectrumTimelineEntry(title: Text('Packed'), time: Text('09:10')),
    SpectrumTimelineEntry(
      title: Text('On its way'),
      time: Text('11:42'),
      details: Text('With the courier, two stops before yours.'),
      status: SpectrumTimelineStatus.current,
      semanticStatus: 'Now',
    ),
    SpectrumTimelineEntry(
      title: Text('Delivered'),
      status: SpectrumTimelineStatus.upcoming,
    ),
  ],
);

SpectrumAccordion<String> _accordion({
  bool multiple = true,
  ValueChanged<Set<String>>? onChanged,
}) => SpectrumAccordion<String>(
  multiple: multiple,
  onExpansionChanged: onChanged,
  children: const [
    SpectrumDisclosure(
      value: 'returns',
      title: Text('Can I send it back?'),
      child: Text('Within thirty days.'),
    ),
    SpectrumDisclosure(
      value: 'repairs',
      title: Text('Do you repair it?'),
      child: Text('Bring it to the workshop.'),
    ),
  ],
);

final Map<String, Widget Function()> _quiet = {
  'section header': () => const SpectrumSectionHeader(
    title: Text('Conversations this week'),
    trailing: Text('12 of 40'),
  ),
  'list group': () => const SpectrumList(
    children: [
      SpectrumListTile(title: Text('Every day'), onPressed: _none),
      SpectrumListTile(
        title: Text('Every week'),
        trailing: Text('Monday'),
        onPressed: _none,
      ),
    ],
  ),
  'disclosure': () => const SpectrumDisclosure(
    initiallyExpanded: true,
    title: Text('Where to pick it up'),
    trailing: Text('Until six'),
    child: Text('At the desk by the door.'),
  ),
  'accordion': _accordion,
  'badge': () => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      SpectrumBadge(child: Text('3')),
      SpectrumBadge(child: Text('128')),
    ],
  ),
  'tag': () => const SpectrumTag(
    icon: SpectrumIcon(SpectrumIcons.edit),
    label: Text('Draft for the autumn issue'),
  ),
  'media': () => const SpectrumMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The harbour',
    caption: Text('The harbour at dawn'),
  ),
  'status view': () => const SpectrumIllustratedMessage(
    title: Text('No projects yet'),
    message: Text('Start one, or bring one in from a file.'),
    actions: [
      SpectrumButton(onPressed: _none, child: Text('New project')),
      SpectrumActionButton(onPressed: _none, child: Text('Bring one in')),
    ],
  ),
  'labelled values': () => const Column(
    children: [
      SpectrumLabeledValue(labelText: 'Room', child: Text('Studio B')),
      SpectrumLabeledValue(
        labelText: 'Booked by',
        child: Text('alexandra.montgomery@northwind-traders.com'),
      ),
    ],
  ),
  'table': () => _table,
};

final Map<String, Widget Function()> _wrong = {
  'badge': () =>
      const SpectrumBadge(tone: SpectrumTone.negative, child: Text('Late')),
  'timeline': () => const SpectrumTimeline(
    entries: [
      SpectrumTimelineEntry(
        title: Text('Nobody was in'),
        status: SpectrumTimelineStatus.error,
      ),
    ],
  ),
};

SpectrumFace _row(WidgetTester tester, Finder of) => tester
    .widget<SpectrumSurface>(
      find.descendant(of: of, matching: find.byType(SpectrumSurface)).first,
    )
    .face;

void main() {
  buildsEverywhere({
    ..._quiet,
    'timeline': () => _timeline,
    for (final MapEntry(:key, :value) in _wrong.entries) 'wrong $key': value,
  });

  for (final MapEntry(key: name, value: build) in _quiet.entries) {
    testWidgets('$name is grey at rest', (tester) async {
      await show(tester, build());
      expect((await colour(tester)).most, lessThan(12));
    });
  }

  for (final MapEntry(key: name, value: build) in _wrong.entries) {
    testWidgets('$name is red when it is wrong', (tester) async {
      await show(tester, build());
      expect((await colour(tester)).most, greaterThan(60));
    });
  }

  group('disclosure', () {
    const row = SpectrumDisclosure(
      title: Text('Where to pick it up'),
      child: Text('At the desk.'),
    );

    testWidgets('opens and closes under a mouse', (tester) async {
      await show(tester, row);
      expect(find.text('At the desk.'), findsNothing);
      expect(_row(tester, find.byType(SpectrumDisclosure)).fill.a, 0);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Where to pick it up')));
      await tester.pumpAndSettle();
      expect(
        _row(tester, find.byType(SpectrumDisclosure)).fill.a,
        greaterThan(0),
      );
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
      expect(_row(tester, find.byType(SpectrumDisclosure)).focus, isTrue);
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
        const SpectrumDisclosure(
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

  testWidgets('an avatar group counts the rest and says who they are', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      await show(
        tester,
        const SpectrumAvatarGroup(
          max: 2,
          semanticLabel: 'Maya Reed, Sam Okafor and 2 more',
          children: [
            SpectrumAvatar(initials: 'MR'),
            SpectrumAvatar(initials: 'SO'),
            SpectrumAvatar(initials: 'JT'),
            SpectrumAvatar(initials: 'KL'),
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
      const SpectrumTimeline(
        entries: [
          SpectrumTimelineEntry(title: Text('Packed')),
          SpectrumTimelineEntry(
            title: Text('Nobody was in'),
            status: SpectrumTimelineStatus.error,
          ),
          SpectrumTimelineEntry(
            title: Text('Delivered'),
            status: SpectrumTimelineStatus.upcoming,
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
