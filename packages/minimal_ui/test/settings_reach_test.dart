// What a component is given reaches it: settings that were taken and did nothing.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/plain_page.dart';

Widget _app(Widget child, {Locale? locale}) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  dark: MinimalThemeData.standard(Brightness.dark),
  brightness: Brightness.light,
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('es'), Locale('ar')],
  home: plainPage(Padding(padding: const EdgeInsets.all(24), child: child)),
);

const _menuStyle = MinimalStyle(
  textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 21)),
  iconSize: WidgetStatePropertyAll(27),
);

void main() {
  setUpAll(minimalLoadFonts);

  testWidgets(
    'a password field shows a label, a hint, a help text and an error '
    'given as widgets',
    (tester) async {
      Widget field({Widget? error}) => _app(
        MinimalPasswordField(
          label: const Text('Password for the safe'),
          hint: const Text('Twelve letters', key: Key('hint')),
          helper: error == null ? const Text('Nobody else sees it') : null,
          error: error,
        ),
      );
      await tester.pumpWidget(field());
      await tester.pumpAndSettle();
      expect(find.text('Password for the safe'), findsOneWidget);
      expect(find.byKey(const Key('hint')), findsOneWidget);
      expect(find.text('Nobody else sees it'), findsOneWidget);
      await tester.pumpWidget(field(error: const Text('Too short')));
      await tester.pumpAndSettle();
      expect(find.text('Too short'), findsOneWidget);
    },
  );

  testWidgets('a table whose chosen rows are deleted says so once the page is '
      'built', (tester) async {
    var rows = ['Apples', 'Pears', 'Plums'];
    var chosen = <String>[];
    late StateSetter change;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return MinimalDataTable<String>(
              rows: rows,
              columns: [MinimalDataColumn('Fruit', value: (r) => r)],
              // An app that shows how many are chosen builds again here.
              onSelectionChanged: (r) => setState(() => chosen = r),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pears'));
    await tester.pumpAndSettle();
    expect(chosen, ['Pears']);
    change(() => rows = ['Apples', 'Plums']);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(chosen, isEmpty);
  });

  testWidgets('the chosen rows of a table stay chosen when it gets a column', (
    tester,
  ) async {
    var wide = false;
    final told = <List<String>>[];
    late StateSetter change;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return MinimalDataTable<String>(
              rows: const ['Apples', 'Pears', 'Plums'],
              columns: [
                MinimalDataColumn('Fruit', value: (r) => r),
                if (wide)
                  MinimalDataColumn('Letters', value: (r) => '${r.length}'),
              ],
              onSelectionChanged: told.add,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pears'));
    await tester.pumpAndSettle();
    change(() => wide = true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plums'));
    await tester.pumpAndSettle();
    expect(told, [
      ['Pears'],
      ['Pears', 'Plums'],
    ]);
  });

  testWidgets('two actions of a split button may have the same label', (
    tester,
  ) async {
    final run = <int>[];
    await tester.pumpWidget(
      _app(
        MinimalSplitButton(
          'Export',
          onPressed: () {},
          actions: [
            MinimalMenuItem(
              'PDF',
              icon: const SizedBox(key: Key('one'), width: 8, height: 8),
              onPressed: () => run.add(1),
            ),
            MinimalMenuItem(
              'PDF',
              icon: const SizedBox(key: Key('two'), width: 8, height: 8),
              onPressed: () => run.add(2),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MinimalGlyph));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('one')), findsOneWidget);
    expect(find.byKey(const Key('two')), findsOneWidget);
    await tester.tap(find.byKey(const Key('two')));
    await tester.pumpAndSettle();
    expect(run, [2]);
  });

  testWidgets('a day that is ruled out is faint and can be chosen neither by a '
      'press nor by Enter', (tester) async {
    final picked = <DateTime>[];
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 340,
          child: MinimalDateTimePicker(
            labelText: 'Pick-up',
            value: DateTime(2026, 3, 12, 9),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            // Not on the thirteenth.
            selectable: (day) => day.day != 13,
            onChanged: (v) => picked.add(v!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MinimalIconButton).first);
    await tester.pumpAndSettle();
    final out = tester.widget<Text>(find.text('13'));
    final open = tester.widget<Text>(find.text('14'));
    expect(out.style!.color, isNot(open.style!.color));
    await tester.tap(find.text('13'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked.map((d) => d.day), isNot(contains(13)));
  });

  testWidgets('a weekday is named in the language of the app', (tester) async {
    final monday = DateTime(2026, 3, 9);
    late String long, short;
    for (final (language, name, cut) in [
      ('en', 'Monday', 'Mon'),
      ('es', 'lunes', 'lun'),
      ('ar', 'الاثنين', 'الاثنين'),
    ]) {
      await tester.pumpWidget(
        _app(
          locale: Locale(language),
          Builder(
            builder: (context) {
              long = MinimalFormat.weekday(context, monday, short: false);
              short = MinimalFormat.weekday(context, monday);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect((long, short), (name, cut), reason: language);
    }
  });

  for (final trigger in MinimalMenuTrigger.values) {
    testWidgets("a menu's rows take the letters and the icons of its style, "
        'opened by ${trigger.name}', (tester) async {
      await tester.pumpWidget(
        _app(
          MinimalMenu(
            trigger: trigger,
            style: _menuStyle,
            items: [
              MinimalMenuItem(
                'Copy',
                icon: const Icon(IconData(0x41), key: Key('icon')),
                onPressed: () {},
              ),
            ],
            child: const SizedBox(
              width: 120,
              height: 60,
              child: Text('Hold or press'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (trigger == MinimalMenuTrigger.longPress) {
        await tester.longPress(find.text('Hold or press'));
      } else {
        await tester.tap(find.text('Hold or press'));
      }
      await tester.pumpAndSettle();
      final row = tester.renderObject<RenderParagraph>(find.text('Copy'));
      expect(row.text.style!.fontSize, 21);
      expect(tester.getSize(find.byKey(const Key('icon'))).height, 27);
    });
  }
}
