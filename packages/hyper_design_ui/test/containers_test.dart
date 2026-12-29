import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void _none() {}

const _table = HyperTable(
  semanticLabel: 'Plans',
  columns: [
    HyperTableColumn(label: Text('Plan')),
    HyperTableColumn(label: Text('Seats'), numeric: true),
    HyperTableColumn(label: Text('A month'), numeric: true),
  ],
  rows: [
    [Text('Studio'), Text('4'), Text('24')],
    [Text('Workshop'), Text('12'), Text('60')],
  ],
);

const _timeline = HyperTimeline(
  entries: [
    HyperTimelineEntry(title: Text('Packed'), time: Text('09:10')),
    HyperTimelineEntry(
      title: Text('On its way'),
      time: Text('11:42'),
      details: Text('With the courier, two stops before yours.'),
      status: HyperTimelineStatus.current,
      semanticStatus: 'Now',
    ),
    HyperTimelineEntry(
      title: Text('Delivered'),
      status: HyperTimelineStatus.upcoming,
    ),
  ],
);

HyperAccordion<String> _accordion({
  bool multiple = true,
  ValueChanged<Set<String>>? onChanged,
}) => HyperAccordion<String>(
  multiple: multiple,
  onExpansionChanged: onChanged,
  children: const [
    HyperDisclosure(
      value: 'returns',
      title: Text('Can I send it back?'),
      child: Text('Within thirty days.'),
    ),
    HyperDisclosure(
      value: 'repairs',
      title: Text('Do you repair it?'),
      child: Text('Bring it to the workshop.'),
    ),
  ],
);

final Map<String, Widget Function()> _quiet = {
  'section header': () => const HyperSectionHeader(
    title: Text('Conversations this week'),
    trailing: Text('12 of 40'),
  ),
  'list group': () => const HyperListGroup(
    divided: true,
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      HyperListTile(title: Text('Every day'), onTap: _none),
      HyperListTile(
        title: Text('Every week'),
        trailing: Text('Monday'),
        onTap: _none,
      ),
    ],
  ),
  'disclosure': () => const HyperDisclosure(
    initiallyExpanded: true,
    leading: HyperIcon(HyperIcons.home),
    title: Text('Where to pick it up'),
    trailing: Text('Until six'),
    child: Text('At the desk by the door.'),
  ),
  'accordion': _accordion,
  'badge': () => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      HyperBadge(label: '3'),
      HyperBadge(label: '128'),
      HyperBadge(semanticLabel: 'New'),
      HyperBadge(
        label: '12',
        child: HyperIconButton(
          icon: HyperIcon(HyperIcons.bell),
          semanticLabel: 'Messages',
          onPressed: _none,
        ),
      ),
    ],
  ),
  'tag': () => const HyperTag(
    icon: HyperIcon(HyperIcons.edit),
    label: Text('Draft for the autumn issue'),
  ),
  'media': () => const HyperMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The harbour',
    caption: Text('The harbour at dawn'),
  ),
  'status view': () => const HyperStatusView(
    icon: HyperIcon(HyperIcons.folder),
    title: Text('No projects yet'),
    message: Text('Start one, or bring one in from a file.'),
    actions: [
      HyperButton(onPressed: _none, child: Text('New project')),
      HyperButton.text(onPressed: _none, child: Text('Bring one in')),
    ],
  ),
  'description list': () => const HyperDescriptionList(
    items: [
      HyperDescription(term: Text('Room'), details: Text('Studio B')),
      HyperDescription(
        term: Text('Booked by'),
        details: Text('alexandra.montgomery@northwind-traders.com'),
      ),
    ],
  ),
  'table': () => _table,
};

final Map<String, Widget Function()> _busy = {
  'badge': () => const HyperBadge(label: '3', tone: HyperTone.accent),
  'tag': () => const HyperTag(label: Text('Running'), tone: HyperTone.accent),
  'timeline': () => _timeline,
  'avatar group': () => const HyperAvatarGroup(
    max: 2,
    children: [
      HyperAvatar(initials: 'MR', active: true),
      HyperAvatar(initials: 'SO'),
      HyperAvatar(initials: 'JT'),
      HyperAvatar(initials: 'KL'),
    ],
  ),
};

final Map<String, Widget Function()> _wrong = {
  'badge': () => const HyperBadge(label: '3', tone: HyperTone.danger),
  'tag': () => const HyperTag(label: Text('Overdue'), tone: HyperTone.danger),
  'timeline': () => const HyperTimeline(
    entries: [
      HyperTimelineEntry(
        title: Text('Nobody was in'),
        status: HyperTimelineStatus.error,
      ),
    ],
  ),
  'status view': () => const HyperStatusView(
    tone: HyperTone.danger,
    title: Text('The list did not load'),
  ),
};

void main() {
  buildsEverywhere({
    ..._quiet,
    for (final MapEntry(:key, :value) in _busy.entries) 'busy $key': value,
    for (final MapEntry(:key, :value) in _wrong.entries) 'wrong $key': value,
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
    const row = HyperDisclosure(
      title: Text('Where to pick it up'),
      child: Text('At the desk.'),
    );

    testWidgets('opens and closes under a mouse', (tester) async {
      await show(tester, row);
      expect(find.text('At the desk.'), findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Where to pick it up')));
      await tester.pumpAndSettle();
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
        const HyperDisclosure(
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
        const HyperBadge(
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
      HyperBadge(
        label: '3',
        semanticLabel: '3 unread messages',
        child: HyperIconButton(
          icon: const HyperIcon(HyperIcons.bell),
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

  testWidgets('round pictures grow with the text, up to twice', (tester) async {
    for (final (scale, side) in [(0.8, 36.0), (1.5, 54.0), (3.0, 72.0)]) {
      await show(
        tester,
        const Column(
          children: [
            HyperAvatar(initials: 'MR', size: 36),
            HyperAvatarGroup(
              children: [
                HyperAvatar(initials: 'SO', size: 36),
                HyperAvatar(initials: 'JT', size: 36),
              ],
            ),
          ],
        ),
        scale: scale,
      );
      for (final one in tester.widgetList<HyperAvatar>(
        find.byType(HyperAvatar),
      )) {
        expect(tester.getSize(find.byWidget(one)), Size.square(side));
      }
      expect(
        tester.getSize(find.byType(HyperAvatarGroup)).width,
        moreOrLessEquals(side * (2 - 1 / 7)),
      );
    }
  });

  testWidgets('an avatar group counts the rest and says who they are', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      await show(
        tester,
        const HyperAvatarGroup(
          max: 2,
          semanticLabel: 'Maya Reed, Sam Okafor and 2 more',
          children: [
            HyperAvatar(initials: 'MR'),
            HyperAvatar(initials: 'SO'),
            HyperAvatar(initials: 'JT'),
            HyperAvatar(initials: 'KL'),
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
      closeTo(tester.getTopLeft(find.text('Room')).dy, 3),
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
      const HyperTimeline(
        entries: [
          HyperTimelineEntry(title: Text('Packed')),
          HyperTimelineEntry(
            title: Text('Nobody was in'),
            status: HyperTimelineStatus.error,
          ),
          HyperTimelineEntry(
            title: Text('Delivered'),
            status: HyperTimelineStatus.upcoming,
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

  testWidgets('a control in a row that opens is reached by itself', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final done = <String>[];
    await show(
      tester,
      HyperListGroup(
        children: [
          HyperListTile(
            leading: HyperCheckbox(
              value: false,
              semanticLabel: 'Mark as done',
              onChanged: (_) => done.add('checked'),
            ),
            title: const Text('Frame the prints'),
            subtitle: const Text('Open studio'),
            trailing: const Text('45m'),
            onTap: () => done.add('opened'),
          ),
        ],
      ),
    );
    final row = find.semantics.byLabel('Frame the prints\nOpen studio\n45m');
    final box = find.semantics.byLabel('Mark as done');
    expect(row, isSemantics(isButton: true, hasTapAction: true));
    expect(
      box,
      isSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true),
    );
    tester.semantics
      ..tap(row)
      ..tap(box);
    expect(done, ['opened', 'checked']);
    handle.dispose();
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
