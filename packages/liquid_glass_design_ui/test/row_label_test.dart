import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// A row with a `semanticLabel` is called that: its words and its count are not
/// said after it.
void main() {
  Widget sidebar({required bool tabs}) {
    const icon = SizedBox.square(dimension: 20);
    final items = [
      const GlassSidebarItem(value: 0, icon: icon, label: Text('Today')),
      const GlassSidebarItem(
        value: 1,
        icon: icon,
        label: Text('Tally'),
        badge: Text('3'),
        semanticLabel: 'Tally, 3 unread',
      ),
    ];
    void go(int _) {}
    return tabs
        ? GlassSidebar<int>.tabs(
            value: 0,
            onChanged: go,
            sections: [GlassSidebarSection(items: items)],
          )
        : GlassSidebar<int>(
            value: 0,
            onChanged: go,
            sections: [GlassSidebarSection(items: items)],
          );
  }

  final rows = <String, Widget>{
    'a sidebar': sidebar(tabs: false),
    "a tab view's sidebar": sidebar(tabs: true),
    'a column': GlassColumnList<int>(
      value: 0,
      onChanged: (_) {},
      items: const [
        GlassColumnItem(value: 0, title: Text('Today')),
        GlassColumnItem(
          value: 1,
          title: Text('Tally'),
          subtitle: Text('3'),
          semanticLabel: 'Tally, 3 unread',
        ),
      ],
    ),
    'a list': GlassListRow(
      title: const Text('Tally'),
      badge: const Text('3'),
      semanticLabel: 'Tally, 3 unread',
      onTap: () {},
    ),
  };

  for (final MapEntry(key: name, value: row) in rows.entries) {
    testWidgets('a row of $name is called what its label says', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 700);
      addTearDown(tester.view.reset);
      final heard = tester.ensureSemantics();
      await tester.pumpWidget(
        GlassApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 280, height: 500, child: row),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final said = <String>[];
      void hear(SemanticsNode node) {
        if (!node.isMergedIntoParent) said.add(node.getSemanticsData().label);
        node.visitChildren((child) {
          hear(child);
          return true;
        });
      }

      hear(tester.getSemantics(find.byType(GlassApp)));
      expect(said.where((words) => words.contains('Tally')), [
        'Tally, 3 unread',
      ]);
      heard.dispose();
    });
  }
}
