// Every part at the widths, text sizes and directions an app meets, read by the
// checks of ui_core_test, and every part that opens on small windows.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/parts/calendar.dart' show HyperMonths;
import 'package:hyper_design_ui/src/parts/chooser.dart' show HyperChooser;
import 'package:hyper_design_ui/src/parts/popover.dart' show HyperFloating;
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

void _any(Object? value) {}

/// What stands under a field, read with it.
const _help = {
  'password field': ['At least twelve letters.'],
  'one-time code': ['It is too old.'],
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
    HyperApp(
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
  // Some parts never stand still.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The parts of a date and a time stand as close as in a written one, each as wide
/// as its figures. A press beside them goes to the first.
const _dated = {'date field', 'typed day', 'time field'};

Widget _page(Widget child) => SingleChildScrollView(
  padding: const EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [child],
  ),
);

void main() {
  for (final MapEntry(key: name, value: build) in everyPart.entries) {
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
            DesignTapTargetCheck(
              label: label,
              floor: _dated.contains(name)
                  ? Size(
                      16,
                      debugDefaultTargetPlatformOverride == TargetPlatform.iOS
                          ? 44
                          : 24,
                    )
                  : null,
            ),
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

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name is drawn whole, its words in their middle', (
      tester,
    ) async {
      const faces = {HyperSurface};
      for (final (scale, direction) in const [
        (1.0, TextDirection.ltr),
        (1.5, TextDirection.rtl),
      ]) {
        await _show(
          tester,
          _page(build()),
          window: const Size(402, 900),
          scale: scale,
          direction: direction,
        );
        final label = '$name, text $scale, ${direction.name}';
        for (final check in [
          // A ruler's numbers stand under its marks.
          if (name != 'ruler') DesignLabelCheck(label: label, faces: faces),
          DesignFaceInsetCheck(label: label, faces: faces),
          DesignClipCheck(label: label, faces: faces),
          DesignShadowClipCheck(label: label),
          DesignBlurCheck(label: label, mostOnWeb: 0),
          DesignTooltipNodeCheck(label: label),
          if (const {
            'slider',
            'range slider',
            'reorderable list',
            'split view',
          }.contains(name))
            DesignDragCursorCheck(label: label),
        ]) {
          expect(await tester.runDesignCheck(check), hasNoDesignProblems);
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: name, value: open) in everyOpened.entries) {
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
              tester.getSize(find.byType(HyperSideSheet)).width,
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
    ('a day', everyPart['date picker']!),
    ('a span of days', everyPart['date range picker']!),
    (
      'a day and a time',
      () => HyperDateTimePicker(
        labelText: 'Meeting',
        value: DateTime(2026, 6, 18, 14, 30),
        firstDate: DateTime(2020),
        lastDate: DateTime(2032),
        onChanged: _any,
      ),
    ),
    ('a day that is typed', everyPart['typed day']!),
  ]) {
    testWidgets('the calendar for $name opens whole on small windows', (
      tester,
    ) async {
      for (final (window, _) in _windows) {
        for (final scale in const [1.0, 2.0]) {
          await _show(tester, _page(field()), window: window, scale: scale);
          await tester.tap(find.byType(HyperIcon).first);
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

  for (final (name, field) in [
    ('a day', everyPart['date picker']!),
    ('a span of days', everyPart['date range picker']!),
    ('a day that is typed', everyPart['typed day']!),
  ]) {
    testWidgets(
      'under its field in a narrow window the calendar for $name is as wide',
      (tester) async {
        for (final (width, spreads) in [
          (360.0, true),
          (402.0, true),
          (1000.0, false),
        ]) {
          for (final direction in TextDirection.values) {
            await _show(
              tester,
              _page(field()),
              window: Size(width, 900),
              direction: direction,
            );
            await tester.tap(find.byType(HyperIcon).first);
            await tester.pumpAndSettle();
            final on = tester.getRect(find.byType(HyperChooser));
            final piece = tester.getRect(find.byType(HyperFloating));
            final label = '$width $direction: $on $piece';
            if (spreads) {
              expect(piece.left, closeTo(on.left, 0.5), reason: label);
              expect(piece.right, closeTo(on.right, 0.5), reason: label);
              // The days go to both its sides.
              final days = tester.getRect(find.byType(HyperMonths));
              expect(days.width, closeTo(piece.width - 28, 0.5), reason: label);
            } else {
              expect(piece.width, lessThan(on.width), reason: label);
            }
            await tester.pumpWidget(const SizedBox());
          }
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets('the wheels of a time open whole on small windows', (
    tester,
  ) async {
    for (final (window, _) in _windows) {
      for (final scale in const [1.0, 2.0]) {
        HyperTimeOfDay? taken;
        await _show(
          tester,
          _page(
            HyperTimeField(
              labelText: 'Starts at',
              value: const HyperTimeOfDay(hour: 9, minute: 15),
              onChanged: (next) => taken = next,
            ),
          ),
          window: window,
          scale: scale,
        );
        await tester.tap(find.byType(HyperIcon));
        await tester.pumpAndSettle();
        final label = 'wheels on $window, text $scale';
        final sheet = window.width < window.height;
        expect(
          find.byType(HyperSheet),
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
        await tester.ensureVisible(find.text('AM').last);
        await tester.pumpAndSettle();
        await tester.drag(find.text('AM').last, const Offset(0, -70));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('OK'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(
          taken,
          const HyperTimeOfDay(hour: 21, minute: 15),
          reason: label,
        );
        expect(find.text('OK'), findsNothing, reason: label);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('numbers are in the reader\'s digits', (tester) async {
    await tester.pumpWidget(
      HyperApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HyperStepProgress(steps: ['A', 'B', 'C'], currentStep: 0),
              const HyperPagination(page: 0, pageCount: 5, onChanged: _any),
              HyperAvatarGroup(
                max: 1,
                children: [
                  for (final who in ['A', 'B', 'C']) HyperAvatar(initials: who),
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

  testWidgets('a sheet covers a phone\'s bar, from side to side', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HyperApp(
        home: Builder(
          builder: (context) => HyperScaffold(
            destinations: const [
              HyperDestination(
                icon: HyperIcon(HyperIcons.home),
                label: 'Today',
              ),
              HyperDestination(
                icon: HyperIcon(HyperIcons.checklist),
                label: 'Tasks',
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: _any,
            body: Center(
              child: HyperButton(
                onPressed: () => showHyperBottomSheet<void>(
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
            of: find.byType(HyperSheet),
            matching: find.byType(HyperSurface),
          )
          .first,
    );
    expect(sheet.left, 0);
    expect(sheet.right, 402);
    expect(sheet.bottom, greaterThanOrEqualTo(874));
    expect(sheet.top, lessThan(bar.top));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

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
        HyperApp(
          home: HyperScaffold(
            destinations: [
              for (final name in names)
                HyperDestination(
                  icon: const HyperIcon(HyperIcons.home),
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

  testWidgets('the names in a bar are whole beside a button, in large text', (
    tester,
  ) async {
    // Its own letters: what fits depends on them.
    await tester.runAsync(hyperLoadFonts);
    const names = ['Hoy', 'Tareas', 'Proyectos', 'Horas', 'Asistente'];
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final tall = <double>[];
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpWidget(
        HyperApp(
          home: HyperScaffold(
            destinations: [
              for (final name in names)
                HyperDestination(
                  icon: const HyperIcon(HyperIcons.home),
                  label: name,
                ),
            ],
            selectedIndex: 0,
            onDestinationSelected: _any,
            floatingAction: HyperFloatingActionButton(
              icon: const HyperIcon(HyperIcons.add),
              semanticLabel: 'Nueva tarea',
              onPressed: () {},
            ),
            body: const SizedBox(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final name in names) {
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(name), matching: find.byType(RichText)),
        );
        expect(words.didExceedMaxLines, isFalse, reason: '$name at $scale');
        expect(
          words.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(words.size.width + 0.1),
          reason: '$name at $scale',
        );
      }
      tall.add(tester.getSize(find.text('Hoy')).height);
    }
    // Larger all the same.
    expect(tall.last, greaterThan(tall.first));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the field of an open command list stays where it opened', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HyperApp(
        home: Builder(
          builder: (context) => Center(
            child: HyperButton(
              onPressed: () => showHyperCommandPalette(
                context,
                commands: [
                  for (final name in ['Today', 'Tasks', 'Projects', 'Time'])
                    HyperCommand(label: name, onPressed: () {}),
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
      HyperApp(
        home: Center(
          child: SizedBox(
            width: 380,
            child: HyperSegmentedButton<int>(
              expand: true,
              segments: const [
                HyperSegment(value: 0, label: 'Follow system'),
                HyperSegment(value: 1, label: '100%'),
                HyperSegment(value: 2, label: '150%'),
                HyperSegment(value: 3, label: '200%'),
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
