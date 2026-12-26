// Every part at the widths, text sizes and directions an app meets, read by the
// checks of ui_core_test, and every part that opens on small windows.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:backlit_ui/src/parts/select.dart' show BacklitMenuRow;
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

void _none() {}
void _any(Object? value) {}

const _places = [
  BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Today'),
  BacklitDestination(
    icon: BacklitIcon(BacklitIcons.folder),
    label: 'Projects',
    badge: '3',
  ),
  BacklitDestination(icon: BacklitIcon(BacklitIcons.chart), label: 'Reports'),
];
const _view = [
  BacklitSegment(value: 1, label: 'List'),
  BacklitSegment(value: 2, label: 'Board'),
];
final _first = DateTime(2020), _last = DateTime(2032);
final _today = DateTime(2026, 6, 16);

/// Each part by its name, as an app writes it.
final Map<String, Widget Function()> _parts = {
  'buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      BacklitButton.primary(onPressed: _none, child: Text('Save')),
      BacklitButton(onPressed: _none, child: Text('Add to today')),
      BacklitButton.text(onPressed: _none, child: Text('Later')),
      BacklitButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'button group': () => const BacklitButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      BacklitButtonGroupItem(label: 'Smaller', onPressed: _none),
      BacklitButtonGroupItem(label: 'Larger', onPressed: _none),
    ],
  ),
  'toggle group': () => const BacklitToggleGroup<int>(
    semanticLabel: 'View',
    options: _view,
    selected: {1},
    onSelectionChanged: _any,
  ),
  'split button': () => const BacklitSplitButton.primary(
    label: 'Send',
    onPressed: _none,
    actions: [BacklitSplitAction(label: 'Send later', onPressed: _none)],
  ),
  'toolbar': () => const BacklitToolbar(
    semanticLabel: 'Text',
    children: [
      BacklitIconButton.plain(
        icon: BacklitIcon(BacklitIcons.edit),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
      BacklitToolbarDivider(),
      BacklitIconButton.plain(
        icon: BacklitIcon(BacklitIcons.trash),
        semanticLabel: 'Delete',
        onPressed: _none,
      ),
    ],
  ),
  'floating button': () => const BacklitFloatingActionButton(
    icon: BacklitIcon(BacklitIcons.add),
    label: Text('Write'),
    onPressed: _none,
  ),
  'link': () =>
      const BacklitLink(onPressed: _none, child: Text('How hours are counted')),
  'banner': () => const BacklitBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [BacklitButton(onPressed: _none, child: Text('Choose a plan'))],
    onDismiss: _none,
  ),
  'app bar': () => const BacklitAppBar(
    title: Text('Studio map'),
    actions: [
      BacklitIconButton.plain(
        icon: BacklitIcon(BacklitIcons.more),
        semanticLabel: 'More',
        onPressed: _none,
      ),
    ],
  ),
  'breadcrumb': () => const BacklitBreadcrumb(
    crumbs: [
      BacklitCrumb(label: 'Projects', onPressed: _none),
      BacklitCrumb(label: 'Old town walk', onPressed: _none),
      BacklitCrumb(label: 'Studio map'),
    ],
  ),
  'menu bar': () => const BacklitMenuBar(
    semanticLabel: 'Menus',
    menus: [
      BacklitMenuEntry(
        label: 'File',
        children: [BacklitMenuEntry(label: 'New', onPressed: _none)],
      ),
      BacklitMenuEntry(
        label: 'Edit',
        children: [BacklitMenuEntry(label: 'Undo', onPressed: _none)],
      ),
    ],
  ),
  'pagination': () =>
      const BacklitPagination(page: 4, count: 24, onChanged: _any),
  'page dots': () =>
      const BacklitPageDots(pageCount: 5, page: 1, onPageChanged: _any),
  'steps': () => const BacklitStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    current: 1,
  ),
  'navigation bar': () => const BacklitNavigationBar(
    destinations: _places,
    selectedIndex: 0,
    onDestinationSelected: _any,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: BacklitNavigationRail(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'sidebar': () => const SizedBox(
    height: 400,
    child: BacklitNavigationRail(
      extended: true,
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'checkbox group': () => BacklitCheckboxGroup<int>(
    legendText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: _any,
  ),
  'search field': () => const BacklitSearchField(hintText: 'Search tasks'),
  'password field': () => const BacklitPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const BacklitNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: _any,
  ),
  'one-time code': () =>
      const BacklitOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => BacklitCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: _any,
  ),
  'tag input': () => const BacklitTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: _any,
  ),
  'file upload': () => const BacklitFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: _none,
    onRemoved: _any,
  ),
  'rating': () => const BacklitRating(value: 3, onChanged: _any),
  'range slider': () => const BacklitRangeSlider(
    values: RawRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: _any,
  ),
  'calendar': () => BacklitCalendar(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: _any,
  ),
  'range calendar': () => BacklitCalendar.range(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedRange: BacklitDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: _any,
  ),
  'date picker': () => BacklitDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date range picker': () => BacklitDateRangePicker(
    labelText: 'Leave',
    value: BacklitDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date field': () =>
      const BacklitDateField(labelText: 'Born', value: null, onChanged: _any),
  'typed day': () => BacklitDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: _any,
  ),
  'time field': () => const BacklitTimeField(
    labelText: 'Starts at',
    value: BacklitTimeOfDay(hour: 9, minute: 15),
    onChanged: _any,
  ),
  'ruler': () => const BacklitRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: _any,
  ),
  'dial': () => const BacklitDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: _any,
  ),
  'wheels': () => BacklitWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      BacklitWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      BacklitWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: _any,
  ),
  'colour picker': () => const BacklitColorPicker(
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
  'dialog': (context) => showBacklitDialog<void>(
    context: context,
    builder: (context) => const BacklitDialog(
      title: Text('Rename'),
      content: BacklitTextField(labelText: 'Name'),
      actions: [
        BacklitButton.text(onPressed: _none, child: Text('Cancel')),
        BacklitButton.primary(onPressed: _none, child: Text('Save')),
      ],
    ),
  ),
  'bottom sheet': (context) => showBacklitBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [
      BacklitButton.primary(onPressed: _none, child: Text('Add')),
    ],
    builder: (context) => const BacklitTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showBacklitSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    actions: const [
      BacklitButton.primary(onPressed: _none, child: Text('Apply')),
    ],
    builder: (context) => const BacklitTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showBacklitCommandPalette(
    context,
    commands: const [
      BacklitCommand(label: 'New task', group: 'Tasks', onPressed: _none),
      BacklitCommand(label: 'Go to reports', group: 'Places', onPressed: _none),
      BacklitCommand(
        label: 'Go to settings',
        group: 'Places',
        onPressed: _none,
      ),
    ],
  ),
  'action sheet': (context) => showBacklitActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      BacklitSheetAction('Open', onPressed: _none),
      BacklitSheetAction('Delete', onPressed: _none, isDestructiveAction: true),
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
    BacklitApp(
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
  setUpAll(backlitLoadFonts);
  setUp(() async {
    await TestWidgetsFlutterBinding.instance.runAsync(BacklitProgram.load);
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
              tester.getSize(find.byType(BacklitSideSheet)).width,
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
      () => BacklitDateTimePicker(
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
          await tester.tap(find.byType(BacklitIcon).first);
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
        BacklitTimeOfDay? taken;
        await _show(
          tester,
          _page(
            BacklitTimeField(
              labelText: 'Starts at',
              value: const BacklitTimeOfDay(hour: 9, minute: 15),
              onChanged: (next) => taken = next,
            ),
          ),
          window: window,
          scale: scale,
        );
        await tester.tap(find.byType(BacklitIcon));
        await tester.pumpAndSettle();
        final label = 'wheels on $window, text $scale';
        final sheet = window.width < window.height;
        expect(
          find.byType(BacklitSheet),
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
          const BacklitTimeOfDay(hour: 21, minute: 15),
          reason: label,
        );
        expect(find.text('OK'), findsNothing, reason: label);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('numbers are in the reader\'s digits', (tester) async {
    await tester.pumpWidget(
      BacklitApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BacklitStepProgress(steps: ['A', 'B', 'C'], current: 0),
              const BacklitPagination(page: 0, count: 5, onChanged: _any),
              BacklitAvatarGroup(
                max: 1,
                children: [
                  for (final who in ['A', 'B', 'C'])
                    BacklitAvatar(initials: who),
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
        BacklitApp(
          home: Builder(
            builder: (context) => BacklitScaffold(
              destinations: _places,
              selectedIndex: 0,
              onDestinationSelected: _any,
              body: Center(
                child: BacklitButton(
                  onPressed: () => showBacklitBottomSheet<void>(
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
              of: find.byType(BacklitSheet),
              matching: find.byType(BacklitSurface),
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
        BacklitApp(
          home: BacklitScaffold(
            destinations: [
              for (final name in names)
                BacklitDestination(
                  icon: const BacklitIcon(BacklitIcons.home),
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
      BacklitApp(
        home: Builder(
          builder: (context) => Center(
            child: BacklitButton(
              onPressed: () => showBacklitCommandPalette(
                context,
                commands: [
                  for (final name in ['Today', 'Tasks', 'Projects', 'Time'])
                    BacklitCommand(label: name, onPressed: _none),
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

  testWidgets('a round picture grows with the text, up to half again', (
    tester,
  ) async {
    Future<Size> at(double scale, Widget part) async {
      await tester.pumpWidget(
        BacklitApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Center(child: part),
            ),
          ),
        ),
      );
      return tester.getSize(find.byWidget(part));
    }

    const one = BacklitAvatar(initials: 'MR', size: 40);
    expect(await at(1, one), const Size(40, 40));
    expect(await at(1.25, one), const Size(50, 50));
    expect(await at(2, one), const Size(60, 60));
    const two = BacklitAvatarGroup(size: 40, overlap: 10, children: [one, one]);
    expect(await at(1, two), const Size(70, 40));
    expect(await at(2, two), const Size(105, 60));
    // In a narrow place it is smaller and still round.
    await at(2, const SizedBox(width: 30, child: one));
    expect(tester.getSize(find.byWidget(one)), const Size(30, 30));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'fields are as tall as each other at ${scale}x text',
      (tester) async {
        await tester.pumpWidget(
          BacklitApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const BacklitTextField(hintText: 'A name'),
                      BacklitTimeField(value: null, onChanged: (_) {}),
                      BacklitDateField(value: null, onChanged: (_) {}),
                      BacklitTagInput<String>(
                        hintText: 'Any of these four people',
                        values: const [],
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        final tall = tester.getSize(find.byType(BacklitTextField)).height;
        for (final other in [BacklitTimeField, BacklitDateField]) {
          expect(
            tester.getSize(find.byType(other)).height,
            closeTo(tall, 0.5),
            reason: '$other',
          );
        }
        // The hint has its whole line.
        expect(
          tester.getSize(find.byType(EditableText).last).width,
          greaterThan(600),
        );
        await tester.pumpWidget(const SizedBox());
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }

  testWidgets('in the command palette the field alone has the line of focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      BacklitApp(
        home: Center(
          child: BacklitCommandPalette(
            commands: [
              BacklitCommand(label: 'New task', onPressed: () {}),
              BacklitCommand(label: 'Search', onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rows = tester.widgetList<BacklitMenuRow>(find.byType(BacklitMenuRow));
    expect(rows.first.states, contains(WidgetState.hovered));
    for (final row in rows) {
      expect(row.states, isNot(contains(WidgetState.focused)));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a clock of 24 hours has its buttons side by side', (
    tester,
  ) async {
    await tester.pumpWidget(
      BacklitApp(
        home: Center(
          child: BacklitTimeField(
            value: const BacklitTimeOfDay(hour: 9, minute: 30),
            alwaysUse24HourFormat: true,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(BacklitIcon));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Cancel')).dy,
      tester.getCenter(find.text('OK')).dy,
    );
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('rows of large text stand further apart', (tester) async {
    Future<double> above(double scale) async {
      await tester.pumpWidget(
        BacklitApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: const Center(
                child: SizedBox(
                  width: 300,
                  child: BacklitListTile(
                    title: Text('A name that goes on over more than one line'),
                    subtitle: Text('And words under it that do the same too'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.textContaining('A name')).dy -
          tester.getTopLeft(find.byType(BacklitListTile)).dy;
    }

    expect(await above(1), 7);
    expect(await above(2), 14);
  });

  testWidgets('the icon of an empty frame stands in its middle, however small '
      'the frame', (tester) async {
    for (final frame in const [Size(48, 36), Size(200, 120)]) {
      await tester.pumpWidget(
        BacklitApp(
          home: Center(
            child: SizedBox.fromSize(
              size: frame,
              child: BacklitMedia(aspectRatio: frame.aspectRatio),
            ),
          ),
        ),
      );
      final icon = tester.getRect(find.byType(BacklitIcon));
      final all = tester.getRect(find.byType(BacklitMedia));
      expect(icon.center, offsetMoreOrLessEquals(all.center));
      expect(icon.width, closeTo(icon.height, 0.01));
      expect(all.deflate(4).contains(icon.topLeft), isTrue);
    }
  });

  testWidgets('the sidebar gives the longest name its line in large text', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BacklitApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: BacklitScaffold(
              destinations: const [
                BacklitDestination(
                  icon: BacklitIcon(BacklitIcons.home),
                  label: 'Hoy',
                ),
                BacklitDestination(
                  icon: BacklitIcon(BacklitIcons.folder),
                  label: 'Proyectos',
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.text('Proyectos')).height,
      tester.getSize(find.text('Hoy')).height,
    );
  });

  testWidgets('segments keep their names on one line where there is room', (
    tester,
  ) async {
    await tester.pumpWidget(
      BacklitApp(
        home: Center(
          child: SizedBox(
            width: 340,
            child: BacklitSegmentedButton<int>(
              expanded: true,
              segments: const [
                BacklitSegment(value: 0, label: 'Automatically'),
                BacklitSegment(value: 1, label: '100%'),
                BacklitSegment(value: 2, label: '150%'),
                BacklitSegment(value: 3, label: '200%'),
              ],
              value: 1,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final one = tester.getSize(find.text('100%'));
    final long = tester.getSize(find.text('Automatically'));
    expect(long.height, lessThan(one.height * 1.8));
    expect(long.width, greaterThan(340 / 4));
    expect(tester.takeException(), isNull);
  });
}
