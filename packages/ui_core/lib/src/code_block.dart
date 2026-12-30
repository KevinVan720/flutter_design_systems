/// Lines of code, with their numbers and changes.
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

/// How a change to the code affects a line.
///
/// {@category Data display}
enum RawLineChange {
  /// The line is added.
  added,

  /// The line is removed.
  removed,
}

/// A line of a [RawCodeBlock].
///
/// {@category Data display}
@immutable
class RawCodeLine {
  /// A line with [text].
  const RawCodeLine(this.text, {this.change, this.number, this.span});

  /// The text, without a line break.
  final String text;

  /// Whether the line is added or removed; null for neither.
  final RawLineChange? change;

  /// The line number; null continues from the line before. A removed line isn't
  /// counted and shows no number, unless you give one.
  final int? number;

  /// The same text with colours; null for none.
  final InlineSpan? span;

  /// The lines of [code].
  static List<RawCodeLine> of(String code) => [
    for (final line in code.split('\n')) RawCodeLine(line),
  ];

  /// The text to copy for [lines]: without line numbers, signs and removed
  /// lines.
  static String textOf(Iterable<RawCodeLine> lines) => [
    for (final line in lines)
      if (line.change != RawLineChange.removed) line.text,
  ].join('\n');
}

/// What a [RawCodeBlock]'s builder gets to draw what is round the lines.
///
/// {@category Data display}
@immutable
class RawCodeBlockDetails {
  /// Made by the code block.
  const RawCodeBlockDetails({
    required this.copied,
    required this.isFocused,
    required this.copy,
  });

  /// Whether the code was just copied; true for two seconds.
  final bool copied;

  /// Whether the lines have the keyboard focus, for a focus ring.
  final bool isFocused;

  /// Copies the code.
  final VoidCallback copy;
}

/// Lines of code, with line numbers and added or removed lines if you want
/// them.
///
/// [builder] draws the frame and a button to copy the code. Long lines scroll
/// sideways, also with the arrow keys, unless you set [wrap].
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
  /// A code block with [lines].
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

  /// The text style of the code, with a monospace typeface.
  final TextStyle textStyle;

  /// The text style of the line numbers, added to [textStyle].
  final TextStyle? numberStyle;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether long lines wrap. When false, they scroll.
  final bool wrap;

  /// The direction of the lines; null is left to right in every language.
  final TextDirection? textDirection;

  /// The colour behind an added or a removed line; null for none.
  final Color? Function(RawLineChange change)? rowColor;

  /// The colour of the sign before an added or a removed line; null uses the
  /// colour of the line numbers.
  final Color? Function(RawLineChange change)? signColor;

  /// The space round the lines, which scrolls with them.
  final EdgeInsets padding;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// What a screen reader reads before an added line; null uses
  /// [RawWidgetsLocalizations.codeLineAddedLabel].
  final String? addedLabel;

  /// What a screen reader reads before a removed line; null uses
  /// [RawWidgetsLocalizations.codeLineRemovedLabel].
  final String? removedLabel;

  /// What a screen reader says when the code was copied; null uses
  /// [RawWidgetsLocalizations.copiedLabel].
  final String? copiedLabel;

  /// Builds what is round the lines in `child`, such as a frame with a button
  /// to copy the code.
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
