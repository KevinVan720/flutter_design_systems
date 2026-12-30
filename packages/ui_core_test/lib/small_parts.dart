/// Tests for a design system's smaller components, which it builds with
/// ui_core's [RawSwap], [RawAnimatedRows], [RawCounter], [RawArrivingText],
/// [RawFollowEnd], [RawWorkMark], [RawCodeBlock] and [RawSoundBars].
///
/// They test what the design system adds: that it works on a small phone, with
/// large text, from right to left and with reduced motion, and that states
/// differ by more than their colour.
///
/// ```dart
/// testSmallParts(
///   SmallParts(
///     app: (child, {required brightness, required locale}) => PlannerApp(
///       brightness: brightness,
///       locale: locale,
///       home: child,
///     ),
///     workMark: (state, size) => PlannerWorkMark(state: state, size: size),
///   ),
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'src/checks.dart';
import 'src/internal/drawn_pixels.dart';

/// The smaller components of a design system, for [testSmallParts]. A component
/// that is null isn't tested.
class SmallParts {
  /// Creates the list of components.
  const SmallParts({
    required this.app,
    this.swap,
    this.animatedRows,
    this.counter,
    this.arrivingText,
    this.followEnd,
    this.followEndAt,
    this.followEndCell = 0,
    this.followEndInset,
    this.workMark,
    this.workMarkApart,
    this.codeBlock,
    this.soundBars,
    this.recording,
    this.timeline,
    this.surfaces = const {},
    this.textField,
  });

  /// Puts `child` in the design system's app, with a brightness and a language.
  /// The app must support all of [RawWidgetsLocalizations.supportedLocales].
  final Widget Function(
    Widget child, {
    required Brightness brightness,
    required Locale locale,
  })
  app;

  /// Builds the component that uses [RawSwap], with `value` shown by `builder`.
  final Widget Function(
    String value,
    Widget Function(BuildContext context, String value) builder,
  )?
  swap;

  /// Builds the component that uses [RawAnimatedRows], with a row from
  /// `builder` for each of `items`.
  final Widget Function(
    List<String> items,
    Widget Function(BuildContext context, String item) builder,
  )?
  animatedRows;

  /// Builds the component that uses [RawCounter], with `value`.
  final Widget Function(int value)? counter;

  /// Builds the component that uses [RawArrivingText], with the `text` so far
  /// and whether it is complete.
  final Widget Function(String text, bool done)? arrivingText;

  /// Builds the component that uses [RawFollowEnd] round the list `child`.
  final Widget Function(
    ScrollController controller,
    int newCount,
    Widget child,
  )?
  followEnd;

  /// The same as [followEnd], with the button that goes to the end at
  /// `alignment`.
  final Widget Function(
    ScrollController controller,
    AlignmentGeometry alignment,
    Widget child,
  )?
  followEndAt;

  /// The width of a cell if the design system places everything on a grid. The
  /// button in [followEndAt] can then be one cell away from its place.
  final double followEndCell;

  /// The same as [followEndAt], with a distance of `inset` between the button
  /// and the edges.
  final Widget Function(
    ScrollController controller,
    AlignmentGeometry alignment,
    EdgeInsetsGeometry inset,
    Widget child,
  )?
  followEndInset;

  /// Builds the component that uses [RawWorkMark], in `state` and with `size`
  /// as its width and height.
  final Widget Function(RawWorkState state, double size)? workMark;

  /// How much of the icon must differ between two states without colour, from 0
  /// to 1. Null means .05, and .04 between [RawWorkState.needsYou] and
  /// [RawWorkState.failed].
  ///
  /// Set it only for thin icons that a design system must take as they are.
  final double? workMarkApart;

  /// Builds the component that uses [RawCodeBlock], with `label` as its name
  /// and with line numbers.
  final Widget Function(List<RawCodeLine> lines, String label)? codeBlock;

  /// Builds the component that uses [RawSoundBars], while it plays.
  final Widget Function(
    List<double> levels,
    Duration position,
    Duration duration,
    ValueChanged<Duration> onSeek,
  )?
  soundBars;

  /// Builds the component that uses [RawSoundBars.recording], at `level`.
  final Widget Function(double level)? recording;

  /// Builds a timeline with an entry for each title, and an icon from
  /// [workMark] beside it. Give [workMark] too.
  final Widget Function(List<(String title, Widget mark)> entries)? timeline;

  /// Widgets that a row or a swap can contain, such as a card, each by its name
  /// and built round `child`. They are tested in [animatedRows] and [swap],
  /// with a [textField] if there is one.
  final Map<String, Widget Function(Widget child)> surfaces;

  /// Builds a text field that keeps its own text and focus.
  final Widget Function()? textField;
}

/// Defines the tests for all components in [parts]. Call it in `main`.
///
/// [loadFonts] loads the design system's fonts. Without it, the test font is
/// used, with letters that are far too wide.
void testSmallParts(SmallParts parts, {Future<void> Function()? loadFonts}) {
  if (loadFonts != null) setUpAll(loadFonts);
  final t = _Tests(parts, fonts: loadFonts != null);
  if (parts.swap != null) t.swap(parts.swap!);
  if (parts.animatedRows != null) t.rows(parts.animatedRows!);
  if (parts.counter != null) t.counter(parts.counter!);
  if (parts.arrivingText != null) t.arriving(parts.arrivingText!);
  if (parts.followEnd != null) t.follow(parts.followEnd!);
  if (parts.followEndAt != null) {
    t.followAt(parts.followEndAt!, parts.followEndCell);
  }
  if (parts.followEndInset != null) t.followInset(parts.followEndInset!);
  if (parts.workMark != null) t.mark(parts.workMark!);
  if (parts.timeline != null) t.timeline(parts.timeline!, parts.workMark!);
  for (final MapEntry(key: name, value: surface) in parts.surfaces.entries) {
    t.kept(name, surface);
  }
  if (parts.codeBlock != null) t.code(parts.codeBlock!);
  if (parts.soundBars != null) t.sound(parts.soundBars!);
  t.together();
}

const _en = Locale('en'), _de = Locale('de'), _ar = Locale('ar');
const _style = TextStyle(fontSize: 16, height: 1.5);
const _lines = [
  RawCodeLine('final a = 1;', number: 7),
  RawCodeLine('final b = 2;', change: RawLineChange.removed),
  RawCodeLine('final b = 3;', change: RawLineChange.added),
  RawCodeLine('print(a + b);'),
];
const _levels = [.2, .5, .9, .4, .7, .3, .8, .5, .2, .6];

class _Tests {
  const _Tests(this.parts, {required this.fonts});

  final SmallParts parts;

  /// Whether the design system's fonts are loaded.
  final bool fonts;

  Widget page(
    Widget child, {
    Brightness brightness = Brightness.light,
    Locale locale = _en,
    double scale = 1,
    bool still = false,
    double width = 390,
  }) => parts.app(
    Builder(
      builder: (context) {
        assert(
          (Directionality.of(context) == TextDirection.rtl) == (locale == _ar),
          "The app doesn't follow its locale's direction: give it a "
          'WidgetsLocalizations delegate, such as '
          'RawWidgetsLocalizations.widgetsDelegate.',
        );
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: still,
          ),
          child: DefaultTextStyle.merge(
            style: _style,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
    brightness: brightness,
    locale: locale,
  );

  // The parts at their own width, as in a button or a row.
  Widget inRow(Widget child) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [Flexible(child: child)],
  );

  void swap(
    Widget Function(String, Widget Function(BuildContext, String)) build,
  ) {
    final part = GlobalKey();
    Widget at(String word, {bool still = false}) => page(
      still: still,
      inRow(
        KeyedSubtree(
          key: part,
          child: build(word, (context, word) => Text(word, style: _style)),
        ),
      ),
    );
    double width() => part.currentContext!.size!.width;

    testWidgets('swap: turned round half way, the first word stands alone '
        'at its own width', (tester) async {
      await tester.pumpWidget(at('Copy'));
      await tester.pumpAndSettle();
      final before = width();
      await tester.pumpWidget(at('Copied it'));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpWidget(at('Copy'));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Copied it'), findsNothing);
      expect(width(), before);
    });

    testWidgets('swap: Reduce Motion takes the new size at once', (
      tester,
    ) async {
      await tester.pumpWidget(at('Copied it', still: true));
      await tester.pumpAndSettle();
      final after = width();
      await tester.pumpWidget(at('Copy', still: true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(at('Copied it', still: true));
      await tester.pump();
      expect(width(), after);
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('swap: a long word on its way out is not drawn past its '
        'button', (tester) async {
      final shot = GlobalKey();
      final beside = GlobalKey();
      Widget at(String word) => page(
        RepaintBoundary(
          key: shot,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: SizedBox(
              height: 60,
              child: Row(
                children: [
                  build(
                    word,
                    (context, word) => Text(
                      word,
                      style: _style.copyWith(color: const Color(0xFF000000)),
                    ),
                  ),
                  // What a button has round its word.
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: SizedBox.expand(key: beside),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(at('Sending it now'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(at('Send'));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          await _greys(tester, shot, beside),
          everyElement(greaterThan(.9)),
          reason: 'the old word stands on the page, frame $i',
        );
      }
    });

    // A button with room to spare, and one that hugs its word.
    final places = <String, Widget Function(Widget)>{
      'with room to spare': (swap) =>
          SizedBox(width: 300, child: Center(child: swap)),
      'that hugs it': (swap) => SizedBox(
        width: 300,
        child: Align(alignment: AlignmentDirectional.centerStart, child: swap),
      ),
    };
    for (final MapEntry(key: place, value: around) in places.entries) {
      for (final locale in [_en, _ar]) {
        testWidgets('swap: the old word keeps its place in a button $place, '
            '${locale.languageCode}', (tester) async {
          Widget at(String word) => page(
            locale: locale,
            around(build(word, (context, word) => Text(word, style: _style))),
          );
          // The old piece's place, whatever its look does to it on its way.
          final old = find.ancestor(
            of: find.text('Send'),
            matching: find.byType(ExcludeFocus),
          );
          double left() => tester.getTopLeft(old.first).dx;
          await tester.pumpWidget(at('Send'));
          await tester.pumpAndSettle();
          final before = left();
          await tester.pumpWidget(at('Sending it now'));
          while (find.text('Send').evaluate().isNotEmpty) {
            expect(left(), closeTo(before, 1));
            await tester.pump(const Duration(milliseconds: 16));
          }
          await tester.pumpAndSettle();
        });
      }
    }
  }

  void rows(
    Widget Function(List<String>, Widget Function(BuildContext, String)) build,
  ) {
    Widget at(List<String> items, {Locale locale = _en, bool still = false}) =>
        page(
          locale: locale,
          still: still,
          build(
            items,
            (context, item) =>
                SizedBox(width: 390, child: Text(item, style: _style)),
          ),
        );
    Offset start(WidgetTester tester, String item, Locale locale) =>
        locale == _ar
        ? tester.getTopRight(find.text(item))
        : tester.getTopLeft(find.text(item));

    for (final locale in [_en, _ar]) {
      testWidgets('rows: one comes and goes in its own place, '
          '${locale.languageCode}', (tester) async {
        await tester.pumpWidget(at(['one', 'three'], locale: locale));
        await tester.pumpAndSettle();
        final side = start(tester, 'one', locale).dx;
        final foot = start(tester, 'three', locale).dy;
        for (final items in [
          ['one', 'two', 'three'],
          ['one', 'three'],
        ]) {
          await tester.pumpWidget(at(items, locale: locale));
          for (var i = 0; i < 40; i++) {
            await tester.pump(const Duration(milliseconds: 16));
            if (find.text('two').evaluate().isEmpty) continue;
            expect(
              start(tester, 'two', locale).dx,
              moreOrLessEquals(side, epsilon: 12),
              reason: 'the row slides in from the side, frame $i',
            );
          }
          await tester.pumpAndSettle();
        }
        expect(find.text('two'), findsNothing);
        expect(start(tester, 'three', locale).dy, foot);
      });
    }

    testWidgets('rows: one taken away and brought back half way is whole '
        'again', (tester) async {
      await tester.pumpWidget(at(['one', 'two', 'three']));
      await tester.pumpAndSettle();
      final before = [
        for (final item in ['one', 'two', 'three'])
          tester.getRect(find.text(item)),
      ];
      await tester.pumpWidget(at(['one', 'three']));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      await tester.pumpWidget(at(['one', 'two', 'three']));
      await tester.pumpAndSettle();
      expect([
        for (final item in ['one', 'two', 'three'])
          tester.getRect(find.text(item)),
      ], before);
    });

    testWidgets('rows: Reduce Motion puts them in place at once', (
      tester,
    ) async {
      await tester.pumpWidget(at(['one', 'three'], still: true));
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(find.text('three'));
      await tester.pumpWidget(at(['one', 'two', 'three'], still: true));
      await tester.pump();
      final now = tester.getTopLeft(find.text('three'));
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump();
      expect(tester.getTopLeft(find.text('three')), now);
      expect(tester.hasRunningAnimations, isFalse);
      // The row that came in goes again, and its room with it.
      await tester.pumpWidget(at(['one', 'three'], still: true));
      await tester.pump();
      expect(find.text('two'), findsNothing);
      expect(tester.getTopLeft(find.text('three')), before);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  void counter(Widget Function(int) build) {
    testWidgets('counter: heard once, at the value it goes to', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(page(inRow(build(38))));
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(inRow(build(42))));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.bySemanticsLabel('42'), findsOne);
      expect(find.bySemanticsLabel(RegExp('38|8')), findsNothing);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('42'), findsOne);
      handle.dispose();
    });
  }

  void arriving(Widget Function(String, bool) build) {
    const all =
        'The first train leaves at six and the next one follows at '
        'seven, both from the platform by the river.';
    testWidgets('arriving text: what has come stays where it is', (
      tester,
    ) async {
      // Where the text's first words stand on the screen.
      List<Rect> words() {
        final text = tester.renderObject<RenderParagraph>(
          find
              .byWidgetPredicate(
                (w) => w is RichText && w.text.toPlainText().startsWith('The '),
              )
              .first,
        );
        return [
          for (final box in text.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 9),
          ))
            box.toRect().shift(text.localToGlobal(Offset.zero)),
        ];
      }

      await tester.pumpWidget(page(build('The first train ', false)));
      await tester.pump(const Duration(seconds: 1));
      final before = words();
      for (var come = 24; come < all.length; come += 9) {
        await tester.pumpWidget(page(build(all.substring(0, come), false)));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          expect(words(), before, reason: 'after $come letters');
        }
      }
      await tester.pumpWidget(page(build(all, true)));
      await tester.pumpAndSettle();
      expect(words(), before);
      expect(find.textContaining(all, findRichText: true), findsWidgets);
    });
  }

  void follow(Widget Function(ScrollController, int, Widget) build) {
    testWidgets('followed list: a way back when the reader has left the end', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget at(int rows, int fresh) => page(
        SizedBox(
          height: 300,
          child: build(
            scroll,
            fresh,
            ListView(
              controller: scroll,
              children: [
                for (var i = 0; i < rows; i++) Text('row $i', style: _style),
              ],
            ),
          ),
        ),
      );
      // By its label, or by the tooltip that names it.
      final name = RegExp('go to the newest', caseSensitive: false);
      final back = find.semantics.byPredicate(
        (node) => name.hasMatch(node.label) || name.hasMatch(node.tooltip),
        describeMatch: (_) => 'button that says "go to the newest"',
      );
      await tester.pumpWidget(at(40, 0));
      await tester.pumpAndSettle();
      expect(scroll.position.extentAfter, 0);
      expect(back, findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, 160));
      await tester.pumpAndSettle();
      expect(back, findsOne);
      final read = scroll.offset;
      await tester.pumpWidget(at(43, 3));
      await tester.pumpAndSettle();
      expect(scroll.offset, read);
      final count = find.bySemanticsLabel(RegExp('3 new'));
      expect(count, findsOne);
      await tester.tap(count);
      await tester.pumpAndSettle();
      expect(scroll.position.extentAfter, 0);
      await tester.pumpWidget(at(43, 0));
      await tester.pumpAndSettle();
      expect(back, findsNothing);
      handle.dispose();
    });
  }

  // How far the way back is from the list's left, top, right and bottom.
  Future<(double, double, double, double)> _gaps(
    WidgetTester tester,
    Locale locale,
    Widget Function(ScrollController scroll, Widget list) build,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final list = GlobalKey();
    await tester.pumpWidget(
      page(
        locale: locale,
        SizedBox(
          key: list,
          width: 360,
          height: 300,
          child: build(
            scroll,
            ListView(
              controller: scroll,
              children: [
                for (var i = 0; i < 40; i++) Text('row $i', style: _style),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 160));
    await tester.pumpAndSettle();
    final node = find.semantics
        .byPredicate((node) => node.flagsCollection.isButton)
        .evaluate()
        .single;
    var button = node.rect;
    for (SemanticsNode? at = node; at != null; at = at.parent) {
      final transform = at.transform;
      if (transform == null) continue;
      button = MatrixUtils.transformRect(transform, button);
    }
    final pixel = tester.view.devicePixelRatio;
    final view = tester.getRect(find.byKey(list));
    return (
      button.left / pixel - view.left,
      button.top / pixel - view.top,
      view.right - button.right / pixel,
      view.bottom - button.bottom / pixel,
    );
  }

  static Matcher _near(double value) => moreOrLessEquals(value, epsilon: 1);

  void followAt(
    Widget Function(ScrollController, AlignmentGeometry, Widget) build,
    double cell,
  ) {
    Matcher near(double value) => moreOrLessEquals(value, epsilon: 1 + cell);
    testWidgets('followed list: the way back stands where it is told, as far '
        'from every edge', (tester) async {
      final handle = tester.ensureSemantics();
      for (final locale in [_en, _ar]) {
        Future<(double, double, double, double)> gaps(
          AlignmentGeometry alignment,
        ) => _gaps(
          tester,
          locale,
          (scroll, list) => build(scroll, alignment, list),
        );
        final (left, _, right, foot) = await gaps(Alignment.bottomCenter);
        expect(left, near(right), reason: '$locale: in the middle');
        final end = await gaps(AlignmentDirectional.bottomEnd);
        final start = await gaps(AlignmentDirectional.topStart);
        final (atEnd, atStart) = locale == _ar
            ? (end.$1, start.$3)
            : (end.$3, start.$1);
        expect(atEnd, near(foot), reason: '$locale: from the end');
        expect(end.$4, _near(foot), reason: '$locale: from the foot');
        expect(atStart, near(foot), reason: '$locale: from the start');
        expect(start.$2, _near(foot), reason: '$locale: from the top');
      }
      handle.dispose();
      // With a mouse: the room a finger gets round a flat button is no distance.
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  void followInset(
    Widget Function(
      ScrollController,
      AlignmentGeometry,
      EdgeInsetsGeometry,
      Widget,
    )
    build,
  ) {
    testWidgets("followed list: the way back stands on the page's own "
        'margin', (tester) async {
      final handle = tester.ensureSemantics();
      for (final locale in [_en, _ar]) {
        final gaps = await _gaps(
          tester,
          locale,
          (scroll, list) => build(
            scroll,
            AlignmentDirectional.bottomEnd,
            const EdgeInsetsDirectional.only(start: 8, end: 40, bottom: 24),
            list,
          ),
        );
        final end = locale == _ar ? gaps.$1 : gaps.$3;
        expect(end, _near(40), reason: '$locale: from the end');
        expect(gaps.$4, _near(24), reason: '$locale: from the foot');
      }
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  // What a surface holds goes on as the surface comes and moves: a tree that
  // has another shape once nothing fades any more begins it all again.
  void kept(String name, Widget Function(Widget child) surface) {
    for (final still in [false, true]) {
      final how = still ? ', Reduce Motion' : '';
      final begun = <String>[];
      setUp(begun.clear);
      Widget held(BuildContext context, String item) => SizedBox(
        width: 360,
        child: surface(
          _Begins(
            () => begun.add(item),
            child: item == 'new' && parts.textField != null
                ? parts.textField!()
                : Text(item),
          ),
        ),
      );
      Future<void> type(WidgetTester tester) async {
        if (parts.textField == null) return;
        await tester.enterText(find.byType(EditableText), 'Typed');
      }

      void expectKept(WidgetTester tester, String when) {
        expect(
          begun.where((item) => item == 'new'),
          hasLength(1),
          reason: 'what the $name holds began again $when',
        );
        if (parts.textField == null) return;
        final field = tester.state<EditableTextState>(
          find.byType(EditableText),
        );
        expect(field.textEditingValue.text, 'Typed', reason: when);
        expect(field.widget.focusNode.hasFocus, isTrue, reason: when);
      }

      if (parts.animatedRows case final rows?) {
        testWidgets('$name: what it holds goes on as its row comes and moves'
            '$how', (tester) async {
          Widget at(List<String> items) =>
              page(still: still, rows(items, held));
          await tester.pumpWidget(at(['one']));
          await _pass(tester);
          await tester.pumpWidget(at(['one', 'new']));
          await tester.pump(const Duration(milliseconds: 50));
          await type(tester);
          await _pass(tester);
          expectKept(tester, 'as its row came');
          await tester.pumpWidget(at(['two', 'new', 'one']));
          await _pass(tester);
          expectKept(tester, 'as its row moved');
          await tester.pumpWidget(const SizedBox());
        });
      }
      if (parts.swap case final swap?) {
        testWidgets('$name: what it holds goes on as it takes a place$how', (
          tester,
        ) async {
          Widget at(String value) => page(still: still, swap(value, held));
          await tester.pumpWidget(at('one'));
          await _pass(tester);
          await tester.pumpWidget(at('new'));
          await tester.pump(const Duration(milliseconds: 50));
          await type(tester);
          await _pass(tester);
          expectKept(tester, 'as it came');
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }

  void timeline(
    Widget Function(List<(String, Widget)>) build,
    Widget Function(RawWorkState, double) mark,
  ) {
    for (final locale in [_en, _ar]) {
      testWidgets('timeline: the marks keep clear of the words in large text, '
          '${locale.languageCode}', (tester) async {
        final marks = [GlobalKey(), GlobalKey()];
        final gaps = <double>[];
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(
            page(
              locale: locale,
              scale: scale,
              build([
                for (final (i, title) in ['First', 'Second'].indexed)
                  (
                    title,
                    KeyedSubtree(
                      key: marks[i],
                      child: mark(RawWorkState.waiting, 20),
                    ),
                  ),
              ]),
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          final first = tester.getRect(find.byKey(marks.first));
          final second = tester.getRect(find.byKey(marks.last));
          final words = tester.getRect(find.text('First'));
          gaps.add(
            locale == _ar ? first.left - words.right : words.left - first.right,
          );
          expect(second.top, greaterThan(first.bottom));
        }
        expect(gaps.first, greaterThan(0));
        expect(gaps.last, greaterThan(gaps.first - 1));
      });
    }
  }

  void mark(Widget Function(RawWorkState, double) build) {
    final part = GlobalKey(), shot = GlobalKey();
    Widget at(
      RawWorkState state,
      double size,
      Brightness brightness, {
      Locale locale = _en,
      bool still = false,
      double scale = 1,
    }) => RepaintBoundary(
      key: shot,
      child: page(
        brightness: brightness,
        locale: locale,
        still: still,
        scale: scale,
        inRow(KeyedSubtree(key: part, child: build(state, size))),
      ),
    );

    for (final brightness in Brightness.values) {
      for (final size in [16.0, 24.0]) {
        testWidgets('work mark: the six states without colour, '
            '${size.round()} px, ${brightness.name}', (tester) async {
          final greys = <RawWorkState, List<double>>{};
          for (final state in RawWorkState.values) {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(at(state, size, brightness, still: true));
            await tester.pump(const Duration(milliseconds: 600));
            greys[state] = await _greys(tester, shot, part);
          }
          for (final a in RawWorkState.values) {
            for (final b in RawWorkState.values.skip(a.index + 1)) {
              final one = greys[a]!, other = greys[b]!;
              final count = math.min(one.length, other.length);
              var apart = (one.length - other.length).abs();
              for (var i = 0; i < count; i++) {
                if ((one[i] - other[i]).abs() > .15) apart++;
              }
              // A question mark and an exclamation mark in a circle differ by
              // 4.4 % in Apple's own proportions; each has its own colour and
              // word as well.
              const alike = {RawWorkState.needsYou, RawWorkState.failed};
              final least =
                  parts.workMarkApart ??
                  (alike.containsAll([a, b]) ? .04 : .05);
              expect(
                apart / count,
                greaterThan(least),
                reason:
                    '${a.name} and ${b.name} look alike without colour: '
                    '${(100 * apart / count).toStringAsFixed(1)} % of the mark '
                    'differs',
              );
            }
          }
        });
      }
    }

    testWidgets('work mark: what is drawn grows with the text', (tester) async {
      for (final state in RawWorkState.values) {
        final inked = <int>[];
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            at(state, 16, Brightness.light, still: true, scale: scale),
          );
          await tester.pump(const Duration(milliseconds: 600));
          // The first grey is the page's, beside the mark.
          final greys = await _greys(tester, shot, part);
          inked.add(greys.where((g) => (g - greys.first).abs() > .15).length);
        }
        expect(inked.last / inked.first, greaterThan(2.5), reason: state.name);
      }
    });

    testWidgets('work mark: says its state in the language of the app', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final locale in [_en, _de]) {
        final words = RawWidgetsLocalizations.forLocale(locale);
        for (final state in RawWorkState.values) {
          await tester.pumpWidget(
            at(state, 20, Brightness.light, locale: locale),
          );
          await tester.pump(const Duration(seconds: 1));
          expect(
            find.bySemanticsLabel(
              RegExp(
                RegExp.escape(words.workStateLabel(state)),
                caseSensitive: false,
              ),
            ),
            findsOne,
          );
        }
      }
      handle.dispose();
    });
  }

  void code(Widget Function(List<RawCodeLine>, String) build) {
    testWidgets('code: changed lines are said, copying leaves out the numbers '
        'and what was removed', (tester) async {
      final handle = tester.ensureSemantics();
      String? held;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            held = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(page(build(_lines, 'sum.dart')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('^Added\\s+final b = 3')), findsOne);
      expect(
        find.bySemanticsLabel(RegExp('^Removed\\s+final b = 2')),
        findsOne,
      );
      await tester.tap(
        find.bySemanticsLabel(RegExp(r'^copy\b', caseSensitive: false)).first,
      );
      await tester.pump();
      expect(held, 'final a = 1;\nfinal b = 3;\nprint(a + b);');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets(
      'code: a line too long for it is a stop for Tab, and it shows',
      (tester) async {
        final shot = GlobalKey();
        final long = 'final sum = ${List.filled(30, 'part').join(' + ')};';
        await tester.pumpWidget(
          page(
            RepaintBoundary(
              key: shot,
              // A dark focus shows only on a ground.
              child: ColoredBox(
                color: const Color(0xFFFFFFFF),
                child: Padding(
                  // Room for a focus drawn round the block.
                  padding: const EdgeInsets.all(12),
                  child: build([RawCodeLine(long)], 'sum.dart'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(
              find
                  .ancestor(
                    of: find.text(long, findRichText: true).first,
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position;
        expect(position.axis, Axis.horizontal);
        final before = await _greys(tester, shot, shot);
        // Past the copy button, which may stand before the lines.
        for (var i = 0; i < 4 && position.pixels == 0; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.end);
          await tester.pumpAndSettle();
        }
        expect(position.pixels, position.maxScrollExtent);
        expect(position.pixels, greaterThan(0));
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        expect(position.pixels, 0);
        final focused = await _greys(tester, shot, shot);
        var changed = 0;
        for (var i = 0; i < before.length; i++) {
          if ((before[i] - focused[i]).abs() > .03) changed++;
        }
        expect(
          changed,
          greaterThan(300),
          reason:
              'the block looks the same with the focus: draw it from '
              'RawCodeBlockDetails.isFocused',
        );
      },
    );

    testWidgets('code: a scroll bar stands under the last line, not on it', (
      tester,
    ) async {
      final long = 'final sum = ${List.filled(30, 'part').join(' + ')};';
      await tester.pumpWidget(
        page(build([const RawCodeLine('a'), RawCodeLine(long)], 'sum.dart')),
      );
      await tester.pumpAndSettle();
      final text = find.text(long, findRichText: true).first;
      final room = tester.getRect(
        find.ancestor(of: text, matching: find.byType(Scrollable)).first,
      );
      final bar = find.ancestor(
        of: text,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.foregroundPainter is ScrollbarPainter,
        ),
      );
      // Some design systems draw none here.
      if (bar.evaluate().isEmpty || tester.getRect(bar.first) != room) return;
      // A bar may grow under the pointer.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: room.bottomCenter - const Offset(0, 2));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      final painter =
          tester.widget<CustomPaint>(bar.first).foregroundPainter!
              as ScrollbarPainter;
      expect(
        room.bottom - painter.thickness - painter.crossAxisMargin,
        greaterThanOrEqualTo(tester.getRect(text).bottom - .5),
        reason: 'more room under the lines: RawCodeBlock.padding',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    // A browser has no such typeface of its own: the design system brings one.
    if (fonts) {
      testWidgets('code: letters of one width, in a typeface that is there', (
        tester,
      ) async {
        await tester.pumpWidget(
          page(build(RawCodeLine.of('iiii\nWWWW\nmm=>'), 'widths.dart')),
        );
        await tester.pumpAndSettle();
        final widths = {
          for (final word in ['iiii', 'WWWW', 'mm=>'])
            word: _advance(tester, word),
        };
        for (final MapEntry(key: word, value: width) in widths.entries) {
          expect(
            width,
            closeTo(widths['iiii']!, .05),
            reason: '"$word" is not as wide as "iiii"',
          );
          // The test's own font is an em wide, and stands in for a missing one.
          expect(
            width,
            lessThan(.9),
            reason: 'the typeface of the code is not loaded',
          );
        }
      });
    }
  }

  void sound(
    Widget Function(List<double>, Duration, Duration, ValueChanged<Duration>)
    build,
  ) {
    for (final locale in [_en, _ar]) {
      testWidgets('sound bars: moved by a tap, from the side reading starts, '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        final words = RawWidgetsLocalizations.forLocale(locale);
        var at = const Duration(seconds: 4);
        const all = Duration(seconds: 20);
        await tester.pumpWidget(
          page(
            locale: locale,
            StatefulBuilder(
              builder: (context, set) =>
                  build(_levels, at, all, (to) => set(() => at = to)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bars = find.bySemanticsLabel(
          RegExp(RegExp.escape(words.voiceMessageLabel), caseSensitive: false),
        );
        expect(
          tester.getSemantics(bars),
          isSemantics(
            isSlider: true,
            value: words.playbackPositionLabel(at, all),
          ),
        );
        final box = tester.getRect(bars);
        final side = locale == _ar ? .25 : .75;
        await tester.tapAt(Offset(box.left + box.width * side, box.center.dy));
        await tester.pumpAndSettle();
        expect(at.inMilliseconds, closeTo(15000, 1500));
        handle.dispose();
      });
    }
  }

  // Every part on one narrow page. While recording, a bar comes in ten times a
  // second, under Reduce Motion as well.
  Widget all(int step, {bool recording = true}) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?parts.swap?.call(
          step == 0 ? 'Send' : 'Sending it now',
          (context, word) => Text(word),
        ),
        ?parts.animatedRows?.call([
          'one',
          if (step > 0) 'a second row with more words than the page is wide',
          'three',
        ], (context, item) => Text(item)),
        ?parts.counter?.call(step == 0 ? 98 : 1204),
        ?parts.arrivingText?.call(
          step == 0 ? 'The first train ' : 'The first train leaves at six.',
          step > 0,
        ),
        ?parts.workMark?.call(
          step == 0 ? RawWorkState.working : RawWorkState.done,
          24,
        ),
        ?parts.codeBlock?.call(_lines, 'a_file_with_a_long_name.dart'),
        ?parts.soundBars?.call(
          _levels,
          Duration(seconds: 3 + step),
          const Duration(seconds: 20),
          (_) {},
        ),
        if (recording) ?parts.recording?.call(step == 0 ? .3 : .8),
      ],
    ),
  );

  void together() {
    for (final brightness in Brightness.values) {
      for (final locale in [_en, _de, _ar]) {
        testWidgets('all of them on a narrow phone in text of 200 %, '
            '${locale.languageCode}, ${brightness.name}', (tester) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          for (var step = 0; step < 2; step++) {
            await tester.pumpWidget(
              page(
                all(step),
                brightness: brightness,
                locale: locale,
                scale: 2,
                width: 320,
              ),
            );
            for (var i = 0; i < 30; i++) {
              await tester.pump(const Duration(milliseconds: 40));
              expect(tester.takeException(), isNull);
            }
          }
          await tester.pumpWidget(const SizedBox());
        });
      }
    }

    final fill = <String, Widget Function()>{
      if (parts.codeBlock case final build?)
        'a code block': () => build(_lines, 'sum.dart'),
      if (parts.soundBars case final build?)
        'sound bars': () => build(
          _levels,
          const Duration(seconds: 4),
          const Duration(seconds: 20),
          (_) {},
        ),
      if (parts.recording case final build?) 'a recording': () => build(.6),
    };
    for (final MapEntry(key: name, value: part) in fill.entries) {
      testWidgets('$name fills the width it is given', (tester) async {
        final check = DesignFillWidthCheck(
          label: name,
          host: (child) =>
              parts.app(child, brightness: Brightness.light, locale: _en),
          part: part,
        );
        expect(await check.check(tester), hasNoDesignProblems);
      });
    }

    testWidgets("all of them take the app's own typeface by its name", (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          DefaultTextStyle.merge(
            style: const TextStyle(
              fontFamily: 'Mine',
              fontFamilyFallback: ['Mine Arabic'],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Mine'),
                Expanded(child: all(1)),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        await tester.runDesignCheck(
          const DesignFontFamilyCheck(families: ['Mine', 'Mine Arabic']),
        ),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });

    if (parts.soundBars != null && parts.codeBlock != null) {
      testWidgets('Tab brings the one it goes to into view', (tester) async {
        tester.view
          ..physicalSize = const Size(390, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final long = 'final sum = ${List.filled(30, 'part').join(' + ')};';
        await tester.pumpWidget(
          page(
            SingleChildScrollView(
              child: Column(
                spacing: 120,
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    parts.soundBars!(
                      _levels,
                      const Duration(seconds: 4),
                      const Duration(seconds: 20),
                      (_) {},
                    ),
                    parts.codeBlock!([RawCodeLine(long)], 'part_$i.dart'),
                  ],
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
    }

    if (parts.soundBars case final build?) {
      for (final brightness in Brightness.values) {
        testWidgets('sound bars: the focus shows, ${brightness.name}', (
          tester,
        ) async {
          final shot = GlobalKey();
          await tester.pumpWidget(
            page(
              brightness: brightness,
              RepaintBoundary(
                key: shot,
                child: ColoredBox(
                  color: brightness == Brightness.light
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFF000000),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: build(
                      _levels,
                      const Duration(seconds: 4),
                      const Duration(seconds: 20),
                      (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final before = await _greys(tester, shot, shot);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          final focused = await _greys(tester, shot, shot);
          var changed = 0;
          for (var i = 0; i < before.length; i++) {
            if ((before[i] - focused[i]).abs() > .1) changed++;
          }
          // A line a pixel thin round bars 120 long, at three pixels each.
          expect(changed, greaterThan(1000), reason: '$changed pixels changed');
        });
      }
    }

    testWidgets('all of them stand still under Reduce Motion', (tester) async {
      for (var step = 0; step < 2; step++) {
        await tester.pumpWidget(page(all(step, recording: false), still: true));
        await tester.pump();
        // Colour may still pass.
        await tester.pump(const Duration(milliseconds: 160));
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse, reason: 'step $step');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}

// The font size [word] is set in, somewhere in [span].
double _sizeAt(InlineSpan span, String word, [double inherited = 14]) {
  final size = span.style?.fontSize ?? inherited;
  for (final child in (span as TextSpan).children ?? const <InlineSpan>[]) {
    if (child is TextSpan && child.toPlainText().contains(word)) {
      return _sizeAt(child, word, size);
    }
  }
  return size;
}

// How wide a letter of [word], a line of code, stands, in ems.
double _advance(WidgetTester tester, String word) {
  for (final line in tester.renderObjectList<RenderParagraph>(
    find.byElementPredicate((e) => e.renderObject is RenderParagraph),
  )) {
    final at = line.text.toPlainText().indexOf(word);
    if (at < 0) continue;
    final boxes = line.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + word.length),
    );
    final width = boxes.last.right - boxes.first.left;
    return width /
        word.length /
        line.textScaler.scale(_sizeAt(line.text, word));
  }
  fail('"$word" is not drawn as text');
}

// Two seconds, frame by frame: a caret that blinks never settles.
Future<void> _pass(WidgetTester tester) async {
  for (var i = 0; i < 80; i++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
}

class _Begins extends StatefulWidget {
  const _Begins(this.onBegin, {required this.child});

  final VoidCallback onBegin;
  final Widget child;

  @override
  State<_Begins> createState() => _BeginsState();
}

class _BeginsState extends State<_Begins> {
  @override
  void initState() {
    super.initState();
    widget.onBegin();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// How light each pixel in [part]'s box is, 0 black to 1 white, of what [shot]
// draws.
Future<List<double>> _greys(
  WidgetTester tester,
  GlobalKey shot,
  GlobalKey part,
) async {
  const ratio = 3.0;
  final boundary =
      shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final box = part.currentContext!.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero, ancestor: boundary) & box.size;
  final (:pixels, origin: _) = await DrawnPixels.readPart(
    boundary,
    rect.inflate(1),
    ratio,
    tester.runAsync,
  );
  return [
    for (var i = 0; i < pixels.width * pixels.height * 4; i += 4)
      (.3 * pixels.bytes.getUint8(i) +
              .59 * pixels.bytes.getUint8(i + 1) +
              .11 * pixels.bytes.getUint8(i + 2)) /
          255,
  ];
}
