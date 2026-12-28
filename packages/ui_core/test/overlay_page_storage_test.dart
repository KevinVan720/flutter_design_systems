// A list that opens over a page's list with a PageStorageKey: it starts at its
// own top, not at the place the page's list remembers.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  final rows = [for (var i = 0; i < 60; i++) 'row $i'];
  Widget button(VoidCallback? onPressed) => RawButton(
    onPressed: onPressed,
    minimumSize: const Size(100, 40),
    builder: (context, states, _) => const Text('open'),
  );
  Widget option(BuildContext context, String option, Set<WidgetState> states) =>
      SizedBox(height: 40, child: Text(option));
  Widget field(BuildContext context, RawComboboxField field) =>
      plainField(controller: field.controller, focusNode: field.focusNode);

  // [child] in the middle of a page's list, scrolled there.
  Future<void> show(WidgetTester tester, Widget child) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      harness(
        ListView(
          key: const PageStorageKey('list'),
          controller: scroll,
          children: [
            const SizedBox(height: 800),
            Align(alignment: Alignment.topLeft, child: child),
            const SizedBox(height: 1200),
          ],
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -640));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(500));
  }

  final surfaces = <String, Widget>{
    'RawPopover': RawPopover(
      anchorBuilder: (context, anchor) => button(anchor.toggle),
      overlayBuilder: (context, info) => SizedBox(
        width: 200,
        height: 200,
        child: ListView(
          children: [
            for (final row in rows) SizedBox(height: 40, child: Text(row)),
          ],
        ),
      ),
    ),
    'RawSelect': RawSelect<String>(
      options: rows,
      onChanged: (_) {},
      presentation: RawSelectPresentation.popover(
        surfaceBuilder: (context, info, menu) =>
            SizedBox(width: 200, height: 200, child: menu.buildList(context)),
      ),
      fieldBuilder: (context, field) => button(field.toggle),
      optionBuilder: option,
    ),
    // Highlighted is the first row that can be taken, a little further down.
    'RawCombobox': RawCombobox<String>(
      options: rows,
      isOptionEnabled: (row) => !rows.take(3).contains(row),
      fieldBuilder: field,
      optionBuilder: option,
      optionsMaxHeight: 200,
    ),
    'RawTagInput': RawTagInput<String>(
      values: const [],
      options: rows,
      isOptionEnabled: (row) => !rows.take(3).contains(row),
      onChanged: (_) {},
      fieldBuilder: field,
      tagBuilder: (context, tag, details) => const SizedBox.shrink(),
      optionBuilder: option,
      optionsMaxHeight: 200,
    ),
  };

  for (final MapEntry(key: name, value: surface) in surfaces.entries) {
    testWidgets('$name: its list opens at the first row', (tester) async {
      await show(tester, surface);
      if (find.byType(EditableText).evaluate().isNotEmpty) {
        await tester.enterText(find.byType(EditableText), 'row');
      } else {
        await tester.tap(find.text('open'));
      }
      await tester.pumpAndSettle();
      expect(find.text('row 0').hitTestable(), findsOne);
    });
  }
}
