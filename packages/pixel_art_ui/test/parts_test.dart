// What each M1 part does: presses, choices, keys, overlays, Reduce Motion,
// and the faults the study left (avatar initials).
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(Widget child, {double textScale = 1, bool reduce = false}) =>
    MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduce,
      ),
      child: PixelApp(home: Center(child: child)),
    );

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('a button presses; one turned off does not', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelButton.primary(
              onPressed: () => n++,
              child: const Text('Save'),
            ),
            const PixelButton(onPressed: null, child: Text('Off')),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Off'));
    expect(n, 1);
    expect(
      tester.getSemantics(find.text('Save')),
      matchesSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
        label: 'Save',
      ),
    );
  });

  testWidgets('a focused button shows its corner brackets, then rests', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(PixelButton(onPressed: () {}, child: const Text('Save'))),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final mark = tester.widget<PixelFocusMark>(find.byType(PixelFocusMark));
    expect(mark.shown, isTrue);
  });

  testWidgets('a check box cycles through mixed when tristate', (tester) async {
    bool? value = false;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) => PixelCheckbox(
            value: value,
            tristate: true,
            semanticLabel: 'Done',
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    final seen = <bool?>[];
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(PixelCheckbox));
      await tester.pump();
      seen.add(value);
    }
    expect(seen, [true, null, false]);
  });

  testWidgets('a radio chooses its value', (tester) async {
    int? group = 0;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final v in [0, 1, 2])
                PixelRadio<int>(
                  value: v,
                  groupValue: group,
                  semanticLabel: '$v',
                  onChanged: (x) => set(() => group = x),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PixelRadio<int>).at(2));
    await tester.pump();
    expect(group, 2);
  });

  testWidgets('a switch steps its thumb across in four frames', (tester) async {
    var on = false;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) => PixelSwitch(
            value: on,
            semanticLabel: 'Alerts',
            onChanged: (v) => set(() => on = v),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PixelSwitch));
    await tester.pump();
    expect(on, isTrue);
    final frames = <int>[];
    for (var i = 0; i < 6; i++) {
      frames.add(
        tester.widget<PixelSwitchFace>(find.byType(PixelSwitchFace)).frame,
      );
      await tester.pump(const Duration(milliseconds: 84));
    }
    expect(frames.first, lessThan(4));
    expect(frames.last, 4);
    // Every frame is a whole step; none repeats out of order.
    for (var i = 1; i < frames.length; i++) {
      expect(frames[i], greaterThanOrEqualTo(frames[i - 1]));
    }
  });

  testWidgets('a switch lands at once under Reduce Motion', (tester) async {
    var on = false;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) => PixelSwitch(
            value: on,
            semanticLabel: 'Alerts',
            onChanged: (v) => set(() => on = v),
          ),
        ),
        reduce: true,
      ),
    );
    await tester.tap(find.byType(PixelSwitch));
    await tester.pump();
    await tester.pump();
    expect(
      tester.widget<PixelSwitchFace>(find.byType(PixelSwitchFace)).frame,
      4,
    );
  });

  testWidgets('a slider steps with the arrow keys', (tester) async {
    var value = 4.0;
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, set) => PixelSlider(
              value: value,
              min: 0,
              max: 10,
              divisions: 10,
              autofocus: true,
              semanticLabel: 'Goal',
              onChanged: (v) => set(() => value = v),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(value, 5);
  });

  testWidgets('a select opens its menu and chooses', (tester) async {
    String? shelf = 'guide';
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, set) => PixelSelect<String>(
              labelText: 'Project',
              items: const [
                PixelSelectItem(value: 'open', label: 'Open studio'),
                PixelSelectItem(value: 'guide', label: 'Field guide'),
              ],
              value: shelf,
              onChanged: (v) => set(() => shelf = v),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Field guide'));
    await tester.pumpAndSettle();
    expect(find.text('Open studio'), findsOneWidget);
    await tester.tap(find.text('Open studio'));
    await tester.pumpAndSettle();
    expect(shelf, 'open');
    expect(find.text('Field guide'), findsNothing);
  });

  testWidgets('the select menu unrolls in whole rows of steps', (tester) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: PixelSelect<String>(
            items: const [
              PixelSelectItem(value: 'a', label: 'Open studio'),
              PixelSelectItem(value: 'b', label: 'Field guide'),
              PixelSelectItem(value: 'c', label: 'Workshop series'),
            ],
            value: 'a',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open studio'));
    final heights = <double>[];
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 84));
      final reveal = find.byType(PixelReveal);
      if (reveal.evaluate().isNotEmpty) {
        heights.add(tester.getSize(reveal).height);
      }
    }
    await tester.pumpAndSettle();
    // A few distinct heights, each on the art grid, ending whole.
    final grid = PixelGrid(devicePixelRatio: tester.view.devicePixelRatio);
    for (final h in heights) {
      final art = h / grid.unit;
      expect(art, closeTo(art.roundToDouble(), 1e-6));
    }
    expect(heights.toSet().length, greaterThan(1));
  });

  testWidgets('tabs choose by tap and by arrow keys', (tester) async {
    var tab = 0;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) => PixelTabBar(
            tabs: const [
              PixelTab(label: Text('Day')),
              PixelTab(label: Text('Week')),
              PixelTab(label: Text('Month')),
            ],
            selectedIndex: tab,
            onChanged: (i) => set(() => tab = i),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Week'));
    await tester.pump();
    expect(tab, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(tab, 2);
  });

  testWidgets('a chip toggles; one turned off does not', (tester) async {
    var on = false;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, set) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelChip(
                label: const Text('Fiction'),
                selected: on,
                onSelected: (v) => set(() => on = v),
              ),
              PixelChip(
                label: const Text('Off'),
                enabled: false,
                onSelected: (_) => fail('pressed'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Fiction'));
    await tester.tap(find.text('Off'));
    await tester.pump();
    expect(on, isTrue);
  });

  testWidgets('a card and a row press; a row turned off does not', (
    tester,
  ) async {
    var n = 0;
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelCard(onTap: () => n++, child: const Text('Card')),
              PixelListTile(title: const Text('Row'), onTap: () => n++),
              PixelListTile(
                title: const Text('Off'),
                enabled: false,
                onTap: () => n++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Card'));
    await tester.tap(find.text('Row'));
    await tester.tap(find.text('Off'));
    expect(n, 2);
  });

  testWidgets('a dialog opens over a dithered scrim and Escape closes it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => PixelButton(
            onPressed: () => showPixelDialog<void>(
              context: context,
              builder: (context) => const PixelDialog(
                title: Text('Delete this task?'),
                content: Text('It goes.'),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this task?'), findsOneWidget);
    expect(find.byType(PixelScrim), findsOneWidget);
    // Nothing fades: no opacity between none and full on the way.
    expect(
      tester.allRenderObjects.whereType<RenderAnimatedOpacity>().where(
        (r) => r.opacity.value > 0 && r.opacity.value < 1,
      ),
      isEmpty,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Delete this task?'), findsNothing);
  });

  testWidgets('a dialog is whole at once under Reduce Motion', (tester) async {
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => PixelButton(
            onPressed: () => showPixelDialog<void>(
              context: context,
              builder: (context) => const PixelDialog(title: Text('Now')),
            ),
            child: const Text('Open'),
          ),
        ),
        reduce: true,
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(PixelUnrollFrame), findsNothing);
    expect(find.text('Now'), findsOneWidget);
  });

  testWidgets('a toast shows its words', (tester) async {
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => PixelButton(
            onPressed: () => showPixelToast(
              context,
              const Text('Timer stopped'),
              duration: const Duration(seconds: 2),
            ),
            child: const Text('Stop'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Stop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Timer stopped'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets(
    'progress reads its value; a spinner holds still under Reduce Motion',
    (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 200,
                child: PixelProgressBar(value: 0.4, semanticLabel: 'Upload'),
              ),
              PixelSpinner(),
            ],
          ),
          reduce: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Upload'), findsOneWidget);
    },
  );

  testWidgets('avatar initials keep clear of the disc edge at any text size', (
    tester,
  ) async {
    for (final scale in [1.0, 1.5, 2.0]) {
      await tester.pumpWidget(
        _host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelAvatar(initials: 'MR'),
              PixelAvatar(initials: 'SO'),
              PixelAvatar(initials: 'NH'),
              PixelAvatar(initials: 'WW'),
            ],
          ),
          textScale: scale,
        ),
      );
      final grid = PixelGrid(devicePixelRatio: tester.view.devicePixelRatio);
      for (final avatar in find.byType(PixelAvatar).evaluate()) {
        final disc = tester.getRect(find.byWidget(avatar.widget));
        final words = find.descendant(
          of: find.byWidget(avatar.widget),
          matching: find.byType(PixelDeviceBox),
        );
        final box = tester.getRect(words);
        expect(
          box.left - disc.left,
          greaterThanOrEqualTo(grid.art(2) - 1e-6),
          reason: 'scale $scale',
        );
        expect(
          disc.right - box.right,
          greaterThanOrEqualTo(grid.art(2) - 1e-6),
          reason: 'scale $scale',
        );
        expect(box.top, greaterThanOrEqualTo(disc.top), reason: 'scale $scale');
        expect(
          box.bottom,
          lessThanOrEqualTo(disc.bottom),
          reason: 'scale $scale',
        );
      }
    }
  });
  testWidgets('avatars of one size are one size, whatever their letters', (
    tester,
  ) async {
    for (final size in [14, 20, 32]) {
      for (final scale in [1.0, 1.3, 1.5, 2.0, 3.0]) {
        await tester.pumpWidget(
          _host(
            PixelAvatarGroup(
              size: size,
              max: 6,
              children: [
                for (final letters in ['MR', 'IL', 'WM', 'SO', 'NH'])
                  PixelAvatar(initials: letters, size: size),
                PixelAvatar(size: size, child: const SizedBox.expand()),
                PixelAvatar(initials: 'AK', size: size),
                PixelAvatar(initials: 'WW', size: size),
              ],
            ),
            textScale: scale,
          ),
        );
        final discs = [
          for (final avatar in find.byType(PixelAvatar).evaluate())
            tester.getSize(find.byWidget(avatar.widget)),
          tester.getSize(
            find.ancestor(
              of: find.text('+2'),
              matching: find.byType(PixelPaint),
            ),
          ),
        ];
        expect(discs, hasLength(7));
        expect(discs.toSet(), hasLength(1), reason: '$size at $scale: $discs');
        // Two letters show as two at the usual size.
        if (size >= 20) expect(find.text('WM'), findsOneWidget);
      }
    }
  });

  group('type at large sizes', () {
    Widget scaled(double scale, Widget child) => PixelApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: PixelTheme(
            data: PixelThemeData.light(),
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    );

    testWidgets('a theme inside another keeps its text scale', (tester) async {
      late double outer;
      late double inner;
      await tester.pumpWidget(
        scaled(
          2,
          Builder(
            builder: (context) {
              outer = PixelTheme.of(context).textTheme.body.fontSize!;
              return PixelTheme(
                data: PixelThemeData.light(),
                child: Builder(
                  builder: (context) {
                    inner = PixelTheme.of(context).textTheme.body.fontSize!;
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(inner, outer);
      expect(outer, greaterThan(20));
    });

    testWidgets('clamped labels stop at the clamp, on whole pixels', (
      tester,
    ) async {
      late double free;
      late double clamped;
      await tester.pumpWidget(
        scaled(
          2,
          Builder(
            builder: (context) {
              free = PixelTheme.of(context).textTheme.caption.fontSize!;
              return PixelTheme.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Builder(
                  builder: (context) {
                    clamped = PixelTheme.of(context)
                        .textTheme
                        .caption
                        .fontSize!;
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(clamped, lessThan(free));
      expect(clamped, lessThanOrEqualTo(20 * 1.3 + 4));
      expect(clamped / PixelGrid.defaultArtPixel % 1, 0);
    });

    testWidgets('a fitted figure steps down whole pixels to one line', (
      tester,
    ) async {
      for (final width in [400.0, 300.0, 200.0, 120.0]) {
        await tester.pumpWidget(
          scaled(
            2,
            SizedBox(
              width: width,
              child: Builder(
                builder: (context) => PixelText(
                  '01:42:05',
                  fit: true,
                  style: PixelTheme.of(context).textTheme.display,
                ),
              ),
            ),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text('01:42:05'),
        );
        final size = paragraph.text.style!.fontSize!;
        // Each font pixel is a whole number of art pixels.
        expect(
          (size / 12 / PixelGrid.defaultArtPixel) % 1,
          0,
          reason: '$width',
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: '$width');
        expect(
          tester.getSize(find.byType(PixelText)).width,
          lessThanOrEqualTo(width),
        );
      }
    });

    testWidgets('a fitted text tells its size before it is laid out', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final (text, family) in [
        ('01:42:05', null),
        ('15h 45m', null),
        ('Deep focus', 'Roboto'),
      ]) {
        for (final ratio in [1.0, 2.0, 3.0]) {
          tester.view.devicePixelRatio = ratio;
          tester.view.physicalSize = const Size(2000, 1600) * ratio;
          for (final width in [double.infinity, 300.0, 131.0, 64.0]) {
            final reason = '$text in $width at $ratio';
            await tester.pumpWidget(
              scaled(
                2,
                UnconstrainedBox(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width),
                    child: Builder(
                      builder: (context) => PixelText(
                        text,
                        fit: true,
                        style: PixelTheme.of(context).textTheme.display
                            .copyWith(fontFamily: family),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final box = tester.renderObject<RenderBox>(find.byType(PixelText));
            expect(
              box.getMinIntrinsicHeight(width),
              moreOrLessEquals(box.size.height),
              reason: reason,
            );
            expect(
              box.getMaxIntrinsicHeight(width),
              moreOrLessEquals(box.size.height),
              reason: reason,
            );
            final dry = box.getDryLayout(BoxConstraints(maxWidth: width));
            expect(
              dry.height,
              moreOrLessEquals(box.size.height),
              reason: reason,
            );
            expect(dry.width, moreOrLessEquals(box.size.width), reason: reason);
          }
        }
      }
    });
  });
  testWidgets('a dialog in a small view scrolls its words', (tester) async {
    tester.view.physicalSize = const Size(480, 320);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PixelApp(
        home: Builder(
          builder: (context) => PixelButton(
            onPressed: () => showPixelDialog<void>(
              context: context,
              builder: (context) => PixelDialog(
                title: const Text('Discard the draft?'),
                content: Text('The draft goes. ' * 12),
                actions: [
                  PixelButton(onPressed: () {}, child: const Text('Keep')),
                ],
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Keep'), findsOneWidget);
    final words = find.textContaining('The draft goes.');
    final top = tester.getTopLeft(words).dy;
    await tester.dragFrom(
      tester.getTopLeft(words) + const Offset(20, 8),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(words).dy, lessThan(top - 20));
  });
}
