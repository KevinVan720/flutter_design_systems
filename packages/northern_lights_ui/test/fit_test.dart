// Every part at the widths, text sizes and directions an app meets, read by the
// checks of ui_core_test, and every part that opens on small windows.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

void _none() {}
void _any(Object? value) {}

const _places = [
  AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Today'),
  AuroraDestination(
    icon: AuroraIcon(AuroraIcons.folder),
    label: 'Projects',
    badge: '3',
  ),
  AuroraDestination(icon: AuroraIcon(AuroraIcons.chart), label: 'Reports'),
];
const _view = [
  AuroraSegment(value: 1, label: 'List'),
  AuroraSegment(value: 2, label: 'Board'),
];
final _first = DateTime(2020), _last = DateTime(2032);
final _today = DateTime(2026, 6, 16);

/// Each part by its name, as an app writes it.
final Map<String, Widget Function()> _parts = {
  'buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      AuroraButton.primary(onPressed: _none, child: Text('Save')),
      AuroraButton(onPressed: _none, child: Text('Add to today')),
      AuroraButton.text(onPressed: _none, child: Text('Later')),
      AuroraButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'button group': () => const AuroraButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      AuroraButtonGroupItem(label: 'Smaller', onPressed: _none),
      AuroraButtonGroupItem(label: 'Larger', onPressed: _none),
    ],
  ),
  'toggle group': () => const AuroraToggleGroup<int>(
    semanticLabel: 'View',
    options: _view,
    selected: {1},
    onSelectionChanged: _any,
  ),
  'split button': () => const AuroraSplitButton.primary(
    label: 'Send',
    onPressed: _none,
    actions: [AuroraSplitAction(label: 'Send later', onPressed: _none)],
  ),
  'toolbar': () => const AuroraToolbar(
    semanticLabel: 'Text',
    children: [
      AuroraIconButton.plain(
        icon: AuroraIcon(AuroraIcons.edit),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
      AuroraToolbarDivider(),
      AuroraIconButton.plain(
        icon: AuroraIcon(AuroraIcons.trash),
        semanticLabel: 'Delete',
        onPressed: _none,
      ),
    ],
  ),
  'floating button': () => const AuroraFloatingActionButton(
    icon: AuroraIcon(AuroraIcons.add),
    label: Text('Write'),
    onPressed: _none,
  ),
  'link': () =>
      const AuroraLink(onPressed: _none, child: Text('How hours are counted')),
  'banner': () => const AuroraBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [AuroraButton(onPressed: _none, child: Text('Choose a plan'))],
    onDismiss: _none,
  ),
  'app bar': () => const AuroraAppBar(
    title: Text('Studio map'),
    actions: [
      AuroraIconButton.plain(
        icon: AuroraIcon(AuroraIcons.more),
        semanticLabel: 'More',
        onPressed: _none,
      ),
    ],
  ),
  'breadcrumb': () => const AuroraBreadcrumb(
    crumbs: [
      AuroraCrumb(label: 'Projects', onPressed: _none),
      AuroraCrumb(label: 'Old town walk', onPressed: _none),
      AuroraCrumb(label: 'Studio map'),
    ],
  ),
  'menu bar': () => const AuroraMenuBar(
    semanticLabel: 'Menus',
    menus: [
      AuroraMenuEntry(
        label: 'File',
        children: [AuroraMenuEntry(label: 'New', onPressed: _none)],
      ),
      AuroraMenuEntry(
        label: 'Edit',
        children: [AuroraMenuEntry(label: 'Undo', onPressed: _none)],
      ),
    ],
  ),
  'pagination': () =>
      const AuroraPagination(page: 4, count: 24, onChanged: _any),
  'page dots': () =>
      const AuroraPageDots(pageCount: 5, page: 1, onPageChanged: _any),
  'steps': () => const AuroraStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    current: 1,
  ),
  'navigation bar': () => const AuroraNavigationBar(
    destinations: _places,
    selectedIndex: 0,
    onDestinationSelected: _any,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: AuroraNavigationRail(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'sidebar': () => const SizedBox(
    height: 400,
    child: AuroraNavigationRail(
      extended: true,
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'checkbox group': () => AuroraCheckboxGroup<int>(
    legendText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: _any,
  ),
  'search field': () => const AuroraSearchField(hintText: 'Search tasks'),
  'password field': () => const AuroraPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const AuroraNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: _any,
  ),
  'one-time code': () =>
      const AuroraOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => AuroraCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: _any,
  ),
  'tag input': () => const AuroraTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: _any,
  ),
  'file upload': () => const AuroraFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: _none,
    onRemoved: _any,
  ),
  'rating': () => const AuroraRating(value: 3, onChanged: _any),
  'range slider': () => const AuroraRangeSlider(
    values: RawRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: _any,
  ),
  'calendar': () => AuroraCalendar(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: _any,
  ),
  'range calendar': () => AuroraCalendar.range(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedRange: AuroraDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: _any,
  ),
  'date picker': () => AuroraDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date range picker': () => AuroraDateRangePicker(
    labelText: 'Leave',
    value: AuroraDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date field': () =>
      const AuroraDateField(labelText: 'Born', value: null, onChanged: _any),
  'typed day': () => AuroraDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: _any,
  ),
  'time field': () => const AuroraTimeField(
    labelText: 'Starts at',
    value: AuroraTimeOfDay(hour: 9, minute: 15),
    onChanged: _any,
  ),
  'ruler': () => const AuroraRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: _any,
  ),
  'dial': () => const AuroraDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: _any,
  ),
  'wheels': () => AuroraWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      AuroraWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      AuroraWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: _any,
  ),
  'colour picker': () => const AuroraColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: _any,
  ),
};

/// What stands under a field, read with it.
const _help = {
  'password field': ['At least twelve letters.'],
  'one-time code': ['It is too old.'],
};

/// What opens, by its name.
final Map<String, void Function(BuildContext context)> _opened = {
  'dialog': (context) => showAuroraDialog<void>(
    context: context,
    builder: (context) => const AuroraDialog(
      title: Text('Rename'),
      content: AuroraTextField(labelText: 'Name'),
      actions: [
        AuroraButton.text(onPressed: _none, child: Text('Cancel')),
        AuroraButton.primary(onPressed: _none, child: Text('Save')),
      ],
    ),
  ),
  'bottom sheet': (context) => showAuroraBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [AuroraButton.primary(onPressed: _none, child: Text('Add'))],
    builder: (context) => const AuroraTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showAuroraSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    actions: const [
      AuroraButton.primary(onPressed: _none, child: Text('Apply')),
    ],
    builder: (context) => const AuroraTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showAuroraCommandPalette(
    context,
    commands: const [
      AuroraCommand(label: 'New task', group: 'Tasks', onPressed: _none),
      AuroraCommand(label: 'Go to reports', group: 'Places', onPressed: _none),
      AuroraCommand(label: 'Go to settings', group: 'Places', onPressed: _none),
    ],
  ),
  'action sheet': (context) => showAuroraActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      AuroraSheetAction('Open', onPressed: _none),
      AuroraSheetAction('Delete', onPressed: _none, isDestructiveAction: true),
    ],
  ),
};

const _windows = [
  (Size(320, 568), 260.0),
  (Size(402, 874), 336.0),
  (Size(568, 320), 200.0),
];

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Size window = const Size(360, 800),
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.dark,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AuroraApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

Widget _page(Widget child) => SingleChildScrollView(
  padding: const EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [child],
  ),
);

void main() {
  setUpAll(auroraLoadFonts);
  setUp(() async {
    await TestWidgetsFlutterBinding.instance.runAsync(AuroraProgram.load);
  });

  for (final MapEntry(key: name, value: build) in _parts.entries) {
    testWidgets(
      'the $name fits',
      (tester) async {
        for (final (width, scale, direction) in const [
          (1000.0, 1.0, TextDirection.ltr),
          (320.0, 1.0, TextDirection.rtl),
          (320.0, 2.0, TextDirection.ltr),
          (402.0, 1.5, TextDirection.rtl),
        ]) {
          await _show(
            tester,
            _page(build()),
            window: Size(width, 900),
            scale: scale,
            direction: direction,
            brightness: scale == 1 ? Brightness.light : Brightness.dark,
          );
          final label = '$name, $width wide, text $scale, ${direction.name}';
          expect(tester.takeException(), isNull, reason: label);
          for (final check in [
            DesignOverflowCheck(label: label),
            DesignWordBreakCheck(label: label),
            DesignTapTargetCheck(label: label),
            DesignControlNodesCheck(label: label),
            DesignCheckableCheck(label: label),
            DesignTextFieldNameCheck(label: label),
            DesignFieldSemanticsCheck(label: label),
            if (_help[name] case final words?)
              DesignFieldWordsCheck(label: label, words: words),
            DesignCursorCheck(label: label),
          ]) {
            expect(await tester.runDesignCheck(check), hasNoDesignProblems);
          }
        }
        await tester.pumpWidget(const SizedBox());
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }

  for (final MapEntry(key: name, value: open) in _opened.entries) {
    testWidgets('the $name stands whole on small windows', (tester) async {
      for (final (window, keyboard) in _windows) {
        for (final scale in const [1.0, 1.5, 2.0]) {
          late BuildContext page;
          await _show(
            tester,
            Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
            window: window,
            scale: scale,
          );
          open(page);
          await tester.pumpAndSettle();
          final label = '$name on $window, text $scale';
          expect(tester.takeException(), isNull, reason: label);
          for (final check in [
            DesignOverlayCheck(label: label),
            DesignOverflowCheck(label: label),
            DesignWordBreakCheck(label: label),
            if (name != 'action sheet')
              DesignKeyboardCheck(label: label, height: keyboard),
          ]) {
            expect(await tester.runDesignCheck(check), hasNoDesignProblems);
          }
          if (name == 'side sheet') {
            expect(
              tester.getSize(find.byType(AuroraSideSheet)).width,
              lessThanOrEqualTo(window.width - 56),
              reason: label,
            );
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (name, field) in [
    ('a day', _parts['date picker']!),
    ('a span of days', _parts['date range picker']!),
    (
      'a day and a time',
      () => AuroraDateTimePicker(
        labelText: 'Meeting',
        value: DateTime(2026, 6, 18, 14, 30),
        firstDate: _first,
        lastDate: _last,
        onChanged: _any,
      ),
    ),
    ('a day that is typed', _parts['typed day']!),
  ]) {
    testWidgets('the calendar for $name opens whole on small windows', (
      tester,
    ) async {
      for (final (window, _) in _windows) {
        for (final scale in const [1.0, 2.0]) {
          await _show(tester, _page(field()), window: window, scale: scale);
          await tester.tap(find.byType(AuroraIcon).first);
          await tester.pumpAndSettle();
          final label = '$name on $window, text $scale';
          expect(find.text('18'), findsWidgets, reason: label);
          expect(tester.takeException(), isNull, reason: label);
          for (final check in [
            DesignOverlayCheck(label: label),
            DesignOverflowCheck(label: label),
          ]) {
            expect(await tester.runDesignCheck(check), hasNoDesignProblems);
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the wheels of a time open whole on small windows', (
    tester,
  ) async {
    for (final (window, _) in _windows) {
      for (final scale in const [1.0, 2.0]) {
        AuroraTimeOfDay? taken;
        await _show(
          tester,
          _page(
            AuroraTimeField(
              labelText: 'Starts at',
              value: const AuroraTimeOfDay(hour: 9, minute: 15),
              onChanged: (next) => taken = next,
            ),
          ),
          window: window,
          scale: scale,
        );
        await tester.tap(find.byType(AuroraIcon));
        await tester.pumpAndSettle();
        final label = 'wheels on $window, text $scale';
        final sheet = window.width < window.height;
        expect(
          find.byType(AuroraSheet),
          sheet ? findsOneWidget : findsNothing,
          reason: label,
        );
        expect(tester.takeException(), isNull, reason: label);
        for (final check in [
          DesignOverlayCheck(label: label),
          DesignOverflowCheck(label: label),
          DesignWordBreakCheck(label: label),
        ]) {
          expect(await tester.runDesignCheck(check), hasNoDesignProblems);
        }
        await tester.drag(find.text('PM').last, const Offset(0, -70));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('OK'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(
          taken,
          const AuroraTimeOfDay(hour: 21, minute: 15),
          reason: label,
        );
        expect(find.text('OK'), findsNothing, reason: label);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('numbers are in the reader\'s digits', (tester) async {
    await tester.pumpWidget(
      AuroraApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AuroraStepProgress(steps: ['A', 'B', 'C'], current: 0),
              const AuroraPagination(page: 0, count: 5, onChanged: _any),
              AuroraAvatarGroup(
                max: 1,
                children: [
                  for (final who in ['A', 'B', 'C'])
                    AuroraAvatar(initials: who),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('٣'), findsNWidgets(2));
    expect(find.text('+٢'), findsOneWidget);
    expect(find.text('3'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a sheet over a phone\'s bar keeps clear of it and of the sides',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        AuroraApp(
          home: Builder(
            builder: (context) => AuroraScaffold(
              destinations: _places,
              selectedIndex: 0,
              onDestinationSelected: _any,
              body: Center(
                child: AuroraButton(
                  onPressed: () => showAuroraBottomSheet<void>(
                    context: context,
                    title: const Text('Filters'),
                    builder: (_) => const Text('Done tasks'),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.text('Today'));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final sheet = tester.getRect(
        find
            .descendant(
              of: find.byType(AuroraSheet),
              matching: find.byType(AuroraSurface),
            )
            .first,
      );
      expect(sheet.left, 14);
      expect(sheet.right, 402 - 14);
      expect(sheet.bottom, lessThan(bar.top));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('the names under a bar\'s icons are one size at text $scale', (
      tester,
    ) async {
      const names = ['Hoy', 'Tareas', 'Proyectos', 'Horas', 'Ajustes'];
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        AuroraApp(
          home: AuroraScaffold(
            destinations: [
              for (final name in names)
                AuroraDestination(
                  icon: const AuroraIcon(AuroraIcons.home),
                  label: name,
                ),
            ],
            selectedIndex: 0,
            onDestinationSelected: _any,
            body: const SizedBox(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tall = [
        for (final name in names) tester.getRect(find.text(name)).height,
      ];
      expect(tall.toSet(), hasLength(1), reason: '$tall');
      // As large as the longest has room for.
      final longest = tester.getRect(find.text('Proyectos'));
      if (scale == 2) expect(longest.width, greaterThan(60));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the field of an open command list stays where it opened', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AuroraApp(
        home: Builder(
          builder: (context) => Center(
            child: AuroraButton(
              onPressed: () => showAuroraCommandPalette(
                context,
                commands: [
                  for (final name in ['Today', 'Tasks', 'Projects', 'Time'])
                    AuroraCommand(label: name, onPressed: _none),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final field = find.byType(EditableText);
    final at = tester.getTopLeft(field);
    for (final typed in ['pro', 'none of them', '']) {
      await tester.enterText(field, typed);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(field), at, reason: 'typed "$typed"');
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('segments keep their names on one line where there is room', (
    tester,
  ) async {
    await tester.pumpWidget(
      AuroraApp(
        home: Center(
          child: SizedBox(
            width: 380,
            child: AuroraSegmentedButton<int>(
              expanded: true,
              segments: const [
                AuroraSegment(value: 0, label: 'Follow system'),
                AuroraSegment(value: 1, label: '100%'),
                AuroraSegment(value: 2, label: '150%'),
                AuroraSegment(value: 3, label: '200%'),
              ],
              value: 1,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    // An equal share would break the long one in two.
    final one = tester.getSize(find.text('100%'));
    final long = tester.getSize(find.text('Follow system'));
    expect(long.width + 32, greaterThan(380 / 4));
    expect(long.height, one.height);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
