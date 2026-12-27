// What lies on a surface that comes, moves or goes is built once: a field keeps its words and the keyboard, and nothing starts again.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

class _Counts extends StatefulWidget {
  const _Counts(this.name, this.built);
  final String name;
  final Map<String, int> built;
  @override
  State<_Counts> createState() => _CountsState();
}

class _CountsState extends State<_Counts> {
  @override
  void initState() {
    super.initState();
    widget.built.update(widget.name, (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 8);
}

void main() {
  SceneBinding.instance;

  final surfaces = <String, Widget Function(Widget child)>{
    'a card': (child) => GlassCard(child: child),
    'a card that is a button': (child) =>
        GlassCard(onPressed: () {}, child: child),
    'a section of a list': (child) => GlassListSection(children: [child]),
    'a row of a list': (child) =>
        GlassListSection(children: [GlassListRow(title: child)]),
    'glass': (child) => Glass(
      shape: const GlassShape.rounded(20),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  };

  for (final MapEntry(key: where, value: surface) in surfaces.entries) {
    for (final still in [false, true]) {
      final how = still ? '$where, Reduce Motion' : where;

      Widget piece(String name, Map<String, int> built) => surface(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Counts(name, built),
            SizedBox(
              width: 200,
              child: GlassTextField(key: ValueKey(name), semanticLabel: name),
            ),
          ],
        ),
      );

      Widget page(Widget child) => stage(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            // A field wants an overlay above it.
            child: SizedBox(
              width: 340,
              height: 460,
              child: Overlay.wrap(
                child: Align(alignment: Alignment.topCenter, child: child),
              ),
            ),
          ),
        ),
        color: const Color(0xFFF2F2F7),
      );

      Finder field(String name) => find.descendant(
        of: find.byKey(ValueKey(name)),
        matching: find.byType(EditableText),
      );

      void expectKept(WidgetTester t, String name, Map<String, int> built) {
        final text = t.widget<EditableText>(field(name));
        expect(text.controller.text, 'a hut', reason: 'the words of $name');
        expect(
          text.focusNode.hasFocus,
          isTrue,
          reason: 'the keyboard on $name',
        );
        expect(built.values, everyElement(1), reason: 'built once: $built');
      }

      testWidgets('rows that come, move and go: $how', (t) async {
        await ready(t);
        final built = <String, int>{};
        Widget rows(List<String> items) => page(
          GlassAnimatedRows<String>(
            items: items,
            itemBuilder: (context, name) => piece(name, built),
          ),
        );
        await t.pumpWidget(rows(['one']));
        await t.pumpAndSettle();
        // Typed into while it still comes.
        await t.pumpWidget(rows(['one', 'two']));
        await t.pump(const Duration(milliseconds: 16));
        await t.pump(const Duration(milliseconds: 60));
        await t.enterText(field('two'), 'a hut');
        await t.pumpAndSettle();
        expectKept(t, 'two', built);
        // And kept while it moves up, and while another goes.
        await t.pumpWidget(rows(['two', 'one']));
        await t.pump(const Duration(milliseconds: 60));
        expectKept(t, 'two', built);
        await t.pumpAndSettle();
        await t.pumpWidget(rows(['two']));
        await t.pumpAndSettle();
        expectKept(t, 'two', built);
      });

      for (final style in GlassSwapStyle.values) {
        testWidgets('a swap (${style.name}): $how', (t) async {
          await ready(t);
          final built = <String, int>{};
          Widget swap(String name) => page(
            GlassSwap<String>(
              value: name,
              style: style,
              builder: (context, name) => piece(name, built),
            ),
          );
          await t.pumpWidget(swap('one'));
          await t.pumpAndSettle();
          await t.pumpWidget(swap('two'));
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 60));
          await t.enterText(field('two'), 'a hut');
          await t.pumpAndSettle();
          expectKept(t, 'two', built);
          expect(built, {'one': 1, 'two': 1});
        });
      }
    }
  }
}
