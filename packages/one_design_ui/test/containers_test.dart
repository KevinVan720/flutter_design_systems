import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

void _none() {}

const _table = OneTable(
  semanticLabel: 'Plans',
  columns: [
    OneTableColumn(label: Text('Plan')),
    OneTableColumn(label: Text('Seats'), numeric: true),
    OneTableColumn(label: Text('A month'), numeric: true),
  ],
  rows: [
    [Text('Studio'), Text('4'), Text('24')],
    [Text('Workshop'), Text('12'), Text('60')],
  ],
);

const _timeline = OneTimeline(
  entries: [
    OneTimelineEntry(title: Text('Packed'), time: Text('09:10')),
    OneTimelineEntry(
      title: Text('On its way'),
      time: Text('11:42'),
      details: Text('With the courier, two stops before yours.'),
      status: OneTimelineStatus.current,
      semanticStatus: 'Now',
    ),
    OneTimelineEntry(
      title: Text('Delivered'),
      status: OneTimelineStatus.upcoming,
    ),
  ],
);

OneAccordion<String> _accordion({
  bool multiple = true,
  ValueChanged<Set<String>>? onChanged,
}) => OneAccordion<String>(
  multiple: multiple,
  onExpansionChanged: onChanged,
  children: const [
    OneDisclosure(
      value: 'returns',
      title: Text('Can I send it back?'),
      child: Text('Within thirty days.'),
    ),
    OneDisclosure(
      value: 'repairs',
      title: Text('Do you repair it?'),
      child: Text('Bring it to the workshop.'),
    ),
  ],
);

final Map<String, Widget Function()> _quiet = {
  'section header': () => const OneSectionHeader(
    title: Text('Conversations this week'),
    trailing: Text('12 of 40'),
  ),
  'list group': () => const OneListGroup(
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      OneListTile(title: Text('Every day'), onTap: _none),
      OneListTile(
        title: Text('Every week'),
        trailing: Text('Monday'),
        onTap: _none,
      ),
    ],
  ),
  'disclosure': () => const OneDisclosure(
    initiallyExpanded: true,
    leading: OneIcon(OneIcons.home),
    title: Text('Where to pick it up'),
    trailing: Text('Until six'),
    child: Text('At the desk by the door.'),
  ),
  'accordion': _accordion,
  'badge': () => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      OneBadge(label: '3'),
      OneBadge(label: '128'),
      OneBadge(semanticLabel: 'New'),
      OneBadge(
        label: '12',
        child: OneIconButton(
          icon: OneIcon(OneIcons.bell),
          semanticLabel: 'Messages',
          onPressed: _none,
        ),
      ),
    ],
  ),
  'tag': () => const OneTag(
    icon: OneIcon(OneIcons.edit),
    label: Text('Draft for the autumn issue'),
  ),
  'media': () => const OneMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The harbour',
    caption: Text('The harbour at dawn'),
  ),
  'status view': () => const OneStatusView(
    icon: OneIcon(OneIcons.folder),
    title: Text('No projects yet'),
    message: Text('Start one, or bring one in from a file.'),
    actions: [
      OneButton(onPressed: _none, child: Text('New project')),
      OneButton.text(onPressed: _none, child: Text('Bring one in')),
    ],
  ),
  'description list': () => const OneDescriptionList(
    items: [
      OneDescription(term: Text('Room'), details: Text('Studio B')),
      OneDescription(
        term: Text('Booked by'),
        details: Text('alexandra.montgomery@northwind-traders.com'),
      ),
    ],
  ),
  'table': () => _table,
};

final Map<String, Widget Function()> _busy = {
  'badge': () => const OneBadge(label: '3', tone: OneTone.accent),
  'tag': () => const OneTag(label: Text('Running'), tone: OneTone.accent),
  'timeline': () => _timeline,
  'avatar group': () => const OneAvatarGroup(
    max: 2,
    children: [
      OneAvatar(initials: 'MR', active: true),
      OneAvatar(initials: 'SO'),
      OneAvatar(initials: 'JT'),
      OneAvatar(initials: 'KL'),
    ],
  ),
};

final Map<String, Widget Function()> _wrong = {
  'badge': () => const OneBadge(label: '3', tone: OneTone.danger),
  'tag': () => const OneTag(label: Text('Overdue'), tone: OneTone.danger),
  'timeline': () => const OneTimeline(
    entries: [
      OneTimelineEntry(
        title: Text('Nobody was in'),
        status: OneTimelineStatus.error,
      ),
    ],
  ),
  'status view': () => const OneStatusView(
    tone: OneTone.danger,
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
    const row = OneDisclosure(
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
        const OneDisclosure(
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

  testWidgets('a group on a page is folded by its name', (tester) async {
    await show(
      tester,
      const SizedBox(
        width: 360,
        child: OneDisclosure.section(
          title: Text('Try these out'),
          child: SizedBox(key: Key('cards'), height: 80),
        ),
      ),
    );
    // The cards are as wide as the page.
    expect(tester.getSize(find.byKey(const Key('cards'))).width, 360);
    await tester.tap(find.text('Try these out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cards')), findsNothing);
  });

  testWidgets('words in a list and on a row that opens line up', (
    tester,
  ) async {
    await show(
      tester,
      const OneListGroup(
        children: [
          OneListTile(leading: OneIcon(OneIcons.tag), title: Text('Labels')),
          OneDisclosure(
            leading: OneIcon(OneIcons.bell),
            title: Text('Alerts'),
            initiallyExpanded: true,
            child: Text('At nine.'),
          ),
        ],
      ),
    );
    final at = tester.getTopLeft(find.text('Labels')).dx;
    expect(tester.getTopLeft(find.text('Alerts')).dx, at);
    expect(tester.getTopLeft(find.text('At nine.')).dx, at);
  });

  testWidgets('a badge stands on the reading end of its child', (tester) async {
    for (final direction in TextDirection.values) {
      await show(
        tester,
        const OneBadge(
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
      OneBadge(
        label: '3',
        semanticLabel: '3 unread messages',
        child: OneIconButton(
          icon: const OneIcon(OneIcons.bell),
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
        const OneAvatarGroup(
          max: 2,
          semanticLabel: 'Maya Reed, Sam Okafor and 2 more',
          children: [
            OneAvatar(initials: 'MR'),
            OneAvatar(initials: 'SO'),
            OneAvatar(initials: 'JT'),
            OneAvatar(initials: 'KL'),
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

  testWidgets('avatars have one size, whatever stands in them', (tester) async {
    for (final (scale, size) in [(1.0, 40.0), (2.0, 60.0)]) {
      await show(
        tester,
        const Row(
          children: [
            OneAvatar(initials: 'M', size: 40),
            OneAvatar(initials: 'WM', size: 40),
            OneAvatar(initials: '', size: 40),
          ],
        ),
        scale: scale,
      );
      for (final avatar in find.byType(OneAvatar).evaluate()) {
        expect(avatar.size, Size.square(size), reason: 'at $scale');
      }
      await show(
        tester,
        const OneAvatarGroup(
          max: 3,
          semanticLabel: 'Three people',
          children: [
            OneAvatar(initials: 'MR'),
            OneAvatar(initials: 'WM'),
            OneAvatar(initials: 'IL'),
          ],
        ),
        scale: scale,
      );
      // In a group they have the group's size, whatever their own.
      for (final avatar in find.byType(OneAvatar).evaluate()) {
        expect(avatar.size, Size.square(36 * size / 40), reason: 'at $scale');
      }
      // No letters lie under the one before.
      for (final (under, over) in [('WM', 'MR'), ('IL', 'WM')]) {
        final face = find.widgetWithText(OneAvatar, over);
        expect(
          tester.getRect(find.text(under)).left,
          greaterThanOrEqualTo(tester.getRect(face).right - 1),
          reason: '$under at $scale',
        );
      }
    }
  });

  testWidgets('a long value goes under its name', (tester) async {
    await show(tester, _quiet['description list']!());
    expect(
      tester.getCenter(find.text('Studio B')).dy,
      closeTo(tester.getCenter(find.text('Room')).dy, 2),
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
      const OneTimeline(
        entries: [
          OneTimelineEntry(title: Text('Packed')),
          OneTimelineEntry(
            title: Text('Nobody was in'),
            status: OneTimelineStatus.error,
          ),
          OneTimelineEntry(
            title: Text('Delivered'),
            status: OneTimelineStatus.upcoming,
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

  testWidgets('what a sheet holds lines up with its title', (tester) async {
    for (final open in <void Function(BuildContext)>[
      (context) => showOneBottomSheet<void>(
        context: context,
        title: const Text('Title'),
        builder: (context) => const Text('Words'),
      ),
      (context) => showOneSideSheet<void>(
        context: context,
        title: const Text('Title'),
        builder: (context) => const Text('Words'),
      ),
      (context) => showOneActionSheet(
        context: context,
        title: const Text('Title'),
        actions: [OneSheetAction('Words', onPressed: () {})],
      ),
    ]) {
      await show(
        tester,
        Builder(
          builder: (context) => OneButton(
            onPressed: () => open(context),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Words')).dx,
        moreOrLessEquals(tester.getTopLeft(find.text('Title')).dx),
      );
    }
  });

  testWidgets('a control in a row that opens is reached by itself', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final done = <String>[];
    await show(
      tester,
      OneListGroup(
        children: [
          OneListTile(
            leading: OneCheckbox(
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
}
