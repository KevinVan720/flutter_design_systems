import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext context) show, {
    Size size = const Size(320, 568),
  }) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = size * 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => show(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Widget field(String label) =>
      TextField(decoration: InputDecoration(labelText: label));

  void dialog(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: const Text('Rename'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [field('Name'), const SizedBox(height: 60)],
      ),
      actions: [
        TextButton(onPressed: () {}, child: const Text('Cancel')),
        TextButton(onPressed: () {}, child: const Text('Save')),
      ],
    ),
  );

  void sheet(BuildContext context, {required bool rises}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: rises ? MediaQuery.viewInsetsOf(context).bottom : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field('Name'),
              TextButton(onPressed: () {}, child: const Text('Save')),
            ],
          ),
        ),
      );

  testWidgets('a dialog that rises and scrolls passes, and comes back', (
    tester,
  ) async {
    await open(tester, dialog);
    final before = tester.getRect(find.text('Save'));
    expect(
      await tester.runDesignCheck(const DesignKeyboardCheck(height: 260)),
      hasNoDesignProblems,
    );
    expect(tester.view.viewInsets.bottom, 0);
    expect(tester.getRect(find.text('Save')), before);
  });

  testWidgets('a sheet left behind the keyboard is named', (tester) async {
    await open(tester, (context) => sheet(context, rises: false));
    final report = await tester.runDesignCheck(
      const DesignKeyboardCheck(label: 'Mine', height: 260),
    );
    expect(report.label, 'Mine');
    expect(report.problems, hasLength(2));
    expect(report.problems.first, contains('a text field "Name" shows 0 of'));
    expect(
      report.problems.last,
      contains('a button "Save" shows 0 of its 48 px over the keyboard once'),
    );
  });

  testWidgets('one that rises passes', (tester) async {
    await open(tester, (context) => sheet(context, rises: true));
    expect(
      await tester.runDesignCheck(const DesignKeyboardCheck(height: 260)),
      hasNoDesignProblems,
    );
  });

  testWidgets('a list whose end is behind the keyboard is named', (
    tester,
  ) async {
    await open(
      tester,
      (context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => Column(
          children: [
            field('Find'),
            Expanded(
              child: ListView(
                children: [
                  for (var i = 0; i < 20; i++)
                    ListTile(title: Text('Row $i'), onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignKeyboardCheck(height: 260),
    );
    expect(
      report.problems,
      contains(allOf(contains('"Row 19" shows'), contains('once it is'))),
    );
    expect(report.problems, isNot(contains(contains('a text field'))));
  });

  testWidgets('a field built anew as the keyboard comes up is named', (
    tester,
  ) async {
    await open(
      tester,
      (context) => showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          key: ValueKey(MediaQuery.viewInsetsOf(context).bottom > 0),
          child: field('Name'),
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignKeyboardCheck(height: 260),
    );
    expect(report.problems.single, contains('loses the focus'));
  });

  testWidgets('a disabled field is not typed in', (tester) async {
    await open(
      tester,
      (context) => showDialog<void>(
        context: context,
        builder: (context) => const Dialog(child: TextField(enabled: false)),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignKeyboardCheck(height: 260),
    );
    expect(report.problems.single, contains('takes the focus'));
  });

  testWidgets('with no field open there is nothing to read', (tester) async {
    await open(tester, (_) {});
    final report = await tester.runDesignCheck(
      const DesignKeyboardCheck(height: 260),
    );
    expect(report.problems, ['no open overlay holds a text field']);
  });
}
