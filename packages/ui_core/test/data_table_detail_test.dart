// Rows of a data table that open: what is inside stands below, the keys, the
// spoken state, and what stays open.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

typedef _Bill = ({String name, int amount, List<String> lines});

const List<_Bill> _bills = [
  (name: 'Ada', amount: 30, lines: ['Paper', 'Ink']),
  (name: 'Bo', amount: 10, lines: []),
  (name: 'Cy', amount: 20, lines: ['Glue']),
];

void main() {
  late RawDataTableController<_Bill> table;
  late Map<String, RawDataRowDetails<_Bill>> rows;
  setUp(() {
    rows = {};
    table = RawDataTableController(
      rows: _bills,
      rowKey: (bill) => bill.name,
      columns: [
        RawDataColumn(id: 'name', label: 'Name', sortKey: (b) => b.name),
        RawDataColumn(id: 'amount', label: 'Sum', sortKey: (b) => b.amount),
      ],
    );
    addTearDown(table.dispose);
  });

  Widget view({
    bool selectable = false,
    ValueChanged<_Bill>? onActivate,
    TextDirection direction = TextDirection.ltr,
    Widget Function(_Bill bill)? inside,
    double? viewportWidth,
    Widget Function(Widget table)? place,
  }) => harness(
    textDirection: direction,
    (place ?? (table) => table)(
      Column(
        children: [
          RawDataTable<_Bill>(
            controller: table,
            selectable: selectable,
            onActivate: onActivate,
            viewportWidth: viewportWidth,
            headerBuilder: (context, column, sort, states) =>
                Text(column.label),
            cellBuilder: (context, row, column) =>
                Text(column.id == 'name' ? row.name : '${row.amount}'),
            rowBuilder: (context, row, cells) {
              rows[row.row.name] = row;
              return SizedBox(
                height: 40,
                child: Row(
                  children: [
                    if (row.toggleExpanded case final toggle?)
                      GestureDetector(
                        key: ValueKey('arrow ${row.row.name}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: toggle,
                        child: const SizedBox(width: 20, height: 20),
                      ),
                    for (final cell in cells) Expanded(child: cell),
                  ],
                ),
              );
            },
            detailBuilder: (context, bill) => bill.lines.isEmpty
                ? null
                : inside?.call(bill) ??
                      SizedBox(height: 60, child: Text(bill.lines.join(', '))),
          ),
        ],
      ),
    ),
  );

  Finder rowOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(RawButton));

  Future<void> focus(WidgetTester tester, String name) async {
    tester.widget<RawButton>(rowOf(name)).focusNode!.requestFocus();
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('the arrow opens a row, what is inside stands below it over the '
      'whole width', (tester) async {
    await tester.pumpWidget(view());
    expect(rows['Bo']!.toggleExpanded, isNull, reason: 'nothing inside');
    expect(find.text('Paper, Ink'), findsNothing);
    final next = tester.getTopLeft(rowOf('Bo')).dy;
    await tester.tap(find.byKey(const ValueKey('arrow Ada')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final onTheWay = tester.getTopLeft(rowOf('Bo')).dy;
    expect(onTheWay, inExclusiveRange(next, next + 60));
    await tester.pumpAndSettle();
    expect(rows['Ada']!.isExpanded, isTrue);
    expect(tester.getTopLeft(rowOf('Bo')).dy, next + 60);
    final detail = tester.getRect(find.byType(SizeTransition));
    expect(detail.left, tester.getRect(rowOf('Ada')).left);
    expect(detail.width, tester.getRect(rowOf('Ada')).width);
    expect(tester.getRect(find.text('Paper, Ink')).left, detail.left);
    await tester.tap(find.byKey(const ValueKey('arrow Ada')));
    await tester.pumpAndSettle();
    expect(find.text('Paper, Ink'), findsNothing);
    expect(tester.getTopLeft(rowOf('Bo')).dy, next);
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      'what is inside stays in view while the columns scroll sideways '
      '(${direction.name})',
      (tester) async {
        var presses = 0;
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await tester.pumpWidget(
          view(
            direction: direction,
            viewportWidth: 300,
            inside: (bill) => GestureDetector(
              key: const ValueKey('inside'),
              behavior: HitTestBehavior.opaque,
              onTap: () => presses++,
              child: const SizedBox(height: 60, width: double.infinity),
            ),
            place: (table) => Center(
              child: SizedBox(
                width: 300,
                child: SingleChildScrollView(
                  controller: scroll,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(width: 500, child: table),
                ),
              ),
            ),
          ),
        );
        table.toggleExpanded(_bills[0]);
        await tester.pumpAndSettle();
        final room = tester.getRect(find.byType(SingleChildScrollView));
        Rect inside() => tester.getRect(find.byKey(const ValueKey('inside')));
        expect((inside().left, inside().right), (room.left, room.right));
        for (final at in [80.0, 200.0]) {
          scroll.jumpTo(at);
          await tester.pump();
          expect((inside().left, inside().right), (room.left, room.right));
          await tester.tap(find.byKey(const ValueKey('inside')));
        }
        expect(presses, 2);
      },
    );
  }

  testWidgets('with motion off it is open at once', (tester) async {
    await tester.pumpWidget(
      RawMotionScope(mode: RawMotionMode.off, child: view()),
    );
    final next = tester.getTopLeft(rowOf('Bo')).dy;
    table.toggleExpanded(_bills[0]);
    await tester.pump();
    await tester.pump();
    expect(tester.getTopLeft(rowOf('Bo')).dy, next + 60);
  });

  for (final direction in TextDirection.values) {
    testWidgets('the arrow keys open and shut (${direction.name})', (
      tester,
    ) async {
      final rtl = direction == TextDirection.rtl;
      final on = rtl
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight;
      final back = rtl
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      await tester.pumpWidget(view(direction: direction));
      await focus(tester, 'Ada');
      await press(tester, back);
      expect(table.isExpanded(_bills[0]), isFalse);
      await press(tester, on);
      expect(table.isExpanded(_bills[0]), isTrue);
      await press(tester, on);
      expect(table.isExpanded(_bills[0]), isTrue);
      await press(tester, back);
      expect(table.isExpanded(_bills[0]), isFalse);
      // A row with nothing inside stays as it is.
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, on);
      expect(table.isExpanded(_bills[1]), isFalse);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, on);
      expect(table.isExpanded(_bills[2]), isTrue);
    });
  }

  testWidgets('a press does what it did, and opens only where it did nothing', (
    tester,
  ) async {
    await tester.pumpWidget(view());
    await tester.tap(rowOf('Ada'));
    await tester.pumpAndSettle();
    expect(table.isExpanded(_bills[0]), isTrue);
    await focus(tester, 'Cy');
    await press(tester, LogicalKeyboardKey.enter);
    expect(table.isExpanded(_bills[2]), isTrue);

    table.collapseAll();
    await tester.pumpWidget(view(selectable: true));
    await tester.tap(rowOf('Ada'));
    await tester.pumpAndSettle();
    expect(table.isExpanded(_bills[0]), isFalse);
    expect(table.isSelected(_bills[0]), isTrue);

    final opened = <String>[];
    await tester.pumpWidget(view(onActivate: (b) => opened.add(b.name)));
    await tester.tap(rowOf('Ada'));
    await tester.pumpAndSettle();
    expect(table.isExpanded(_bills[0]), isFalse);
    expect(opened, ['Ada']);
  });

  testWidgets('sorting and turning the page keep what is open', (tester) async {
    await tester.pumpWidget(view());
    table.toggleExpanded(_bills[0]);
    await tester.pumpAndSettle();
    table.sortBy('amount');
    await tester.pumpAndSettle();
    expect(find.text('Paper, Ink'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Paper, Ink')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(rowOf('Ada')).dy),
    );
    table
      ..pageSize = 1
      ..goToPage(0);
    await tester.pumpAndSettle();
    expect(find.text('Paper, Ink'), findsNothing);
    table.goToPage(2);
    await tester.pumpAndSettle();
    expect(find.text('Paper, Ink'), findsOneWidget);
    // A row that is gone is forgotten; the others stay open.
    table.rows = _bills.sublist(1);
    table.rows = _bills;
    expect(table.isExpanded(_bills[0]), isFalse);
  });

  test('expandAll and collapseAll reach every page', () {
    table
      ..pageSize = 1
      ..expandAll();
    expect(_bills.every(table.isExpanded), isTrue);
    table.collapseAll();
    expect(_bills.any(table.isExpanded), isFalse);
  });

  testWidgets('a text field inside keeps its keys', (tester) async {
    final note = TextEditingController(text: 'one two');
    addTearDown(note.dispose);
    await tester.pumpWidget(
      view(
        selectable: true,
        inside: (bill) => bill.name == 'Ada'
            ? RawTextField(controller: note)
            : const SizedBox(height: 20),
      ),
    );
    table.toggleExpanded(_bills[0]);
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(EditableText));
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.home);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(table.isExpanded(_bills[0]), isTrue);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(table.selectedRows, isEmpty);
    // Shutting it by the arrow key's row takes the focus back to the row.
    table.toggleExpanded(_bills[0]);
    await tester.pumpAndSettle();
    expect(tester.widget<RawButton>(rowOf('Ada')).focusNode!.hasFocus, isTrue);
  });

  testWidgets('a screen reader hears the state and can open a row that is '
      'pressed for something else', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(view(selectable: true));
    SemanticsNode node(String name) => tester.getSemantics(rowOf(name));
    expect(node('Ada'), isSemantics(hasExpandedState: true, isExpanded: false));
    expect(node('Bo'), isSemantics(hasExpandedState: false));
    final id = node('Ada')
        .getSemanticsData()
        .customSemanticsActionIds!
        .firstWhere(
          (id) => CustomSemanticsAction.getAction(id)!.label == 'Expand',
        );
    semanticsOwner().performAction(
      node('Ada').id,
      SemanticsAction.customAction,
      id,
    );
    await tester.pumpAndSettle();
    expect(table.isExpanded(_bills[0]), isTrue);
    expect(
      node('Ada'),
      isSemantics(hasExpandedState: true, isExpanded: true, isChecked: false),
    );
    semantics.dispose();
  });
}
