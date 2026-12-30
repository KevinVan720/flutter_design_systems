/// Text that arrives in pieces: words come in where they stay, and what has
/// arrived never moves.
library;

import 'dart:math' as math;
import 'dart:ui' as ui show BoxHeightStyle, TextBox;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'tap_target.dart';

/// Words of a [RawArrivingText] on their way in, as a design system draws
/// them.
///
/// {@category Typography}
@immutable
class RawArrival {
  /// Words on their way; the text makes them.
  const RawArrival({
    required this.box,
    required this.presence,
    required this.textDirection,
    required this.paint,
  });

  /// Where they stand, on one line, in the canvas's coordinates.
  final Rect box;

  /// How far they are there, 0 to 1.
  final double presence;

  /// The direction they are read in.
  final TextDirection textDirection;

  /// Paints them where they stand and nothing round them. Move, fade or cut
  /// the canvas before calling it.
  final VoidCallback paint;
}

/// Draws the words on their way in and what stands after the last one.
///
/// {@category Typography}
abstract class RawArrivalPainter {
  /// Const constructor for subclasses.
  const RawArrivalPainter();

  /// Paints [arrival]'s words as far as they are there.
  void paintArrival(Canvas canvas, RawArrival arrival);

  /// Paints what stands after the last word while more is to come and none is
  /// on its way: a cursor. [after] is as tall as the line and no wider than a
  /// hair, at the last word's end. Nothing by default.
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {}
}

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again; the
/// new words come in and the rest stands still.
///
/// ## Arriving
///
/// The last word is held back until it is whole (a space follows it, or the
/// text is [done]), so no word jumps to the next line as it grows. New words
/// come in one after another, drawn by [painter], and all set out within
/// about a quarter of a second however many come at once: text that comes in
/// bursts reads as a steady flow. Text there from the start stands still,
/// unless it [isNew].
///
/// Under Reduce Motion new words stand there at once.
///
/// ## Long text
///
/// One paragraph is one [RawArrivingText]: only the last one is laid out
/// again as words come in, so a long text costs what its last paragraph
/// does. Put the paragraphs in a `ListView`.
///
/// ## Widgets in the text
///
/// A widget in the text (a source's number, a name) stands within its line.
/// Under a finger it answers from as far round it as a touch target reaches
/// ([RawTapTargets]), the nearest one where two are close; the line is not
/// moved for it.
///
/// ## Screen reader
///
/// The text that has arrived is read as any text. Its arriving isn't
/// announced: say once that it began and once that it ended.
///
/// ```dart
/// RawArrivingText(
///   const TextSpan(text: 'The first train leaves at '),
///   done: false,
///   painter: fadeIn,
/// )
/// ```
///
/// {@category Typography}
class RawArrivingText extends StatefulWidget {
  /// [span], the text so far.
  const RawArrivingText(
    this.span, {
    super.key,
    required this.done,
    required this.painter,
    this.style,
    this.textAlign,
    this.motion = const RawMotion.timed(duration: Duration(milliseconds: 200)),
    this.oneByOne = false,
    this.isNew = false,
  });

  /// All the text so far.
  final InlineSpan span;

  /// Whether nothing more will come.
  final bool done;

  /// Draws the words on their way in.
  final RawArrivalPainter painter;

  /// The text's style, over the [DefaultTextStyle] as a [Text]'s.
  final TextStyle? style;

  /// How the lines stand; null: as the [DefaultTextStyle] says.
  final TextAlign? textAlign;

  /// How words come in: its time and curve
  /// ([RawMotion.durationOf], [RawMotion.curveOf]).
  final RawMotion motion;

  /// Whether words wait until the ones before them are there, as if typed;
  /// else they overlap.
  final bool oneByOne;

  /// Whether the words it starts with come in as well: the next paragraph of
  /// a text that is still being written. Read once, at the start.
  final bool isNew;

  @override
  State<RawArrivingText> createState() => _RawArrivingTextState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(DiagnosticsProperty<RawArrivalPainter>('painter', painter))
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(FlagProperty('oneByOne', value: oneByOne, ifTrue: 'one by one'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'));
  }
}

// Words that come in together: from [start] to [end] of the text, setting out
// at [at] on the ticker's clock.
class _Words {
  _Words(this.start, this.end, this.at, this.length);

  final int start;
  final int end;
  final Duration at;
  final Duration length;
}

// What is on its way, and how far.
class _Arrivals extends ChangeNotifier {
  List<_Words> words = [];
  Duration now = Duration.zero;
  Curve curve = Curves.linear;

  // Whether the lines a group of words stands on fill one after the other.
  bool oneByOne = false;

  double presenceOf(_Words w) {
    if (now <= w.at) return 0;
    final gone = (now - w.at).inMicroseconds / w.length.inMicroseconds;
    return gone >= 1 ? 1 : curve.transform(gone);
  }

  void changed() => notifyListeners();
}

class _RawArrivingTextState extends State<RawArrivingText>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _Arrivals _arrivals = _Arrivals();

  // The text shown, its last word held back, and the span cut to it.
  late String _shown;
  late InlineSpan _span;

  // However many words come at once, they set out within this time, in at
  // most this many groups.
  static const Duration _spread = Duration(milliseconds: 240);
  static const int _groups = 12;

  @override
  void initState() {
    super.initState();
    _take(widget.span.toPlainText(includeSemanticsLabels: false));
  }

  // Whether the words it starts with have set out, if they do.
  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    if (widget.isNew && _shown.isNotEmpty) _setOut(0);
  }

  void _take(String text) {
    _shown = text.substring(0, _wholeOf(text, done: widget.done));
    _span = _shown.length == text.length
        ? widget.span
        : _cut(widget.span, _Room(_shown.length)) ?? const TextSpan(text: '');
  }

  @override
  void didUpdateWidget(RawArrivingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.span == oldWidget.span && widget.done == oldWidget.done) return;
    final before = _shown;
    _take(widget.span.toPlainText(includeSemanticsLabels: false));
    if (_shown == before) return;
    // Written over: what is the same stands, the rest comes in.
    var same = 0;
    final shorter = math.min(before.length, _shown.length);
    while (same < shorter &&
        before.codeUnitAt(same) == _shown.codeUnitAt(same)) {
      same++;
    }
    _setOut(same);
  }

  // Sends the words after [from] on their way.
  void _setOut(int from) {
    final mode = RawMotionScope.of(context);
    final length = RawMotion.durationOf(widget.motion, mode: mode);
    if (mode != RawMotionMode.full || length <= Duration.zero) {
      _settle();
      return;
    }
    if (!_ticker.isActive) {
      _arrivals.now = Duration.zero;
      _ticker.start();
    }
    _arrivals
      ..curve = RawMotion.curveOf(widget.motion, mode: mode)
      ..oneByOne = widget.oneByOne;
    final now = _arrivals.now;
    // Those already on their way go on; the ones that wait are spread anew
    // with the new.
    final going = [
      for (final w in _arrivals.words)
        if (w.at < now && w.end <= from) w,
    ];
    final start = going.isEmpty
        ? math.min(from, _arrivals.words.firstOrNull?.start ?? from)
        : going.last.end;
    final ends = [for (final m in _word.allMatches(_shown, start)) m.end];
    final each = math.max(1, (ends.length / _groups).ceil());
    final starts = [
      for (var i = 0; i < ends.length; i += each) i == 0 ? start : ends[i - 1],
    ];
    final gap = _least(length * .25, _spread ~/ math.max(1, starts.length));
    var at = now;
    if (going.isNotEmpty) {
      final next = going.last.at + (widget.oneByOne ? going.last.length : gap);
      if (next > at) at = next;
    }
    _arrivals.words = [
      ...going,
      for (final (i, s) in starts.indexed)
        _Words(
          s,
          i + 1 < starts.length ? starts[i + 1] : _shown.length,
          at + gap * i,
          widget.oneByOne ? gap : length,
        ),
    ];
  }

  static final RegExp _word = RegExp(r'\S+\s*|\s+');

  static Duration _least(Duration a, Duration b) => a < b ? a : b;

  void _settle() {
    _ticker.stop();
    _arrivals.words = [];
    _arrivals.changed();
  }

  void _tick(Duration elapsed) {
    _arrivals.now = elapsed;
    _arrivals.words = [
      for (final w in _arrivals.words)
        if (elapsed < w.at + w.length) w,
    ];
    if (_arrivals.words.isEmpty) _ticker.stop();
    _arrivals.changed();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _arrivals.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Turned on half way, Reduce Motion lands what is on its way.
    if (_ticker.isActive && RawMotionScope.of(context) != RawMotionMode.full) {
      _ticker.stop();
      _arrivals.words = [];
    }
    final inherited = DefaultTextStyle.of(context);
    var style = inherited.style.merge(widget.style);
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final registrar = SelectionContainer.maybeOf(context);
    final selection = DefaultSelectionStyle.of(context);
    return MouseRegion(
      cursor: registrar == null
          ? MouseCursor.defer
          : selection.mouseCursor ?? SystemMouseCursors.text,
      child: _ArrivingRichText(
        text: TextSpan(style: style, children: [_span]),
        textAlign: widget.textAlign ?? inherited.textAlign ?? TextAlign.start,
        textScaler: MediaQuery.textScalerOf(context),
        textHeightBehavior:
            inherited.textHeightBehavior ??
            DefaultTextHeightBehavior.maybeOf(context),
        selectionRegistrar: registrar,
        selectionColor:
            selection.selectionColor ?? DefaultSelectionStyle.defaultColor,
        arrivals: _arrivals,
        painter: widget.painter,
        open: !widget.done,
      ),
    );
  }

  // How much of [text] is whole words.
  static int _wholeOf(String text, {required bool done}) {
    if (done) return text.length;
    final last = text.lastIndexOf(_space) + 1;
    final tail = text.substring(last);
    if (tail.isEmpty) return text.length;
    // Written without spaces, a line may break after any letter: only the
    // last one may still grow.
    if (tail.length > 32 || _unspaced.hasMatch(tail)) {
      return text.length - tail.characters.last.length;
    }
    return last;
  }

  static final RegExp _space = RegExp(r'\s');

  // Thai and Lao, Burmese, Khmer, kana, and the Chinese characters.
  static final RegExp _unspaced = RegExp(
    r'[\p{Script=Thai}\p{Script=Lao}\p{Script=Myanmar}\p{Script=Khmer}'
    r'\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Han}]',
    unicode: true,
  );

  // The first [left] letters of [span].
  static InlineSpan? _cut(InlineSpan span, _Room left) {
    if (left.count <= 0) return null;
    if (span is! TextSpan) {
      left.count--;
      return span;
    }
    final text = span.text;
    String? own;
    if (text != null) {
      own = text.length <= left.count ? text : text.substring(0, left.count);
      left.count -= own.length;
    }
    return TextSpan(
      text: own,
      children: [
        for (final child in span.children ?? const <InlineSpan>[])
          ?_cut(child, left),
      ],
      style: span.style,
      recognizer: span.recognizer,
      mouseCursor: span.mouseCursor,
      onEnter: span.onEnter,
      onExit: span.onExit,
      semanticsLabel: own == text ? span.semanticsLabel : null,
      semanticsIdentifier: span.semanticsIdentifier,
      locale: span.locale,
      spellOut: span.spellOut,
    );
  }
}

// How many letters are still to be cut.
class _Room {
  _Room(this.count);

  int count;
}

class _ArrivingRichText extends RichText {
  _ArrivingRichText({
    required super.text,
    required super.textAlign,
    required super.textScaler,
    required super.textHeightBehavior,
    required super.selectionRegistrar,
    required super.selectionColor,
    required this.arrivals,
    required this.painter,
    required this.open,
  });

  final _Arrivals arrivals;
  final RawArrivalPainter painter;
  final bool open;

  static Size _reachOf(BuildContext context) {
    final targets = RawTapTargets.of(context);
    return targets.inputOn() == RawInput.touch ? targets.touch : Size.zero;
  }

  @override
  RenderParagraph createRenderObject(BuildContext context) => _RenderArriving(
    text,
    textAlign: textAlign,
    textDirection: Directionality.of(context),
    textScaler: textScaler,
    textHeightBehavior: textHeightBehavior,
    locale: Localizations.maybeLocaleOf(context),
    registrar: selectionRegistrar,
    selectionColor: selectionColor,
    arrivals: arrivals,
    painter: painter,
    open: open,
    reach: _reachOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderParagraph renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderArriving)
      ..painter = painter
      ..open = open
      ..reach = _reachOf(context);
  }
}

class _RenderArriving extends RenderParagraph {
  _RenderArriving(
    super.text, {
    required super.textAlign,
    required super.textDirection,
    required super.textScaler,
    required super.textHeightBehavior,
    required super.locale,
    required super.registrar,
    required super.selectionColor,
    required this.arrivals,
    required this._painter,
    required this._open,
    required this.reach,
  });

  final _Arrivals arrivals;

  // How large a widget in the text is to a finger; read as one lands.
  Size reach;

  RawArrivalPainter _painter;
  set painter(RawArrivalPainter value) {
    if (value == _painter) return;
    _painter = value;
    markNeedsPaint();
  }

  // Whether more is to come.
  bool _open;
  set open(bool value) {
    if (value == _open) return;
    _open = value;
    markNeedsPaint();
  }

  // What stands for a widget in a text's plain letters.
  static final String _widget = String.fromCharCode(
    PlaceholderSpan.placeholderCodeUnit,
  );

  // What the letters are painted for; nothing is ever added to it.
  final LayerHandle<ContainerLayer> _noLayer = LayerHandle(ContainerLayer());

  @override
  void dispose() {
    _noLayer.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (reach.isEmpty) return super.hitTestChildren(result, position: position);
    RenderBox? near;
    var distance = double.infinity;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final place = (c.parentData! as TextParentData).offset;
      if (place == null) continue;
      final own = place & c.size;
      if (own.contains(position)) {
        return super.hitTestChildren(result, position: position);
      }
      final off = position - own.center;
      if (off.dx.abs() * 2 < math.max(own.width, reach.width) &&
          off.dy.abs() * 2 < math.max(own.height, reach.height) &&
          off.distance < distance) {
        near = c;
        distance = off.distance;
      }
    }
    if (near == null) return super.hitTestChildren(result, position: position);
    final child = near;
    return result.addWithPaintOffset(
      offset: (child.parentData! as TextParentData).offset,
      position: position,
      hitTest: (result, _) =>
          child.hitTest(result, position: child.size.center(Offset.zero)),
    );
  }

  String get _plain => text.toPlainText(includeSemanticsLabels: false);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    arrivals.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    arrivals.removeListener(markNeedsPaint);
    super.detach();
  }

  List<ui.TextBox> _boxesOf(int start, int end) => getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: end),
    boxHeightStyle: ui.BoxHeightStyle.max,
  );

  // The places [w]'s words stand in, in the order they are read, each with how
  // far it is there: a place for every line and for every widget among them.
  List<({Rect rect, TextDirection direction, double presence})> _placesOf(
    _Words w,
  ) {
    final presence = arrivals.presenceOf(w);
    final boxes = [..._boxesOf(w.start, w.end)];
    if (!arrivals.oneByOne || boxes.length < 2) {
      return [
        for (final b in boxes)
          (rect: b.toRect(), direction: b.direction, presence: presence),
      ];
    }
    final ltr = textDirection == TextDirection.ltr;
    boxes.sort((a, b) {
      // On another line, else further along the same.
      if (a.bottom <= b.top + .5) return -1;
      if (b.bottom <= a.top + .5) return 1;
      return ltr ? a.left.compareTo(b.left) : b.right.compareTo(a.right);
    });
    var left = presence * boxes.fold(0.0, (sum, b) => sum + (b.right - b.left));
    return [
      for (final b in boxes)
        (
          rect: b.toRect(),
          direction: b.direction,
          presence: () {
            final width = b.right - b.left;
            final there = width <= 0 ? 1.0 : (left / width).clamp(0.0, 1.0);
            left -= width;
            return there;
          }(),
        ),
    ];
  }

  // The whole plane round [holes], in upright boxes. Only those with letters in
  // them that have arrived.
  List<Rect> _round(List<Rect> holes) {
    var parts = [Rect.largest];
    for (final hole in holes) {
      parts = [
        for (final part in parts)
          if (!part.overlaps(hole))
            part
          else
            for (final piece in [
              Rect.fromLTRB(part.left, part.top, part.right, hole.top),
              part.intersect(
                Rect.fromLTRB(part.left, hole.top, hole.left, hole.bottom),
              ),
              part.intersect(
                Rect.fromLTRB(hole.right, hole.top, part.right, hole.bottom),
              ),
              Rect.fromLTRB(part.left, hole.bottom, part.right, part.bottom),
            ])
              if (!piece.isEmpty) piece,
      ];
    }
    final standing = <Rect>[];
    void stands(int from, int to) {
      if (from >= to) return;
      standing.addAll(_boxesOf(from, to).map((box) => box.toRect()));
    }

    var from = 0;
    for (final w in arrivals.words) {
      stands(from, w.start);
      from = w.end;
    }
    stands(from, _plain.length);
    return [
      for (final part in parts)
        if (standing.any(part.overlaps)) part,
    ];
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final words = arrivals.words;
    if (words.isEmpty) {
      super.paint(context, offset);
      _paintEnd(context.canvas, offset, _plain.length);
      return;
    }
    final canvas = context.canvas;
    final letters = _LettersContext(canvas, _noLayer.layer!, offset & size);
    final coming = [
      for (final w in words)
        (end: w.end, presence: arrivals.presenceOf(w), places: _placesOf(w)),
    ];
    // Cut between whole pixels, where what stands beside it is cut as well.
    void paintIn(Rect box) {
      canvas
        ..save()
        ..clipRect(box, doAntiAlias: false);
      super.paint(letters, offset);
      canvas.restore();
    }

    // What has arrived, without the words on their way: in boxes round them. To
    // cut holes into it takes a renderer a program for each number of holes, or
    // a mask painted anew in every frame.
    for (final part in _round([
      for (final w in coming)
        for (final place in w.places) place.rect,
    ])) {
      paintIn(part.shift(offset));
    }
    var there = words.first.start;
    var moving = false;
    for (final w in coming) {
      if (w.presence <= 0) continue;
      there = w.end;
      moving = moving || w.presence < 1;
      for (final place in w.places) {
        if (place.presence <= 0) continue;
        final box = place.rect.shift(offset);
        // There, while the next line fills.
        if (place.presence >= 1 && w.presence < 1) {
          paintIn(box);
          continue;
        }
        canvas.save();
        _painter.paintArrival(
          canvas,
          RawArrival(
            box: box,
            presence: place.presence,
            textDirection: place.direction,
            paint: () => paintIn(box),
          ),
        );
        canvas.restore();
      }
    }
    if (!moving) _paintEnd(canvas, offset, there);
    _paintWidgets(context, offset);
  }

  void _paintEnd(Canvas canvas, Offset offset, int at) {
    if (!_open) return;
    final last = at == 0 ? null : _boxesOf(at - 1, at).lastOrNull;
    // Before the first word: where it will begin, one line tall.
    final box =
        last?.toRect() ??
        Offset(textDirection == TextDirection.rtl ? size.width : 0, 0) &
            Size(0, getFullHeightForCaret(const TextPosition(offset: 0)));
    final x = (last?.direction ?? textDirection) == TextDirection.ltr
        ? box.right
        : box.left;
    _painter.paintEnd(
      canvas,
      Rect.fromLTRB(x, box.top, x, box.bottom).shift(offset),
      textDirection,
    );
  }

  bool _isThere(_Words words, Rect widget) {
    if (!arrivals.oneByOne) return arrivals.presenceOf(words) >= .5;
    for (final place in _placesOf(words)) {
      if (place.rect.inflate(.5).contains(widget.center)) {
        return place.presence >= 1;
      }
    }
    return true;
  }

  // The widgets in the text, each once the words round it are half there; one
  // by one, once its own place is filled.
  void _paintWidgets(PaintingContext context, Offset offset) {
    final plain = _plain;
    var at = -1;
    var child = firstChild;
    while (child != null) {
      at = plain.indexOf(_widget, at + 1);
      final place = (child.parentData! as TextParentData).offset;
      if (place == null || at < 0) return;
      final words = arrivals.words
          .where((w) => w.start <= at && at < w.end)
          .firstOrNull;
      if (words == null || _isThere(words, place & child.size)) {
        context.paintChild(child, place + offset);
      }
      child = childAfter(child);
    }
  }
}

// A paint of the letters alone on [canvas]: no widget in the text and no
// layer, so the canvas stays the same and the paint can be repeated.
class _LettersContext extends PaintingContext {
  _LettersContext(this.canvas, super.containerLayer, super.estimatedBounds);

  @override
  final Canvas canvas;

  @override
  void paintChild(RenderObject child, Offset offset) {}

  @override
  void pushLayer(
    ContainerLayer childLayer,
    PaintingContextCallback painter,
    Offset offset, {
    Rect? childPaintBounds,
  }) {}
}
