// The large parts: what every design system's must do, and what is the glass look's own.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/large_parts.dart';

import 'roboto.dart';
import 'scene.dart';

void main() {
  SceneBinding.instance;

  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => GlassApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: roboto),
          child: child,
        ),
      ),
      slideToConfirm: (label, onConfirm) =>
          GlassSlideToConfirm(label: label, onConfirm: onConfirm),
      // Behind the glass of the knob nothing fills.
      slideFillInset: null,
      holdToConfirm: (label, onConfirm) =>
          GlassHoldToConfirm(label: label, onConfirm: onConfirm),
      thumbnail: (images, index) =>
          GlassThumbnail(images: images, index: index),
      mentions: (triggers, child) =>
          GlassMentions(triggers: triggers, child: child),
      board: (columns, onMove, canMove, itemBuilder) => GlassBoard<String>(
        columns: columns,
        onMove: onMove,
        canMove: canMove,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
      ),
      textField: (label, controller, suggestion) => GlassTextField(
        controller: controller,
        semanticLabel: label,
        hintText: label,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => GlassTextField(
        controller: controller,
        semanticLabel: label,
        hintText: label,
        maxLines: null,
        suggestion: suggestion,
      ),
      composer: (controller, suggestion) => GlassComposer(
        controller: controller,
        onSend: (_) {},
        suggestion: suggestion,
      ),
      // GlassTable keeps no RawDataTableController; its rows that open are tested below.
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          GlassMeter.parts(
            semanticLabel: 'Storage',
            parts: parts,
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            legend: GlassMeterLegend.namesAndValues,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: loadRoboto,
  );

  group('a table whose rows open', () {
    const inside = 'Paper, ink and a day of work';

    Future<List<bool>> show(
      WidgetTester tester, {
      required double wide,
      bool mac = false,
      bool still = false,
      TextDirection way = TextDirection.ltr,
      ValueChanged<bool>? onChoose,
      double scale = 1,
    }) async {
      tester.view
        ..physicalSize = Size(wide, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final open = [false, false];
      final table = StatefulBuilder(
        builder: (context, setState) => GlassTable(
          columns: const [
            GlassTableColumn(label: Text('Name')),
            GlassTableColumn(label: Text('Cost')),
          ],
          rows: [
            GlassTableRow(
              cells: const [Text('Front window'), Text('48')],
              onSelectChanged: onChoose,
              detail: const Text(inside),
              expanded: open[0],
              onExpansionChanged: (now) => setState(() => open[0] = now),
            ),
            const GlassTableRow(cells: [Text('Cover'), Text('12')]),
          ],
        ),
      );
      await tester.pumpWidget(
        GlassApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: still,
                textScaler: TextScaler.linear(scale),
              ),
              child: Directionality(
                textDirection: way,
                child: mac ? GlassSizes.desktop(child: table) : table,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return open;
    }

    for (final way in TextDirection.values) {
      for (final mac in [false, true]) {
        testWidgets(
          'the arrow before the words opens it, ${mac ? 'a Mac' : 'an iPad'}, ${way.name}',
          (tester) async {
            final semantics = tester.ensureSemantics();
            await show(
              tester,
              wide: 1000,
              mac: mac,
              way: way,
              onChoose: (_) {},
            );
            final rtl = way == TextDirection.rtl,
                name = tester.getRect(find.text('Front window')),
                gap = rtl ? 1000 - name.right : name.left;
            expect(gap, greaterThanOrEqualTo(24));
            await tester.tapAt(
              Offset(rtl ? 1000 - gap * .75 : gap * .75, name.center.dy),
            );
            await tester.pumpAndSettle();
            final words = tester.getRect(find.text(inside));
            expect(words.top, greaterThan(name.bottom));
            expect(
              rtl ? name.right - words.right : words.left - name.left,
              inInclusiveRange(10, 24),
              reason: 'a level further in than the words of the row',
            );
            expect(
              tester.getTopLeft(find.text('Cover')).dy,
              greaterThanOrEqualTo(words.bottom),
            );
            expect(find.bySemanticsLabel('Collapse'), findsOneWidget);
            semantics.dispose();
          },
        );
      }
    }

    testWidgets('on a phone the arrow stands at the end', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, wide: 402, onChoose: (_) {});
      final arrow = tester.getRect(find.bySemanticsLabel('Expand'));
      expect(arrow.right, 402);
      // The row's own button ends where the arrow's begins.
      final row = tester.getSemantics(find.bySemanticsLabel('Front window'));
      expect(row.rect.width, moreOrLessEquals(arrow.left));
      await tester.tapAt(
        Offset(402 - 22, tester.getCenter(find.text('Front window')).dy),
      );
      await tester.pumpAndSettle();
      expect(find.text(inside), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('on a phone the arrow grows with the words, clear of them', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, wide: 402, onChoose: (_) {});
      final small = tester.getRect(find.bySemanticsLabel('Expand'));
      await tester.pumpWidget(const SizedBox());
      await show(tester, wide: 402, scale: 3, onChoose: (_) {});
      final large = tester.getRect(find.bySemanticsLabel('Expand'));
      expect(large.width, greaterThan(small.width + 15));
      expect(
        tester.getRect(find.text('Front window')).right,
        lessThanOrEqualTo(large.left + 8),
      );
      semantics.dispose();
    });

    testWidgets('the arrow keys open and close it, and a press chooses it', (
      tester,
    ) async {
      var chosen = 0;
      final open = await show(tester, wide: 1000, onChoose: (_) => chosen++);
      await tester.tap(find.text('Front window'));
      await tester.pumpAndSettle();
      expect(chosen, 1);
      expect(open.first, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(open.first, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(open.first, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(open.first, isFalse);
      expect(find.text(inside), findsNothing);
      expect(chosen, 1);
    });

    testWidgets('a row that can only open does so at a press anywhere, and is '
        'one button that says so', (tester) async {
      final semantics = tester.ensureSemantics();
      final open = await show(tester, wide: 1000);
      final row = find.bySemanticsLabel(RegExp('Front window'));
      expect(
        tester.getSemantics(row),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(find.text('48'));
      await tester.pumpAndSettle();
      expect(open.first, isTrue);
      expect(tester.getSemantics(row), isSemantics(isExpanded: true));
      expect(find.bySemanticsLabel('Collapse'), findsNothing);
      semantics.dispose();
    });

    testWidgets('it comes out in between, and at once where nothing moves', (
      tester,
    ) async {
      final top = find.text('Cover');
      await show(tester, wide: 1000);
      final shut = tester.getTopLeft(top).dy;
      await tester.tap(find.text('48'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final between = tester.getTopLeft(top).dy;
      await tester.pumpAndSettle();
      final out = tester.getTopLeft(top).dy;
      expect(between, inExclusiveRange(shut + 1, out - 1));
      await show(tester, wide: 1000, still: true);
      await tester.tap(find.text('48'));
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(top).dy, out);
    });

    testWidgets('in text twice as large nothing is cut', (tester) async {
      await show(tester, wide: 320, scale: 2);
      await tester.tap(find.text('Front window'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final words = tester.getRect(find.text(inside));
      expect(words.left, greaterThanOrEqualTo(0));
      expect(words.right, lessThanOrEqualTo(320));
    });
  });

  group('the meter with several parts', () {
    Widget meter({GlassMeterLegend legend = GlassMeterLegend.names}) =>
        GlassApp(
          home: Center(
            child: SizedBox(
              width: 340,
              child: GlassMeter.parts(
                semanticLabel: 'Storage',
                parts: const [
                  RawMeterPart('Apps', 62),
                  RawMeterPart('Photos', 61, color: Color(0xFF123456)),
                ],
                total: 256,
                freeLabel: 'Free',
                formatValue: (value) => '${value.round()} GB',
                legend: legend,
              ),
            ),
          ),
        );

    testWidgets(
      'says how much is free, and how much a part takes once picked',
      (tester) async {
        await tester.pumpWidget(meter());
        await tester.pumpAndSettle();
        expect(find.text('133 GB'), findsOneWidget);
        expect(find.text('62 GB'), findsNothing);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Apps')));
        await tester.pumpAndSettle();
        expect(find.text('62 GB'), findsOneWidget);
        expect(find.text('Apps'), findsNWidgets(2), reason: 'the callout too');
        final callout = tester.getRect(find.byType(Glass));
        expect(callout.left, greaterThanOrEqualTo(400 - 170));
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(find.byType(Glass), findsNothing);
      },
    );

    testWidgets('without its names it is the bar alone', (tester) async {
      await tester.pumpWidget(meter(legend: GlassMeterLegend.none));
      await tester.pumpAndSettle();
      expect(find.text('Apps'), findsNothing);
    });
  });

  testWidgets('suggested words have a key for a finger, none for a Mac\'s', (
    tester,
  ) async {
    Widget at({required bool mac}) {
      const field = Center(child: GlassTextField(suggestion: 'See you'));
      return GlassApp(
        home: mac ? const GlassSizes.desktop(child: field) : field,
      );
    }

    final keys = find.descendant(
      of: find.byType(GlassTextField),
      matching: find.byType(MouseRegion),
    );
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    Future<int> count({required bool mac}) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(at(mac: mac));
      await tester.showKeyboard(find.byType(GlassTextField));
      await tester.pumpAndSettle();
      return keys.evaluate().length;
    }

    expect(await count(mac: false), await count(mac: true) + 1);
  });
}
