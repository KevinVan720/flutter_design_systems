import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/icons/icons.dart';
import 'package:spectrum_ui/src/icons/marks.dart';

void main() {
  setUpAll(spectrumLoadFonts);

  Future<void> show(WidgetTester tester, Widget part, {double width = 300}) =>
      tester.pumpWidget(
        SpectrumApp(
          home: Center(
            child: SizedBox(width: width, child: part),
          ),
        ),
      );

  testWidgets("a meter's value stands at the end of its name's line, and under "
      'it where both have no room', (tester) async {
    const name = 'Time against estimate', value = '57 minutes over';
    const meter = SpectrumMeter(value: 1, labelText: name, valueText: value);
    await show(tester, meter);
    final beside = tester.getRect(find.text(value));
    expect(beside.top, tester.getRect(find.text(name)).top);
    expect(beside.right, tester.getRect(find.byWidget(meter)).right);

    await show(tester, meter, width: 160);
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.text(value)).top,
      greaterThanOrEqualTo(tester.getRect(find.text(name)).bottom),
    );
  });

  testWidgets('a tab is spoken by its own words, in a row and folded', (
    tester,
  ) async {
    final tabs = SpectrumTabs(
      tabs: const [
        SpectrumTab(label: 'Details'),
        SpectrumTab(label: 'Comments (2)', semanticLabel: 'Comments, 2 unread'),
      ],
      selectedIndex: 1,
      onChanged: (_) {},
    );
    for (final width in [400.0, 120.0]) {
      await show(tester, tabs, width: width);
      await tester.pumpAndSettle();
      expect(find.text('Comments (2)'), findsOneWidget);
      expect(
        find.semantics.byPredicate((node) {
          final data = node.getSemanticsData();
          return '${data.label} ${data.value}'.contains('Comments, 2 unread');
        }),
        findsAtLeast(1),
        reason: 'at $width',
      );
    }
  });

  testWidgets("a board's card says its words, and a control on it is heard as "
      'one of its own', (tester) async {
    await show(
      tester,
      SizedBox(
        height: 400,
        child: SpectrumBoard<String>(
          columns: const [
            RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
          ],
          labelOf: (card) => card,
          onActivate: (_) {},
          itemBuilder: (context, card) => Row(
            children: [
              Expanded(child: Text(card)),
              SpectrumActionButton.icon(
                icon: const SpectrumIcon(SpectrumIcons.user),
                semanticLabel: 'Give it to somebody',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    final said = [
      for (final node
          in find.semantics.byAction(SemanticsAction.tap).evaluate())
        node.getSemanticsData().label,
    ];
    expect(said, ['Order paper', 'Give it to somebody']);
  });

  testWidgets('a prompt field empties as it sends, its own words and an '
      "app's", (tester) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    for (final controller in [null, words]) {
      final sent = <String>[];
      await show(
        tester,
        SpectrumPromptField(
          key: ValueKey(controller),
          controller: controller,
          semanticLabel: 'Ask',
          sendLabel: 'Send',
          onSubmitted: sent.add,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Shorten it');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(sent, ['Shorten it']);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
    }
  });

  for (final width in [402.0, 800.0, 1200.0]) {
    testWidgets('a frame says how many are new in a place, ${width.round()} '
        'wide', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        SpectrumApp(
          home: SpectrumScaffold(
            destinations: const [
              SpectrumDestination(label: 'Today', icon: SizedBox(), badge: '3'),
              SpectrumDestination(label: 'Tasks', icon: SizedBox()),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel(RegExp('^Today, 3')), findsOne);
      expect(find.semantics.byLabel(RegExp('^Tasks')), findsOne);
      semantics.dispose();
    });
  }

  testWidgets('tags stay on one line where they are asked how wide they are', (
    tester,
  ) async {
    await tester.pumpWidget(
      SpectrumApp(
        home: Center(
          child: IntrinsicWidth(
            child: SpectrumTagGroup(
              children: [
                for (final name in ['Planning', 'Review', 'Fieldwork'])
                  SpectrumTag(label: Text(name)),
              ],
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Fieldwork')).dy,
      tester.getCenter(find.text('Planning')).dy,
    );
  });

  testWidgets("a menu's tick is a step stronger under the keyboard", (
    tester,
  ) async {
    late SpectrumColors colors;
    await tester.pumpWidget(
      SpectrumApp(
        home: Center(
          child: Builder(
            builder: (context) {
              colors = SpectrumTheme.of(context).colors;
              return SpectrumPicker<String>(
                labelText: 'City',
                value: 'Lisbon',
                items: const [
                  SpectrumPickerItem(value: 'Lisbon', label: 'Lisbon'),
                  SpectrumPickerItem(value: 'Porto', label: 'Porto'),
                ],
                onChanged: (_) {},
              );
            },
          ),
        ),
      ),
    );
    Color? tick() => tester
        .widgetList<SpectrumMark>(find.byType(SpectrumMark))
        .where((mark) => mark.mark == SpectrumMarks.checkmark100)
        .single
        .color;

    await tester.tap(find.text('Lisbon'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(tick(), colors.accent[900]);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tick(), colors.accent[1000]);
  });
}
