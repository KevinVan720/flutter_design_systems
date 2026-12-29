// What stands at the foot of a page, as large as on a phone 384 wide.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

void main() {
  Future<void> open(WidgetTester tester, Widget home) async {
    tester.view
      ..physicalSize = const Size(384, 832)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OneApp(debugShowCheckedModeBanner: false, home: home),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Widget page(Widget foot, {OneGlow? glow}) => OneScreen(
    glow: glow,
    foot: foot,
    slivers: const [SliverToBoxAdapter(child: SizedBox(height: 40))],
  );

  Rect face(WidgetTester tester, Finder of) => tester.getRect(
    find.descendant(of: of, matching: find.byType(OneSurface)).first,
  );

  const cancel = OneButton(onPressed: _any, child: Text('Cancel'));
  const next = OneButton.primary(onPressed: _any, child: Text('Next'));

  testWidgets('one button', (tester) async {
    await open(tester, page(const OneFootButtons(children: [next])));
    final box = face(tester, find.byType(OneButton));
    expect(box.width, closeTo(201, 1));
    expect(box.height, 53);
    expect(box.center.dx, closeTo(192, 0.5));
    await clear(tester);
  });

  testWidgets('two buttons share the width', (tester) async {
    await open(tester, page(const OneFootButtons(children: [cancel, next])));
    final a = face(tester, find.byType(OneButton).first);
    final b = face(tester, find.byType(OneButton).last);
    expect(a.width, closeTo(168, 0.5));
    expect(b.width, closeTo(168, 0.5));
    expect(a.height, 53);
    expect(b.left - a.right, closeTo(9, 0.5));
    expect(a.left, closeTo(19.5, 0.5));
    await clear(tester);
  });

  testWidgets('on a soft colour they are white and lower', (tester) async {
    await open(
      tester,
      page(
        const OneFootButtons(children: [cancel, cancel]),
        glow: const OneGlow(),
      ),
    );
    final a = face(tester, find.byType(OneButton).first);
    expect(a.size.width, closeTo(164, 0.5));
    expect(a.height, 44);
    expect(
      near(
        colorAt(tester, await seen(tester), a.centerLeft + const Offset(20, 0)),
        OneColors.light.bar,
      ),
      isTrue,
    );
    await clear(tester);
  });

  testWidgets('a field to write in is a pill, and rounds off at more lines', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await open(
      tester,
      page(
        OneTextField(
          isFloating: true,
          controller: text,
          minLines: 1,
          maxLines: 4,
        ),
      ),
    );
    final field = find.byType(OneTextField);
    expect(face(tester, field).size, const Size(364, 50));
    text.text = 'one\ntwo\nthree';
    await tester.pump();
    expect(face(tester, field).height, greaterThan(80));
    final outline = tester
        .widget<OneSurface>(
          find.descendant(of: field, matching: find.byType(OneSurface)).first,
        )
        .face;
    expect(outline.radius, 26);
    expect(outline.edgeWidth, 0.7);
    await clear(tester);
  });

  testWidgets('a chip is 36 high, and none is wider apart than it says', (
    tester,
  ) async {
    await show(
      tester,
      const RawChipGroup(
        spacing: 8,
        runSpacing: 8,
        children: [
          OneChip(label: Text('Planning'), selected: true, onSelected: _on),
          OneChip(label: Text('Research and reading'), onSelected: _on),
          OneChip(label: Text('Writing it all down'), onSelected: _on),
        ],
      ),
      width: 200,
    );
    final chips = find.byType(OneChip);
    final a = face(tester, chips.at(0)), b = face(tester, chips.at(1));
    expect(a.height, 36);
    expect(b.top - a.bottom, closeTo(8, 0.5));
    await clear(tester);
  });

  testWidgets('it goes down as a bar of places leaves, and never jumps', (
    tester,
  ) async {
    var bar = true;
    late StateSetter set;
    await open(
      tester,
      StatefulBuilder(
        builder: (context, change) {
          set = change;
          return OneScaffold(
            destinations: const [
              OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
              OneDestination(icon: OneIcon(OneIcons.clock), label: 'Time'),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            showNavigation: bar,
            body: page(const OneSearchField(isFloating: true)),
          );
        },
      ),
    );
    final field = find.byType(OneSearchField);
    double foot() => tester.getRect(field).bottom;
    // Nothing takes it along with the bar.
    expect(
      find.ancestor(of: field, matching: find.byType(RawToasterKeepClear)),
      findsNothing,
    );
    for (final to in [false, true]) {
      final from = foot();
      set(() => bar = to);
      var last = from;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 8));
        final now = foot();
        expect(to ? last - now : now - last, inInclusiveRange(-0.01, 30));
        last = now;
      }
      expect((last - from).abs(), greaterThan(40));
    }
    await clear(tester);
  });
}

void _any() {}
void _on(bool _) {}
