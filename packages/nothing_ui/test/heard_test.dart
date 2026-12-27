// What a screen reader hears and does.
import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

void _none() {}

// Runs what a screen reader does on the node [words] are heard on.
void _activate(WidgetTester tester, Finder words) {
  final node = tester.getSemantics(words);
  node.owner!.performAction(node.id, SemanticsAction.tap);
}

void main() {
  for (final width in [402.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets("a page's bar is read before the page, ${width.round()} "
          '${direction.name}', (tester) async {
        tester.view
          ..physicalSize = Size(width, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        Widget button(String label) => NothingIconButton(
          icon: const NothingIcon(NothingIcons.add),
          semanticLabel: label,
          onPressed: _none,
        );
        await tester.pumpWidget(
          NothingApp(
            builder: (context, page) =>
                Directionality(textDirection: direction, child: page!),
            home: CustomScrollView(
              slivers: [
                NothingSliverAppBar(
                  title: 'Hours',
                  leading: button('Back'),
                  actions: [button('Find'), button('Add')],
                ),
                const NothingSliverPage(
                  sliver: SliverToBoxAdapter(
                    child: SizedBox(height: 2000, child: Text('Monday')),
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          [
            for (final node
                in tester.semantics.simulatedAccessibilityTraversal())
              if (node.label.isNotEmpty) node.label,
          ],
          ['Back', 'Hours', 'Find', 'Add', 'Monday'],
        );
        semantics.dispose();
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets("a control at a pressing row's end is reached apart from it", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var row = 0, menu = 0;
    await show(
      tester,
      NothingListTile(
        title: const Text('Proof the map'),
        subtitle: const Text('Open studio'),
        selected: true,
        onTap: () => row++,
        trailing: NothingIconButton.plain(
          icon: const NothingIcon(NothingIcons.more),
          semanticLabel: 'Actions',
          onPressed: () => menu++,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Proof the map')),
      isSemantics(
        label: 'Proof the map\nOpen studio',
        isButton: true,
        isSelected: true,
      ),
    );
    _activate(tester, find.bySemanticsLabel('Actions'));
    await tester.pumpAndSettle();
    expect((row, menu), (0, 1));
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a control on a pressing card is reached apart from it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var card = 0, button = 0;
    await show(
      tester,
      NothingCard(
        onTap: () => card++,
        child: Column(
          children: [
            const Text('Studio map'),
            NothingButton(
              onPressed: () => button++,
              child: const Text('Share'),
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Share')),
      isSemantics(label: 'Share', isButton: true),
    );
    _activate(tester, find.text('Share'));
    _activate(tester, find.text('Studio map'));
    await tester.pumpAndSettle();
    expect((card, button), (1, 1));
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a chosen row is heard as chosen, another is not', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const Column(
        children: [
          NothingListTile(title: Text('Chosen'), selected: true, onTap: _none),
          NothingListTile(title: Text('Other'), onTap: _none),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.text('Chosen')),
      isSemantics(label: 'Chosen', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Other')),
      isSemantics(label: 'Other', isButton: true, isSelected: false),
    );
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a row offers what a swipe shows on the row's own node", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const NothingSwipeActions(
        endActions: [NothingSwipeAction(label: 'Delete', onPressed: _none)],
        child: NothingListTile(title: Text('Proof'), onTap: _none),
      ),
    );
    final row = tester.getSemantics(find.text('Proof')).getSemanticsData();
    expect(row.label, 'Proof');
    expect(row.hasAction(SemanticsAction.tap), isTrue);
    expect(row.hasAction(SemanticsAction.customAction), isTrue);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a chip chooses, acts, says something and is taken away', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var on = false, acted = 0, gone = 0;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => Wrap(
          children: [
            NothingChip(
              label: const Text('Billable'),
              selected: on,
              onSelected: (next) => set(() => on = next),
            ),
            NothingChip(label: const Text('Share'), onPressed: () => acted++),
            const NothingChip(label: Text('Lisbon')),
            NothingChip(
              label: const Text('Design'),
              onPressed: () => acted += 10,
              onDeleted: () => gone++,
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Billable')),
      isSemantics(label: 'Billable', isButton: true, isSelected: false),
    );
    expect(
      tester.getSemantics(find.text('Lisbon')),
      isSemantics(label: 'Lisbon', isButton: false, hasEnabledState: false),
    );
    _activate(tester, find.text('Billable'));
    _activate(tester, find.text('Share'));
    _activate(tester, find.bySemanticsLabel('Delete Design'));
    await tester.pumpAndSettle();
    expect((on, acted, gone), (true, 1, 1));
    // Under a pointer too the cross is not the chip.
    final chip = tester.getRect(find.widgetWithText(NothingChip, 'Design'));
    await tester.tapAt(chip.centerRight - const Offset(18, 0));
    await tester.tapAt(chip.centerLeft + const Offset(24, 0));
    await tester.pumpAndSettle();
    expect((acted, gone), (11, 2));
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a slider says its value in the words of the app', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      NothingSlider(
        value: 20,
        max: 40,
        divisions: 40,
        semanticLabel: 'Week',
        semanticFormatterCallback: (value) => '${value.round()} hours',
        onChanged: (_) {},
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Week')),
      isSemantics(
        label: 'Week',
        value: '20 hours',
        increasedValue: '21 hours',
        decreasedValue: '19 hours',
      ),
    );
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a row that opens is a heading of the level asked for', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const NothingDisclosure(
        headingLevel: 3,
        title: Text('Where to pick it up'),
        child: Text('At the desk.'),
      ),
    );
    final levels = <int>[];
    void visit(SemanticsNode node) {
      levels.add(node.getSemanticsData().headingLevel);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(levels, contains(3));
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  // On the web a group whose words change is built anew, and a field in it
  // loses the keyboard in the middle of a word.
  for (final MapEntry(key: name, value: build) in <String, Widget Function()>{
    'nothing found': () => NothingStatusView(
      title: const Text('No matching tasks'),
      message: const Text('Try another word.'),
      actions: [NothingButton(onPressed: () {}, child: const Text('Clear'))],
    ),
    'a list with a name and a note': () => const NothingListGroup(
      header: Text('Reminders'),
      footer: Text('Sent at nine.'),
      children: [NothingListTile(title: Text('Water the plants'))],
    ),
    'a placeholder': () => const NothingSkeleton(semanticLabel: 'Loading'),
    'code': () => NothingCodeBlock('flutter pub get', label: 'Terminal'),
    'a banner': () => const NothingBanner(message: Text('You are offline.')),
  }.entries) {
    testWidgets("$name does not change a search field's group", (tester) async {
      final semantics = tester.ensureSemantics();
      Future<List<String>> groups(Widget under) async {
        await show(
          tester,
          Semantics(
            container: true,
            child: Column(
              children: [
                const NothingSearchField(hintText: 'Search'),
                under,
              ],
            ),
          ),
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 500));
        return [
          for (
            var node = tester.getSemantics(find.byType(EditableText)).parent;
            node != null;
            node = node.parent
          )
            '${node.id} ${node.label}',
        ];
      }

      final before = await groups(const SizedBox());
      expect(await groups(build()), before);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  group('choices that are searched for', () {
    Future<void> type(WidgetTester tester, String words) async {
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), words);
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('say that they are on their way, then come', (tester) async {
      final semantics = tester.ensureSemantics();
      final found = Completer<List<String>>();
      String? taken;
      await show(
        tester,
        NothingCombobox<String>(
          labelText: 'City',
          search: (query) => found.future,
          displayStringForOption: (city) => city,
          onSelected: (city) => taken = city,
        ),
      );
      await type(tester, 'Li');
      expect(find.text('Loading'), findsOneWidget);
      found.complete(['Lisbon', 'Lima']);
      await tester.pumpAndSettle();
      expect(find.text('Loading'), findsNothing);
      await tester.tap(find.text('Lisbon'));
      await tester.pumpAndSettle();
      expect(taken, 'Lisbon');
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('say that they did not come, and try again', (tester) async {
      var isDown = true;
      await show(
        tester,
        NothingTagInput<String>(
          labelText: 'Labels',
          values: const [],
          search: (query) {
            if (isDown) throw StateError('offline');
            return ['Design'];
          },
          onChanged: (_) {},
        ),
      );
      await type(tester, 'De');
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      isDown = false;
      // The arrow goes to it from the field, and Enter runs it.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Design'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
