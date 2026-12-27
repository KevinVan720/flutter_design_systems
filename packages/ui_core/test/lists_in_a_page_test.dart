// Lists and panes in a page: something round them measures them, scrolls them
// or changes what they hold.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/browser_menu.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Counted extends StatefulWidget {
  const _Counted();

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  static int made = 0;

  @override
  void initState() {
    super.initState();
    made++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 40);
}

void main() {
  testWidgets('RawDataTable: an edited row keeps the state of its cells', (
    tester,
  ) async {
    for (final hasDetail in [false, true]) {
      final controller = RawDataTableController<(int, String)>(
        rows: const [(1, 'a'), (2, 'b')],
        rowKey: (row) => row.$1,
        columns: const [RawDataColumn(id: 'name', label: 'Name')],
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        harness(
          RawDataTable<(int, String)>(
            key: ValueKey(hasDetail),
            controller: controller,
            headerBuilder: (_, column, _, _) => Text(column.label),
            cellBuilder: (_, _, _) => const _Counted(),
            rowBuilder: (_, _, cells) => cells.single,
            detailBuilder: hasDetail ? (_, row) => Text(row.$2) : null,
          ),
        ),
      );
      final made = _CountedState.made;
      controller.rows = const [(1, 'a'), (2, 'b, edited')];
      await tester.pump();
      expect(_CountedState.made, made);
      // In another order too.
      controller.rows = const [(2, 'b, edited'), (1, 'a')];
      await tester.pump();
      expect(_CountedState.made, made);
    }
  });
}

class _Item extends StatefulWidget {
  const _Item({required this.child});

  final Widget child;

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawRovingFocusItem(
    focusNode: _node,
    child: Focus(focusNode: _node, child: widget.child),
  );
}
