import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  // An app whose button opens [content] in a sheet [wrap] makes.
  Future<void> Function(Widget content) sheet(
    WidgetTester tester,
    Widget Function(BuildContext context, Widget content) wrap,
  ) => (content) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (context) => wrap(context, content),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
  };

  Widget risen(BuildContext context, Widget child) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: child,
  );

  Widget card(List<Widget> rows) => Card(child: Column(children: rows));

  void phone(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(402, 874) * 2;
    addTearDown(tester.view.reset);
  }

  testWidgets('a sheet that limits its content and rises passes', (
    tester,
  ) async {
    phone(tester);
    final report = await DesignListContentCheck(
      limitsHeight: true,
      open: sheet(tester, risen),
    ).check(tester);
    expect(report, hasNoDesignProblems);
    expect(tester.view.viewInsets.bottom, 0);
  });

  testWidgets('one that scrolls its content passes, with a group too', (
    tester,
  ) async {
    phone(tester);
    final report = await DesignListContentCheck(
      limitsHeight: false,
      group: card,
      open: sheet(
        tester,
        (context, content) =>
            risen(context, SingleChildScrollView(child: content)),
      ),
    ).check(tester);
    expect(report, hasNoDesignProblems);
  });

  testWidgets('a limit that is gone is named', (tester) async {
    phone(tester);
    final report = await DesignListContentCheck(
      label: 'Mine',
      limitsHeight: true,
      open: sheet(
        tester,
        (context, content) => SingleChildScrollView(child: content),
      ),
    ).check(tester);
    expect(report.label, 'Mine');
    expect(report.problems.single, 'a ListView: its height has no limit');
  });

  testWidgets('a group that runs off is named', (tester) async {
    phone(tester);
    final report = await DesignListContentCheck(
      limitsHeight: true,
      group: card,
      open: sheet(tester, risen),
    ).check(tester);
    expect(report.problems.single, startsWith('its own group of rows: '));
    expect(report.problems.single, contains('overflowed'));
  });

  testWidgets('every row built at once is named', (tester) async {
    phone(tester);
    final report = await DesignListContentCheck(
      limitsHeight: true,
      open: sheet(
        tester,
        (context, content) => SingleChildScrollView(
          child: SizedBox(height: 3000, child: content),
        ),
      ),
    ).check(tester);
    expect(
      report.problems.single,
      'a ListView: builds 30 rows where a screen holds 19',
    );
  });

  testWidgets('an end behind the keyboard is named', (tester) async {
    phone(tester);
    Future<DesignReport> read({required double? keyboard}) =>
        DesignListContentCheck(
          limitsHeight: true,
          keyboard: keyboard,
          open: sheet(tester, (context, content) => content),
        ).check(tester);
    expect(
      (await read(keyboard: 336)).problems.single,
      "a ListView: its last row can't be scrolled to over the keyboard",
    );
    expect(await read(keyboard: null), hasNoDesignProblems);
  });
}
