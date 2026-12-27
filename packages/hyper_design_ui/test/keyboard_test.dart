// At a keyboard: Tab brings the control it goes to into view, wherever the
// page has been scrolled, and clear of the bar at the foot. And what a
// tooltip's button is called.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    HyperApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label) =>
    HyperButton(onPressed: () {}, child: Text(label));

void main() {
  testWidgets('Tab brings a control scrolled out of sight into view', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 1; i <= 15; i++) _button('Row $i'),
              // A part with a Tab order of its own, which hands on the app's
              // way of bringing a control into view.
              HyperRadioGroup<String>(
                options: const ['By day', 'By week'],
                groupValue: 'By day',
                labelOf: (option) => option,
                onChanged: (_) {},
              ),
              for (var i = 16; i <= 30; i++) _button('Row $i'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(const DesignFocusInViewCheck()),
      hasNoDesignProblems,
    );
  });

  testWidgets('Tab stops at nothing behind the bar at the foot', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        HyperScaffold(
          destinations: const [
            HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
            HyperDestination(
              icon: HyperIcon(HyperIcons.checklist),
              label: 'Tasks',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: ListView(
            children: [for (var i = 1; i <= 30; i++) _button('Row $i')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.text('Today')).top;
    var met = 0;
    for (var i = 0; i < 30; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final box =
          FocusManager.instance.primaryFocus!.context!.findRenderObject()!
              as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      expect(rect.bottom, lessThan(bar), reason: 'stop $i');
      met++;
    }
    expect(met, 30);
  });

  testWidgets('Tab goes through the bar at the top, then through the page', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    HyperIconButton action(HyperIconData icon, String name) => HyperIconButton(
      icon: HyperIcon(icon),
      semanticLabel: name,
      onPressed: () {},
    );
    await tester.pumpWidget(
      _app(
        CustomScrollView(
          slivers: [
            HyperSliverAppBar(
              title: const Text('Tasks'),
              actions: [
                action(HyperIcons.search, 'Search'),
                action(HyperIcons.add, 'Add'),
              ],
            ),
            HyperSliverPage(
              sliver: SliverList.list(
                children: [for (var i = 1; i <= 30; i++) _button('Row $i')],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    // What has the focus: a row by its words, a button of the bar by its name.
    Future<String> tab({bool back = false}) async {
      if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      final at = FocusManager.instance.primaryFocus!.context! as Element;
      final button = at.findAncestorWidgetOfExactType<HyperIconButton>();
      if (button != null) return button.semanticLabel;
      final row = at.findAncestorWidgetOfExactType<HyperButton>()!;
      return (row.child as Text).data!;
    }

    final rows = [for (var i = 1; i <= 25; i++) 'Row $i'];
    expect(
      [for (var i = 0; i < 27; i++) await tab()],
      ['Search', 'Add', ...rows],
    );
    // Rows have gone up behind the bar, and none of them is lost there.
    expect(
      [for (var i = 0; i < 26; i++) await tab(back: true)],
      [...rows.reversed.skip(1), 'Add', 'Search'],
    );
  });

  testWidgets('a tooltip says the name of its button once', (tester) async {
    final handle = tester.ensureSemantics();
    Widget tip(String message) => HyperTooltip(
      message: message,
      child: HyperIconButton(
        icon: const HyperIcon(HyperIcons.search),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
    );
    await tester.pumpWidget(
      _app(Column(children: [tip('Search'), tip('Search  ⌘K')])),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(HyperIconButton).first),
      isSemantics(label: 'Search', tooltip: '', isButton: true),
    );
    expect(
      tester.getSemantics(find.byType(HyperIconButton).last),
      isSemantics(label: 'Search', tooltip: 'Search  ⌘K', isButton: true),
    );
    handle.dispose();
  });
}
