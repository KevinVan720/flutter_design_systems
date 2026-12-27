/// Lines of code: their numbers, what a change adds and takes away, and a copy
/// that leaves both out.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/own_place.dart';
import 'localizations.dart';
import 'motion.dart';

/// What a change does to a line of code.
///
/// {@category Data display}
enum RawLineChange {
  /// The line is new.
  added,

  /// The line is taken away.
  removed,
}

/// One line of a [RawCodeBlock].
///
/// {@category Data display}
@immutable
class RawCodeLine {
  /// A line reading [text].
  const RawCodeLine(this.text, {this.change, this.number, this.span});

  /// The line, without its line break.
  final String text;

  /// Whether a change adds the line or takes it away; null: neither.
  final RawLineChange? change;

  /// Its number; null: one more than the line's before. A line taken away
  /// isn't counted and shows none of its own.
  final int? number;

  /// The line in its colours, the same letters as [text]; null: plain.
  final InlineSpan? span;

  /// The lines of [code].
  static List<RawCodeLine> of(String code) => [
    for (final line in code.split('\n')) RawCodeLine(line),
  ];

  /// What a copy of [lines] holds: the code as it stands after the change,
  /// without numbers, signs or the lines taken away.
  static String textOf(Iterable<RawCodeLine> lines) => [
    for (final line in lines)
      if (line.change != RawLineChange.removed) line.text,
  ].join('\n');
}

/// What a [RawCodeBlock]'s builder draws from.
///
/// {@category Data display}
@immutable
class RawCodeBlockDetails {
  /// A block's details; the block makes them.
  const RawCodeBlockDetails({
    required this.copied,
    required this.isFocused,
    required this.copy,
  });

  /// Whether the code was copied a moment ago: true for two seconds.
  final bool copied;

  /// Whether the keyboard is on the lines, to scroll them: draw the design
  /// system's focus round them.
  final bool isFocused;

  /// Puts the code on the clipboard.
  final VoidCallback copy;
}

/// Lines of code in the design system's own monospace.
///
/// ## Anatomy
///
/// A line's number and its sign (`+` or `−`, where any line has a
/// [RawCodeLine.change]) stand before it, and [rowColor] runs under the whole
/// row. Long lines scroll sideways together, or [wrap]. [builder] puts the
/// frame, a caption and the copy button round them. Code reads from left to
/// right in every language; words that are no code (a changed text) take the
/// [textDirection] of their own.
///
/// ## Keyboard
///
/// Lines wider than the block are a stop for Tab
/// ([RawCodeBlockDetails.isFocused]): Left and Right scroll them, Home goes to
/// their start and End to their end.
///
/// ## Copying
///
/// [RawCodeBlockDetails.copy] and a selection hold the code alone
/// ([RawCodeLine.textOf]): no numbers and no signs, and the button leaves out
/// the lines taken away. A screen reader hears [copiedLabel].
///
/// ## Screen reader
///
/// Each line is read as it stands, a changed one after [addedLabel] or
/// [removedLabel]. Numbers aren't read.
///
/// ```dart
/// RawCodeBlock(
///   lines: RawCodeLine.of('flutter pub add ui_core'),
///   textStyle: const TextStyle(fontFamily: 'monospace'),
///   builder: (context, details, child) => child,
/// )
/// ```
///
/// {@category Data display}
class RawCodeBlock extends StatefulWidget {
  /// A block of [lines].
  const RawCodeBlock({
    super.key,
    required this.lines,
    required this.textStyle,
    required this.builder,
    this.numberStyle,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.rowColor,
    this.signColor,
    this.padding = EdgeInsets.zero,
    this.onCopy,
    this.addedLabel,
    this.removedLabel,
    this.copiedLabel,
  });

  /// The lines, in order.
  final List<RawCodeLine> lines;

  /// The code's text style, a monospace.
  final TextStyle textStyle;

  /// The numbers' style, over [textStyle].
  final TextStyle? numberStyle;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether a long line goes on under itself instead of scrolling.
  final bool wrap;

  /// Which way the lines run; null: from left to right, as code does. From
  /// right to left the numbers and the signs stand at the right.
  final TextDirection? textDirection;

  /// The colour under a changed row; null: none.
  final Color? Function(RawLineChange change)? rowColor;

  /// The colour of a changed row's sign; null: the numbers'.
  final Color? Function(RawLineChange change)? signColor;

  /// The room round the lines, inside what scrolls.
  final EdgeInsets padding;

  /// Told after the code was copied.
  final VoidCallback? onCopy;

  /// What a screen reader hears before a line that is new; null:
  /// [RawWidgetsLocalizations.codeLineAddedLabel].
  final String? addedLabel;

  /// What a screen reader hears before a line taken away; null:
  /// [RawWidgetsLocalizations.codeLineRemovedLabel].
  final String? removedLabel;

  /// What a screen reader hears after a copy; null:
  /// [RawWidgetsLocalizations.copiedLabel].
  final String? copiedLabel;

  /// Puts the frame and the copy button round the lines.
  final Widget Function(
    BuildContext context,
    RawCodeBlockDetails details,
    Widget child,
  )
  builder;

  @override
  State<RawCodeBlock> createState() => _RawCodeBlockState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('lines', lines.length))
      ..add(FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'numbered'))
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wraps'))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<TextStyle>('textStyle', textStyle))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'numberStyle',
          numberStyle,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<Color? Function(RawLineChange change)?>.has(
          'rowColor',
          rowColor,
        ),
      )
      ..add(
        ObjectFlagProperty<Color? Function(RawLineChange change)?>.has(
          'signColor',
          signColor,
        ),
      )
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('addedLabel', addedLabel, defaultValue: null))
      ..add(StringProperty('removedLabel', removedLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null));
  }
}

enum _Sideways { left, right, start, end }

// Scrolls the lines a step, or to an end of them.
class _SidewaysIntent extends Intent {
  const _SidewaysIntent(this.way);

  final _Sideways way;
}

class _RawCodeBlockState extends State<RawCodeBlock> {
  Timer? _copied;

  late final ScrollController _sideways;
  late final RawFocusShown _focus = RawFocusShown((_) => setState(() {}));

  // Whether the lines are wider than their room.
  bool _scrolls = false;

  // How far a press of an arrow scrolls, as Flutter's own keys do.
  static const double _step = 50;

  @override
  void initState() {
    super.initState();
    _sideways = ScrollController(keepScrollOffset: keepsOwnPlace(context));
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth == 0) {
      final scrolls = metrics.maxScrollExtent - metrics.minScrollExtent > 0.5;
      if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
    }
    return false;
  }

  void _scroll(_SidewaysIntent intent) {
    final position = _sideways.position;
    final onward = position.axisDirection == AxisDirection.right
        ? _step
        : -_step;
    position.moveTo(
      switch (intent.way) {
        _Sideways.left => position.pixels - onward,
        _Sideways.right => position.pixels + onward,
        _Sideways.start => position.minScrollExtent,
        _Sideways.end => position.maxScrollExtent,
      },
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 100),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _copy() async {
    final text = RawCodeLine.textOf(widget.lines);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _copied?.cancel();
    setState(() {
      _copied = Timer(const Duration(seconds: 2), () {
        setState(() => _copied = null);
      });
    });
    rawAnnounce(
      context,
      widget.copiedLabel ?? RawWidgetsLocalizations.of(context).copiedLabel,
    );
    widget.onCopy?.call();
  }

  @override
  void dispose() {
    _copied?.cancel();
    _focus.dispose();
    _sideways.dispose();
    super.dispose();
  }

  // The lines' numbers; a line taken away has none unless it is given.
  List<String> get _numbers {
    var last = 0;
    return [
      for (final line in widget.lines)
        if (line.number case final number?)
          '${line.change == RawLineChange.removed ? number : last = number}'
        else if (line.change == RawLineChange.removed)
          ''
        else
          '${++last}',
    ];
  }

  double _widthOf(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  // The room above and below the lines.
  EdgeInsets get _above =>
      EdgeInsets.only(top: widget.padding.top, bottom: widget.padding.bottom);

  // [lines], scrolling sideways where they are wider than their room.
  Widget _scrollable(Widget lines) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: LayoutBuilder(
          builder: (context, room) => SingleChildScrollView(
            controller: _sideways,
            scrollDirection: Axis.horizontal,
            // Inside, so that a scroll bar stands under the last line, not on
            // its letters.
            padding: _above,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: room.hasBoundedWidth ? room.maxWidth : 0,
              ),
              child: IntrinsicWidth(child: lines),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final code = DefaultTextStyle.of(context).style.merge(widget.textStyle);
    final quiet = code.merge(widget.numberStyle);
    // Every line as high as the first, whichever typeface its script falls back
    // to.
    final strut = StrutStyle.fromTextStyle(code, forceStrutHeight: true);
    final words = RawWidgetsLocalizations.of(context);
    final numbers = widget.lineNumbers ? _numbers : null;
    final signed = widget.lines.any((line) => line.change != null);
    final cell = _widthOf(context, '0', quiet);
    final longest = numbers == null
        ? 0
        : numbers.fold(1, (n, s) => s.length > n ? s.length : n);
    final padding = widget.padding;

    Widget row(int i) {
      final line = widget.lines[i];
      final change = line.change;
      final fill = change == null ? null : widget.rowColor?.call(change);
      final text = Text.rich(
        line.span ?? TextSpan(text: line.text),
        style: code,
        strutStyle: strut,
        softWrap: widget.wrap,
      );
      final row = Padding(
        padding: EdgeInsets.only(left: padding.left, right: padding.right),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (numbers != null)
              ExcludeSemantics(
                child: SelectionContainer.disabled(
                  child: SizedBox(
                    width: cell * (longest + 2),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: cell * 2),
                      child: Text(
                        numbers[i],
                        style: quiet,
                        textAlign: TextAlign.end,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
              ),
            if (signed)
              SelectionContainer.disabled(
                child: SizedBox(
                  width: cell * 2,
                  child: change == null
                      ? null
                      : Text(
                          change == RawLineChange.added ? '+' : '−',
                          semanticsLabel: change == RawLineChange.added
                              ? widget.addedLabel ?? words.codeLineAddedLabel
                              : widget.removedLabel ??
                                    words.codeLineRemovedLabel,
                          style: quiet.copyWith(
                            color: widget.signColor?.call(change),
                          ),
                        ),
                ),
              ),
            if (widget.wrap) Expanded(child: text) else text,
          ],
        ),
      );
      return MergeSemantics(
        child: fill == null ? row : ColoredBox(color: fill, child: row),
      );
    }

    Widget lines = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (var i = 0; i < widget.lines.length; i++) row(i)],
    );
    lines = widget.wrap
        ? Padding(padding: _above, child: lines)
        : _scrollable(lines);
    final scrolls = _scrolls && !widget.wrap;
    lines = FocusableActionDetector(
      enabled: scrolls,
      includeFocusSemantics: scrolls,
      onFocusChange: _focus.onFocusChange,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowLeft): _SidewaysIntent(
          _Sideways.left,
        ),
        SingleActivator(LogicalKeyboardKey.arrowRight): _SidewaysIntent(
          _Sideways.right,
        ),
        SingleActivator(LogicalKeyboardKey.home): _SidewaysIntent(
          _Sideways.start,
        ),
        SingleActivator(LogicalKeyboardKey.end): _SidewaysIntent(_Sideways.end),
      },
      actions: {
        _SidewaysIntent: CallbackAction<_SidewaysIntent>(
          onInvoke: (intent) {
            _scroll(intent);
            return null;
          },
        ),
      },
      child: lines,
    );
    return widget.builder(
      context,
      RawCodeBlockDetails(
        copied: _copied != null,
        isFocused: _focus.value,
        copy: _copy,
      ),
      Directionality(
        textDirection: widget.textDirection ?? TextDirection.ltr,
        child: lines,
      ),
    );
  }
}
