/// Labels that are given as widgets.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid.dart';
import '../localizations.dart';
import '../theme.dart';

/// The text "esc close" in the app's language ([TermLocalizations.closeKeyHint]).
///
/// A sheet has it at its bottom by itself.
class TermCloseHint extends StatelessWidget {
  /// The text for the key that closes a sheet.
  const TermCloseHint({super.key});

  @override
  Widget build(BuildContext context) =>
      Text(TermLocalizations.of(context).closeKeyHint);
}

/// [label], or its text if it is a [TermCloseHint].
Widget? termResolveHint(BuildContext context, Widget? label) =>
    label is TermCloseHint
    ? Text(TermLocalizations.of(context).closeKeyHint)
    : label;

/// [word] in lower case if the app is in English.
String termSmall(BuildContext context, String word) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
    ? word.toLowerCase()
    : word;

/// The text of [widget] if it is a [Text]; null for any other widget.
String? termTextOf(Widget? widget) => switch (widget) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [label] in [style], on whole cells.
Widget termLabel(
  BuildContext context,
  Widget label, {
  required TextStyle style,
  TextAlign? textAlign,
  int? maxLines,
  bool? softWrap,
  TextOverflow? overflow,
  TextDirection? textDirection,
  double? iconSize,
}) {
  if (label is Text) {
    final own = label.style;
    final merged = own == null ? style : style.merge(own);
    if (label.textSpan != null) {
      return Text.rich(
        label.textSpan!,
        key: label.key,
        style: merged,
        strutStyle: label.strutStyle,
        locale: label.locale,
        textScaler: label.textScaler,
        textWidthBasis: label.textWidthBasis,
        textHeightBehavior: label.textHeightBehavior,
        selectionColor: label.selectionColor,
        textAlign: label.textAlign ?? textAlign,
        maxLines: label.maxLines ?? maxLines,
        softWrap: label.softWrap ?? softWrap,
        overflow: label.overflow ?? overflow,
        textDirection: label.textDirection ?? textDirection,
        semanticsLabel: label.semanticsLabel,
      );
    }
    return Text(
      label.data!,
      key: label.key,
      style: merged,
      strutStyle: label.strutStyle,
      locale: label.locale,
      textScaler: label.textScaler,
      textWidthBasis: label.textWidthBasis,
      textHeightBehavior: label.textHeightBehavior,
      selectionColor: label.selectionColor,
      textAlign: label.textAlign ?? textAlign,
      maxLines: label.maxLines ?? maxLines,
      softWrap: label.softWrap ?? softWrap,
      overflow: label.overflow ?? overflow,
      textDirection: label.textDirection ?? textDirection,
      semanticsLabel: label.semanticsLabel,
    );
  }
  final grid = context.termGrid;
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    child: IconTheme.merge(
      data: IconThemeData(
        color: style.color,
        size: iconSize ?? grid.fontSize * 1.2,
      ),
      child: TermCellSnap(child: label),
    ),
  );
}

/// Keeps all lines as high as those of [style], in every script.
StrutStyle termStrut(TextStyle style) =>
    StrutStyle.fromTextStyle(style, forceStrutHeight: true);

/// Makes [child] whole cells wide and whole lines high.
class TermCellSnap extends SingleChildRenderObjectWidget {
  /// Puts [child] on whole cells.
  const TermCellSnap({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCellSnap(
    context.termGrid,
    Directionality.maybeOf(context) ?? TextDirection.ltr,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderCellSnap)
      ..grid = context.termGrid
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }
}

class _RenderCellSnap extends RenderShiftedBox {
  _RenderCellSnap(this._grid, this._textDirection) : super(null);

  TermGrid _grid;
  set grid(TermGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // Text reports its width rounded up to a whole pixel: under a pixel over is
  // no cell more.
  double _snap(double v, double unit, [double over = 0.99]) => unit <= 0
      ? v
      : ((v - over) / unit).ceil().clamp(v > 0 ? 1 : 0, 1 << 20) * unit;

  // A line of a fallback face (Arabic) is a little taller than the grid's: no
  // line more.
  double _snapLines(double v) =>
      _snap(v, _grid.lineHeight, _grid.lineHeight / 8);

  Size _sized(Size child, BoxConstraints constraints) => constraints.constrain(
    Size(_snap(child.width, _grid.cellWidth), _snapLines(child.height)),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _snap(child?.getMinIntrinsicWidth(height) ?? 0, _grid.cellWidth);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _snap(child?.getMaxIntrinsicWidth(height) ?? 0, _grid.cellWidth);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _snapLines(child?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _snapLines(child?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return _sized(c.getDryLayout(constraints.loosen()), constraints);
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints.loosen(), parentUsesSize: true);
    size = _sized(c.size, constraints);
    final dx = _textDirection == TextDirection.rtl
        ? size.width - c.size.width
        : 0.0;
    (c.parentData! as BoxParentData).offset = Offset(
      dx,
      (size.height - c.size.height) / 2,
    );
  }
}

/// Tells how wide [child] is.
class TermReportWidth extends SingleChildRenderObjectWidget {
  /// Tells [width] how wide [child] is.
  const TermReportWidth({super.key, required this.width, super.child});

  /// Is given the width.
  final ValueNotifier<double> width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportWidth(width);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReportWidth).width = width;
}

class _RenderReportWidth extends RenderProxyBox {
  _RenderReportWidth(this.width);

  ValueNotifier<double> width;

  @override
  void performLayout() {
    super.performLayout();
    if (width.value != size.width) width.value = size.width;
  }
}
