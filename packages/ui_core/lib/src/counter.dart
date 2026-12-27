/// A number whose digits change places as its value changes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/swap_wait.dart';
import 'localizations.dart';
import 'motion.dart';
import 'swap.dart';

/// One piece of a [RawCounter] on its way, as a transition draws it: a digit, a
/// mark between them, a sign, or a whole word such as a unit.
///
/// {@category Motion & haptics}
class RawCounterDetails extends RawSwapDetails {
  /// A piece's details, those of the [swap] it changes in; the counter makes
  /// them.
  RawCounterDetails(RawSwapDetails swap, {required this.place})
    : super(
        value: swap.value,
        presence: swap.presence,
        isLeaving: swap.isLeaving,
        isAhead: swap.isAhead,
        covered: () => swap.covered,
        room: () => swap.room,
      );

  /// Which place of the number it stands in, counted from the end of what
  /// [RawCounter.format] writes: 0 is the last piece. Each digit, mark and
  /// space has a place, and so has a whole word. In "1,284" the 4 is in place 0
  /// and the comma in place 3; in "45 min" the word is in place 0 and the 5 in
  /// place 2.
  final int place;

  /// What is written there, the old piece while it leaves: a digit, a mark or a
  /// word; empty where a place comes or goes.
  String get letter => value! as String;
}

/// Draws a piece of a [RawCounter] on its way in or out; [isUp] is whether
/// the number grew.
///
/// {@category Motion & haptics}
typedef RawCounterTransitionBuilder = Widget Function(
  BuildContext context,
  RawCounterDetails details,
  bool isUp,
  Widget child,
);

/// A number that rolls to its new value: a balance, a score, the items in a
/// basket. Only the places that change move, told apart from the end, so the
/// ones stay the ones as the number grows.
///
/// Each place is a [RawSwap] drawn on its way by [transitionBuilder]; a place
/// that comes or goes opens or closes its width. A word, such as a unit, is one
/// piece and changes as a whole.
///
/// The pieces stand in the order a sentence of the reader's direction puts them
/// in: "15 h 45 m" in Arabic begins at the right, and a time such as 09:45
/// reads as it does everywhere. A number with no [format] stands from left to
/// right.
///
/// A screen reader hears the value once, as [format] writes it, never the
/// digits on their way. Under Reduce Motion the new number fades in where it
/// stands.
///
/// ```dart
/// RawCounter(
///   value: points,
///   transitionBuilder: (context, details, isUp, child) =>
///       FadeTransition(opacity: details.presence, child: child),
/// )
/// ```
///
/// {@category Motion & haptics}
class RawCounter extends StatefulWidget {
  /// A counter at [value].
  const RawCounter({
    super.key,
    required this.value,
    required this.transitionBuilder,
    this.format,
    this.style,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.widthMotion,
    this.stagger = Duration.zero,
    this.tabular = false,
  });

  /// The number.
  final num value;

  /// Writes the number, as with a unit; null:
  /// [RawWidgetsLocalizations.formatDecimal], in the reader's digits.
  final String Function(num value)? format;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? style;

  /// How a piece comes and leaves.
  final RawMotion motion;

  /// How a place opens and closes its width, on a spring
  /// ([RawMotionPolicy.springOf]); null: as [motion].
  final RawMotion? widthMotion;

  /// How long each piece that changes waits after the one before it, from the
  /// start of the number; zero: all change together. Each then takes the time
  /// of its own [motion].
  ///
  /// The number's width and what a screen reader hears don't wait, and under
  /// Reduce Motion nothing does. Values that follow each other fast don't
  /// queue up: a piece on its way turns to the new value at once, and one that
  /// still waits goes to the new value when its turn comes.
  final Duration stagger;

  /// Whether every digit is as wide as the widest, so that a number of as many
  /// digits keeps its width. For a typeface with no tabular figures of its own;
  /// one that has them takes them from [style]
  /// ([FontFeature.tabularFigures]).
  final bool tabular;

  /// Draws a piece on its way.
  final RawCounterTransitionBuilder transitionBuilder;

  @override
  State<RawCounter> createState() => _RawCounterState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawCounterTransitionBuilder>.has(
          'transitionBuilder',
          transitionBuilder,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'widthMotion',
          widthMotion,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'stagger',
          stagger,
          defaultValue: Duration.zero,
        ),
      )
      ..add(FlagProperty('tabular', value: tabular, ifTrue: 'tabular'));
  }
}

class _RawCounterState extends State<RawCounter> {
  // What the number is written with, and its pieces, the first first.
  String _text = '';
  List<String> _pieces = const [];

  // As many places as the longest number had; those past the number are
  // empty. [_grown] of them are to open from nothing.
  int _places = 0;
  int _grown = 0;
  bool _isUp = true;

  // The places from left to right, and the direction of what stands in each.
  List<int> _line = const [];
  final Map<int, TextDirection> _directions = {};
  TextDirection? _direction;

  // Which of the changing pieces a place was at its last change, the first 0.
  final Map<int, int> _turns = {};

  // How wide a digit stands, by its script's zero, in [_measured] at [_scaler].
  final Map<int, double> _widths = {};
  TextStyle? _measured;
  TextScaler? _scaler;

  static final RegExp _letter = RegExp(r'^\p{L}', unicode: true);
  static final RegExp _digit = RegExp(r'^\p{Nd}$', unicode: true);

  // Marks that only say how the text runs: they show nothing.
  static final RegExp _unseen = RegExp(
    '^['
    '\u{61c}\u{200e}\u{200f}\u{202a}-\u{202e}\u{2066}-\u{2069}'
    r']+$',
  );

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_measureAnew);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_measureAnew);
    super.dispose();
  }

  // A typeface came late.
  void _measureAnew() => setState(_widths.clear);

  // The room a digit takes, that of the widest of its script's ten; 0 for any
  // other piece.
  double _widthOf(String piece) {
    if (!widget.tabular || !_digit.hasMatch(piece)) return 0;
    var zero = piece.runes.first;
    while (_digit.hasMatch(String.fromCharCode(zero - 1))) {
      zero--;
    }
    return _widths.putIfAbsent(zero, () {
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        textScaler: _scaler!,
      );
      var widest = 0.0;
      for (var digit = 0; digit < 10; digit++) {
        painter
          ..text = TextSpan(
            text: String.fromCharCode(zero + digit),
            style: _measured,
          )
          ..layout();
        widest = math.max(widest, painter.width);
      }
      painter.dispose();
      return widest;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _write();
  }

  @override
  void didUpdateWidget(RawCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _isUp = widget.value > oldWidget.value;
    }
    _write();
  }

  void _write() {
    final format = widget.format;
    final text =
        format?.call(widget.value) ??
        RawWidgetsLocalizations.of(context).formatDecimal(widget.value);
    final direction = format == null
        ? TextDirection.ltr
        : Directionality.of(context);
    if (text == _text && direction == _direction) return;
    final first = _direction == null;
    _text = text;
    _direction = direction;

    // A digit or a mark each, the letters of a word together.
    final pieces = <String>[];
    final starts = <int>[];
    var at = 0;
    var inWord = false;
    for (final letter in text.characters) {
      final start = at;
      at += letter.length;
      if (_unseen.hasMatch(letter)) continue;
      final isLetter = _letter.hasMatch(letter);
      if (isLetter && inWord) {
        pieces.last += letter;
      } else {
        pieces.add(letter);
        starts.add(start);
      }
      inWord = isLetter;
    }

    final old = _pieces;
    _pieces = pieces;
    final places = math.max(_places, pieces.length);
    if (first) {
      _places = places;
    } else {
      String of(List<String> pieces, int place) =>
          place < pieces.length ? pieces[pieces.length - 1 - place] : '';
      final changed = [
        for (var place = places - 1; place >= 0; place--)
          if (of(old, place) != of(pieces, place)) place,
      ];
      for (final (order, place) in changed.indexed) {
        _turns[place] = order;
      }
      if (places > _places) {
        _grown = places - _places;
        _places = places;
        // The new places stand empty for a frame, then change.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _grown = 0);
        });
      }
    }
    _setLine(starts);
  }

  // Puts the places where a line of this direction puts the pieces, which
  // begin at [starts] in the text; one that is empty now stays by its
  // neighbour.
  void _setLine(List<int> starts) {
    final painter = TextPainter(
      text: TextSpan(text: _text, style: const TextStyle(fontSize: 14)),
      textDirection: _direction,
      maxLines: 1,
    )..layout();
    final count = _pieces.length;
    final lefts = <int, double>{};
    for (var i = 0; i < count; i++) {
      final place = count - 1 - i;
      final boxes = painter.getBoxesForSelection(
        TextSelection(
          baseOffset: starts[i],
          extentOffset: starts[i] + _pieces[i].length,
        ),
      );
      if (boxes.isEmpty) continue;
      lefts[place] = boxes.map((box) => box.left).reduce(math.min);
      _directions[place] = boxes.first.direction;
    }
    painter.dispose();
    final line = lefts.keys.toList()
      ..sort((a, b) => lefts[a]!.compareTo(lefts[b]!));
    final old = [
      for (var place = _places - 1; place >= _line.length; place--) place,
      ..._line,
    ];
    for (final (i, place) in old.indexed) {
      if (lefts.containsKey(place)) continue;
      line.insert(i == 0 ? 0 : line.indexOf(old[i - 1]) + 1, place);
    }
    _line = line;
  }

  @override
  Widget build(BuildContext context) {
    final count = _pieces.length;
    String at(int place) => place >= count || place >= _places - _grown
        ? ''
        : _pieces[count - 1 - place];
    final style = (widget.style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final measured = DefaultTextStyle.of(context).style
        .merge(style)
        .merge(
          MediaQuery.boldTextOf(context)
              ? const TextStyle(fontWeight: FontWeight.bold)
              : null,
        );
    final scaler = MediaQuery.textScalerOf(context);
    if (measured != _measured || scaler != _scaler) {
      _measured = measured;
      _scaler = scaler;
      _widths.clear();
    }
    return Semantics(
      label: _text,
      excludeSemantics: true,
      child: DefaultTextStyle.merge(
        style: style,
        softWrap: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            for (final place in _line)
              SwapWait(
                key: ValueKey(place),
                duration: widget.stagger * (_turns[place] ?? 0),
                child: RawSwap<String>(
                  value: at(place),
                  motion: widget.motion,
                  sizeMotion: widget.widthMotion,
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  builder: (context, piece) => ConstrainedBox(
                    constraints: BoxConstraints(minWidth: _widthOf(piece)),
                    child: Text(
                      piece,
                      textAlign: TextAlign.center,
                      textDirection: _directions[place],
                    ),
                  ),
                  transitionBuilder: (context, details, child) =>
                      widget.transitionBuilder(
                        context,
                        RawCounterDetails(details, place: place),
                        _isUp,
                        child,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
